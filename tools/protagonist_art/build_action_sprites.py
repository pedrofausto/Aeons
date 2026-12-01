#!/usr/bin/env python3
"""Sprites grandes do protagonista (resolução nativa, sem ampliar), guardados para cut-ins,
golpe final, interlúdios e menus. Nenhuma tela os usa ainda.

1. Hanfu de Jade — prancha hair_variants_jade_4x.png, faixa de baixo (y ≥ 588): por coluna,
   3 figuras (investida, golpe longo, esquiva agachada) → core/ui/art/protagonist/jade/
   hair_<id>_action.png: tira de 3 quadros ACTION_FRAME, pés na mesma linha, centro do corpo no meio.
2. Corpo inteiro dos var_act0N_*.jpg (só o busto vira retrato) → eras/<ato>/art/characters/
   protagonist/full_protagonist_act0N.png, recortado justo.

Uso: python3 -I tools/protagonist_art/build_action_sprites.py
"""
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
from build_protagonist_sheets import components, key_and_despill  # noqa: E402
from build_hair_variants import SETS, _gap, render  # noqa: E402

JADE_TOP = 588
COL_W = 384
ACTION_FRAME = (384, 448)
ACTION_BASE = 436
MIN_FIGURE = 3000
FULL = {
    "act01": "eras/act_01_tianxu/art/characters/variations/var_act01_male_black_topknot.jpg",
    "act02": "eras/act_02_occitania/art/characters/variations/var_act02_male_auburn_wavy.jpg",
    "act03": "eras/act_03_ash_and_steel/art/characters/variations/var_act03_male_blonde_crop.jpg",
    "act04": "eras/act_04_modern/art/characters/variations/var_act04_male_brown_spiky.jpg",
    "act05": "eras/act_05_technocracy/art/characters/variations/var_act05_male_silver_ponytail.jpg",
}


def group(comps, n):
    """As n maiores viram figuras; o resto (rastros, espadas soltas) vai para a mais próxima."""
    comps = sorted(comps, key=lambda c: -len(c[0]))
    figs = [[c] for c in comps[:n]]
    for c in comps[n:]:
        min(figs, key=lambda f: min(_gap(c[1], p[1]) for p in f)).append(c)
    return figs


def build_jade():
    source, ids, *_ = SETS["jade"]
    rgba = key_and_despill(Image.open(ROOT / source).convert("RGB"))
    px = rgba.load()
    comps = [c for c in components(rgba) if c[2][1] >= JADE_TOP and len(c[0]) >= 12]
    out_dir = ROOT / "core/ui/art/protagonist/jade"
    for col, hair_id in enumerate(ids):
        mine = [c for c in comps if col * COL_W <= c[2][0] < (col + 1) * COL_W]
        figs = sorted(group(mine, 3), key=lambda f: min(c[1][1] for c in f))  # de cima p/ baixo
        strip = Image.new("RGBA", (ACTION_FRAME[0] * 3, ACTION_FRAME[1]), (0, 0, 0, 0))
        for n, fig in enumerate(figs):
            tile, box = render(px, fig)
            body = max(fig, key=lambda c: len(c[0]))[1]  # centraliza pelo corpo, não pelo rastro
            cx = (body[0] + body[2]) / 2 - box[0]
            x = int(n * ACTION_FRAME[0] + ACTION_FRAME[0] / 2 - cx)
            x = max(n * ACTION_FRAME[0], min(x, (n + 1) * ACTION_FRAME[0] - tile.width))
            strip.alpha_composite(tile, (x, max(0, ACTION_BASE - tile.height)))
        strip.save(out_dir / f"hair_{hair_id}_action.png")
        print(f"OK jade/{hair_id:<15} 3 sprites de ação")


def build_full():
    for act, source in FULL.items():
        rgba = key_and_despill(Image.open(ROOT / source).convert("RGB"))
        px = rgba.load()
        half = rgba.width * 0.45
        comps = [c for c in components(rgba) if c[2][0] < half and len(c[0]) >= 12]
        fig = max(group([c for c in comps if len(c[0]) >= 12], 1), key=lambda f: len(f[0][0]))
        fig = [c for c in fig if len(c[0]) >= MIN_FIGURE or _gap(c[1], fig[0][1]) <= 24]
        tile, _ = render(px, fig)
        dest = ROOT / Path(source).parents[1] / "protagonist" / f"full_protagonist_{act}.png"
        dest.parent.mkdir(parents=True, exist_ok=True)
        tile.save(dest)
        print(f"OK {act} corpo inteiro {tile.width}x{tile.height}")


if __name__ == "__main__":
    build_jade()
    build_full()
