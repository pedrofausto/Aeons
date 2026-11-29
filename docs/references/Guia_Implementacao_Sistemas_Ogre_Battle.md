# Guia de Implementação — Sistemas *Ogre Battle* (Referência Não Conflitante)

> **Escopo Canônico:** Este documento reúne **apenas** as diretrizes matemáticas, de fluxo de UI e de *pacing* compatíveis com a arquitetura atual do projeto (`SquadData` `3×2`, `OverworldMap`, `BattleArena`/`TurnBattleSession`, `CartographyLoader`, `DangerMeter`). Itens conflitantes com o projeto (grade `3×3`/5 slots, classes de fantasia genérica, Cartas de Tarô e arena CTB com `Jump`/`MP`) foram omitidos.

---

## 1. Arquitetura de Batalhões (`SquadData` `3×2`)
- **Vanguarda (*Front Row*, slots `0..2`) vs. Retaguarda (*Back Row*, slots `3..5`):** as habilidades de combate variam conforme a fileira em que cada unidade está posicionada.
- **Regra de Liderança (*Squad Leader*):** cada esquadrão possui 1 líder designado. Caso o líder caia em combate, o esquadrão entra em estado **Desordem (*Routed / Leaderless*)**:
  1. Não pode capturar ou liberar localidades;
  2. Perde os bônus passivos de liderança;
  3. Só pode recuar até uma base aliada ou receber cura/ressurreição.
- **Custo de Manutenção Diária (*Upkeep*):** cobrado no ciclo diário (meio-dia *in-game*) e balanceado contra o tributo das localidades sob controle aliado.

---

## 2. Experiência (XP), Alinhamento (`ALI`) e Carisma (`CHA`)
- **Fórmula de XP com Trava Anti-Grinding:**
  ```text
  XP_ganho = BaseXP * (1 + (Nível_alvo - Nível_atacante) / 10)
  ```
  - Se `Nível_atacante - Nível_alvo >= 5`, o ganho cai para o mínimo simbólico (`1` a `5` XP), incentivando o avanço na campanha.
- **Flutuação Dinâmica de Alinhamento (`ALI`: `0..100`):**
  - Derrotar inimigo com `ALI` menor: `+2 a +5 ALI` | com `ALI` maior: `-3 a -6 ALI`.
  - Abater inimigo de nível muito inferior (`ΔNível >= 3`): `-2 a -4 ALI` | superior (`ΔNível <= -2`): `+1 a +3 ALI`.
  - Combate noturno (tropas humanas/leais): `-1 ALI` | combate diurno (tropas sombrias): `+1 ALI`.
- **Flutuação Dinâmica de Carisma (`CHA`: `0..100`):**
  - Ganho (`+1 a +3`): liberar localidades com alinhamento compatível, vencer em desvantagem ou derrotar chefes.
  - Perda (`-2 a -5`): recuar (*Retreat*), saquear localidades (`ALI < 35`) ou sofrer derrotas repetidas.

---

## 3. Pacing de Exércitos, Ciclo Dia/Noite e Fadiga
- **Pacing de Marcha e Spawn Inimigo:**
  - Velocidade de referência em estrada (`1×`): `~45–60s` reais para cruzar `25%` do mapa.
  - Cadência de reforços inimigos: limite simultâneo (`MaxActiveSquads`) com *cooldown* de `90–120s` após a destruição de um esquadrão.
- **Ciclo de 24h (Dia/Noite):**
  - **Amanhecer (`05:00–07:59`) / Dia (`08:00–17:59`):** visibilidade máxima; às `12:00` ocorre o gatilho econômico de manutenção e coleta de tributos.
  - **Anoitecer (`18:00–19:59`) / Noite (`20:00–04:59`):** unidades noturnas recebem bônus (`+25%` atributos/marcha conforme a era) e humanos sofrem penalidade de precisão/alinhamento.
- **Fadiga e Descanso:**
  - Combates consecutivos sem descanso reduzem eficiência (`-10%` acima de 3 confrontos).
  - Estacionar em localidade aliada recupera HP e reduz fadiga com segurança; acampar em campo aberto recupera HP/fadiga, porém expõe o esquadrão a emboscadas.

---

## 4. Diretivas Táticas e Fluxo de Combate (`BattleArena`)
- **Tela de Pré-Confronto:** exibe líderes, terreno, horário (Dia/Noite) e modificadores ativos.
- **Retratos de Diálogo HD:** em cenas de diálogo e interlúdio (`InterludeRoom` / `LocationRoom`), seguir [`Spec_Retratos_Dialogo_HD_Ogre_Battle.md`](Spec_Retratos_Dialogo_HD_Ogre_Battle.md) (`128×128 px` busto `3/4` com mãos/adereços, folha `4×1` de expressões e destaque do falante ativo).
- **Diretivas de Esquadrão (`TacticalOrder`):** *Sem Ordem*, *Focar Líder*, *Focar Fraco*, *Poupar/Render*, *Defender*.
- **Parâmetros de Referência de Balanço:** confrontos equilibrados calibrados para durar `2 a 4` ciclos completos de turno; taxa base de recrutamento pós-batalha de `15%` (até `45%` com liderança de alto `CHA`).
