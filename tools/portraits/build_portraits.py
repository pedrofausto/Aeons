#!/usr/bin/env python3
"""Gera retratos de diálogo (Spec_Retratos_Dialogo_HD_Ogre_Battle.md) a partir de arte existente.

Para cada entrada de portraits_manifest.json:
  1. recorta o quadro da folha de origem (grade cols×rows, índice `frame`);
  2. remove o fundo (alfa da PNG, ou flood-fill a partir das bordas para JPG);
  3. recorta o busto em quadrado (`bust` = [x0, y0, x1, y1] no quadro; ou automático);
  4. amplia até 128 (192 para chefes), binariza o alfa, reduz a paleta e aplica
     contorno #0D1117 — PNG-32 transparente, olhando para a direita.

Uso:  python3 -I tools/portraits/build_portraits.py [--only id1,id2] [--sheet saida.png]
Arte nova gerada por IA: coloque o PNG em tools/portraits/inbox/<id>.png (busto já
enquadrado, fundo transparente ou liso) — ela substitui a origem da entrada de mesmo id.
"""
import json
import sys
from collections import deque
from pathlib import Path

from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
OUTLINE = (13, 17, 23, 255)  # #0D1117


def load_frame(entry):
    inbox = HERE / "inbox" / f"{entry['id']}.png"
    if inbox.exists():
        return Image.open(inbox).convert("RGBA"), True
    img = Image.open(ROOT / entry["source"]).convert("RGBA")
    cols, rows = entry.get("grid", [1, 1])
    fw, fh = img.width // cols, img.height // rows
    idx = entry.get("frame", 0)
    x, y = (idx % cols) * fw, (idx // cols) * fh
    return img.crop((x, y, x + fw, y + fh)), False


def remove_background(img, tol):
    """Flood-fill a partir das bordas: pixels parecidos com o fundo viram transparentes."""
    px = img.load()
    w, h = img.size
    if any(px[x, y][3] < 250 for x in range(0, w, 4) for y in range(0, h, 4)):
        return img  # já tem alfa
    border = [px[x, 0] for x in range(w)] + [px[x, h - 1] for x in range(w)]
    border += [px[0, y] for y in range(h)] + [px[w - 1, y] for y in range(h)]
    bg = tuple(sorted(c[i] for c in border)[len(border) // 2] for i in range(3))

    def near(c):
        return sum(abs(c[i] - bg[i]) for i in range(3)) <= tol

    seen = bytearray(w * h)
    q = deque()
    for x in range(w):
        q.extend([(x, 0), (x, h - 1)])
    for y in range(h):
        q.extend([(0, y), (w - 1, y)])
    while q:
        x, y = q.popleft()
        i = y * w + x
        if seen[i] or not near(px[x, y]):
            continue
        seen[i] = 1
        px[x, y] = (0, 0, 0, 0)
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < w and 0 <= ny < h and not seen[ny * w + nx]:
                q.append((nx, ny))
    return img


def _runs(alpha, y, w):
    """Trechos opacos contíguos da linha y: [(x0, x1), ...]."""
    runs, start = [], None
    for x in range(w):
        on = alpha[x, y] > 128
        if on and start is None:
            start = x
        elif not on and start is not None:
            runs.append((start, x))
            start = None
    if start is not None:
        runs.append((start, w))
    return runs


def auto_bust(img, ratio):
    """Busto automático: ignora formas finas (lanças, halos, glaives) e acha o topo da
    cabeça como a 1ª linha com um trecho opaco largo; o quadrado cobre ~`ratio` do corpo."""
    w, h = img.size
    alpha = img.getchannel("A").load()
    bbox = img.getchannel("A").point(lambda a: 255 if a > 128 else 0).getbbox()
    if not bbox:
        return (0, 0, w, h)
    body_h = bbox[3] - bbox[1]
    min_run = max(3, int(body_h * 0.055))
    top, centers = None, []
    for y in range(bbox[1], bbox[3]):
        wide = [r for r in _runs(alpha, y, w) if r[1] - r[0] >= min_run]
        if wide:
            if top is None:
                top = y
            r = max(wide, key=lambda r: r[1] - r[0])
            centers.append((r[0] + r[1]) / 2)
            if len(centers) >= max(4, int(body_h * 0.08)):
                break
    if top is None:
        return bbox
    cx = sum(centers) / len(centers)
    size = int(body_h * ratio)
    y0 = top - size // 10
    return (int(cx - size / 2), y0, int(cx + size / 2), y0 + size)


def stylize(img, size, colors, margin_top):
    """Amplia o busto, binariza alfa, reduz paleta e contorna — estética pixel-art HD."""
    content = size - margin_top
    scale = content / img.height
    w = max(1, round(img.width * scale))
    big = img.resize((w, content), Image.LANCZOS).filter(ImageFilter.UnsharpMask(1.2, 60, 2))
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.alpha_composite(big, ((size - w) // 2, margin_top))
    alpha = canvas.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
    rgb = canvas.convert("RGB").quantize(colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    out = rgb.convert("RGBA")
    out.putalpha(alpha)
    px = out.load()
    src = out.copy().load()
    for y in range(size - 1):  # sem contorno na borda inferior (busto ancorado na caixa)
        for x in range(size):
            if src[x, y][3]:
                continue
            for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if 0 <= nx < size and 0 <= ny < size and src[nx, ny][3]:
                    px[x, y] = OUTLINE
                    break
    return out


def keep_main_figure(img, min_share=0.08):
    """Remove fragmentos soltos: mantém só componentes opacos com >= `min_share` da área
    do maior (8-conexo) — elimina pontas de armas vizinhas, drones e talismãs recortados."""
    w, h = img.size
    a = img.getchannel("A").load()
    label = [0] * (w * h)
    sizes = {}
    cur = 0
    for sy in range(h):
        for sx in range(w):
            if a[sx, sy] <= 128 or label[sy * w + sx]:
                continue
            cur += 1
            q = deque([(sx, sy)])
            label[sy * w + sx] = cur
            n = 0
            while q:
                x, y = q.popleft()
                n += 1
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        nx, ny = x + dx, y + dy
                        if 0 <= nx < w and 0 <= ny < h and not label[ny * w + nx] and a[nx, ny] > 128:
                            label[ny * w + nx] = cur
                            q.append((nx, ny))
            sizes[cur] = n
    if not sizes:
        return img
    biggest = max(sizes.values())
    keep = {k for k, v in sizes.items() if v >= biggest * min_share}
    out = img.copy()
    px = out.load()
    for y in range(h):
        for x in range(w):
            if label[y * w + x] and label[y * w + x] not in keep:
                px[x, y] = (0, 0, 0, 0)
    return out


def despill_magenta(img):
    """Arte gerada sobre magenta: tira o tom lilás que vaza nas bordas e em metais."""
    px = img.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = px[x, y]
            e = min(r, b) - g
            if a and e > 0:
                px[x, y] = (r - e, g, b - e, a)
    return img


def _ellipse_mask(img):
    """Recorte oval (arte sem fundo liso, ex.: retrato pintado do Demiurgo)."""
    from PIL import ImageDraw
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).ellipse((0, 0, img.width - 1, int(img.height * 1.25)), fill=255)
    out = img.copy()
    out.putalpha(mask)
    return out


def debug_sheet(manifest, path):
    """Quadro de origem (sem fundo) com o retângulo do busto, para revisar enquadramentos."""
    from PIL import ImageDraw
    tiles = []
    for entry in manifest:
        frame, _ = load_frame(entry)
        frame = remove_background(frame, entry.get("bg_tol", 60))
        box = entry.get("bust") or auto_bust(frame, entry.get("ratio", 0.30))
        tile = Image.new("RGBA", frame.size, (60, 140, 200, 255))
        tile.alpha_composite(frame)
        d = ImageDraw.Draw(tile)
        d.rectangle(box, outline=(255, 255, 0, 255))
        d.text((2, 2), entry["id"], fill=(255, 255, 255, 255))
        tile.thumbnail((256, 256))
        tiles.append(tile)
    cols = 6
    sheet = Image.new("RGBA", (cols * 258, ((len(tiles) + cols - 1) // cols) * 258), (30, 30, 30, 255))
    for i, t in enumerate(tiles):
        sheet.alpha_composite(t, ((i % cols) * 258, (i // cols) * 258))
    sheet.save(path)


def build(entry):
    frame, from_inbox = load_frame(entry)
    frame = remove_background(frame, entry.get("bg_tol", 60))
    if entry.get("despill"):
        frame = despill_magenta(frame)
    box = entry.get("bust") if not from_inbox else None
    if from_inbox:
        box = frame.getchannel("A").getbbox() or (0, 0, frame.width, frame.height)
    elif not box:
        box = auto_bust(frame, entry.get("ratio", 0.30))
    entry["_box"] = list(box)
    bust = frame.crop(tuple(box))
    if entry.get("mask") == "ellipse":
        bust = _ellipse_mask(bust)
    else:
        bust = keep_main_figure(bust, entry.get("min_share", 0.08))
    if entry.get("flip"):
        bust = bust.transpose(Image.FLIP_LEFT_RIGHT)
    size = entry.get("size", 128)
    return stylize(bust, size, entry.get("colors", 40), entry.get("margin_top", 10 if size == 128 else 14))


def main():
    manifest = json.loads((HERE / "portraits_manifest.json").read_text(encoding="utf-8"))
    only = None
    sheet_path = None
    args = sys.argv[1:]
    if "--only" in args:
        only = set(args[args.index("--only") + 1].split(","))
    if "--sheet" in args:
        sheet_path = Path(args[args.index("--sheet") + 1])
    if "--debug" in args:
        entries = [e for e in manifest["portraits"] if not only or e["id"] in only]
        debug_sheet(entries, Path(args[args.index("--debug") + 1]))
        return
    results = []
    for entry in manifest["portraits"]:
        if only and entry["id"] not in only:
            continue
        out = build(entry)
        dest = ROOT / entry["out"]
        dest.parent.mkdir(parents=True, exist_ok=True)
        out.save(dest)
        results.append(out)
        print(f"OK {entry['id']:<22} {out.size[0]}x{out.size[1]} -> {entry['out']}")
    if sheet_path and results:
        cell = 196
        cols = 6
        rows = (len(results) + cols - 1) // cols
        sheet = Image.new("RGBA", (cols * cell, rows * cell), (64, 160, 220, 255))
        for i, img in enumerate(results):
            sheet.alpha_composite(img, ((i % cols) * cell + (cell - img.width) // 2, (i // cols) * cell + (cell - img.height) // 2))
        sheet.save(sheet_path)


if __name__ == "__main__":
    main()
