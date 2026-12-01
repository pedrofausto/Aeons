# Prompt — Prancha de sequências de combate do protagonista

Gera uma prancha de **animações de combate**: sequências contínuas do mesmo movimento, quadro a
quadro, para um personagem de RPG tático em pixel art.

Cada prancha mostra **1 traje com 1 penteado**. O cabelo é sempre desenhado **preto-azulado**: a
cor final é aplicada depois, no jogo.

**Anexos (opcionais, ajudam a manter o personagem igual):**
- uma imagem do personagem com o traje e o penteado desejados;
- uma folha de sprites no estilo pixel art que você quer seguir.

Se não houver anexos, apague do prompt a frase *"same style as the attached reference images"*.

---

## 1. Como a prancha deve ser

| Item | Valor |
|---|---|
| Tamanho | **1536 × 1024 px** |
| Fundo | magenta chapado **#FF00FF**, sem gradiente, sem sombra no chão, **sem linhas de grade** |
| Grade invisível | **12 colunas × 8 linhas** de células de **128 × 128 px**; cada célula é um quadro |
| Figura | **100 a 108 px de altura** de pé, a mesma escala em todos os quadros |
| Pés | sempre na mesma linha, **8 px acima da base da célula** |
| Limites | nada sai da própria célula: espada, capa, rastro do golpe e cabelo cabem nos 128 × 128 |
| Direção | todos os quadros olhando e avançando para a **direita** |
| Contorno | 1 px escuro (#0D1117), paleta limitada, luz vinda do alto à esquerda |
| Células sem quadro | magenta puro |

## 2. O que vai em cada linha (da esquerda para a direita)

| Linha | Quadros | Animação | Detalhe |
|---|---|---|---|
| 1 | 1–4 | **Parado** (repete em loop) | respiração: mudam só ombros, capa e cabelo |
| 1 | 5–8 | **Guarda** (repete em loop) | espada erguida na frente do corpo |
| 2 | 1–6 | **Corrida** (repete em loop) | o quadro 6 emenda no quadro 1 |
| 3 | 1–6 | **Ataque básico** | 1–2 preparação · 3 golpe com rastro em arco · 4 impacto · 5–6 volta à guarda |
| 4 | 1–8 | **Golpe especial** | 1–2 preparação · 3–4 investida · 5 estocada longa · 6 impacto · 7–8 recuperação |
| 5 | 1–3 | **Dano** | cambaleia para trás e se recupera |
| 5 | 4–7 | **Derrota** | exausto: apoia na espada → um joelho no chão → senta e descansa (quadro 7 parado) |
| 6 | 1–4 | **Esquiva** | salto curto para trás e pouso |
| 6 | 5–8 | **Técnica ou item** | mão livre estendida; brilho na mão só no quadro 7 |
| 7 | 1–6 | **Salto** | agacha · impulso · sobe · topo · desce · pousa |
| 8 | 1–6 | **Vitória** | gira a espada e termina numa pose firme (quadro 6) |

**Regras de continuidade:**
- **O mesmo personagem em todos os quadros**: rosto, cabelo, roupa, cores e espada iguais. Só a
  pose muda.
- Quadros vizinhos da mesma animação mudam **pouco**. É um movimento contínuo, não poses soltas.
- O rastro do golpe (branco-azulado) aparece só nos quadros de golpe e fica dentro da célula.
- Nada de sangue, ferimentos ou inimigo na prancha: só o personagem, sozinho.

## 3. Textos para trocar no prompt

Troque `{OUTFIT}` e `{HAIR}` por um texto de cada tabela.

| Traje | `{OUTFIT}` |
|---|---|
| Artista Marcial | `martial artist: sleeveless slate-blue tabard over a cream long-sleeve shirt, dark sash belt with long tails, cream trousers, black boots, leather bracers` |
| Manto Imperial | `imperial general robe: long dark navy layered robe with gold embroidery, short shoulder mantle, red tassels, cream inner layer, black boots` |
| Armadura de Batalha | `ancient Chinese general battle armor: lamellar torso, layered pauldrons, bracers, plated skirt to the knees, greaves, no helmet` |
| Hanfu de Jade | `jade-green and cream hanfu: jade sleeveless overcoat with long flowing tails, cream long sleeves and trousers, dark belt, black boots` |

| Penteado | `{HAIR}` |
|---|---|
| Coque alto + cabelo longo | `high topknot with long loose hair behind` |
| Rabo de cavalo | `long high ponytail` |
| Curto | `short layered hair` |
| Longo solto | `long loose hair` |
| Meio-preso | `half-up hair` |
| Trança longa | `single long braid` |
| Espetado | `short spiky hair` |
| Coque com grampo | `tight bun with a hairpin, no loose strands` |

## 4. Prompt (em inglês)

```
Pixel art character animation sheet for a fantasy strategy game, 1536x1024, flat solid magenta
background (#FF00FF), no grid lines, no gradient, no floor shadow. Invisible grid of 12 columns x
8 rows of 128x128 px cells, one animation frame per cell. The character is 100-108 px tall in
every frame, feet on the same baseline 8 px above the bottom of each cell; nothing (sword, cape,
motion arc, hair) leaves its own cell. Empty cells stay plain magenta. All frames face right.
Character: adult swordmaster hero, {OUTFIT}, hair: {HAIR}, hair color blue-black, straight
jian sword. Exactly the same character, face, hair, clothes, colors and sword in every frame;
only the pose changes, with small changes between consecutive frames (smooth animation).
Rows, left to right:
row 1: frames 1-4 idle breathing loop, frames 5-8 guard stance loop;
row 2: frames 1-6 run cycle loop;
row 3: frames 1-6 sword swing (raise, raise, swing with a white-blue motion arc, follow-through,
return, return);
row 4: frames 1-8 signature technique (raise, raise, dash, dash, long thrust, follow-through,
return, return);
row 5: frames 1-3 stagger backward and recover, frames 4-7 exhausted (lean on sword, drop to one
knee, sit down, resting);
row 6: frames 1-4 hop backward and land, frames 5-8 magic gesture with open hand (glow in the
hand only in frame 7);
row 7: frames 1-6 jump (crouch, push off, rise, apex, descend, land);
row 8: frames 1-6 celebration (sword twirl ending in a proud held pose).
Style: 16-bit retro tactical RPG sprites, crisp pixels, 1 px dark outline (#0D1117), limited
palette, light from the upper left, same style as the attached reference images.
```

**Negativo (se a ferramenta aceitar):**
```
grid lines, cell borders, numbers, text, watermark, gradient background, floor shadow,
different character between frames, different hair between frames, different clothes between
frames, figures crossing cell borders, blurry, anti-aliased edges, 3d render, chibi
```

**Se a ferramenta recusar mesmo assim:** gere a prancha em duas metades com o mesmo texto de
personagem e estilo, mantendo 12 colunas e células de 128 px:
- **Metade A (1536 × 512, linhas 1–4):** parado/guarda, corrida, golpe, técnica especial.
- **Metade B (1536 × 512, linhas 5–8):** cambaleio/exausto, salto para trás/magia, salto,
  comemoração.

Na metade B, renumere as linhas como 1–4 no prompt.

## 5. Ordem sugerida

São 4 trajes × 8 penteados. Comece por:
1. Artista Marcial + coque alto com cabelo longo;
2. os outros 3 trajes com o mesmo penteado;
3. os demais penteados.

## 6. Conferência antes de entregar

- [ ] 1536×1024, magenta chapado, **sem linhas de grade**.
- [ ] Figura de 100–108 px, pés na mesma linha em todas as células.
- [ ] Nada atravessa a borda da célula (espada, capa, rastro).
- [ ] Mesmo personagem, cabelo, roupa e espada em todos os quadros.
- [ ] Linhas e quantidade de quadros como na tabela da seção 2.
- [ ] Mudança pequena entre quadros vizinhos (parado e corrida emendam no loop).
- [ ] Cabelo preto-azulado; tudo olhando para a direita.
