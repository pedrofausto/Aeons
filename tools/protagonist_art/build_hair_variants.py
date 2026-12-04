#!/usr/bin/env python3
"""Variações de cabelo do protagonista por traje (Artista Marcial, Armadura de Batalha), prancha 4×2.

Entrada: eras/act_01_tianxu/art/characters/variations/hair_variants_martial_8x.png
  8 células 384×512 (fundo magenta): busto no topo + 7 poses pequenas
  (linha de cima: parado, guarda, golpe · linha de baixo: corrida 1, corrida 2, salto, agachado).

Saída em core/ui/art/protagonist/<traje>/ (um conjunto por id de AvatarOptions.HAIR_STYLES):
  hair_<id>_poses.png  7 quadros de 256 px (ampliação ×2 sem filtro; pés em y=244)
  hair_<id>_4x4.png    sheet de batalha (parado/corrida/ataque/dano), formato de sheet_youxia_4x4
  hair_<id>_bust.png   retrato de diálogo 192×192 (pipeline de tools/portraits)

Uso: python3 -I tools/protagonist_art/build_hair_variants.py [--only martial,armor]
"""
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(ROOT / "tools" / "portraits"))
from build_protagonist_sheets import components, key_and_despill  # noqa: E402
from build_portraits import keep_main_figure, stylize  # noqa: E402

# traje → (prancha, pasta de saída, id do estilo por célula em ordem de leitura).
# A célula 0 (coque alto + cabelo longo) é o visual do protagonista do Ato I: reserva "coque_longo".
SETS = {
    "martial": ("eras/act_01_tianxu/art/characters/variations/hair_variants_martial_8x.png",
                ["coque_longo", "rabo_de_cavalo", "curto", "longo_solto",
                 "meio_preso", "tranca", "espetado", "coque"]),
    "armor": ("eras/act_01_tianxu/art/characters/variations/hair_variants_armor_8x.png",
                ["coque_longo", "rabo_de_cavalo", "curto", "meio_preso",
                 "longo_solto", "tranca", "espetado", "coque"]),
    "robe": ("eras/act_01_tianxu/art/characters/variations/hair_variants_robe_8x.png",
             ["coque_longo", "rabo_de_cavalo", "curto", "meio_preso",
              "longo_solto", "tranca", "espetado", "coque"]),
    # Hanfu de Jade: 4 células numa só linha, células de 384×585 (abaixo, sprites de ação grandes,
    # fora do recorte por enquanto).
    "jade": ("eras/act_01_tianxu/art/characters/variations/hair_variants_jade_4x.png",
             ["coque_longo", "meio_preso", "curto", "rabo_de_cavalo"], 585),
}
OUT_ROOT = ROOT / "core/ui/art/protagonist"
CELL = (384, 512)
SCALE = 2
FRAME = 256
BASELINE = 244
# quadros das poses → sheet 4×4 (linhas parado / corrida / ataque / dano)
SHEET_ROWS = [[0, 0, 1, 0], [3, 4, 3, 4], [1, 2, 2, 1], [6, 5, 6, 0]]


def split_cell(comps, cx0, cy0):
    inside = [c for c in comps if cx0 <= c[2][0] < cx0 + CELL[0] and cy0 <= c[2][1] < cy0 + CELL[1]]
    inside.sort(key=lambda c: -len(c[0]))
    bust, rest = inside[0], inside[1:]
    while len([c for c in rest if len(c[0]) >= 1000]) < 7:  # figuras fundidas (capas encostadas)
        rest = _split_vertical(rest)
    figures = [[c] for c in rest[:7]]  # as 7 maiores (rest já vem por tamanho decrescente)
    for c in rest[7:]:  # rastros de golpe e pedaços de espada vão para a figura mais próxima
        b = c[1]
        best = min(figures, key=lambda f: _gap(b, f[0][1]))
        best.append(c)
    # ordem: linha de cima (3, por x) e linha de baixo (corridas por x, depois salto e agachado)
    figures.sort(key=lambda f: f[0][1][1])
    top = sorted(figures[:3], key=lambda f: f[0][1][0])
    bottom = figures[3:]
    runs = sorted(sorted(bottom, key=lambda f: f[0][1][3] - f[0][1][1])[-2:], key=lambda f: f[0][1][0])
    others = sorted([f for f in bottom if f not in runs], key=lambda f: f[0][1][3])
    return bust, top + runs + others


def _split_vertical(rest):
    """Separa o maior componente do canto inferior direito (salto + agachado unidos)
    cortando na linha horizontal menos povoada da faixa central do seu bbox."""
    target = max(rest[:7], key=lambda c: c[1][0] + c[1][1])
    pts, (x0, y0, x1, y1), _ = target
    counts = {}
    for _, y in pts:
        counts[y] = counts.get(y, 0) + 1
    lo, hi = y0 + (y1 - y0) * 0.35, y0 + (y1 - y0) * 0.8
    cut = min((y for y in range(int(lo), int(hi))), key=lambda y: counts.get(y, 0))
    parts = []
    for sel in (lambda y: y < cut, lambda y: y >= cut):
        sub = [(x, y) for x, y in pts if sel(y)]
        xs = [x for x, _ in sub]; ys = [y for _, y in sub]
        box = (min(xs), min(ys), max(xs) + 1, max(ys) + 1)
        parts.append((sub, box, (sum(xs) / len(xs), sum(ys) / len(ys))))
    rest = [c for c in rest if c is not target] + parts
    return sorted(rest, key=lambda c: -len(c[0]))


def _gap(a, b):
    dx = max(0, max(a[0], b[0]) - min(a[2], b[2]))
    dy = max(0, max(a[1], b[1]) - min(a[3], b[3]))
    return dx + dy


def render(src_px, comps):
    x0 = min(c[1][0] for c in comps); y0 = min(c[1][1] for c in comps)
    x1 = max(c[1][2] for c in comps); y1 = max(c[1][3] for c in comps)
    tile = Image.new("RGBA", (x1 - x0, y1 - y0), (0, 0, 0, 0))
    tp = tile.load()
    for pts, _, _ in comps:
        for x, y in pts:
            tp[x - x0, y - y0] = src_px[x, y]
    return tile, (x0, y0, x1, y1)


def main():
    global CELL
    only = sys.argv[sys.argv.index("--only") + 1].split(",") if "--only" in sys.argv else list(SETS)
    for set_id in only:
        source, ids, *height = SETS[set_id]
        CELL = (384, height[0] if height else 512)
        build_set(set_id, source, ids)


def build_set(set_id, source, cell_ids):
    out_dir = OUT_ROOT / set_id
    rgba = key_and_despill(Image.open(ROOT / source).convert("RGB"))
    px = rgba.load()
    comps = components(rgba)
    out_dir.mkdir(parents=True, exist_ok=True)
    for i, hair_id in enumerate(cell_ids):
        cx0, cy0 = (i % 4) * CELL[0], (i // 4) * CELL[1]
        bust, figures = split_cell(comps, cx0, cy0)
        btile, _ = render(px, [bust])
        btile = keep_main_figure(btile).transpose(Image.FLIP_LEFT_RIGHT)  # olhar à direita
        stylize(btile, 192, 40, 14).save(out_dir / f"hair_{hair_id}_bust.png")
        frames = []
        for fig in figures:
            tile, box = render(px, fig)
            big = tile.resize((tile.width * SCALE, tile.height * SCALE), Image.NEAREST)
            frames.append((big, box))
        main_fig = frames[0][1]
        anchor_x = (main_fig[0] + main_fig[2]) / 2  # centro do corpo parado → x=128
        strip = Image.new("RGBA", (FRAME * len(frames), FRAME), (0, 0, 0, 0))
        cells = []
        for n, (big, box) in enumerate(frames):
            frame = Image.new("RGBA", (FRAME, FRAME), (0, 0, 0, 0))
            cx = (box[0] + box[2]) / 2 if n else anchor_x
            frame.paste(big, (int(FRAME / 2 - (cx - box[0]) * SCALE), BASELINE - big.height), big)
            strip.alpha_composite(frame, (n * FRAME, 0))
            cells.append(frame)
        strip.save(out_dir / f"hair_{hair_id}_poses.png")
        sheet = Image.new("RGBA", (FRAME * 4, FRAME * 4), (0, 0, 0, 0))
        for r, row in enumerate(SHEET_ROWS):
            for c, idx in enumerate(row):
                sheet.alpha_composite(cells[idx], (c * FRAME, r * FRAME))
        if not (out_dir / f"hair_{hair_id}_combat.json").exists():  # senão: build_combat_sequences
            sheet.save(out_dir / f"hair_{hair_id}_4x4.png")
        print(f"OK {set_id}/{hair_id:<15} {len(frames)} poses")


if __name__ == "__main__":
    main()
