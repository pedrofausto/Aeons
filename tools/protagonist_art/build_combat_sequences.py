#!/usr/bin/env python3
"""Sequências de combate do protagonista (pranchas de animação quadro a quadro).

Entrada: eras/act_01_tianxu/art/characters/combat/combat_<traje>_<cabelo>.jpg — prancha de IA
(prompt em docs/references/Prompt_Prancha_Sequencias_Combate.md). As pranchas não seguem a grade
à risca, então cada uma tem aqui o seu mapa: animação → (linha detectada, índices dos quadros).
Os quadros são achados por combat_detect.py; os *_alt.jpg são versões guardadas, sem mapa.

Saída em core/ui/art/protagonist/<traje>/:
  hair_<id>_combat.png   uma linha por animação (ANIMS), quadros de 256 px, pés em y=244,
                         corpo centrado em x=128; a altura do personagem parado = a da sheet atual
  hair_<id>_combat.json  {"frame": 256, "anims": {nome: {"row", "frames", "loop"}}}
  hair_<id>_4x4.png      sheet de batalha refeita (parado/corrida/ataque/dano) com quadros das
                         sequências; linha marcada KEEP fica como estava (vinda das poses)

Ordem: build_hair_variants.py → build_combat_sequences.py → build_hair_masks.py
Uso: python3 -I tools/protagonist_art/build_combat_sequences.py [--only armor/coque_longo,...]
"""
import json
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
from build_hair_variants import render  # noqa: E402
from combat_detect import body, detect  # noqa: E402

PLATES = ROOT / "eras/act_01_tianxu/art/characters/combat"
OUT_ROOT = ROOT / "core/ui/art/protagonist"
FRAME = 256
BASELINE = 244
MAX_IDLE_H = 220
KEEP = None
# (nome, repete em loop)
ANIMS = [("idle", True), ("guard", True), ("run", True), ("attack", False), ("special", False),
         ("hit", False), ("defeat", False), ("dodge", False), ("cast", False), ("jump", False),
         ("victory", False)]


def _r(a, b):
    return list(range(a, b + 1))


# (traje, cabelo) → {"anims": {nome: (linha, [quadros])}, "sheet": [4 linhas: [(anim, i) × 4] ou KEEP]}
# Linhas e quadros conferidos contra a detecção (dbg); quadros com traje trocado ficam de fora.
CONFIG = {
    ("armor", "rabo_de_cavalo"): {
        "anims": {"idle": (0, _r(0, 5)), "guard": (0, _r(6, 8)), "run": (1, _r(0, 5)),
                  "attack": (2, _r(0, 7)), "special": (3, _r(0, 8)), "hit": (4, _r(0, 2)),
                  "defeat": (4, _r(3, 8)), "dodge": (5, _r(0, 3)), "cast": (5, _r(4, 6)),
                  "jump": (6, _r(0, 6)), "victory": (7, _r(0, 5))},
        "sheet": [[("idle", 0), ("idle", 1), ("idle", 2), ("idle", 3)],
                  [("run", 2), ("run", 3), ("run", 4), ("run", 5)],
                  [("attack", 1), ("attack", 3), ("attack", 4), ("attack", 6)],
                  [("hit", 0), ("hit", 1), ("hit", 2), ("hit", 1)]],
    },
    ("martial", "rabo_de_cavalo"): {
        "anims": {"idle": (0, _r(0, 3)), "guard": (0, _r(4, 7)), "run": (1, _r(0, 8)),
                  "attack": (2, _r(0, 8)), "special": (3, _r(0, 7)), "hit": (4, _r(0, 2)),
                  "defeat": (4, _r(3, 8)), "dodge": (5, _r(0, 3)), "cast": (5, _r(4, 7)),
                  "jump": (6, _r(0, 7)), "victory": (7, _r(0, 4))},
        "sheet": [[("idle", 0), ("idle", 1), ("idle", 2), ("idle", 3)],
                  [("run", 2), ("run", 3), ("run", 4), ("run", 3)],
                  [("attack", 1), ("attack", 3), ("attack", 4), ("attack", 6)],
                  [("hit", 0), ("hit", 1), ("hit", 2), ("hit", 1)]],
    },
    ("armor", "coque_longo"): {
        "anims": {"idle": (0, _r(0, 4)), "guard": (0, _r(5, 7)), "run": (1, _r(0, 6)),
                  "attack": (2, _r(0, 7)), "special": (3, _r(0, 8)), "hit": (4, _r(0, 2)),
                  "defeat": (4, _r(3, 7)), "dodge": (5, _r(0, 2)), "cast": (5, _r(3, 7)),
                  "jump": (6, _r(0, 7)), "victory": (7, _r(0, 4))},
        "sheet": [[("idle", 0), ("idle", 1), ("idle", 2), ("idle", 3)],
                  [("run", 0), ("run", 1), ("run", 2), ("run", 3)],
                  [("attack", 1), ("attack", 2), ("attack", 3), ("attack", 4)],
                  [("hit", 0), ("hit", 1), ("hit", 2), ("hit", 1)]],
    },
    ("jade", "coque_longo"): {  # linha de parado sem loop: 0 e 5 calmos, 1–4 posturas
        "anims": {"idle": (0, [0, 5]), "guard": (0, _r(1, 4)), "run": (1, _r(0, 4)),
                  "attack": (2, _r(0, 7)), "special": (3, _r(0, 7)), "hit": (4, _r(1, 3)),
                  "defeat": (4, _r(4, 7)), "dodge": (5, _r(0, 2)), "cast": (5, _r(3, 5)),
                  "jump": (6, _r(0, 6)), "victory": (7, _r(0, 3))},
        "sheet": [[("idle", 0), ("idle", 1), ("idle", 0), ("idle", 1)],
                  [("run", 1), ("run", 2), ("run", 3), ("run", 4)],
                  [("attack", 2), ("attack", 3), ("attack", 4), ("attack", 5)],
                  [("hit", 0), ("hit", 1), ("hit", 2), ("idle", 0)]],
    },
    ("robe", "coque_longo"): {  # sem corrida nem guarda; linhas 3–4 trocam o manto por túnica
        "anims": {"idle": (0, _r(0, 9)), "attack": (1, _r(0, 7)), "special": (2, _r(0, 4)),
                  "hit": (3, _r(0, 2)), "victory": (5, _r(0, 6))},
        "sheet": [[("idle", 0), ("idle", 3), ("idle", 6), ("idle", 9)],
                  KEEP,
                  [("attack", 1), ("attack", 2), ("attack", 3), ("attack", 6)],
                  KEEP],
    },
}


def idle_height(sheet_path):
    """Altura do personagem parado na sheet 4×4 atual (para a sequência casar com ela)."""
    if not sheet_path.exists():
        return MAX_IDLE_H
    box = Image.open(sheet_path).convert("RGBA").crop((0, 0, FRAME, FRAME)).getbbox()
    return min(MAX_IDLE_H, box[3] - box[1]) if box else MAX_IDLE_H


def build(outfit, hair, cfg):
    rgba, rows = detect(PLATES / f"combat_{outfit}_{hair}.jpg")
    px = rgba.load()
    out_dir = OUT_ROOT / outfit
    sheet_path = out_dir / f"hair_{hair}_4x4.png"
    idle_row, idle_ids = cfg["anims"]["idle"]
    heights = sorted(body(rows[idle_row][i])[3] - body(rows[idle_row][i])[1] for i in idle_ids)
    scale = idle_height(sheet_path) / heights[len(heights) // 2]
    # pés de cada linha da prancha = mediana do pé dos quadros (salto fica acima dela)
    feet = [sorted(body(f)[3] for f in row)[len(row) // 2] for row in rows]

    def frame(row, idx):
        fig = rows[row][idx]
        tile, box = render(px, fig)
        big = tile.resize((max(1, round(tile.width * scale)), max(1, round(tile.height * scale))),
                          Image.NEAREST)
        b = body(fig)
        cx = ((b[0] + b[2]) / 2 - box[0]) * scale
        out = Image.new("RGBA", (FRAME, FRAME), (0, 0, 0, 0))
        y = BASELINE - round((feet[row] - box[3]) * scale) - big.height
        out.paste(big, (round(FRAME / 2 - cx), y), big)
        return out

    frames = {name: [frame(r, i) for i in ids] for name, (r, ids) in cfg["anims"].items()}
    cols = max(len(v) for v in frames.values())
    combat = Image.new("RGBA", (FRAME * cols, FRAME * len(ANIMS)), (0, 0, 0, 0))
    layout = {}
    for r, (name, loop) in enumerate(ANIMS):
        for c, f in enumerate(frames.get(name, [])):
            combat.alpha_composite(f, (c * FRAME, r * FRAME))
        layout[name] = {"row": r, "frames": len(frames.get(name, [])), "loop": loop}
    combat.save(out_dir / f"hair_{hair}_combat.png")
    (out_dir / f"hair_{hair}_combat.json").write_text(
        json.dumps({"frame": FRAME, "anims": layout}, indent=1) + "\n", encoding="utf-8")

    old = Image.open(sheet_path).convert("RGBA") if sheet_path.exists() else None
    sheet = Image.new("RGBA", (FRAME * 4, FRAME * 4), (0, 0, 0, 0))
    for r, picks in enumerate(cfg["sheet"]):
        if picks is KEEP:
            if old is not None:
                sheet.alpha_composite(old.crop((0, r * FRAME, FRAME * 4, (r + 1) * FRAME)), (0, r * FRAME))
            continue
        for c, (name, i) in enumerate(picks):
            sheet.alpha_composite(frames[name][i], (c * FRAME, r * FRAME))
    sheet.save(sheet_path)
    print(f"OK {outfit}/{hair:<15} escala {scale:.2f} · "
          + " ".join(f"{n}:{len(v)}" for n, v in frames.items()))


def main():
    only = sys.argv[sys.argv.index("--only") + 1].split(",") if "--only" in sys.argv else None
    for (outfit, hair), cfg in CONFIG.items():
        if only is None or f"{outfit}/{hair}" in only:
            build(outfit, hair, cfg)


if __name__ == "__main__":
    main()
