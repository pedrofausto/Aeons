# Especificação Visual 2.5D e Combate — Sete Arcontes (Chefes Finais do Ato V)

> **Escopo canônico:** Este documento reúne **apenas** as artes e orientações extras de combate compatíveis para os **Sete Arcontes (chefes finais do Ato V)**, distintos dos chefes locais dos Atos I–IV. Fica restrito a `docs/Lore_Aeons_Verdade/` para preservar o sigilo narrativo dos Atos I–IV (`SCHEMA_CANON.md`).

---

## 1. Direção Visual 2.5D da Arena Final
- **Elevação e Profundidade:** os Arcontes posicionam-se 1 ou 2 degraus acima do esquadrão humano em plataforma elevada, com **sombras de contato elípticas** na base (`Z -10`).
- **Contraste Térmico de Iluminação:** luz fria/ciano-astral (`#5CE1E6`, `#8FF0F4`, `#DFF9FF`) emanando do Arconte contra luz quente/âmbar (`#E89B3C`) nas tochas, armas e *buffs* do esquadrão humano.
- **Referências visuais extraídas:**
  - Cena de batalha 2.5D: `eras/act_05_technocracy/art/archons/references/archon_battle_25d_vertical_slice.jpg`
  - Prancha I (`01_athoth`..`04_yao`): `eras/act_05_technocracy/art/archons/references/archons_plate_01_athoth_eloaiou_astaphaios_yao.jpg`
  - Prancha II (`05_sabaoth`..`07_sabbede`): `eras/act_05_technocracy/art/archons/references/archons_plate_02_sabaoth_adonin_sabbede.jpg`
  - Tileset modular da arena astral: `eras/act_05_technocracy/art/battle_25d/tilesets/archon_arena_modular_tileset_25d.jpg`

---

## 2. Paleta Oficial (HEX) e Uso em Cena
| Papel | Nome | HEX | Uso em Cena |
|---|---|---|---|
| Base / Sombra | Obsidiana | `#0D1117` | Contornos externos, fendas profundas e sombras de contato |
| Metal / Pedra | Aço Ardósia | `#2C3644` | Corpo principal das armaduras rachadas e lajes do chão |
| Luz de Contorno | Prata Fria | `#6E7F91` | Arestas metálicas, *rim lighting* e camadas médias de névoa |
| Detalhe Antigo | Bronze Oxidado | `#8C5332` | Fissuras de ferrugem, coroas, bordados de Adonin e anéis |
| Energia Inimiga | Ciano Astral | `#5CE1E6` | Glifos no chão, halos, raios de Astaphaios e golpes dos Arcontes |
| Pico Emissivo | Chama Pura | `#DFF9FF` | Chama incandescente de Sabbede e olhos em modo de ataque |
| Contraste Aliado | Âmbar Humano | `#E89B3C` | Tochas, armas e *buffs* do esquadrão humano |

---

## 3. Papel Tático, Subcamadas e Luz Emissiva por Arconte (Ato V)
*(Partículas usam exclusivamente `CPUParticles2D` — compatibilidade OpenGL 3.3 / WebGL 2.0 / Mac mini 2011).*

| ID Canônico | Spritesheet (4×2) | Subcamada Animada (`Z -1`) | Luz Emissiva (`PointLight2D`) | Papel Tático & Golpes |
|---|---|---|---|---|
| `01_athoth` | `athoth_spritesheet.jpg` | Anel astrolábio girando (`0.15 rad/s`) + manto oscilante | Olhos e cajado crescente em `#8FF0F4` (energia `0.9`) | Altera iniciativa do turno e drena Moral com ondas lunares |
| `02_eloaiou` | `eloaiou_spritesheet.jpg` | Névoa contínua nos pés e braços (`CPUParticles2D`) | Fissuras rúnicas pulsando em `#C9824E` / `#5CE1E6` | Tanque de defesa física altíssima; aplica paralisia e neblina cegante |
| `03_astaphaios` | `astaphaios_spritesheet.jpg` | Arcos elétricos procedurais (`Line2D`) entre garras e ombros | Clarões intermitentes em `#DFF9FF` (energia `1.4`) | Caçador veloz; multi-ataques mirando a retaguarda do esquadrão |
| `04_yao` | `yao_spritesheet.jpg` | Eclipse negro com corona pulsante + 6 pescoços em ciclo senoidal | Corona em `#ECF2F8` + presas em `#5CE1E6` | Devastador em área; veneno e queda de defesa em toda a grade `3×2` |
| `05_sabaoth` | `sabaoth_spritesheet.jpg` | Halo de eclipse + rastro aditivo na lâmina ondulada | Olhos e fio da espada em `#5CE1E6` (energia `1.2`) | Varredura marcial em toda a linha frontal; muda de postura abaixo de 50% HP |
| `06_adonin` | `adonin_spritesheet.jpg` | Pedestal rochoso oscilando em Y (`±6 px`) + anéis planetários | Luz saindo do livro aberto em `#8FF0F4` sobre a coroa | Reescreve *buffs*/*debuffs*, silencia magias e marca glifos explosivos no chão |
| `07_sabbede` | `sabbede_spritesheet.jpg` | Trono fixo (`LightOccluder2D`) + chama animada + anéis | Fonte dominante da arena em `#DFF9FF` (energia `2.0`) | Soberano imóvel; controla o tabuleiro alterando gravidade e cadência dos turnos |

---

## 4. Pipeline de Normal Maps e Camadas Visuais da Arena
- **Normal maps (`_n.png`):** recortar em `Nearest Neighbor` com fundo transparente, gerar mapas normais no **Laigter** (`Height 5–7`, `Softness` baixo) e aplicar via `CanvasTexture` (`diffuse_texture` + `normal_texture`, já suportado em `ArchonBoss.gd`) com `Default Texture Filter = Nearest` e *mipmaps* desligados.
- **Camadas visuais de referência do tileset astral:**
  - Fundo astral (`Z -200`, parallax `0.2x` e `0.45x`): nuvens densas e anéis/astrolábios gigantes girando lentamente.
  - Piso base (`Z -50`) e elevação (`Z -40`): lajes de obsidiana rachada, círculos astrais ciano, degraus de pedra e altar do chefe.
  - Halos & sombras (`Z -10`), Entidades & pilares com `y_sort_enabled` (`Z 0`, braseiros com `LightOccluder2D`), VFX & `PointLight2D` (`Z +40`) e primeiro plano (`Z +100`, parallax `1.25x`).

---

## 5. Arconte Secreto: `00_yaldabaoth` — Yaldabaoth (O Demiurgo)
- **Papel narrativo e de combate:** Entidade Suprema acima das 7 esferas, chefe secreto de **3 fases** no clímax do Ato V (oculto da Tela Inicial e dos Atos I–IV).
- **Face e conceito:** Cabeça de Leão e Corpo de Serpente — *Onipotência Cega ("Não há outro deus além de mim")*.
- **Atributos base (`3×2`):** `HP 420 · Moral 150 · ATQ 42 · DEF 32 · INT 44 · AGI 26`
- **Habilidades `3×2`:**
  - **Fileira da Frente:** *Decreto Leonino* (`LIGHT`)
  - **Fileira de Trás:** *Colapso das Cinco Camadas* (`ARCANE`)
- **Artes extraídas (Ato V):**
  - Retrato principal: `eras/act_05_technocracy/art/archons/00_yaldabaoth/yaldabaoth_portrait.jpg`
  - Spritesheet multi-pose: `eras/act_05_technocracy/art/archons/00_yaldabaoth/yaldabaoth_spritesheet.jpg`
  - Silhueta (uso exclusivo Ato V): `eras/act_05_technocracy/art/archons/00_yaldabaoth/yaldabaoth_silhouette.jpg`

---

## 6. Atributos Base e Habilidades `3×2` dos Sete Arcontes (Referência Ato V)
*(Preservados os IDs canônicos `02_eloaiou` e `07_sabbede`. Os elementos `PIERCE` e `ARCANE` ficam registrados como referência de design do Ato V sem alterar `core/combat/SkillMath.gd`.)*

| ID Canônico | HP | Moral | ATQ | DEF | INT | AGI | Habilidade Frente | Habilidade Trás |
|---|---:|---:|---:|---:|---:|---:|---|---|
| `01_athoth` | 220 | 110 | 24 | 22 | 30 | 18 | *Cajado da Mansidão* (`SPIRITUAL`) | *Misericórdia Anestésica* (`LIGHT`) |
| `02_eloaiou` | 240 | 105 | 26 | 28 | 28 | 16 | *Jugo de Pedra Rúnica* (`SIEGE`) | *Cálculo do Destino Falso* (`ARCANE`) |
| `03_astaphaios` | 215 | 100 | 32 | 18 | 24 | 28 | *Garras do Fanatismo* (`SHADOW`) | *Riso da Tempestade* (`SHADOW`) |
| `04_yao` | 265 | 115 | 30 | 26 | 32 | 22 | *Presas da Sétupla Tirania* (`PIERCE`) | *Domínio do Eclipse* (`SHADOW`) |
| `05_sabaoth` | 280 | 125 | 36 | 30 | 26 | 20 | *Corte da Lâmina Ondulada* (`SIEGE`) | *Julgamento do Arrependido* (`PURIFY`) |
| `06_adonin` | 230 | 115 | 22 | 22 | 36 | 24 | *Édito do Tomo Fechado* (`ARCANE`) | *Selo do Ciúme* (`SHADOW`) |
| `07_sabbede` | 295 | 130 | 28 | 28 | 38 | 20 | *Chama Cegante do Trono* (`FIRE`) | *Supernova do Falso Entendimento* (`LIGHT`) |

---

## 7. Artes Conceituais de Meta-Lore (`docs/Lore_Aeons_Verdade/art_concepts/`)
- `docs/Lore_Aeons_Verdade/art_concepts/concept_wanderer_citadel.jpg` — Andarilho solitário em penhasco observando cidadela enevoada sob tempestade.
- `docs/Lore_Aeons_Verdade/art_concepts/concept_five_protagonists_rings.jpg` — Os 5 protagonistas dos Atos I–V diante dos anéis concêntricos de astrolábio (uso estrito fora dos Atos I–IV por sigilo narrativo).
