"""Detecção de quadros nas pranchas de sequência de combate (ver build_combat_sequences.py).

As pranchas vêm de IA de imagem e não seguem a grade pedida à risca: linhas de grade pretas ou
magenta-escuras, células de larguras diferentes, quadros faltando ou a mais. Por isso a grade
desenhada é ignorada — ela é apagada e os quadros saem dos próprios desenhos:

1. linhas de grade: traços escuros longos e finos (≥ LINE_RUN px, com fundo dos dois lados)
   viram fundo; as magenta-escuras já somem no chroma key;
2. faixas (linhas da prancha): linhas horizontais sem nenhum pixel opaco separam as faixas;
3. quadros: na faixa, os componentes grandes são sementes; o resto (rastros, espada solta)
   vai para a semente com mais sobreposição em x — ou vira quadro próprio se for grande e
   estiver longe (célula só com o rastro do golpe).
"""
from PIL import Image

from build_protagonist_sheets import components, key_and_despill

LINE_RUN = 80        # px contínuos de traço escuro fino para contar como linha de grade
DARK = 110           # max(r,g,b) abaixo disto = escuro
SEED_FRAC = 0.30     # semente: ≥ 30% do tamanho mediano das figuras da prancha
LONE_FRAC = 0.12     # fragmento sem dono vira quadro próprio se ≥ 12% da mediana
LONE_GAP = 30        # … e estiver a mais disto (px) da semente mais próxima


def _erase_lines(img):
    """Pinta de magenta os traços escuros longos e finos (linhas de grade)."""
    px = img.load()
    w, h = img.size
    dark = lambda x, y: 0 <= x < w and 0 <= y < h and max(px[x, y]) < DARK
    hits = []
    for horizontal in (True, False):
        outer, inner = (h, w) if horizontal else (w, h)
        for o in range(outer):
            run = []
            for i in range(inner + 1):
                x, y = (i, o) if horizontal else (o, i)
                thin = i < inner and dark(x, y) and (
                    (not dark(x, y - 3) or not dark(x, y + 3)) if horizontal
                    else (not dark(x - 3, y) or not dark(x + 3, y)))
                if thin:
                    run.append((x, y))
                    continue
                if len(run) >= LINE_RUN:
                    hits.extend(run)
                run = []
    per_row = {}
    for x, y in hits:
        per_row[y] = per_row.get(y, 0) + 1
        for d in (-1, 0, 1):  # a borda antisserrilhada do traço também sai
            for qx, qy in ((x + d, y), (x, y + d)):
                if 0 <= qx < w and 0 <= qy < h and max(px[qx, qy]) < DARK + 40:
                    px[qx, qy] = (255, 0, 255)
    # linhas de grade que cruzam a prancha inteira: separam as faixas e apagam o resto do traço
    rows = sorted(y for y, n in per_row.items() if n > w * 0.5)
    grid = [y for i, y in enumerate(rows) if i == 0 or y - rows[i - 1] > 4]
    for y in grid:
        for yy in range(y - 2, y + 4):
            for x in range(w):
                if 0 <= yy < h and max(px[x, yy]) < DARK + 40:
                    px[x, yy] = (255, 0, 255)
    return img, grid


def _bands(rgba, grid):
    alpha = rgba.getchannel("A")
    w, h = rgba.size
    if len(grid) >= 3:  # grade desenhada: as próprias linhas separam as faixas
        edges = [0] + grid + [h]
        return [(a, b) for a, b in zip(edges, edges[1:]) if b - a >= 24]
    filled = [alpha.crop((0, y, w, y + 1)).getbbox() is not None for y in range(h)]
    bands, start = [], None
    for y, f in enumerate(filled + [False]):
        if f and start is None:
            start = y
        elif not f and start is not None:
            if y - start >= 24:
                bands.append((start, y))
            start = None
    # duas linhas da prancha encostadas (salto que toca a linha de cima): corta na linha
    # menos povoada do miolo da faixa alta demais
    median = sorted(b - a for a, b in bands)[len(bands) // 2]
    out = []
    for a, b in bands:
        if b - a > median * 1.6:
            fill = lambda y: sum(1 for v in alpha.crop((0, y, w, y + 1)).getdata() if v)
            cut = min(range(a + (b - a) * 35 // 100, a + (b - a) * 65 // 100), key=fill)
            out += [(a, cut), (cut, b)]
        else:
            out.append((a, b))
    return out


def _x_overlap(a, b):
    return min(a[2], b[2]) - max(a[0], b[0])


def _gap(a, b):
    dx = max(0, max(a[0], b[0]) - min(a[2], b[2]))
    dy = max(0, max(a[1], b[1]) - min(a[3], b[3]))
    return dx + dy


def detect(path):
    """→ (rgba, [faixa: [quadro: [componentes]]]) — quadros da esquerda para a direita."""
    clean, grid = _erase_lines(Image.open(path).convert("RGB"))
    rgba = key_and_despill(clean)
    if len(grid) >= 3:  # corta o que atravessa a linha (espada erguida que encosta na figura de cima)
        rpx = rgba.load()
        for y in grid:
            for yy in range(y - 1, y + 3):
                for x in range(rgba.width):
                    if 0 <= yy < rgba.height:
                        rpx[x, yy] = (0, 0, 0, 0)
    comps = components(rgba)
    big = sorted(len(c[0]) for c in comps)[-40:]
    median = big[len(big) // 2]
    rows = []
    for y0, y1 in _bands(rgba, grid):
        mine = [c for c in comps if y0 <= c[2][1] < y1]
        seeds = []
        for c in sorted((c for c in mine if len(c[0]) >= median * SEED_FRAC), key=lambda c: -len(c[0])):
            # rastro grande solto por cima do corpo: mesma figura se cobre ≥ 30% da largura dela
            host = next((f for f in seeds if _x_overlap(c[1], f[0][1]) > 0.3 * (c[1][2] - c[1][0])), None)
            if host:
                host.append(c)
            else:
                seeds.append([c])
        small = [c for c in mine if len(c[0]) < median * SEED_FRAC
                 and not (c[1][1] <= y0 + 4 or c[1][3] >= y1 - 4)]  # pedaço cortado do vizinho
        for c in sorted(small, key=lambda c: -len(c[0])):
            if not seeds:
                seeds.append([c]); continue
            best = max(seeds, key=lambda f: max(_x_overlap(c[1], p[1]) for p in f))
            if max(_x_overlap(c[1], p[1]) for p in best) <= 0:
                best = min(seeds, key=lambda f: min(_gap(c[1], p[1]) for p in f))
                if len(c[0]) >= median * LONE_FRAC and min(_gap(c[1], p[1]) for p in best) > LONE_GAP:
                    seeds.append([c]); continue
            best.append(c)
        rows.append(sorted(seeds, key=lambda f: min(p[1][0] for p in f)))
    return rgba, rows


def bbox(fig):
    return (min(c[1][0] for c in fig), min(c[1][1] for c in fig),
            max(c[1][2] for c in fig), max(c[1][3] for c in fig))


def body(fig):
    """Bbox do maior componente (o corpo, sem rastro nem espada solta)."""
    return max(fig, key=lambda c: len(c[0]))[1]
