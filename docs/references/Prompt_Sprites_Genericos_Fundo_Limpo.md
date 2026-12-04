# Prompt — Sprites genéricos de personagem, redesenhados com fundo limpo

Os 10 sprites genéricos (`eras/*/art/characters/sprite_aN_*.png`) são "cartas": figura pintada de
84 × 160 px sobre um cenário escuro (pilares, névoa, piso, partículas soltas). No jogo eles aparecem
como token do mapa e, para quem não tem folha de batalha, no palco 2.5D. O fundo não sai de forma
limpa: o recorte automático come armaduras e roupas escuras. Este prompt pede os mesmos 10
personagens redesenhados, com mais definição e fundo chapado para recorte.

**Anexos:**
- `docs/references/ref_sprites_genericos_prancha.png`: grade 5 × 2, numerada de 1 a 10, na mesma
  ordem da tabela abaixo. É a chave da numeração.
- `docs/references/ref_fila_linha_de_frente_5_eras.jpg` e `docs/references/ref_fila_sabios_5_eras.jpg`:
  os mesmos personagens em alta resolução (≈ 560 px de altura; os sprites atuais foram cortados
  delas). Ordem, da esquerda para a direita:
  - linha de frente: 2 · 3 · 6 · 8 · 10;
  - sábios: 1 · 4 · 5 · 7 · 9.

Use os anexos só como referência de personagem, roupa, arma e cores. O fundo (escuro, com brilho
dourado ou verde-azulado), o piso e as partículas, talismãs voando e hologramas **não** fazem parte do
personagem. A prancha a entregar segue a numeração de 1 a 10.

---

## 1. Como a imagem deve ser

| Item | Valor |
|---|---|
| Tamanho | **1280 × 1024 px** (grade de **5 colunas × 2 linhas**, células de **256 × 512**) |
| Fundo | magenta chapado **#FF00FF** em toda a imagem: sem degradê, sem piso, sem sombra no chão, sem grade, sem moldura |
| Figura | **uma por célula**, corpo inteiro, de pé, **olhando para a direita em 3/4**, centralizada na célula |
| Altura | **400 a 440 px** do topo da cabeça (ou do capacete) até a sola; pés na **mesma linha** em todas (≈ 40 px acima da base da célula) |
| Margem | **16 px** livres em volta de cada figura; nada encosta na borda da célula nem em outra figura |
| Ordem | igual à da prancha anexa: linha de cima 1–5, linha de baixo 6–10 |
| Estilo | pixel art **16-bit de RPG tático**, pixels nítidos, **contorno escuro de 1 px (#0D1117)** fechado em volta de toda a figura, luz vinda de **cima-esquerda**, paleta limitada por personagem |
| Proibido | partículas, papéis, faíscas, hologramas, fumaça ou efeitos **soltos** da figura; texto; rótulos; números |

**Por que essas regras:** o jogo recorta o magenta (chroma key) e corta a grade em células fixas.
Qualquer coisa solta (talismã voando, holograma, faísca) vira pixel perdido. O contorno fechado separa
roupa escura de fundo. O magenta não aparece em nenhum dos personagens.

## 2. Os 10 personagens

| Nº | Arquivo | Ato | Personagem (manter da referência) | Cuidados |
|---|---|---|---|---|
| 1 | `sprite_a1_mystic` | I | Mestre taoísta idoso, barba e cabelo grisalhos longos, chapéu de erudito preto, hanfu índigo com faixas amarelo-ouro, bússola luopan dourada numa mão e talismãs de papel na outra | talismãs **na mão**, não flutuando |
| 2 | `sprite_a1_vanguard` | I | Guerreiro chinês em armadura lamelar de bronze, elmo com pluma vermelha, lenço vermelho no pescoço, saiote vermelho, capa vermelha, alabarda ji longa na mão esquerda | a haste da alabarda dentro da célula; nada de pilares atrás |
| 3 | `sprite_a2_knight` | II | Cavaleiro cruzado com elmo de balde, cota de malha, sobreveste creme com cruz occitana cinza, espada longa baixa na mão direita, escudo redondo nas costas | malha cinza com contorno nítido contra o magenta |
| 4 | `sprite_a2_parfait` | II | Monge cátaro idoso, capuz e túnica de lã escura, livro vermelho aberto nas mãos, bolsa de ervas no quadril | túnica escura precisa de luz de borda para não sumir |
| 5 | `sprite_a3_cryptographer` | III | Soldado da 2ª Guerra, quepe verde-oliva, fones de ouvido, sobretudo oliva, rádio de válvulas grande nas costas, aparelho de mão | rádio inteiro dentro da célula |
| 6 | `sprite_a3_rifleman` | III | Fuzileiro com capacete de aço, sobretudo cinza-azulado, cinto de munição, fuzil de ferrolho de madeira em posição de porte | — |
| 7 | `sprite_a4_analyst` | IV | Analista hacker moderno, óculos de visor ciano, jaqueta técnica preta, luvas, tablet na mão | **sem** telas holográficas em volta |
| 8 | `sprite_a4_operator` | IV | Operador tático moderno, capacete com óculos de visão noturna, colete, uniforme preto, fuzil compacto | preto sobre magenta: contorno e luz de borda azulada |
| 9 | `sprite_a5_codeweaver` | V | Tecelã de código cibernética, traje justo grafite com veios ciano, visor, cabos finos saindo dos braços | **sem** anéis holográficos soltos; cabos presos ao corpo |
| 10 | `sprite_a5_sentinel` | V | Sentinela em exoesqueleto blindado grafite com luzes ciano, capacete de visor, fuzil pesado | — |

## 3. Prompt (em inglês)

```
Pixel art character sheet for a fantasy/historical tactical RPG, 1280x1024, flat solid magenta
background (#FF00FF) everywhere, no floor, no ground shadow, no gradient, no grid lines, no frames,
no text. A 5 columns x 2 rows layout of 256x512 cells; one full-body standing character per cell,
centered, facing right in three-quarter view, 400-440 px tall, feet on the same baseline about 40 px
above the bottom of each cell, at least 16 px of empty magenta around every figure.
Redraw the ten characters of the attached reference sheet in the same order (top row 1-5, bottom
row 6-10), keeping each one's identity, outfit, weapon and colors, but with much higher definition
and clean readable shapes. Ignore the dark scenery, fog, pillars, floor and floating particles
behind them in the reference: they are NOT part of the characters.
1: elderly Taoist master, long grey beard and hair, black scholar hat, indigo hanfu with gold-yellow
bands, golden luopan compass in one hand, paper talismans held in the other hand.
2: Chinese vanguard warrior, bronze lamellar armor, helmet with red plume, red neck scarf, red
skirt and cape, long ji halberd held upright.
3: crusader knight, great helm, chainmail, cream surcoat with grey Occitan cross, longsword held low,
round shield on the back.
4: elderly Cathar monk, dark wool hood and robe, open red book in both hands, herb pouch at the hip.
5: WWII radio cryptographer, olive field cap, headphones, olive greatcoat, large valve radio backpack,
handheld device.
6: WWII rifleman, steel helmet, blue-grey greatcoat, ammo belt, wooden bolt-action rifle at port arms.
7: modern hacker analyst, cyan visor goggles, black tech jacket, gloves, tablet in hand.
8: modern tactical operator, helmet with night-vision goggles, plate carrier, black fatigues,
compact rifle.
9: cyberpunk code weaver woman, tight graphite suit with cyan veins, visor, thin cables attached to
the arms.
10: armored exoskeleton sentinel, graphite plates with cyan lights, visor helmet, heavy rifle.
Style: 16-bit retro tactical RPG pixel art, crisp hard pixels, closed 1 px dark outline (#0D1117)
around every figure, light from the upper left, limited palette per character, subtle rim light on
dark clothing so it separates from the background.
Nothing detached from the bodies: no floating talismans, papers, sparks, smoke, holograms or rings.
```

**Negativo (se a ferramenta aceitar):**
```
background scenery, pillars, fog, floor, ground shadow, gradient background, floating particles,
floating paper, holograms, sparks, smoke, text, labels, numbers, grid lines, cell borders, frames,
cropped figures, figures touching the border, blurry, anti-aliased soft edges, 3d render, chibi,
magenta or pink clothing
```

## 4. Conferência antes de entregar

- [ ] 1280 × 1024 (ou o dobro, 2560 × 2048, mantendo a grade), magenta chapado em todo o fundo.
- [ ] 10 personagens na ordem da prancha, um por célula, pés na mesma linha.
- [ ] Nenhum pixel da figura encosta na borda da célula; nada solto em volta.
- [ ] Contorno escuro fechado; roupas escuras (2, 4, 8, 9, 10) legíveis contra o magenta.
- [ ] Nenhuma cor magenta/rosa no personagem (o recorte apagaria esses pixels).

## 5. Depois da geração

Salve a imagem em `eras/act_01_tianxu/art/characters/variations/sprites_genericos_v2.png` e avise.
A conversão (recorte do magenta, corte das células, redução para a altura do jogo e gravação em
`eras/<ato>/art/characters/sprite_aN_*.png`) é feita por script. Os originais ficam no histórico do Git.
