# Prompt de Geração de Arte — Protagonista Customizável (Corpos + Cabelos)

> **Para quem é:** a IA de imagem (Midjourney, ComfyUI com Flux/SDXL, Firefly…) e a pessoa que a opera.
> **Objetivo:** gerar as camadas que a tela de criação (`ProtagonistSelect`) combina em tempo real:
> **9 corpos** (3 gêneros × 3 trajes) e **21 cabelos** (7 estilos × 3 gêneros), no **mesmo estilo** de
> `eras/act_01_tianxu/art/characters/sheet_youxia_4x4.png` (referência obrigatória de estilo).
> Cor do traje, do cabelo e dos olhos **não** são geradas: o jogo pinta por cima em tempo real.

---

## 1. Regras inegociáveis (valem para TODAS as imagens)

Cole este bloco no início de qualquer conversa com a IA ou como *system prompt*:

```text
You are generating game sprite assets that will be layered and recolored by code. Follow these
rules exactly; an image that breaks any rule is unusable.

STYLE: high-definition pixel art, 16-bit/32-bit tactical RPG sprite style (Ogre Battle / Tactics Ogre
HD, Akihiko Yoshida inspired), painterly pixel shading with subtle dithering, controlled dark outline
(#0D1117, never pure black on lit areas), realistic adult anatomy 7.5–8 heads tall (NEVER chibi,
never big heads), light coming from the upper left. Match the attached style reference exactly:
same pixel density, same outline weight, same shading softness.

VIEW: full body, three-quarter view facing RIGHT, standing on flat ground, whole body visible,
nothing cropped (feet, hands, hair ends, cape and sword tip fully inside the frame).

FRAME: each frame is exactly 256×256 px. Character height ≈ 200 px from sole to top of head.
Soles of the feet touching the line y = 240. Head centered at x = 128.
Head and neck in EXACTLY the same position, size and angle in every frame (only arms, torso
lean and legs change between poses).

BACKGROUND: perfectly flat solid magenta #FF00FF (or real transparency). No floor, no cast
shadow, no glow, no particles, no text, no frame, no signature, no watermark.

RECOLOR ZONES: the main outfit fabric is painted in NEUTRAL GRAYS only (light gray to dark
charcoal, zero saturation) so the game can tint it. Hair is painted in NEUTRAL GRAYS only.
Irises are neutral gray. Skin, leather, wood, metal, gold trims and white linen keep their real
colors. Never use magenta or pure green anywhere on the character.
```

**Prompt negativo** (SDXL/Flux/ComfyUI) ou `--no` (Midjourney):

```text
chibi, big head, anime proportions, cropped feet, cropped weapon, background scenery, floor,
cast shadow, glow, particles, motion blur, speed lines, text, logo, watermark, frame, border,
colored fabric, colored hair, saturated cloth, helmet, hat, crown, hood up, beard on female,
photorealistic, 3d render, smooth vector, blurry, jpeg artifacts, multiple characters
```

---

## 2. As 5 poses de cada corpo (tira 1280×256, 5 quadros lado a lado)

Cada corpo é entregue como uma tira horizontal **1280×256** com estes 5 quadros, nesta ordem.
**Cabeça e pescoço idênticos nos 5 quadros** (regra que permite um único cabelo servir a todas as poses).

| Quadro | Nome no jogo | Descrição para a IA |
|---|---|---|
| 0 | Neutro (prévia) | `relaxed ready stance, weight on back leg, sword sheathed at left hip, hands at rest` |
| 1 | Espada Cravada em Silêncio | `sword planted vertically into the ground in front of the body, both hands resting on the pommel` |
| 2 | Mão Erguida ao Céu | `right fist raised straight up above the head in victory, left hand on sword hilt at hip` |
| 3 | Olhar Sobre o Ombro | `body turned slightly away, right hand on hip, left hand on sword hilt (head stays identical)` |
| 4 | Reverência Serena | `martial salute: right fist pressed into the open left palm in front of the chest (baoquan)` |

> Fase 2 (combate, opcional depois): folha 4×4 = 1024×1024 com linhas Idle · Dash · Attack · Hit,
> igual à do Youxia, com a mesma regra de cabeça fixa só dentro de cada linha.

---

## 3. Os 9 corpos

**Todos sem cabelo visível:** cabeça com **touca justa de tecido cinza-escuro** cobrindo o couro cabeludo
(skullcap), orelhas à mostra, testa livre. Sem elmo, chapéu, coroa ou capuz. Sem barba.
O cabelo virá das camadas da seção 4.

### 3.1 Descrição dos gêneros (use na linha `BODY`)

| Gênero | Texto para o prompt |
|---|---|
| `masculino` | `adult man in his late twenties, broad shoulders, defined jaw, clean-shaven, athletic build` |
| `feminino` | `adult woman in her late twenties, athletic warrior build, narrower shoulders, softer jaw, modest practical clothing, no sexualization` |
| `androgino` | `androgynous adult in their late twenties, ambiguous gender presentation, lean build, medium shoulders, fine neutral facial features, clean-shaven` |

### 3.2 Descrição dos trajes (use na linha `OUTFIT`)

| Traje | Texto para o prompt |
|---|---|
| `artista_marcial` | `ancient Chinese wandering martial artist (youxia): cross-collar long tunic with side slits over loose trousers, wide dark leather belt with cloth sash, leather bracers, cloth-wrapped ankles, dark boots, straight jian sword; main fabric in neutral grays, inner linen off-white` |
| `robe_general` | `ancient Chinese general in court robe: long layered robe to the ankles with wide flared sleeves, embroidered gold trim on hems and collar, dark shoulder mantle, leather belt with a jade buckle, black boots, ornate jian sword; main robe fabric in neutral grays, gold trim stays gold` |
| `armadura_completa` | `ancient Chinese full battle armor: steel lamellar cuirass, layered lamellar skirt to the knees, round shoulder pauldrons, steel greaves and bracers, cloth undertunic and short cape in neutral grays, NO helmet, jian sword at the hip; metal stays steel, cords and cloth neutral gray` |

### 3.3 Prompt modelo de corpo (troque `{BODY}` e `{OUTFIT}`)

```text
[cole as Regras inegociáveis da seção 1]

Create a horizontal sprite strip of 5 frames, 1280×256 px total, each frame 256×256.
BODY: {BODY}
OUTFIT: {OUTFIT}
HEAD: bald-looking head covered by a tight dark gray cloth skullcap, ears visible, no hair at all,
neutral gray irises, calm determined expression.
FRAMES (left to right):
0 relaxed ready stance, weight on back leg, sword sheathed at left hip, hands at rest;
1 sword planted vertically into the ground in front of the body, both hands on the pommel;
2 right fist raised straight up above the head in victory, left hand on sword hilt;
3 body turned slightly away, right hand on hip, left hand on sword hilt;
4 martial salute, right fist pressed into the open left palm in front of the chest.
The head, neck and face are pixel-identical in all 5 frames.
Style reference: the attached Youxia sprite sheet.
```

**Midjourney:** anexe `sheet_youxia_4x4.png` como `--sref` e use `--ar 5:1 --style raw --stylize 50`.
**ComfyUI:** IP-Adapter (peso 0.7–0.85) com o Youxia + ControlNet OpenPose com as 5 poses; gere em
2× (2560×512) e reduza com *nearest neighbor* para 1280×256.

### 3.4 Lista de entrega dos corpos

| Arquivo (em `tools/avatar_art/inbox/`) | Gênero | Traje |
|---|---|---|
| `body_masculino_artista_marcial.png` | masculino | artista marcial |
| `body_masculino_robe_general.png` | masculino | robe de general |
| `body_masculino_armadura_completa.png` | masculino | armadura |
| `body_feminino_artista_marcial.png` | feminino | artista marcial |
| `body_feminino_robe_general.png` | feminino | robe de general |
| `body_feminino_armadura_completa.png` | feminino | armadura |
| `body_androgino_artista_marcial.png` | andrógino | artista marcial |
| `body_androgino_robe_general.png` | andrógino | robe de general |
| `body_androgino_armadura_completa.png` | andrógino | armadura |

---

## 4. Os 21 cabelos (gerados por *inpainting* sobre o corpo)

**Método obrigatório:** o cabelo NÃO é gerado sozinho. Pinte-o por **inpainting** sobre o **quadro 0** de
`body_{gênero}_artista_marcial.png`, com máscara só na cabeça, pescoço e costas (onde cabelo longo cai).
O pipeline compara a imagem pintada com o corpo original e extrai o cabelo pela diferença —
por isso o resto da imagem deve ficar **pixel-idêntico** (inpainting com *denoise* só na máscara).
O mesmo cabelo serve depois aos 3 trajes e às 5 poses, porque a cabeça não se move.

### 4.1 Descrição dos 7 estilos (use na linha `HAIR`)

| Estilo (id) | Texto para o prompt |
|---|---|
| `curto` | `short neat hair, ears visible, short side-swept fringe` |
| `espetado` | `short spiky hair with sharp upward and outward spikes, a few spiky strands over the forehead` |
| `longo_solto` | `long straight loose hair falling past the shoulders down to the middle of the back, center part` |
| `rabo_de_cavalo` | `high ponytail tied at the crown with a dark cord, tail falling down behind to the shoulder blades, forehead clear` |
| `coque` | `hair pulled back into a tight top bun at the crown, held by a long gold hairpin, forehead clear` |
| `tranca` | `long single braid falling over the right shoulder to the waist, tied with a small gold ring, short side fringe` |
| `meio_preso` | `half-up hair: small topknot at the crown, the rest long and loose to the upper back, two thin strands framing the face` |

### 4.2 Prompt modelo de cabelo (inpainting)

```text
[cole as Regras inegociáveis da seção 1]

INPAINT ONLY the masked area (head, neck and upper back). Remove the gray skullcap and paint
HAIR: {HAIR}
Hair painted in NEUTRAL GRAYS only (zero saturation), same pixel-art style, same outline and
shading as the body. Do not change the face, ears, eyes, body, clothes or background.
```

### 4.3 Lista de entrega dos cabelos

`hair_{gênero}_{estilo}.png` em `tools/avatar_art/inbox/` — a imagem 256×256 do quadro 0 **já com o
cabelo pintado** (o pipeline extrai a diferença). Exemplos:
`hair_feminino_tranca.png`, `hair_masculino_espetado.png`, `hair_androgino_coque.png`.
Total: 3 gêneros × 7 estilos = **21 arquivos**.

---

## 5. Pós-processamento antes de entregar

1. **Fundo:** magenta `#FF00FF` chapado (o pipeline o remove) ou transparência real.
2. **Tamanho exato:** 1280×256 (corpos) e 256×256 (cabelos). Se a IA gerar maior, reduza com
   *nearest neighbor* por fator inteiro (2×, 4×), nunca bilinear.
3. **Paleta (Aseprite):** `Sprite → Color Mode → Indexed`, no máximo 64 cores por arquivo, sem dithering
   novo. Confira que o tecido principal e o cabelo continuam cinza puro (saturação 0).
4. **Alinhamento:** sobreponha o quadro 0 de todos os corpos do mesmo gênero; a cabeça deve coincidir
   pixel a pixel. Sola dos pés em `y = 240`.

---

## 6. Checklist de validação (rejeite a imagem se algum item falhar)

- [ ] Estilo igual ao Youxia (densidade de pixel, contorno, sombreamento).
- [ ] Proporção realista (7,5–8 cabeças), corpo inteiro visível, olhando para a direita em 3/4.
- [ ] 256 px por quadro, pés em `y = 240`, cabeça centrada em `x = 128`.
- [ ] Cabeça e pescoço idênticos nos 5 quadros do corpo.
- [ ] Fundo magenta chapado ou transparente; sem chão, sombra, brilho ou texto.
- [ ] Tecido principal e cabelo em cinza neutro; pele, couro, metal e dourado em cores reais.
- [ ] Corpos sem cabelo (touca cinza), sem elmo/chapéu, sem barba.
- [ ] Cabelo pintado por inpainting, resto da imagem inalterado.
- [ ] Nomes de arquivo exatamente como nas listas das seções 3.4 e 4.3.

---

## 7. Como o jogo usa as camadas (para referência da equipe)

Ordem de composição: **cabelo de trás** (parte fora da silhueta do corpo) → **corpo** (tecido tingido
pela cor do traje) → **cabelo da frente** (tingido pela cor do cabelo) → **íris** (tingida pela cor dos
olhos). O tingimento multiplica a cor escolhida pelos tons de cinza, preservando a luz e o
sombreamento da arte. Gênero e traje escolhem o arquivo do corpo; estilo e gênero escolhem o cabelo;
a postura de vitória escolhe o quadro (1–4); o quadro 0 é a prévia neutra.
