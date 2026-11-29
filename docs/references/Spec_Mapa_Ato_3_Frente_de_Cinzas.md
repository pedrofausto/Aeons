# Especificação Cartográfica — Ato III: A Frente de Cinzas

> **Escala Canônica:** Canvas Panorâmico `4800 × 2700 px` | Grid Lógico `120 × 68` tiles (`40 × 40 px` por tile) | Projeção Oblíqua 3/4.
> **Arte do Mapa:** `eras/act_03_ash_and_steel/art/maps/act3_world_map_ash_and_steel.jpg`
> **Cartografia JSON:** `eras/act_03_ash_and_steel/map/cartography_act03.json` (`10` teatros, `23` nós, `43` arestas).

---

## 1. Os 10 Teatros de Operações e Eixos Estratégicos
- **Teatros:** `th_eisenwerk` (Oeste), `th_grauenwald` (Noroeste), `th_dornwald` (Centro-Norte), `th_passo_branco` (Sudoeste), `th_rio_grisel` (Centro-Sul), `th_saliente_cinzas` (Centro), `th_vlanden` (Leste), `th_osthaven` (Sudeste), `th_rustfeld` (Nordeste) e `th_stahlmarschall` (Extremo Nordeste).
- **Eixo Norte (Flanco Florestal):** Bacia Siderúrgica de Eisenwerk → Grauenwald → Reduto de Dornwald → Estepes de Rüstfeld → Complexo de Stahlmarschall.
- **Eixo Central (Desgaste):** Eisenwerk → O Saliente de Cinzas → Portão Ferroviário de Rüstfeld → Complexo de Stahlmarschall.
- **Eixo Sul (Alpino-Fluvial-Naval):** Passo Branco → Estuário do Rio Grisel → Porto Militar de Osthaven → Pôlderes de Vlanden → Rüstfeld.

---

## 2. Regras de Locomoção, Ferrovias e `DangerMeter`
- **Locomoções suportadas (`allowed_movement`):** `ground`, `mechanized`, `rail`, `naval`, `flying`.
- **Fórmula de Marcha (`CartographyLoader.effective_hours`):**
  ```text
  effective_hours = (base_hours * cost) / speed_modifier
  ```
  - Unidades `flying` tratam qualquer `movement_cost_multiplier > 1.0` como `1.0`.
  - **Bônus Ferroviário (`is_railway: true`):** se o nó de origem pertencer à mesma facção do esquadrão em marcha, o multiplicador de custo recebe `0.65×` para unidades `ground` e `mechanized`.
- **Custos base por terreno:** `railway` (`0.85` / `0.65` aliada), `paved_road` (`0.9`), `steppe_plains` (`1.0`), `coastal_sea` (`1.0`), `trench_belt` (`1.4`), `dense_forest` (`1.5`), `alpine_pass` (`1.7`), `no_mans_land` (`1.85`), `flooded_polders` (`1.9`).
- **`DangerMeter`:** acumula `danger_rate_per_hour` (`+25%` à noite) e dispara emboscada/barragem ao atingir `100`.
