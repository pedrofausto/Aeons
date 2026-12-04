class_name BattleGauge
extends RefCounted
## Barras de turno (ATB) por batalhão: cada lado enche de 0 a FULL; quem enche primeiro age com todas
## as suas unidades e volta a 0. Enquanto um lado age, as barras param (espera ativa).
## Aliado: velocidade pelo status do batalhão (agilidade média × moral média).
## Inimigo: velocidade pelo nível (evolução) médio, com um pouco da agilidade.
## Determinístico: sem RNG; empate → atacante primeiro.

const FULL: float = 100.0
const PLAYER_BASE: float = 14.0      # pontos/s
const PLAYER_PER_AGILITY: float = 1.0
const ENEMY_BASE: float = 12.0
const ENEMY_PER_LEVEL: float = 3.5
const ENEMY_PER_AGILITY: float = 0.4
const MIN_RATE: float = 6.0
const SPEED: float = 1.6             # ritmo geral (medido no jogo: 1,0 dava ~4 s até o 1º turno; 1,6 ≈ 2,4 s)

var values: Dictionary = {"attacker": 0.0, "defender": 0.0}
var rates: Dictionary = {"attacker": 20.0, "defender": 20.0}


func setup(squads: Dictionary, player_side: String) -> void:
	for side: String in ["attacker", "defender"]:
		values[side] = 0.0
		rates[side] = rate_for(squads[side] as SquadData, side == player_side)


## Pontos por segundo de um batalhão.
static func rate_for(squad: SquadData, is_player: bool) -> float:
	if squad == null:
		return MIN_RATE
	var living := squad.get_living_units()
	if living.is_empty():
		return MIN_RATE
	var agi := 0.0
	var morale_pct := 0.0
	var lvl := 0.0
	for u: UnitInstance in living:
		agi += u.get_agility()
		morale_pct += float(u.morale) / float(maxi(1, u.get_max_morale()))
		lvl += u.level
	var n := float(living.size())
	agi /= n
	morale_pct /= n
	lvl /= n
	var rate: float
	if is_player:
		rate = (PLAYER_BASE + PLAYER_PER_AGILITY * agi) * (0.75 + 0.25 * morale_pct)
	else:
		rate = ENEMY_BASE + ENEMY_PER_LEVEL * lvl + ENEMY_PER_AGILITY * agi
	return maxf(MIN_RATE, rate) * SPEED


## Avança o tempo; devolve o lado que encheu ("" se nenhum).
func tick(delta: float) -> String:
	for side: String in ["attacker", "defender"]:
		values[side] = minf(FULL, float(values[side]) + float(rates[side]) * delta)
	return ready_side()


func ready_side() -> String:
	for side: String in ["attacker", "defender"]:
		if float(values[side]) >= FULL:
			return side
	return ""


## Tempo até a próxima barra cheia (para avançar sem animação: testes e IA).
func time_to_next() -> float:
	var best := INF
	for side: String in ["attacker", "defender"]:
		best = minf(best, maxf(0.0, FULL - float(values[side])) / maxf(0.001, float(rates[side])))
	return best


func reset(side: String) -> void:
	values[side] = 0.0


func ratio(side: String) -> float:
	return clampf(float(values[side]) / FULL, 0.0, 1.0)
