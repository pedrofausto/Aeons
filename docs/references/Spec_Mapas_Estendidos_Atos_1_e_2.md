# Especificação Cartográfica — Mapas Estendidos (Atos I e II)

> **Escala Canônica:** Canvas Panorâmico `4800 × 2700 px` | Grid Lógico `120 × 68` tiles (`40 × 40 px` por tile) | Projeção Oblíqua 3/4.
> **Compatibilidade:** Integração aditiva sobre os nós canônicos de `EraConfig_Act01.tres` e `EraConfig_Act02.tres`, preservando 100% dos diálogos, dilemas e sigilo narrativo dos Atos I–IV.

---

## 1. Arquitetura de Runtime (`core/overworld/`)
- **`MapCamera.gd`:** Câmera 2D sobre `4800 × 2700` com *pan* (arraste com mouse/toque, `WASD`/setas), *zoom* centrado no cursor/pinça (`min_zoom` dinâmico para nunca mostrar bordas pretas, `max_zoom = 1.5`) e botões `+` / `−` / `⌖` no `OverworldHUD`. Desabilitada automaticamente ao abrir `BattleArena`, `InterludeRoom` ou `LocationRoom`.
- **`CartographyLoader.gd`:** Carrega `cartography_act01.json` / `cartography_act02.json` via `EraConfig.cartography_json_path`, indexa arestas bidirecionais e valida integridade contra os `.tres`.
- **`MapGraph.gd`:** Mantém `find_path()` (BFS determinística) e adiciona `find_weighted_path()` via `AStar2D` ponderado por `effective_hours` e `allowed_movement`, além de `estimate_route()` e desenho escalado de estradas com marcadores de `chokepoint`.
- **`DangerMeter.gd`:** Acumula `danger_rate_per_hour` durante a marcha (`+25%` à noite, `18:00–06:00`); ao atingir `100.0`, zera e dispara emboscada via `EncounterTable` da região.

### Fórmula de Tempo de Marcha
```text
effective_hours = (base_hours * cost) / speed_modifier
```
*(Unidades `flying` / `ethereal` tratam qualquer `movement_cost_multiplier > 1.0` como `1.0`.)*

---

## 2. Ato I — Império de Tianxu (`19` nós · `29` arestas)
- **Arte:** `eras/act_01_tianxu/art/maps/act1_world_map_tianxu.jpg`
- **Cartografia:** `eras/act_01_tianxu/map/cartography_act01.json`
- **12 nós canônicos reposicionados:** `linhai` `(2660, 2380)`, `aldeia_terracos` `(1700, 1860)`, `templo_bambu` `(1140, 2220)`, `forte_regencia` `(2420, 1300)`, `hanmen_pass` `(1260, 1500)`, `hanmen_gate` `(780, 1140)`, `estreito_linhai` `(3540, 2180)`, `cais_neblina` `(3460, 1380)`, `gruta_jade` `(3940, 1220)`, `santuarios_bambu` `(4180, 1060)`, `ponte_mare` `(4340, 900)`, `observatorio_nove_ceus` `(4500, 740)`.
- **7 nós aditivos (opcionais):** `guarnicao_oeste` `(1780, 1300)`, `acampamento_norte` `(2580, 860)`, `portao_dragao` `(1380, 700)`, `portao_central` `(2340, 500)`, `torre_mar` `(3380, 580)`, `nomade_oeste` `(1460, 280)`, `nomade_leste` `(2720, 240)`.

---

## 3. Ato II — Terras d'Oc (`16` nós · `30` arestas)
- **Arte:** `eras/act_02_occitania/art/maps/act2_world_map_occitania.jpg`
- **Cartografia:** `eras/act_02_occitania/map/cartography_act02.json`
- **9 nós canônicos reposicionados:** `castelo_cabaret` `(1540, 860)`, `toulouse` `(420, 1460)`, `montagne_noire` `(2660, 420)`, `burgo_sao_vicente` `(1460, 1460)`, `cite_carcassonne` `(2340, 1180)`, `pontes_aude` `(2220, 1700)`, `montsegur` `(1820, 2420)`, `beziers` `(3540, 1900)`, `tarascon` `(3740, 1140)`.
- **7 nós aditivos (opcionais):** `vinhedos_lauragais` `(980, 1060)`, `abadia_saint_hilaire` `(1380, 420)`, `abadia_fronteira` `(3620, 420)`, `aldeias_baixas` `(1100, 1940)`, `passo_neves` `(2020, 2100)`, `porto_delta` `(4460, 1580)`, `enseada_penhascos` `(3380, 2460)`.
