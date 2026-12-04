#!/usr/bin/env python3
"""Máscaras de cabelo para recolorir a arte pintada do protagonista no jogo (HairTint).

Para cada hair_<id>_{bust,poses,4x4,combat}.png em core/ui/art/protagonist/<traje>/ gera
hair_<id>_<tipo>_hairmask.png (RGB, sem perda):
  R = 1 onde é cabelo · G = sombreado relativo (luminância / luminância média do cabelo × 0,5)
O shader faz  cor_final = cor_escolhida × G × 2  dentro da máscara — mantém luz e sombra do
desenho, troca só o matiz/valor do cabelo.

Detecção: cor de referência = topo da cabeça (no busto, as primeiras linhas; nas poses, o
topo do quadro parado). Candidatos = cromaticidade próxima da referência + luminância numa
faixa em torno dela, só na região da cabeça; no busto, apenas o que está ligado ao topo
(flood-fill), o que evita pegar a roupa de cor parecida.

Uso: python3 -I tools/protagonist_art/build_hair_masks.py
"""
from collections import deque
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "core/ui/art/protagonist"
OUTLINE = (13, 17, 23)
FRAME = 256
SHEET_ROWS = [[0, 0, 1, 0], [3, 4, 3, 4], [1, 2, 2, 1], [6, 5, 6, 0]]  # = build_hair_variants
CHROMA_TOL = 0.10
SHORT_HAIR = {"curto", "espetado", "coque"}  # não chegam aos ombros: logo abaixo do pescoço é roupa
BELOW_NECK = {True: 0.06, False: 0.30}     # fração da altura do busto que o cabelo pode descer


def lum(c):
    return (0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]) / 255.0


def chroma(c):
    s = c[0] + c[1] + c[2] + 1e-6
    return (c[0] / s, c[1] / s, c[2] / s)


def is_skin(p):
    return p[0] > p[1] > p[2] and p[0] - p[2] > 30 and lum(p) > 0.30


def is_warm(p, ref=None):
    """Tom quente = pele, fita creme, couro. Com `ref`, deixa passar cabelo quente de verdade:
    prata com reflexo quase branco (limiar alto) e marrom escuro (só se for escuro como o cabelo)."""
    if not (p[0] - p[2] > 10 and lum(p) > 0.12):
        return False
    if ref is None:
        return True
    if ref[1] >= 0.5:
        return p[0] - p[2] > 30
    return lum(p) > ref[1] * 2.2 + 0.05 or p[0] - p[2] > 45


def reference(img, box, frac):
    """Mediana (cromaticidade, luminância) dos pixels não-quentes da fração superior do bbox
    (exclui pele, fitas creme e contorno)."""
    px = img.load()
    x0, y0, x1, y1 = box
    samples = [px[x, y] for y in range(y0, y0 + max(3, int((y1 - y0) * frac))) for x in range(x0, x1)
               if px[x, y][3] > 128 and px[x, y][:3] != OUTLINE and not is_warm(px[x, y])]
    if not samples:
        return None
    ls = sorted(lum(p) for p in samples)
    cs = [sorted(chroma(p)[i] for p in samples) for i in range(3)]
    mid = len(samples) // 2
    return (cs[0][mid], cs[1][mid], cs[2][mid]), ls[mid]


def is_hair(p, ref):
    if p[3] <= 128 or p[:3] == OUTLINE or is_warm(p, ref):
        return False
    cref, lref = ref
    l = lum(p)
    dist = sum(abs(chroma(p)[i] - cref[i]) for i in range(3))
    if lref < 0.30:  # cabelo escuro: cromaticidade instável no escuro, vale mais o valor
        return l <= max(0.25, lref * 1.8) and (dist < 0.14 or l < 0.12)
    # no escuro a cromaticidade oscila mais (azul-marinho do rabo): a tolerância cresce com o escuro
    tol = CHROMA_TOL * (1 + 0.15 / (l + 0.05))
    return dist <= tol and lref * 0.25 - 0.02 <= l <= max(lref * 2.2, lref + 0.25)


def neck_row(img, box):
    """(linha do pescoço, faixa x do rosto). Pescoço: abaixo da linha mais larga de pele (bochechas), a 1ª em que a
    largura de pele cai para menos de 55% — o decote do traje não conta."""
    px = img.load()
    x0, y0, x1, y1 = box
    widths = []
    for y in range(y0, y0 + int((y1 - y0) * 0.7)):
        best = run = 0  # maior trecho contínuo de pele (frisos dourados são finos e soltos)
        end = 0
        for x in range(x0, x1):
            run = run + 1 if px[x, y][3] > 128 and is_skin(px[x, y]) else 0
            if run > best:
                best, end = run, x
        widths.append((y, best, end))
    if not widths or max(w for _, w, _ in widths) == 0:
        return y1, (0, 0)
    peak_y, peak_w, peak_end = max(widths, key=lambda e: e[1])
    face = (peak_end - peak_w, peak_end)
    for y, w, _ in widths:
        if y > peak_y and w < peak_w * 0.55:
            return y, face
    return y1, face


def mask_region(img, mask, box, ref, head_frac, flood, below=0.30):
    """Marca cabelo em `box`: fração superior do bbox; cabelo escuro para no pescoço
    (abaixo dele a roupa escura se confunde com o cabelo)."""
    px, mp = img.load(), mask.load()
    x0, y0, x1, y1 = box
    limit = y0 + int((y1 - y0) * head_frac)
    cand = {(x, y) for y in range(y0, limit) for x in range(x0, x1) if is_hair(px[x, y], ref)}
    if flood and ref[1] < 0.30:
        # cabelo escuro × roupa escura: abaixo do pescoço, só dentro da largura da cabeça
        neck, (fx0, fx1) = neck_row(img, box)
        head_xs = [x for x, y in cand if y < neck]
        if head_xs:
            hx0, hx1 = min(head_xs) - 4, max(head_xs) + 4
            # abaixo do queixo: lados do rosto (mechas), nunca o centro (gola/colarinho)
            cand = {(x, y) for x, y in cand if y < neck or (hx0 <= x <= hx1 and not fx0 - 2 <= x <= fx1 + 2)}
            cand = {(x, y) for x, y in cand if y < neck + int((y1 - y0) * below)}
    if flood:  # só o que está ligado às linhas do topo da cabeça
        seeds = deque(p for p in cand if p[1] < y0 + max(4, (y1 - y0) // 8))
        keep = set(seeds)
        while seeds:
            x, y = seeds.popleft()
            for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1), (x + 1, y + 1), (x - 1, y + 1)):
                if n in cand and n not in keep:
                    keep.add(n)
                    seeds.append(n)
        cand = keep
    lref = ref[1]
    for x, y in cand:
        shade = min(1.0, 0.5 * lum(px[x, y]) / max(lref, 0.02))
        mp[x, y] = (255, int(shade * 255), 0)


def opaque_box(img, region):
    crop = img.crop(region).getchannel("A").point(lambda a: 255 if a > 128 else 0)
    b = crop.getbbox()
    return None if b is None else (region[0] + b[0], region[1] + b[1], region[0] + b[2], region[1] + b[3])


def bust_mask(path, short=False):
    img = Image.open(path).convert("RGBA")
    mask = Image.new("RGB", img.size, (0, 0, 0))
    box = opaque_box(img, (0, 0, img.width, img.height))
    ref = reference(img, box, 0.22)
    if ref:
        mask_region(img, mask, box, ref, 0.85, True, BELOW_NECK[short])
    return mask


def poses_mask(path):
    img = Image.open(path).convert("RGBA")
    mask = Image.new("RGB", img.size, (0, 0, 0))
    idle = opaque_box(img, (0, 0, FRAME, FRAME))
    ref = reference(img, idle, 0.12) if idle else None
    for n in range(img.width // FRAME):
        box = opaque_box(img, (n * FRAME, 0, (n + 1) * FRAME, FRAME))
        if box and ref:
            mask_region(img, mask, box, ref, 0.30 if ref[1] >= 0.30 else 0.20, False)
    return mask


def grid_mask(path):
    """Máscara de uma sheet em grade de 256 px (4×4 ou sequências de combate); referência de
    cor no quadro (0, 0), o personagem parado."""
    img = Image.open(path).convert("RGBA")
    mask = Image.new("RGB", img.size, (0, 0, 0))
    idle = opaque_box(img, (0, 0, FRAME, FRAME))
    ref = reference(img, idle, 0.12) if idle else None
    body = img.copy()  # bbox sem rastro de golpe nem lâmina erguida (claros), que deslocam a cabeça
    body.putalpha(Image.eval(img.convert("L"), lambda v: 0 if v > 190 else 255))
    body = Image.composite(body, Image.new("RGBA", img.size), img.getchannel("A"))
    for r in range(img.height // FRAME):
        for c in range(img.width // FRAME):
            box = opaque_box(body, (c * FRAME, r * FRAME, (c + 1) * FRAME, (r + 1) * FRAME))
            if box and ref:
                mask_region(img, mask, box, ref, 0.30 if ref[1] >= 0.30 else 0.20, False)
    return mask


def write_import(png):
    """Importação sem perda e sem compressão VRAM (a máscara é dado, não imagem). Só cria quando
    falta: o Godot completa o .import (uid, path) e o versionado não deve voltar à versão enxuta."""
    rel = png.relative_to(ROOT).as_posix()
    dest = png.with_name(png.name + ".import")
    if dest.exists():
        return
    dest.write_text(
        '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\n'
        f'source_file="res://{rel}"\n\n[params]\n\ncompress/mode=0\ncompress/high_quality=false\n'
        'compress/lossy_quality=0.7\nmipmaps/generate=false\nroughness/mode=0\n'
        'process/fix_alpha_border=false\nprocess/premult_alpha=false\ndetect_3d/compress_to=0\n',
        encoding="utf-8")


def main():
    for outfit in sorted(p for p in ART.iterdir() if p.is_dir()):
        for poses in sorted(outfit.glob("hair_*_poses.png")):
            base = poses.name[:-len("_poses.png")]
            pm = poses_mask(poses)
            sheet = Image.new("RGB", (FRAME * 4, FRAME * 4), (0, 0, 0))
            for r, row in enumerate(SHEET_ROWS):
                for c, idx in enumerate(row):
                    sheet.paste(pm.crop((idx * FRAME, 0, (idx + 1) * FRAME, FRAME)), (c * FRAME, r * FRAME))
            outs = {
                outfit / f"{base}_poses_hairmask.png": pm,
                outfit / f"{base}_4x4_hairmask.png": sheet,
                outfit / f"{base}_bust_hairmask.png": bust_mask(outfit / f"{base}_bust.png", base[5:] in SHORT_HAIR),
            }
            combat = outfit / f"{base}_combat.png"
            if combat.exists():  # sheet 4×4 refeita por build_combat_sequences: máscara própria
                outs[outfit / f"{base}_4x4_hairmask.png"] = grid_mask(outfit / f"{base}_4x4.png")
                outs[outfit / f"{base}_combat_hairmask.png"] = grid_mask(combat)
            for dest, img in outs.items():
                img.save(dest)
                write_import(dest)
            print(f"OK {outfit.name}/{base}")


if __name__ == "__main__":
    main()
