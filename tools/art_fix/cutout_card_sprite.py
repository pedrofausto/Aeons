# Recorta o fundo pintado dos sprites genericos de personagem ("cartas" sprite_aN_*.png): o fundo e um
# degrade suave (luz de canto + piso escuro). Modelo do fundo: plano quadratico por canal ajustado nos
# pixels da borda; e fundo o pixel ligado a borda (flood fill 4-vizinhos) cuja cor fica a menos de TOL do
# modelo, ou a menos de STEP do vizinho de fundo (degrade local). Fiapos de 1 px viram fundo; alfa so 0/255.
# 2a passada opcional (DARK > 0): a partir do fundo, avanca por pixels escuros e neutros (luminancia < DARK,
# max-min < 16) acima de DARK_MAXY (fracao da altura; abaixo ficam pernas/botas escuras): pilares e
# sombras que o degrade nao explica.
# Uso: python3 -I tools/art_fix/cutout_card_sprite.py <entrada.png> <saida.png> [TOL] [STEP] [DARK] [DARK_MAXY]
# Sem numpy: imagens pequenas (~84x160). Nao toca no .import (o Godot reimporta sozinho).
import sys
from PIL import Image


def solve(A, b):  # minimos quadrados por equacoes normais (6 incognitas)
    n = len(A[0])
    M = [[sum(r[i] * r[j] for r in A) for j in range(n)] + [sum(r[i] * v for r, v in zip(A, b))] for i in range(n)]
    for c in range(n):
        p = max(range(c, n), key=lambda r: abs(M[r][c]))
        M[c], M[p] = M[p], M[c]
        if abs(M[c][c]) < 1e-9:
            continue
        for r in range(n):
            if r != c:
                f = M[r][c] / M[c][c]
                M[r] = [a - f * b2 for a, b2 in zip(M[r], M[c])]
    return [M[i][n] / M[i][i] if abs(M[i][i]) > 1e-9 else 0.0 for i in range(n)]


def main():
    src, dst = sys.argv[1], sys.argv[2]
    tol = float(sys.argv[3]) if len(sys.argv) > 3 else 30.0
    step = float(sys.argv[4]) if len(sys.argv) > 4 else 9.0
    dark = float(sys.argv[5]) if len(sys.argv) > 5 else 0.0
    dark_maxy = float(sys.argv[6]) if len(sys.argv) > 6 else 1.0
    im = Image.open(src).convert("RGBA")
    W, H = im.size
    px = im.load()
    feat = lambda x, y: [1.0, x / W, y / H, (x / W) ** 2, (y / H) ** 2, x * y / (W * H)]
    ring = [(x, y) for y in range(H) for x in range(W) if (x < 3 or y < 3 or x >= W - 3 or y >= H - 3) and px[x, y][3] > 128]
    model = [solve([feat(x, y) for x, y in ring], [px[x, y][c] for x, y in ring]) for c in range(3)]
    bgc = lambda x, y: [sum(k * f for k, f in zip(model[c], feat(x, y))) for c in range(3)]
    dist = lambda a, b: sum((a[i] - b[i]) ** 2 for i in range(3)) ** 0.5
    bg = set()
    stack = [(x, y) for y in range(H) for x in range(W) if x in (0, W - 1) or y in (0, H - 1)]
    for p in stack:
        bg.add(p)
    while stack:
        x, y = stack.pop()
        for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if q in bg or not (0 <= q[0] < W and 0 <= q[1] < H):
                continue
            c = px[q]
            if c[3] < 128 or dist(c, bgc(*q)) < tol or dist(c, px[x, y]) < step and dist(c, bgc(*q)) < tol * 2.2:
                bg.add(q)
                stack.append(q)
    if dark > 0:
        stack = list(bg)
        while stack:
            x, y = stack.pop()
            for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if q in bg or not (0 <= q[0] < W and 0 <= q[1] < H) or q[1] > H * dark_maxy:
                    continue
                c = px[q]
                if 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2] < dark and max(c[:3]) - min(c[:3]) < 16:
                    bg.add(q)
                    stack.append(q)
    for _ in range(2):  # fiapos: pixel de figura com <= 1 vizinho de figura
        for y in range(H):
            for x in range(W):
                if (x, y) in bg:
                    continue
                n = sum(1 for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)) if 0 <= q[0] < W and 0 <= q[1] < H and q not in bg)
                if n <= 1:
                    bg.add((x, y))
    out = Image.new("RGBA", (W, H))
    o = out.load()
    for y in range(H):
        for x in range(W):
            o[x, y] = (0, 0, 0, 0) if (x, y) in bg else px[x, y][:3] + (255,)
    out.save(dst)
    print(dst, "fundo %.0f%%" % (100.0 * len(bg) / (W * H)))


main()
