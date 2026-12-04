# Prompt — Versão masculina do protagonista (4 trajes × 8 penteados)

Gera a **versão masculina** do protagonista para a tela de criação. Cada prancha mostra **1 traje
com 8 penteados**: em cada um, um retrato (busto) e 7 sprites pequenos. São **4 pranchas**.

O formato é idêntico ao das pranchas já usadas para a versão atual. Só o corpo e o rosto mudam:
**homem adulto**, e **o mesmo homem nas 8 células**.

O cabelo é sempre **preto-azulado** e os olhos são **castanhos**.

**Anexos (anexe os dois em cada geração):**
1. **referência de rosto e corpo**: o busto e os sprites de um homem adulto de coque alto com cabelo
   longo, em fundo magenta. É o rosto que todas as células devem repetir;
2. **referência de traje e formato**: a prancha atual do mesmo traje (8 células, busto + 7 sprites).
   Ela define a roupa, a espada, o estilo dos sprites e onde cada coisa fica na célula.

> Por que insistir no "mesmo homem"? Nas pranchas atuais, só a primeira célula saiu masculina; nas
> outras, o gerador foi suavizando o rosto a cada penteado. O prompt repete a regra e a lista negativa
> proíbe traços femininos.

---

## 1. Como a prancha deve ser

| Item | Valor |
|---|---|
| Tamanho | **1536 × 1024 px** |
| Fundo | magenta chapado **#FF00FF**, sem gradiente, sem sombra, **sem linhas de grade** |
| Grade invisível | **4 colunas × 2 linhas** de células de **384 × 512 px**; cada célula é **um penteado** |
| Busto | metade de cima da célula (cerca de **384 × 250 px**): cabeça e ombros, de três quartos, olhando para a direita, cortado reto na altura do peito |
| Sprites | metade de baixo: **7 figuras de corpo inteiro** de **95 a 110 px** de altura, em duas fileiras |
| Fileira de cima | 3 sprites: **parado** · **guarda** (espada à frente) · **golpe** (com rastro em arco branco-azulado) |
| Fileira de baixo | 4 sprites: **corrida 1** · **corrida 2** · **salto** · **agachado** (um joelho no chão) |
| Separação | nenhuma figura encosta em outra nem cruza a borda da célula; espaço magenta entre elas |
| Direção | todos olhando e avançando para a **direita** |
| Contorno | 1 px escuro (#0D1117), paleta limitada, luz vinda do alto à esquerda |

## 2. Ordem dos penteados nas células

Leitura da esquerda para a direita, linha de cima e depois a de baixo:

| Célula | Penteado | `{HAIR}` |
|---|---|---|
| 1 | Coque alto + cabelo longo | `high topknot with long loose hair behind` |
| 2 | Rabo de cavalo | `long high ponytail` |
| 3 | Curto | `short layered hair` |
| 4 | Longo solto | `long loose hair` |
| 5 | Meio-preso | `half-up hair` |
| 6 | Trança longa | `single long braid` |
| 7 | Espetado | `short spiky hair` |
| 8 | Coque com grampo | `tight bun with a hairpin, no loose strands` |

## 3. Textos para trocar no prompt

Uma prancha por traje. Salve com o nome sugerido.

| Traje | `{OUTFIT}` | Nome do arquivo |
|---|---|---|
| Artista Marcial | `martial artist: sleeveless slate-blue tabard over a cream long-sleeve shirt, dark sash belt with long tails, cream trousers, black boots, leather bracers` | `masculino_martial_8x.png` |
| Manto Imperial | `imperial general robe: long dark navy layered robe with gold embroidery, short shoulder mantle, red tassels, cream inner layer, black boots` | `masculino_robe_8x.png` |
| Armadura de Batalha | `ancient Chinese general battle armor: lamellar torso, layered pauldrons, bracers, plated skirt to the knees, greaves, no helmet` | `masculino_armor_8x.png` |
| Hanfu de Jade | `jade-green and cream hanfu: jade sleeveless overcoat with long flowing tails, cream long sleeves and trousers, dark belt, black boots` | `masculino_jade_8x.png` |

## 4. Prompt (em inglês)

```
Pixel art character variation sheet for a fantasy tactical RPG, 1536x1024, flat solid magenta
background (#FF00FF), no grid lines, no gradient, no shadows. Invisible grid of 4 columns x 2 rows
of 384x512 px cells; each cell shows the same hero with a different hairstyle.
The hero in ALL 8 cells is the same adult man in his late twenties, the man from the first
attached image: broad shoulders, defined jaw, strong brow, straight nose, clean-shaven, athletic
build, brown eyes, blue-black hair. Identical masculine face and body in every cell; only the
hairstyle changes. Outfit in every cell: {OUTFIT}, straight jian sword. Match the outfit, sword,
layout and sprite style of the second attached image.
Each cell: top half is a bust portrait (head and shoulders, three-quarter view facing right,
cropped straight at the chest, about 384x250 px); bottom half has 7 small full-body sprites,
95-110 px tall, facing right, not touching each other or the cell border: top row idle stance,
guard stance with the sword forward, sword swing with a white-blue motion arc; bottom row run
frame 1, run frame 2, jump, crouch on one knee.
Hairstyles by cell, left to right, top row then bottom row:
1 high topknot with long loose hair behind; 2 long high ponytail; 3 short layered hair;
4 long loose hair; 5 half-up hair; 6 single long braid; 7 short spiky hair;
8 tight bun with a hairpin, no loose strands.
Style: 16-bit retro tactical RPG pixel art, crisp pixels, 1 px dark outline (#0D1117), limited
palette, light from the upper left, same style as the attached reference images.
```

**Negativo (se a ferramenta aceitar):**
```
woman, feminine face, soft feminine features, delicate jaw, makeup, lipstick, long eyelashes,
narrow shoulders, bust, beard, mustache, teenager, child, different face between cells, grid
lines, cell borders, numbers, text, watermark, gradient background, shadows, colored hair, grey
hair, white hair, helmet, figures touching, figures crossing cell borders, blurry, anti-aliased
edges, 3d render, chibi
```

**Se o rosto continuar mudando entre células:** gere **uma célula por imagem** (384 × 512, busto +
7 sprites) com o mesmo texto, trocando só o penteado, e anexe sempre a referência de rosto. Depois,
monte as 8 células na ordem da seção 2 numa tela 1536 × 1024 magenta.

## 5. Ordem sugerida

1. Artista Marcial. Confira com a seção 6.
2. Manto Imperial, Armadura de Batalha e Hanfu de Jade.

Todas as 8 células servem de reserva. A criação hoje oferece estes penteados:
- Artista Marcial: Curto, Rabo de Cavalo, Coque, Trança e Meio-Preso;
- Manto Imperial: Curto, Longo Solto, Rabo de Cavalo, Coque e Trança;
- Armadura de Batalha: Curto, Espetado, Longo Solto e Trança;
- Hanfu de Jade: Curto e Meio-Preso.

Capriche nesses.

## 6. Conferência antes de entregar

- [ ] 1536×1024, magenta chapado, **sem linhas de grade**; 8 células na ordem da seção 2.
- [ ] **O mesmo homem** nas 8 células: mandíbula marcada, ombros largos, sem barba, olhos castanhos.
- [ ] Cabelo preto-azulado em todos os quadros (nada cinza, prateado ou azul vivo).
- [ ] Traje fiel: a armadura continua armadura em todos os sprites (sem virar túnica).
- [ ] Busto em cima; 3 + 4 sprites embaixo, na ordem da tabela da seção 1.
- [ ] Nenhuma figura encosta em outra nem cruza a borda da célula.
