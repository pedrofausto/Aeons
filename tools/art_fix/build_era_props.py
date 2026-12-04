#!/usr/bin/env python3
"""Gera atlases de props 2.5D, mosaicos de piso e props_regions.json para os Atos II-V.
Para o Ato V, extrai também peças do tileset modular 2.5D existente quando aplicável.
"""
from __future__ import annotations

import json
import random
from collections import deque
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
OUTLINE = (13, 17, 23, 255)


def _shade(c: tuple[int, int, int], factor: float) -> tuple[int, int, int, 255]:
    return (
        max(0, min(255, int(c[0] * factor))),
        max(0, min(255, int(c[1] * factor))),
        max(0, min(255, int(c[2] * factor))),
        255,
    )


def _outline_sprite(im: Image.Image) -> Image.Image:
    w, h = im.size
    px = im.load()
    out = im.copy()
    opx = out.load()
    for y in range(h):
        for x in range(w):
            if px[x, y][3] == 0:
                for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                    if 0 <= nx < w and 0 <= ny < h and px[nx, ny][3] > 0:
                        opx[x, y] = OUTLINE
                        break
    return out


def _make_floor_tiles(base: tuple[int, int, int], accent: tuple[int, int, int], style: str, seed: int) -> tuple[Image.Image, list[list[int]]]:
    rng = random.Random(seed)
    cell = 88
    atlas = Image.new("RGBA", (cell * 4, cell), (0, 0, 0, 0))
    rects = []
    for idx in range(4):
        tile = Image.new("RGBA", (cell, cell), _shade(base, 0.92))
        d = ImageDraw.Draw(tile)
        # Sub-grid pavers
        step = 22 if style != "modern" else 44
        for gy in range(0, cell, step):
            for gx in range(0, cell, step):
                tint = 0.88 + rng.random() * 0.20
                d.rectangle([gx + 1, gy + 1, gx + step - 2, gy + step - 2], fill=_shade(base, tint))
                d.line([(gx + 1, gy + 1), (gx + step - 2, gy + 1)], fill=_shade(base, tint + 0.14))
                d.line([(gx + 1, gy + 1), (gx + 1, gy + step - 2)], fill=_shade(base, tint + 0.10))
                d.line([(gx + 1, gy + step - 2), (gx + step - 2, gy + step - 2)], fill=_shade(base, 0.55))
        # Era-specific surface details
        if style == "medieval" and idx % 2 == 1:
            for _ in range(5):
                mx, my = rng.randint(6, 76), rng.randint(6, 76)
                d.rectangle([mx, my, mx + 5, my + 3], fill=_shade(accent, 0.85))
        elif style == "industrial":
            for gy in (4, 42, 82):
                for gx in range(6, 84, 14):
                    d.point((gx, gy), fill=_shade(accent, 1.1))
            if idx == 2:
                d.line([(0, 44), (88, 44)], fill=_shade(accent, 0.9), width=2)
        elif style == "modern":
            if idx in (1, 3):
                d.line([(4, 44), (84, 44)], fill=_shade(accent, 0.95), width=2)
        elif style == "technocracy":
            if idx in (1, 2):
                d.ellipse([20, 20, 68, 68], outline=_shade(accent, 1.15), width=2)
                d.ellipse([34, 34, 54, 54], outline=_shade(accent, 0.85), width=1)
        atlas.paste(tile, (idx * cell, 0))
        rects.append([idx * cell, 0, cell, cell])
    return atlas, rects


def _draw_pillar(pal: dict, style: str) -> Image.Image:
    im = Image.new("RGBA", (64, 144), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    main, trim, glow = pal["main"], pal["trim"], pal["glow"]
    # Base & cap
    d.rectangle([12, 120, 52, 138], fill=_shade(main, 0.78))
    d.rectangle([16, 22, 48, 122], fill=_shade(main, 0.95))
    d.rectangle([16, 22, 26, 122], fill=_shade(main, 1.12))
    d.rectangle([38, 22, 48, 122], fill=_shade(main, 0.72))
    d.rectangle([10, 10, 54, 24], fill=_shade(trim, 1.0))
    if style == "medieval":
        for y in range(32, 118, 18):
            d.line([(16, y), (48, y)], fill=_shade(main, 0.62))
        d.rectangle([26, 40, 38, 98], fill=_shade(trim, 0.85))
    elif style == "industrial":
        for y in range(28, 120, 16):
            d.line([(16, y), (48, y)], fill=_shade(trim, 0.7))
            d.point((20, y + 4), fill=_shade(glow, 0.9))
            d.point((44, y + 4), fill=_shade(glow, 0.9))
    elif style == "modern":
        d.rectangle([29, 24, 35, 120], fill=_shade(glow, 1.1))
    elif style == "technocracy":
        d.rectangle([28, 28, 36, 114], fill=_shade(glow, 1.15))
        d.polygon([(32, 4), (48, 14), (16, 14)], fill=_shade(trim, 1.05))
    return _outline_sprite(im)


def _draw_light(pal: dict, style: str) -> Image.Image:
    im = Image.new("RGBA", (56, 120), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    main, trim, glow = pal["main"], pal["trim"], pal["glow"]
    d.rectangle([24, 42, 32, 114], fill=_shade(trim, 0.75))
    d.rectangle([16, 106, 40, 116], fill=_shade(trim, 0.85))
    if style in ("medieval", "industrial"):
        d.rectangle([18, 26, 38, 44], fill=_shade(trim, 0.9))
        d.polygon([(28, 8), (37, 26), (19, 26)], fill=_shade(glow, 1.15))
        d.ellipse([23, 16, 33, 26], fill=(255, 245, 190, 255))
    else:
        d.rectangle([14, 18, 42, 36], fill=_shade(main, 0.85))
        d.rectangle([18, 22, 38, 32], fill=_shade(glow, 1.2))
    return _outline_sprite(im)


def _draw_banner(pal: dict, style: str) -> Image.Image:
    im = Image.new("RGBA", (64, 128), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    trim, banner, glow = pal["trim"], pal["banner"], pal["glow"]
    d.rectangle([29, 8, 35, 122], fill=_shade(trim, 0.85))
    d.rectangle([12, 16, 52, 22], fill=_shade(trim, 1.05))
    d.polygon([(14, 22), (50, 22), (50, 88), (32, 104), (14, 88)], fill=_shade(banner, 1.0))
    d.polygon([(14, 22), (28, 22), (28, 98), (14, 88)], fill=_shade(banner, 1.15))
    # Emblem
    d.rectangle([29, 36, 35, 68], fill=_shade(glow, 1.1))
    d.rectangle([21, 47, 43, 53], fill=_shade(glow, 1.1))
    return _outline_sprite(im)


def _draw_brazier(pal: dict, style: str) -> Image.Image:
    im = Image.new("RGBA", (64, 72), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    main, trim, glow = pal["main"], pal["trim"], pal["glow"]
    d.rectangle([18, 44, 46, 66], fill=_shade(main, 0.8))
    d.polygon([(12, 28), (52, 28), (44, 46), (20, 46)], fill=_shade(trim, 0.95))
    d.ellipse([18, 12, 46, 30], fill=_shade(glow, 1.15))
    d.ellipse([24, 16, 40, 26], fill=(255, 250, 210, 255))
    return _outline_sprite(im)


def _draw_barricade(pal: dict, style: str) -> Image.Image:
    im = Image.new("RGBA", (112, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    main, trim, glow = pal["main"], pal["trim"], pal["glow"]
    if style == "medieval":
        for x in range(8, 100, 14):
            d.polygon([(x + 6, 8), (x + 12, 20), (x + 12, 58), (x, 58), (x, 20)], fill=_shade(trim, 0.85))
        d.rectangle([6, 32, 106, 40], fill=_shade(trim, 1.05))
    elif style == "industrial":
        for row, y in enumerate((38, 24)):
            for x in range(8 + row * 8, 96 - row * 8, 20):
                d.rounded_rectangle([x, y, x + 18, y + 16], radius=4, fill=_shade(main, 0.9 + row * 0.1))
    else:
        d.polygon([(12, 20), (100, 20), (106, 56), (6, 56)], fill=_shade(main, 0.9))
        d.rectangle([14, 24, 98, 29], fill=_shade(glow, 1.05))
    return _outline_sprite(im)


def _draw_arch(pal: dict, style: str) -> Image.Image:
    im = Image.new("RGBA", (128, 112), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    main, trim, glow = pal["main"], pal["trim"], pal["glow"]
    d.rectangle([10, 24, 34, 106], fill=_shade(main, 0.9))
    d.rectangle([94, 24, 118, 106], fill=_shade(main, 0.8))
    d.rectangle([6, 10, 122, 28], fill=_shade(trim, 1.0))
    d.rectangle([34, 18, 94, 34], fill=_shade(main, 1.05))
    d.rectangle([36, 14, 92, 18], fill=_shade(glow, 1.1))
    return _outline_sprite(im)


def _keep_largest_cc(im: Image.Image) -> Image.Image:
    w, h = im.size
    px = im.load()
    seen = [[False] * w for _ in range(h)]
    comps = []
    for y in range(h):
        for x in range(w):
            if px[x, y][3] > 0 and not seen[y][x]:
                q = deque([(x, y)])
                seen[y][x] = True
                pts = []
                while q:
                    cx, cy = q.popleft()
                    pts.append((cx, cy))
                    for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
                        if 0 <= nx < w and 0 <= ny < h and not seen[ny][nx] and px[nx, ny][3] > 0:
                            seen[ny][nx] = True
                            q.append((nx, ny))
                comps.append(pts)
    if not comps:
        return im
    largest = max(comps, key=len)
    keep = set(largest)
    for y in range(h):
        for x in range(w):
            if (x, y) not in keep:
                px[x, y] = (0, 0, 0, 0)
    return im


def _extract_act5_archon_props(pal: dict) -> list[Image.Image] | None:
    src_path = ROOT / "eras/act_05_technocracy/art/battle_25d/tilesets/archon_arena_modular_tileset_25d.jpg"
    if not src_path.exists():
        return None
    im = Image.open(src_path).convert("RGBA")
    bg = im.getpixel((0, 0))[:3]
    # Exact crop boxes on 512x286 tileset: pillar, blue flame, (banner procedural), planetoid, ruined wall, arch
    crops = [
        (308, 68, 340, 152),   # 0: Tall monolith pillar
        (344, 212, 372, 250),  # 1: Blue flame
        None,                  # 2: Archon banner (clean procedural)
        (380, 144, 422, 184),  # 3: Orbiting planetoid
        (450, 74, 506, 154),   # 4: Ruined wall
        (344, 62, 404, 142),   # 5: Stone arch
    ]
    out = []
    for box in crops:
        if box is None:
            out.append(_draw_banner(pal, "technocracy"))
            continue
        part = im.crop(box)
        pw, ph = part.size
        ppx = part.load()
        seen = [[False] * pw for _ in range(ph)]
        q = deque()
        for x in range(pw):
            q.extend([(x, 0), (x, ph - 1)])
        for y in range(ph):
            q.extend([(0, y), (pw - 1, y)])
        while q:
            cx, cy = q.popleft()
            if not (0 <= cx < pw and 0 <= cy < ph) or seen[cy][cx]:
                continue
            r, g, b, _ = ppx[cx, cy]
            if abs(r - bg[0]) + abs(g - bg[1]) + abs(b - bg[2]) <= 36:
                seen[cy][cx] = True
                ppx[cx, cy] = (0, 0, 0, 0)
                q.extend([(cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)])
        part = _keep_largest_cc(part)
        bb = part.getbbox()
        out.append(part.crop(bb) if bb else part)
    return out


ERAS = {
    "act_02_occitania": {
        "style": "medieval",
        "seed": 202,
        "floor_base": (118, 112, 98),
        "floor_accent": (72, 96, 58),
        "pal": {"main": (145, 138, 122), "trim": (118, 92, 62), "banner": (152, 38, 38), "glow": (245, 185, 75)},
        "light": [1.0, 0.68, 0.35, 1.0],
        "glow_light": [1.0, 0.58, 0.25, 1.0],
    },
    "act_03_ash_and_steel": {
        "style": "industrial",
        "seed": 303,
        "floor_base": (82, 86, 92),
        "floor_accent": (126, 98, 66),
        "pal": {"main": (96, 102, 108), "trim": (68, 72, 78), "banner": (94, 106, 78), "glow": (240, 148, 60)},
        "light": [1.0, 0.62, 0.28, 1.0],
        "glow_light": [1.0, 0.45, 0.20, 1.0],
    },
    "act_04_modern": {
        "style": "modern",
        "seed": 404,
        "floor_base": (66, 72, 82),
        "floor_accent": (64, 200, 235),
        "pal": {"main": (78, 86, 98), "trim": (46, 52, 62), "banner": (34, 52, 74), "glow": (70, 225, 255)},
        "light": [0.40, 0.88, 1.0, 1.0],
        "glow_light": [0.35, 0.82, 1.0, 1.0],
    },
    "act_05_technocracy": {
        "style": "technocracy",
        "seed": 505,
        "floor_base": (52, 58, 72),
        "floor_accent": (90, 210, 255),
        "pal": {"main": (88, 96, 114), "trim": (146, 128, 92), "banner": (42, 48, 76), "glow": (105, 225, 255)},
        "light": [0.45, 0.85, 1.0, 1.0],
        "glow_light": [0.55, 0.90, 1.0, 1.0],
    },
}


def main() -> None:
    for era_dir, cfg in ERAS.items():
        out_dir = ROOT / "eras" / era_dir / "art/battle_25d/props"
        out_dir.mkdir(parents=True, exist_ok=True)

        floor_img, floor_rects = _make_floor_tiles(cfg["floor_base"], cfg["floor_accent"], cfg["style"], cfg["seed"])
        floor_img.save(out_dir / "stone_floor_tiles.png")

        if era_dir == "act_05_technocracy":
            sprites = _extract_act5_archon_props(cfg["pal"])
        else:
            sprites = None
        if sprites is None:
            pal, style = cfg["pal"], cfg["style"]
            sprites = [
                _draw_pillar(pal, style),
                _draw_light(pal, style),
                _draw_banner(pal, style),
                _draw_brazier(pal, style),
                _draw_barricade(pal, style),
                _draw_arch(pal, style),
            ]

        pad = 8
        total_w = sum(s.width + pad for s in sprites) + pad
        max_h = max(s.height for s in sprites) + pad * 2
        atlas = Image.new("RGBA", (total_w, max_h), (0, 0, 0, 0))
        prop_rects = []
        cx = pad
        for s in sprites:
            atlas.paste(s, (cx, pad))
            prop_rects.append([cx, pad, s.width, s.height])
            cx += s.width + pad
        atlas.save(out_dir / "era_props.png")

        lc = cfg["light"]
        gl = cfg["glow_light"]
        no_light = [0, 0, 0, 0]
        layout = [
            ["era_props", 0, [4.75, 0, 3.25], 2.1, no_light],
            ["era_props", 0, [-4.75, 0, 3.25], 2.1, no_light],
            ["era_props", 0, [4.75, 0, -3.25], 2.1, no_light],
            ["era_props", 0, [-4.75, 0, -3.25], 2.1, no_light],
            ["era_props", 1, [4.25, 0, 3.55], 1.65, lc],
            ["era_props", 1, [-4.25, 0, -3.55], 1.65, lc],
            ["era_props", 1, [-4.25, 0, 3.55], 1.65, lc],
            ["era_props", 1, [4.25, 0, -3.55], 1.65, lc],
            ["era_props", 2, [4.95, 0, -1.6], 1.55, no_light],
            ["era_props", 2, [4.95, 0, 1.6], 1.55, no_light],
            ["era_props", 2, [-4.95, 0, -1.6], 1.55, no_light],
            ["era_props", 2, [-4.95, 0, 1.6], 1.55, no_light],
            ["era_props", 3, [5.0, 0, 0.0], 0.85, gl],
            ["era_props", 3, [-5.0, 0, 0.0], 0.85, gl],
            ["era_props", 4, [-2.2, 0, 3.55], 0.65, no_light],
            ["era_props", 4, [2.2, 0, 3.55], 0.65, no_light],
            ["era_props", 4, [-2.4, 0, -3.6], 0.65, no_light],
            ["era_props", 5, [1.4, 0, -3.75], 1.25, no_light],
        ]
        regions = {
            "era_props": prop_rects,
            "stone_floor_tiles": floor_rects,
            "_layout": layout,
        }
        (out_dir / "props_regions.json").write_text(json.dumps(regions, indent=1), encoding="utf-8")
        print(f"OK {era_dir}: {len(prop_rects)} props + {len(floor_rects)} floor tiles -> {out_dir}")


if __name__ == "__main__":
    main()
