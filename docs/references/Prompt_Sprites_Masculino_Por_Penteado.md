# Prompt — Sprites do protagonista masculino, um penteado por imagem

Gera os **7 sprites pequenos** de um penteado do protagonista masculino. O busto já existe. São
**5 imagens**, uma por penteado.

**Por que uma imagem por penteado:** quando os 8 penteados são pedidos numa prancha só, o gerador
copia os mesmos sprites (com coque alto) em todas as células.

**Anexos (anexe os dois em cada geração):**
1. **o busto do penteado**: retrato do homem com o cabelo que os sprites devem ter;
2. **o modelo de sprites**: um busto com 7 sprites embaixo, do mesmo homem de **coque alto**. Use-o
   só para pose, tamanho, roupa e estilo; **o cabelo dele NÃO vale**.

---

## 1. Como a imagem deve ser

| Item | Valor |
|---|---|
| Tamanho | **384 × 260 px** (se a ferramenta não aceitar, use 768 × 520 e mantenha as proporções) |
| Fundo | magenta chapado **#FF00FF**, sem gradiente, sem sombra, sem grade |
| Figuras | **7 sprites de corpo inteiro**, **95 a 110 px** de altura, olhando para a direita |
| Fileira de cima | **parado** · **guarda** (espada à frente) · **golpe** (rastro em arco branco-azulado) |
| Fileira de baixo | **corrida 1** · **corrida 2** · **salto** · **agachado** (um joelho no chão) |
| Separação | nenhuma figura encosta em outra nem na borda |
| Cabelo | **igual ao do busto anexo**, visível nos 7 sprites, preto-azulado |

## 2. Textos para trocar no prompt

| Penteado | Busto para anexar | `{HAIR}` | `{HAIR_SPRITE}` (como o cabelo aparece no sprite pequeno) | Arquivo |
|---|---|---|---|---|
| Rabo de cavalo | `ref_busto_rabo_de_cavalo.png` | `long high ponytail` | `a long ponytail tied high at the back of the head, swinging behind him, no topknot` | `sprites_m_martial_rabo_de_cavalo.png` |
| Curto | `ref_busto_curto.png` | `short layered hair` | `short messy hair ending above the neck, nothing tied, no topknot, no long hair` | `sprites_m_martial_curto.png` |
| Meio-preso | `ref_busto_meio_preso.png` | `half-up hair` | `long hair falling to the shoulder blades with a small tie at the back, no topknot` | `sprites_m_martial_meio_preso.png` |
| Trança longa | `ref_busto_tranca.png` | `single long braid` | `one thick braid hanging down the back to the waist, no topknot` | `sprites_m_martial_tranca.png` |
| Coque com grampo | `ref_busto_coque.png` | `tight bun with a hairpin, no loose strands` | `a small tight bun on top with a hairpin, no hair falling on the back` | `sprites_m_martial_coque.png` |

Os nomes da coluna "Busto para anexar" são só para você achar o arquivo. Eles não entram no prompt.

## 3. Prompt (em inglês)

```
Pixel art sprite set for a fantasy tactical RPG, 384x260, flat solid magenta background
(#FF00FF), no grid, no gradient, no shadows. Seven small full-body sprites of the same adult man,
95-110 px tall, all facing right, not touching each other or the image border.
Top row: idle stance, guard stance with the straight jian sword forward, sword swing with a
white-blue motion arc. Bottom row: run frame 1, run frame 2, jump, crouch on one knee.
The man is the one in the first attached image, and his hairstyle in EVERY sprite must match
that image: {HAIR}. In the small sprites this reads as {HAIR_SPRITE}. Hair color blue-black.
Copy pose, size, outfit, sword and pixel style from the second attached image, but NOT its hair
(ignore its topknot).
Outfit: martial artist, sleeveless slate-blue tabard over a cream long-sleeve shirt, dark sash
belt with long tails, cream trousers, black boots, leather bracers.
Style: 16-bit retro tactical RPG pixel art, crisp pixels, 1 px dark outline (#0D1117), limited
palette, light from the upper left.
```

**Negativo (se a ferramenta aceitar):**
```
topknot, high bun (except for the bun hairstyle), hair different from the first image, woman,
feminine face, portrait, bust, text, grid, cell borders, gradient, shadows, figures touching,
blurry, anti-aliased edges, 3d render, chibi
```

## 4. Conferência antes de entregar

- [ ] 384×260 (ou 768×520), magenta chapado, 7 sprites na ordem da seção 1.
- [ ] **O cabelo dos 7 sprites é o do busto anexo, e não um coque alto** (exceto no Coque com grampo).
- [ ] O mesmo homem, a mesma roupa e a mesma espada do modelo.
- [ ] Nenhuma figura encosta em outra nem na borda.
