#!/usr/bin/env python3
"""Recorta a prancha 5x2 `sprites_genericos_v2.png` (fundo magenta) nos 10 sprites
genéricos de personagem (altura 160 px, RGBA limpo sem halo magenta).
"""
from __future__ import annotations

from collections import deque
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "eras/act_01_tianxu/art/characters/variations/sprites_genericos_v2.png"

TARGETS = [
    "eras/act_01_tianxu/art/characters/sprite_a1_mystic.png",
    "eras/act_01_tianxu/art/characters/sprite_a1_vanguard.png",
    "eras/act_02_occitania/art/characters/sprite_a2_knight.png",
    "eras/act_02_occitania/art/characters/sprite_a2_parfait.png",
    "eras/act_03_ash_and_steel/art/characters/sprite_a3_cryptographer.png",
    "eras/act_03_ash_and_steel/art/characters/sprite_a3_rifleman.png",
    "eras/act_04_modern/art/characters/sprite_a4_analyst.png",
    "eras/act_04_modern/art/characters/sprite_a4_operator.png",
    "eras/act_05_technocracy/art/characters/sprite_a5_codeweaver.png",
    "eras/act_05_technocracy/art/characters/sprite_a5_sentinel.png",
]


def _is_magenta(r: int, g: int, b: int, strict: bool = False) -> bool:
    if strict:
        return min(r, b) - g > 70 and r > 160 and b > 160
    return min(r, b) - g > 45 and r > 130 and b > 130


def _remove_magenta_bg(cell: Image.Image) -> Image.Image:
    im = cell.convert("RGBA")
    w, h = im.size
    px = im.load()

    visited = [[False] * w for _ in range(h)]
    q: deque[tuple[int, int]] = deque()
    for x in range(w):
        for y in (0, h - 1):
            r, g, b, _ = px[x, y]
            if not visited[y][x] and _is_magenta(r, g, b):
                visited[y][x] = True
                q.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            r, g, b, _ = px[x, y]
            if not visited[y][x] and _is_magenta(r, g, b):
                visited[y][x] = True
                q.append((x, y))

    while q:
        cx, cy = q.popleft()
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < w and 0 <= ny < h and not visited[ny][nx]:
                r, g, b, _ = px[nx, ny]
                if _is_magenta(r, g, b):
                    visited[ny][nx] = True
                    q.append((nx, ny))

    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if visited[y][x] or _is_magenta(r, g, b, strict=True):
                px[x, y] = (r, g, b, 0)

    # Despill pixels adjacent to transparent background.
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            adj_bg = any(
                not (0 <= nx < w and 0 <= ny < h) or px[nx, ny][3] == 0
                for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))
            )
            if adj_bg and min(r, b) > g + 15:
                cap = min(255, g + 12)
                px[x, y] = (min(r, cap), g, min(b, cap), a)

    return im


def main() -> None:
    sheet = Image.open(SRC).convert("RGBA")
    sw, sh = sheet.size
    cw, ch = sw // 5, sh // 2

    for idx, rel in enumerate(TARGETS):
        row, col = divmod(idx, 5)
        cell = sheet.crop((col * cw, row * ch, (col + 1) * cw, (row + 1) * ch))
        cut = _remove_magenta_bg(cell)
        bbox = cut.getbbox()
        if bbox is None:
            raise RuntimeError(f"Empty cutout for {rel}")
        cropped = cut.crop(bbox)
        w, h = cropped.size
        target_h = 160
        target_w = max(1, round(w * target_h / h))
        resized = cropped.resize((target_w, target_h), Image.Resampling.LANCZOS)
        rpx = resized.load()
        for y in range(target_h):
            for x in range(target_w):
                r, g, b, a = rpx[x, y]
                rpx[x, y] = (r, g, b, 255 if a >= 128 else 0)
        out_path = ROOT / rel
        resized.save(out_path)
        print(f"OK {idx + 1:2d}: {target_w}x{target_h} -> {rel}")


if __name__ == "__main__":
    main()
