# Especificação de Arte e Programação — Retratos de Diálogo HD (Estilo *Ogre Battle*)

> **Objetivo:** Instrumentalizar a direção de arte e a direção de programação para a criação e integração de perfis/retratos em alta definição (*HD Pixel Art*) para todos os personagens do jogo — protagonistas, classes jogáveis, líderes de facção, guardiões e NPCs — exibidos em destaque durante momentos de diálogo.
> **Referência Visual:** ![Referência Ogre Battle](ref_ogre_battle_dialogue_portraits.jpg)

---

## 1. Direção de Arte

### 1.1. Linguagem Visual e Composição (Inspiração *Ogre Battle*)
- **Enquadramento:** busto / meio-torso (*chest-up* a *waist-up*) em ângulo **3/4** (não frontal rígido), com silhueta imediatamente reconhecível.
- **Estilo e Proporção:** *pixel art* pictórica de alta definição inspirada em *Ogre Battle* / Akihiko Yoshida — **proporções anatômicas realistas** (nunca *chibi*), claro-escuro dramático, sombreamento por *dithering* sutil ou *cel-shading* pictórico, e contorno escuro controlado (`#0D1117` / sépia escuro, nunca preto puro chapado em áreas iluminadas).
- **Mãos e Adereços em Cena:** diferentemente de retratos genéricos apenas de rosto, os perfis devem trazer **postura, mãos e elementos narrativos** característicos do personagem (punho no cabo da espada, livro/pergaminho aberto, capuz, selo, estandarte, visor tático, rosário ou talismã).
- **Fundo e Moldura:** **PNG-32 com fundo 100% transparente** e **sem moldura embutida** (a UI do jogo controla posicionamento e contraste).

### 1.2. Dimensões, Enquadramento e Folhas de Expressão
| Categoria | Resolução do Quadro | Formato / Grade | Uso |
|---|---|---|---|
| **Padrão (Todos os Personagens)** | `128 × 128 px` | PNG-32 transparente (`1×1` ou `4×1`) | Protagonistas, classes, líderes de facção, guardiões de local e NPCs |
| **Chefe / Figura Colossal (Opcional)** | `192 × 192 px` | PNG-32 transparente (`1×1` ou `4×1`) | Chefes de era e figuras de grande porte em cenas climáticas |

- **Ancoragem e Margens (para `128 × 128 px`):**
  - **Linha dos olhos:** entre **`35%` e `42%`** a partir da borda superior (`Y ≈ 45..54 px`).
  - **Margem superior livre:** `8` a `12 px` acima do topo da cabeça/elmo/capuz (para não cortar chapéus ou coroas).
  - **Base:** busto/braços fechados rente à borda inferior (`Y = 128 px`), para ancorar diretamente acima da borda superior da caixa de diálogo.
  - **Orientação padrão:** personagem olhando para a **direita** (posição esquerda da tela). No slot direito da UI, o motor aplica `flip_h = true` automaticamente.
- **Folha de Expressões (`4 × 1` = `512 × 128 px`, opcional para personagens-chave):**
  - Coluna `0`: `neutral` (expressão padrão/firme)
  - Coluna `1`: `stern` (determinação / tensão / combate)
  - Coluna `2`: `sorrow` (hesitação / dor / luto)
  - Coluna `3`: `resolve` (convicção / clímax moral)
  - *(NPCs secundários e retratos genéricos de classe podem usar quadro único `128 × 128 px`.)*

### 1.3. Iluminação, Normal Maps e Sigilo Narrativo por Era
- **Normal Maps (`_n.png`, opcional):** gerar no **Laigter** (*Height* `4–6`, *Softness* baixo) e compor via `CanvasTexture` para que o retrato reaja à `PointLight2D` da lanterna em `InterludeRoom.tscn`.
- **Coerência Histórica e Sigilo (Atos I–IV):**
  - **Ato I (Tianxu):** seda, laca, bronze oxidado, bambu, chapéus de palha/letrado, armadura lamelar.
  - **Ato II (Occitânia):** cota de malha, lã, pergaminho, hábitos monásticos, mantos heráldicos desgastados.
  - **Ato III (Frente de Cinzas):** capotes de trincheira, capacetes de aço, latão, rádios de campanha, fuligem.
  - **Ato IV (Nova Vespera):** jaquetas urbanas sóbrias, coletes táticos discretos, crachás, chuva e iluminação fria/âmbar realista (sem neon futurista).
  - **Ato V (Tecnocracia):** trajes de alta tecnologia e estética astral reservada exclusivamente ao clímax.
  - **Regra Inviolável:** retratos, nomes de arquivo e metadados dos Atos I–IV **não** podem conter referências a elementos secretos do Ato V.

### 1.4. Nomenclatura e Importação no Godot 4
- **Diretório canônico:** `eras/act_0N_<slug>/art/portraits/`
- **Prefixo recomendado:** `dlg_<personagem_ou_classe>.png` (ex.: `dlg_aimeric.png`, `dlg_esclarmonde.png`, `dlg_gao_shen.png`). Normal map opcional: `dlg_<id>_n.png`.
- **Preset de Importação (`.import`):** `Filter = Nearest`, `Mipmaps = Off`, `Compress Mode = Lossless` (preserva nitidez de pixel art em qualquer zoom/resolução).

---

## 2. Direção de Programação (Godot 4.7.2 · `gl_compatibility` · Dialogic 2)

### 2.1. Extensões Aditivas de Dados (Nomes Reservados para `SCHEMA_CANON.md`)
Sem quebrar os recursos `.tres` existentes (fallback automático para `portrait_texture` / `location_npc_sprite`):
- **`UnitClassData`:** `@export var dialogue_portrait_texture: Texture2D` (opcional; fallback para `portrait_texture`).
- **`MapNodeData`:** `@export var location_npc_portrait: Texture2D` (opcional; fallback para `location_npc_sprite`).
- **`EraConfig`:** `@export var dialogue_portraits: Dictionary = {}` (`speaker_id: String -> Texture2D`) para personagens nomeados fora de uma classe fixa.

### 2.2. Palco de Retratos em Cena (`DialoguePortraitStage`)
A ser integrado em `InterludeRoom.tscn` (camada acima do `_backdrop` e atrás da caixa do Dialogic) e reutilizado em `LocationRoom.tscn`:
- **2 Slots Simétricos (`LeftSlot`, `RightSlot`):**
  - `LeftSlot` (aliado / protagonista): ancorado à esquerda, `flip_h = false`.
  - `RightSlot` (interlocutor / líder / NPC): ancorado à direita, `flip_h = true`.
  - Base dos retratos alinhada logo acima de `EraConfig.dialogue_box_margin_bottom + EraConfig.dialogue_box_size.y` na resolução lógica `640 × 360`.
- **Destaque do Falante Ativo (Estilo *Ogre Battle* / JRPG Tático):**
  - **Falante ativo:** `modulate = Color.WHITE`, avanço suave de `+4 px` em direção ao centro e leve elevação (`Tween` de `0.15s`, `EASE_OUT`).
  - **Ouvinte inativo:** `modulate = Color(0.55, 0.55, 0.60, 1.0)` e retorno à posição base.
- **Suporte a Folha `4 × 1`:** quando `texture.get_width() >= texture.get_height() * 4`, fatiar via `AtlasTexture` (`region = Rect2(expr_index * frame_w, 0, frame_w, frame_h)`), mantendo `TEXTURE_FILTER_NEAREST`.

### 2.3. Integração com Dialogic 2 e Limites de Arquitetura
- **Desacoplamento:** nenhum texto de diálogo vive em `.gd`. As timelines `.dtl` controlam trocas de retrato e expressão por personagens `.dch` do Dialogic ou por sinal leve já compatível com `InterludeController.gd`:
  ```text
  [signal arg="portrait|slot=left|id=aimeric|expr=resolve"]
  [signal arg="portrait|slot=right|id=esclarmonde|expr=neutral"]
  ```
- **Limite de Scripts:** extrair a lógica de exibição/tween dos slots para um controlador dedicado `core/interlude/DialoguePortraitStage.gd` (`<= 120` linhas), mantendo `InterludeController.gd` e `LocationRoom.gd` abaixo do teto de `250` linhas.
- **Compatibilidade WebGL 2.0 / OpenGL 3.3 / Mobile:** usar apenas `TextureRect` / `Sprite2D` + `Tween` e `CanvasTexture` padrão (zero *shaders* pesados), garantindo legibilidade tanto em paisagem quanto em modo retrato mobile sem sobrepor o texto do diálogo.
