# Acha as pecas de cada atlas de props (componentes conexos por alfa, pecas proximas unidas: chama +
# braseiro, lanterna + poste) e grava <dir>/props_regions.json = {prop: [[x, y, w, h], ...]} em ordem de
# leitura (linhas de cima para baixo, esquerda para direita). Fragmentos < MIN_AREA px sao ignorados.
# Uso: python3 -I tools/art_fix/props_regions.py eras/act_01_tianxu/art/battle_25d/props
import sys, os, glob, json
from PIL import Image

MIN_AREA = 150
GAP = 4


def boxes(path):
    im = Image.open(path).convert("RGBA")
    W, H = im.size
    a = im.getchannel("A").load()
    seen = [[False] * W for _ in range(H)]
    comps = []
    for y in range(H):
        for x in range(W):
            if seen[y][x] or a[x, y] < 128:
                continue
            stack, n, x0, y0, x1, y1 = [(x, y)], 0, x, y, x, y
            seen[y][x] = True
            while stack:
                cx, cy = stack.pop()
                n += 1
                x0, y0, x1, y1 = min(x0, cx), min(y0, cy), max(x1, cx), max(y1, cy)
                for q in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                    if 0 <= q[0] < W and 0 <= q[1] < H and not seen[q[1]][q[0]] and a[q[0], q[1]] >= 128:
                        seen[q[1]][q[0]] = True
                        stack.append(q)
            comps.append([x0, y0, x1, y1, n])
    merged = True
    while merged:  # une caixas que se tocam (com folga GAP)
        merged = False
        for i in range(len(comps)):
            for j in range(i + 1, len(comps)):
                p, q = comps[i], comps[j]
                if p[0] - GAP <= q[2] and q[0] - GAP <= p[2] and p[1] - GAP <= q[3] and q[1] - GAP <= p[3]:
                    comps[i] = [min(p[0], q[0]), min(p[1], q[1]), max(p[2], q[2]), max(p[3], q[3]), p[4] + q[4]]
                    del comps[j]
                    merged = True
                    break
            if merged:
                break
    comps = [c for c in comps if c[4] >= MIN_AREA]
    comps.sort(key=lambda c: (round(c[1] / 40), c[0]))
    return [[c[0], c[1], c[2] - c[0] + 1, c[3] - c[1] + 1] for c in comps]


d = sys.argv[1]
out = {}
for p in sorted(glob.glob(os.path.join(d, "*.png"))):
    name = os.path.basename(p)[:-4]
    if name.endswith("_n") or "atlas" in name:
        continue
    out[name] = boxes(p)
    print(name, len(out[name]), out[name])
json.dump(out, open(os.path.join(d, "props_regions.json"), "w"), indent=1)
