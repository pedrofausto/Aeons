# Especificação Cartográfica — Ato IV: Nova Vespera (Era Moderna)

> **Escala Canônica:** Canvas Panorâmico `4800 × 2700 px` | Grid Lógico `120 × 68` tiles (`40 × 40 px` por tile) | Projeção Oblíqua 3/4.
> **Arte do Mapa:** `eras/act_04_modern/art/maps/act4_world_map_modern.jpg` (realismo brutalista chuvoso, sem neon cyberpunk).
> **Cartografia JSON:** `eras/act_04_modern/map/cartography_act04.json` (`10` teatros, `20` nós, `34` arestas).

---

## 1. Os 10 Teatros de Operações e Eixos Estratégicos
- **Teatros:** `th_zona_franca` (Sudoeste), `th_periferias_cegas` (Oeste), `th_entroncamento_sul` (Centro-Sul), `th_cabos_submarinos` (Sudeste), `th_subestacao_leste` (Leste), `th_distrito_financeiro` (Centro), `th_linha_zero` (Subsolo Centro), `th_serra_antenas` (Noroeste), `th_datacenters` (Norte) e `th_panoptico` (Extremo Nordeste).
- **Eixo Norte (Contra-Vigilância e Serra):** Zona Franca → Periferias Cegas → Serra das Antenas → Campus de Datacenters → Torre do Panóptico.
- **Eixo Central (Linha Zero):** Periferias Cegas → Malha Subterrânea da Linha Zero → Campus de Datacenters.
- **Eixo Leste (Sabotagem e Apagão):** Zona Franca → Entroncamento Sul → Cabos Submarinos → Complexo Termelétrico Leste → Torre do Panóptico.

---

## 2. Regras de Navegação Urbana, Metrô e Vigilância
- **Locomoções suportadas (`allowed_movement`):** `ground`, `vehicle`, `metro_rail`, `naval`, `aerial`.
- **Ciclo Dia/Noite Urbano (`CartographyLoader.effective_hours` & `DangerMeter.effective_danger_rate`):**
  - **Dia (`06:00–18:00`):** `expressway` e `urban_avenue` sofrem `+20%` no tempo de marcha (trânsito); células `ground` ganham `-25%` em `danger_rate_per_hour` (camuflagem na multidão).
  - **Noite (`18:00–06:00`):** `expressway` ganha `-20%` no tempo de marcha; arestas com `surveillance_monitored: true` sofrem `+35%` em `danger_rate_per_hour`.
- **Malha Subterrânea (`is_metro: true`):** `0.6×` no tempo de marcha quando originado em nó da mesma facção; imune à vigilância de superfície e bloqueio aéreo.
- **Sabotagem e Jamming:**
  - Capturar `n4_termeletrica` reduz em `30%` o `danger_rate_per_hour` das arestas monitoradas.
  - Enquanto `n4_serra_jamming` for inimigo, unidades `aerial`/`flying` sofrem `+60%` de risco de interceptação em `th_serra_antenas`, `th_distrito_financeiro` e `th_datacenters`.
