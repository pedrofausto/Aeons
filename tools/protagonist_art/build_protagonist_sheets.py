#!/usr/bin/env python3
"""Converte as sheets 5×5 dos protagonistas (JPG, fundo magenta) para o formato 4×4 do jogo.

Entrada  (manifest.json → "sheets"): eras/act_0N/art/characters/variations/sheet_5x5_*.jpg
Saída    : PNG-32 transparente 1024×1024, quadros de 256 px (mesmo formato de sheet_youxia_4x4):
           linha 0 = parado · 1 = corrida · 2 = ataque · 3 = esquiva/dano (BattleUnit3D.play_anim).
           A 5ª linha da origem (poses especiais) vira <out>_poses.png (1×5) para usos futuros.

Etapas: chroma-key do magenta → despill (tira o tom lilás de espadas/bordas) → componentes
conexos atribuídos à célula pelo centro → cada quadro colado em 256 px preservando o
movimento autoral (deslocamento único por folha no eixo X; base dos pés por linha em y≈244).

Uso: python3 -I tools/protagonist_art/build_protagonist_sheets.py [--only act01,act02]
"""
import json
import sys
from collections import deque
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
FRAME = 256
BASELINE = 244
KEY_THRESHOLD = 95   # min(r,b) - g acima disto = fundo magenta
MIN_COMPONENT = 40   # px; ruído de JPG abaixo disto é descartado
BODY_HEIGHT = 205    # altura do corpo parado (px), como em sheet_youxia_4x4


def key_and_despill(img):
    """Fundo magenta → alfa 0; nos pixels restantes remove o excesso de magenta."""
    rgba = img.convert("RGBA")
    px = rgba.load()
    w, h = rgba.size
    for y in range(h):
        for x in range(w):
            r, g, b, _ = px[x, y]
            excess = min(r, b) - g
            if excess > KEY_THRESHOLD:
                px[x, y] = (0, 0, 0, 0)
            elif excess > 0:
                px[x, y] = (r - excess, g, b - excess, 255)
    return rgba


def components(rgba):
    """Rotula componentes opacos (8-conexo). Devolve lista de (pixels, bbox)."""
    w, h = rgba.size
    a = rgba.getchannel("A").load()
    seen = bytearray(w * h)
    out = []
    for sy in range(h):
        for sx in range(w):
            if a[sx, sy] == 0 or seen[sy * w + sx]:
                continue
            seen[sy * w + sx] = 1
            q = deque([(sx, sy)])
            pts = []
            x0, y0, x1, y1 = sx, sy, sx, sy
            while q:
                x, y = q.popleft()
                pts.append((x, y))
                x0, y0, x1, y1 = min(x0, x), min(y0, y), max(x1, x), max(y1, y)
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        nx, ny = x + dx, y + dy
                        if 0 <= nx < w and 0 <= ny < h and a[nx, ny] and not seen[ny * w + nx]:
                            seen[ny * w + nx] = 1
                            q.append((nx, ny))
            if len(pts) >= MIN_COMPONENT:
                cx = sum(x for x, _ in pts) / len(pts)
                cy = sum(y for _, y in pts) / len(pts)
                out.append((pts, (x0, y0, x1 + 1, y1 + 1), (cx, cy)))
    return out


def split_cells(rgba, grid):
    """Agrupa componentes por célula (centro de massa — rastros de golpe que invadem a
    célula vizinha não arrastam o quadro). Fragmentos pequenos e soltos longe do corpo
    principal são descartados. Cada célula → (imagem, bbox relativo à célula)."""
    cols, rows = grid
    cw, ch = rgba.width / cols, rgba.height / rows
    src = rgba.load()
    cells = {}
    for pts, box, (cx, cy) in components(rgba):
        for (c, r), part in _split_fused(pts, cw, ch, cols, rows, (cx, cy)).items():
            xs = [x for x, _ in part]; ys = [y for _, y in part]
            cells.setdefault((c, r), []).append((part, (min(xs), min(ys), max(xs) + 1, max(ys) + 1)))
    result = {}
    for (c, r), comps in cells.items():
        main = max(comps, key=lambda e: len(e[0]))
        mb = main[1]
        comps = [e for e in comps if len(e[0]) >= len(main[0]) * 0.03 or _touches(e[1], mb)]
        ox, oy = int(c * cw), int(r * ch)
        bx0 = min(b[0] for _, b in comps); by0 = min(b[1] for _, b in comps)
        bx1 = max(b[2] for _, b in comps); by1 = max(b[3] for _, b in comps)
        tile = Image.new("RGBA", (bx1 - bx0, by1 - by0), (0, 0, 0, 0))
        tp = tile.load()
        for pts, _ in comps:
            for x, y in pts:
                tp[x - bx0, y - by0] = src[x, y]
        # bbox relativo à origem da célula, para preservar o movimento entre quadros
        result[(c, r)] = (tile, (bx0 - ox, by0 - oy, bx1 - ox, by1 - oy))
    return result


def _split_fused(pts, cw, ch, cols, rows, centroid):
    """Duas figuras vizinhas fundidas (rastro de golpe encostando na espada ao lado):
    se ≥2 células têm ≥20% dos pixels, divide pela célula de cada pixel; senão, centro de massa."""
    by_cell = {}
    for x, y in pts:
        by_cell.setdefault((min(cols - 1, int(x / cw)), min(rows - 1, int(y / ch))), []).append((x, y))
    big = [k for k, v in by_cell.items() if len(v) >= len(pts) * 0.2]
    if len(big) >= 2:
        return by_cell
    return {(min(cols - 1, int(centroid[0] / cw)), min(rows - 1, int(centroid[1] / ch))): pts}


def _touches(a, b):
    return a[0] < b[2] and b[0] < a[2] and a[1] < b[3] and b[1] < a[3]


def rescale(cells, factor):
    """Normaliza a altura do corpo: Lanczos + alfa binarizado (borda nítida de pixel-art)."""
    if abs(factor - 1.0) < 0.02:
        return cells
    out = {}
    for key, (tile, (x0, y0, x1, y1)) in cells.items():
        big = tile.resize((max(1, round(tile.width * factor)), max(1, round(tile.height * factor))), Image.LANCZOS)
        big.putalpha(big.getchannel("A").point(lambda a: 255 if a >= 128 else 0))
        out[key] = (big, (x0 * factor, y0 * factor, x0 * factor + big.width, y0 * factor + big.height))
    return out


def build(entry):
    src = Image.open(ROOT / entry["source"]).convert("RGB")
    cells = split_cells(key_and_despill(src), entry.get("grid", [5, 5]))
    row_map = entry.get("rows", [0, 1, 2, 3])
    col_map = entry.get("cols", [0, 1, 2, 3])
    idle = [cells[(c, row_map[0])][1] for c in col_map if (c, row_map[0]) in cells]
    heights = sorted(b[3] - b[1] for b in idle)
    cells = rescale(cells, entry.get("body_height", BODY_HEIGHT) / heights[len(heights) // 2])
    idle = [cells[(c, row_map[0])][1] for c in col_map if (c, row_map[0]) in cells]
    centers = sorted((b[0] + b[2]) / 2 for b in idle)
    dx = FRAME / 2 - centers[len(centers) // 2]  # centro mediano do corpo parado → x=128

    def frame_at(frame, c, r, base):
        if (c, r) in cells:  # paste recorta sozinho o que passar da borda do quadro
            tile, (x0, y0, _x1, _y1) = cells[(c, r)]
            frame.paste(tile, (int(x0 + dx), int(y0 + base)), tile)

    sheet = Image.new("RGBA", (FRAME * 4, FRAME * 4), (0, 0, 0, 0))
    for out_r, r in enumerate(row_map):
        bottoms = [cells[(c, r)][1][3] for c in col_map if (c, r) in cells]
        base = BASELINE - max(bottoms) if bottoms else 0
        for out_c, c in enumerate(col_map):
            frame = Image.new("RGBA", (FRAME, FRAME), (0, 0, 0, 0))
            frame_at(frame, c, r, base)
            sheet.alpha_composite(frame, (out_c * FRAME, out_r * FRAME))
    poses_row = entry.get("poses_row")
    poses = None
    if poses_row is not None:
        n = entry.get("grid", [5, 5])[0]
        poses = Image.new("RGBA", (FRAME * n, FRAME), (0, 0, 0, 0))
        bottoms = [cells[(c, poses_row)][1][3] for c in range(n) if (c, poses_row) in cells]
        base = BASELINE - max(bottoms) if bottoms else 0
        for c in range(n):
            frame = Image.new("RGBA", (FRAME, FRAME), (0, 0, 0, 0))
            frame_at(frame, c, poses_row, base)
            poses.alpha_composite(frame, (c * FRAME, 0))
    return sheet, poses


def main():
    manifest = json.loads((HERE / "manifest.json").read_text(encoding="utf-8"))
    args = sys.argv[1:]
    only = set(args[args.index("--only") + 1].split(",")) if "--only" in args else None
    for entry in manifest["sheets"]:
        if only and entry["id"] not in only:
            continue
        sheet, poses = build(entry)
        dest = ROOT / entry["out"]
        dest.parent.mkdir(parents=True, exist_ok=True)
        sheet.save(dest)
        print(f"OK {entry['id']:<8} {sheet.size[0]}x{sheet.size[1]} -> {entry['out']}")
        if poses is not None:
            pdest = dest.with_name(dest.stem.replace("_4x4", "") + "_poses.png")
            poses.save(pdest)
            print(f"   poses   {poses.size[0]}x{poses.size[1]} -> {pdest.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
