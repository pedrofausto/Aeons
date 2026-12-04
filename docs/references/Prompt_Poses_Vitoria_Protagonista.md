# Prompt — Prancha de poses de vitória do protagonista

Gera as **4 posturas de vitória** que o jogador escolhe na criação do personagem, animadas quadro a
quadro, para um RPG tático em pixel art.

Cada prancha mostra **1 traje com 1 penteado** (um perfil). São **16 perfis**, portanto **16 pranchas**.
O cabelo é sempre **preto-azulado** e os olhos são **castanhos**.

**Anexos (anexe os dois em cada geração):**
1. a **folha de sprites** do personagem com esse traje e penteado (a folha 4×4 de batalha: parado,
   corrida, ataque e dano). Ela define rosto, corpo, roupa, espada e o estilo dos sprites;
2. o **retrato (busto)** do mesmo personagem. Ele define o rosto e o cabelo em detalhe.

O prompt pede *"exactly the same character as the attached images"*. Sem anexos, o resultado não
casa com o resto do jogo.

---

## 1. Como a prancha deve ser

| Item | Valor |
|---|---|
| Tamanho | **1536 × 1024 px** |
| Fundo | magenta chapado **#FF00FF**, sem gradiente, sem sombra no chão, **sem linhas de grade** |
| Grade invisível | **6 colunas × 4 linhas** de células de **256 × 256 px**; cada célula é um quadro |
| Figura | **200 a 216 px de altura** de pé, a mesma escala em todos os quadros |
| Pés | sempre na mesma linha, **16 px acima da base da célula** |
| Limites | nada sai da própria célula: espada, mangas, faixas, cabelo e brilhos cabem nos 256 × 256 |
| Direção | o corpo começa virado para a **direita** (como nos sprites anexos) |
| Contorno | 1 px escuro (#0D1117), paleta limitada, luz vinda do alto à esquerda |

Os pixels da figura devem ter o **dobro do tamanho** dos da folha anexa (blocos de 2 × 2). É o mesmo
sprite em escala ×2, não um desenho mais detalhado.

## 2. O que vai em cada linha (6 quadros, da esquerda para a direita)

O **quadro 6 de cada linha é a pose final**, que o jogo segura parada. Quadros vizinhos mudam pouco.

| Linha | Postura (nome no jogo) | Quadros |
|---|---|---|
| 1 | **Espada Cravada em Silêncio** | 1 guarda · 2 ergue a espada de ponta para baixo com as duas mãos · 3 crava a ponta no chão à frente · 4 as duas mãos apoiadas no pomo · 5 a cabeça começa a baixar · 6 **cabeça baixa, olhos fechados, imóvel** |
| 2 | **Mão Erguida ao Céu** | 1 guarda · 2 baixa a espada ao lado do corpo · 3 a mão livre começa a subir · 4 braço na altura do ombro · 5 braço quase reto para cima · 6 **mão aberta erguida ao céu, rosto voltado para cima, espada baixa na outra mão** |
| 3 | **Olhar Sobre o Ombro** | 1 guarda · 2 apoia a espada no ombro · 3 o corpo começa a girar para a esquerda · 4 de costas, meio perfil · 5 a cabeça vira por cima do ombro · 6 **de costas para a direita, olhando por cima do ombro para a direita, espada no ombro** |
| 4 | **Reverência Serena** | 1 guarda · 2 passa a espada para a mão esquerda, lâmina para baixo junto ao braço · 3 junta as mãos à frente do peito (punho direito na palma esquerda) · 4 começa a inclinar o tronco · 5 inclinação mais funda · 6 **saudação marcial de punho na palma, tronco inclinado, olhos baixos** |

**Regras:**
- **O mesmo personagem em todos os quadros e igual ao dos anexos**: rosto, cabelo, roupa, cores e
  espada iguais. Só a pose muda.
- Sem efeitos grandes: no máximo um brilho pequeno na mão erguida (linha 2, quadro 6).
- Sem cenário, inimigos ou outras pessoas: só o personagem, sozinho.

## 3. Textos para trocar no prompt

Troque `{OUTFIT}` e `{HAIR}` pelo texto do perfil. Salve a imagem com o nome sugerido.

| # | Traje | Penteado | `{OUTFIT}` | `{HAIR}` | Nome do arquivo |
|---|---|---|---|---|---|
| 1 | Artista Marcial | Curto | A | `short layered hair` | `vitoria_martial_curto.png` |
| 2 | Artista Marcial | Rabo de Cavalo | A | `long high ponytail` | `vitoria_martial_rabo_de_cavalo.png` |
| 3 | Artista Marcial | Coque com Grampo | A | `tight bun with a hairpin, no loose strands` | `vitoria_martial_coque.png` |
| 4 | Artista Marcial | Trança Longa | A | `single long braid` | `vitoria_martial_tranca.png` |
| 5 | Artista Marcial | Meio-Preso | A | `half-up hair` | `vitoria_martial_meio_preso.png` |
| 6 | Manto Imperial | Curto | B | `short layered hair` | `vitoria_robe_curto.png` |
| 7 | Manto Imperial | Longo Solto | B | `long loose hair` | `vitoria_robe_longo_solto.png` |
| 8 | Manto Imperial | Rabo de Cavalo | B | `long high ponytail` | `vitoria_robe_rabo_de_cavalo.png` |
| 9 | Manto Imperial | Coque com Grampo | B | `tight bun with a hairpin, no loose strands` | `vitoria_robe_coque.png` |
| 10 | Manto Imperial | Trança Longa | B | `single long braid` | `vitoria_robe_tranca.png` |
| 11 | Armadura de Batalha | Curto | C | `short layered hair` | `vitoria_armor_curto.png` |
| 12 | Armadura de Batalha | Espetado | C | `short spiky hair` | `vitoria_armor_espetado.png` |
| 13 | Armadura de Batalha | Longo Solto | C | `long loose hair` | `vitoria_armor_longo_solto.png` |
| 14 | Armadura de Batalha | Trança Longa | C | `single long braid` | `vitoria_armor_tranca.png` |
| 15 | Hanfu de Jade | Curto | D | `short layered hair` | `vitoria_jade_curto.png` |
| 16 | Hanfu de Jade | Meio-Preso | D | `half-up hair` | `vitoria_jade_meio_preso.png` |

| Código | `{OUTFIT}` |
|---|---|
| A | `martial artist: sleeveless slate-blue tabard over a cream long-sleeve shirt, dark sash belt with long tails, cream trousers, black boots, leather bracers` |
| B | `imperial general robe: long dark navy layered robe with gold embroidery, short shoulder mantle, red tassels, cream inner layer, black boots` |
| C | `ancient Chinese general battle armor: lamellar torso, layered pauldrons, bracers, plated skirt to the knees, greaves, no helmet` |
| D | `jade-green and cream hanfu: jade sleeveless overcoat with long flowing tails, cream long sleeves and trousers, dark belt, black boots` |

## 4. Prompt (em inglês)

```
Pixel art victory animation sheet for a fantasy tactical RPG, 1536x1024, flat solid magenta
background (#FF00FF), no grid lines, no gradient, no floor shadow. Invisible grid of 6 columns x
4 rows of 256x256 px cells, one animation frame per cell. The character is 200-216 px tall when
standing, feet on the same baseline 16 px above the bottom of each cell; nothing (sword, sleeves,
sash tails, hair, glow) leaves its own cell. The character starts facing right.
Character: exactly the same character as the attached images (same face, body, proportions,
clothes, colors and straight jian sword): adult swordmaster hero, {OUTFIT}, hair: {HAIR}, hair
color blue-black, brown eyes. Same character in every frame; only the pose changes, with small
changes between consecutive frames (smooth animation). Frame 6 of each row is the final held pose.
Rows, left to right:
row 1 "sword planted in silence": guard, lift the sword point-down with both hands, drive the
point into the ground in front, both hands resting on the pommel, head starts to lower, head
bowed with eyes closed, still;
row 2 "hand raised to the sky": guard, lower the sword to the side, free hand starts rising, arm
at shoulder height, arm almost straight up, open hand raised to the sky with face looking up and
the sword low in the other hand (tiny glow on the raised hand only in frame 6);
row 3 "glance over the shoulder": guard, rest the sword on the shoulder, body starts turning
away to the left, back half-turned, head turning, back to the viewer looking over the shoulder
toward the right with the sword on the shoulder;
row 4 "serene bow": guard, move the sword to the left hand with the blade pointing down along the
forearm, right fist pressed into the left palm in front of the chest, torso starts to bow,
deeper bow, martial fist-and-palm salute with the torso bowed and eyes lowered.
Style: 16-bit retro tactical RPG sprites matching the attached sprite sheet, upscaled 2x (every
pixel drawn as a crisp 2x2 block), 1 px dark outline (#0D1117) at sprite scale, limited palette,
light from the upper left.
```

**Negativo (se a ferramenta aceitar):**
```
grid lines, cell borders, numbers, text, watermark, gradient background, floor shadow, scenery,
enemies, other people, different character between frames, different hair, different clothes,
different face from the reference, figures crossing cell borders, large magic effects, blurry,
anti-aliased edges, smooth painting, 3d render, chibi
```

**Se a ferramenta recusar ou misturar as linhas:** gere uma postura por imagem, em **1536 × 256**
(6 células de 256 × 256 numa linha), com o mesmo texto de personagem e estilo e só a linha da
postura. Nomeie com o sufixo da linha: `vitoria_martial_curto_1.png` … `_4.png`.

## 5. Ordem sugerida

1. Artista Marcial + Curto (perfil 1). Confira o resultado com a seção 6 antes de seguir.
2. Os outros trajes com Curto (perfis 6, 11 e 15): fixam a roupa de cada traje.
3. Os demais penteados.

## 6. Conferência antes de entregar

- [ ] 1536×1024, magenta chapado, **sem linhas de grade**.
- [ ] 6 × 4 quadros; figura de 200–216 px, pés na mesma linha em todas as células.
- [ ] Nada atravessa a borda da célula.
- [ ] Rosto, cabelo, roupa e espada iguais aos dos anexos e iguais em todos os quadros.
- [ ] Cabelo preto-azulado, olhos castanhos.
- [ ] Linhas na ordem da seção 2; o quadro 6 de cada linha é uma pose firme e parada.
- [ ] Pixels em blocos de 2 × 2 (mesmo estilo da folha anexa, só maior).
