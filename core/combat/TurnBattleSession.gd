class_name TurnBattleSession
extends RefCounted
## Sessão de combate por turnos (3x2) com barras de turno (BattleGauge): o batalhão cuja barra enche
## age com todas as unidades (ordem de agilidade); o jogador escolhe ação e alvo de cada uma das suas.
## Reutiliza SkillMath, CombatTargeting, TacticalOrder e CombatResolver sem duplicar fórmulas.

const MAX_MANUAL_ROUNDS: int = 6   # rodada = 2 fases (barras cheias); 12 fases → tempo esgotado
const PHASES_PER_ROUND: int = 2

var squads: Dictionary = {}
var player_side: String = "attacker"
var state: Dictionary = {}
var orders: Dictionary = {"attacker": TacticalOrder.Order.NONE, "defender": TacticalOrder.Order.NONE}
var turn_order: Array[Dictionary] = []
var round_index: int = 1
var round_started: bool = false
var current_actor_ref: Dictionary = {}
var result: Dictionary = {}
var gauge := BattleGauge.new()
var active_side: String = ""                 # lado em fase (barra cheia); "" = barras enchendo
var phase_queue: Array[Dictionary] = []      # unidades do lado ativo que ainda vão agir
var phase_count: int = 0


func setup(p_attacker: SquadData, p_defender: SquadData, p_player_side: String = "attacker",
		p_context: Dictionary = {}) -> void:
	squads = {"attacker": p_attacker, "defender": p_defender}
	player_side = p_player_side
	state = SkillMath.new_state(String(p_context.get("terrain", "")))
	state["orders"] = orders
	for squad: SquadData in [p_attacker, p_defender]:
		for unit: UnitInstance in squad.units:
			unit.ensure_vitals()
	turn_order = CombatResolver._build_turn_order(p_attacker, p_defender)
	round_index = 1
	round_started = false
	current_actor_ref = {}
	result = {}
	gauge.setup(squads, player_side)
	active_side = ""
	phase_queue.clear()
	phase_count = 0


## Barras enchendo (nenhum lado em fase nem ator do jogador esperando): a UI anima com tick().
func needs_fill() -> bool:
	return not is_finished() and active_side.is_empty() and current_actor_ref.is_empty()


## Enche as barras em tempo real; devolve o lado que acabou de encher ("" se nenhum).
func tick(delta: float) -> String:
	if not needs_fill():
		return ""
	var side := gauge.tick(delta)
	if not side.is_empty():
		_start_phase(side)
	return side


func _start_phase(side: String) -> void:
	active_side = side
	phase_queue.clear()
	for ref: Dictionary in turn_order:
		if String(ref["side"]) == side:
			phase_queue.append(ref)


func is_finished() -> bool:
	return not result.is_empty()


func get_result() -> Dictionary:
	return result


func get_current_actor() -> UnitInstance:
	if current_actor_ref.is_empty():
		return null
	return (squads[current_actor_ref["side"]] as SquadData).units[int(current_actor_ref["index"])]


func get_current_actor_index() -> int:
	return int(current_actor_ref.get("index", -1))


## Lista as ações disponíveis para `unit`: golpe da fileira atual, golpe secundário, Poupar/Moral e Defender.
func get_available_actions(unit: UnitInstance) -> Array[Dictionary]:
	var actions: Array[Dictionary] = []
	if unit == null or unit.class_data == null:
		return actions
	var primary: ActionSkillData = unit.get_action()
	var secondary: ActionSkillData = unit.class_data.back_action if unit.get_row() == 0 else unit.class_data.front_action
	if primary != null:
		actions.append({"kind": "skill", "label": primary.display_name, "skill": primary,
			"order": TacticalOrder.Order.NONE, "needs_target": _needs_enemy_target(primary)})
	if secondary != null and secondary != primary:
		actions.append({"kind": "skill", "label": secondary.display_name, "skill": secondary,
			"order": TacticalOrder.Order.NONE, "needs_target": _needs_enemy_target(secondary)})
	if primary != null and primary.effect != ActionSkillData.Effect.HEAL and primary.effect != ActionSkillData.Effect.BUFF:
		actions.append({"kind": "skill", "label": "Poupar (%s)" % primary.display_name, "skill": primary,
			"order": TacticalOrder.Order.SPARE, "needs_target": _needs_enemy_target(primary)})
	actions.append({"kind": "defend", "label": "Defender", "skill": null,
		"order": TacticalOrder.Order.DEFEND, "needs_target": false})
	return actions


## Avança a fase atual (inimigos agem, aliados param à espera do jogador) até o próximo turno do jogador,
## o fim da batalha ou, com `realtime`, até as barras voltarem a encher (a UI anima o enchimento).
## Sem `realtime` o tempo salta direto até a próxima barra cheia (testes, previsões).
func advance_until_player_turn(realtime: bool = false) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	current_actor_ref = {}
	while not is_finished():
		if active_side.is_empty():
			if realtime:
				return events
			tick(gauge.time_to_next() + 0.0001)
			continue
		if not round_started:
			orders[active_side] = TacticalOrder.Order.NONE
			events.append({"type": "round_start", "round": round_index, "side": active_side})
			round_started = true
		if phase_queue.is_empty():
			if _end_phase(events):
				return events
			continue
		var actor_ref: Dictionary = phase_queue.pop_front()
		var side: String = actor_ref["side"]
		var actor: UnitInstance = (squads[side] as SquadData).units[int(actor_ref["index"])]
		if not actor.can_act():
			continue
		if SkillMath.consume_confusion(actor, state):
			events.append({"type": "confused", "side": side, "index": actor_ref["index"]})
			continue
		if side == player_side:
			current_actor_ref = actor_ref
			return events
		CombatResolver._perform_action(actor, actor_ref, squads[side], squads[CombatResolver._other(side)], orders[side], state, events)
		if _check_and_finish(events):
			return events
	return events


## Fecha a fase: barra do lado zera, veneno a cada rodada (2 fases), tempo esgotado após MAX_MANUAL_ROUNDS.
func _end_phase(events: Array[Dictionary]) -> bool:
	gauge.reset(active_side)
	events.append({"type": "phase_end", "side": active_side})
	active_side = ""
	round_started = false
	phase_count += 1
	if phase_count % PHASES_PER_ROUND == 0:
		CombatResolver._tick_poison(squads, state, events)
		if _check_and_finish(events):
			return true
		round_index += 1
	if round_index > MAX_MANUAL_ROUNDS:
		_set_finished(events, CombatResolver._timeout_result(squads["attacker"], squads["defender"]))
		return true
	return false


## Executa a ação escolhida pelo jogador (com `target_index` opcional para alvos únicos).
func execute_player_action(action_index: int, target_index: int = -1) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	var actor: UnitInstance = get_current_actor()
	if actor == null or is_finished():
		return events
	var actions := get_available_actions(actor)
	if action_index < 0 or action_index >= actions.size():
		action_index = 0
	var act: Dictionary = actions[action_index]
	var own: SquadData = squads[player_side]
	var foes: SquadData = squads[CombatResolver._other(player_side)]
	if String(act["kind"]) == "defend":
		orders[player_side] = TacticalOrder.Order.DEFEND
		actor.morale = mini(actor.morale + 10, actor.get_max_morale())
		events.append({"type": "action", "actor_side": player_side, "actor_index": get_current_actor_index(),
			"skill": "Defender", "target_side": player_side, "target_index": get_current_actor_index(),
			"damage": 0, "morale_damage": 0, "heal": 0, "target_hp": actor.hp, "target_morale": actor.morale})
	else:
		var skill: ActionSkillData = act["skill"]
		var order: TacticalOrder.Order = act["order"] as TacticalOrder.Order
		_execute_skill(actor, current_actor_ref, skill, own, foes, order, target_index, events)
	current_actor_ref = {}
	_check_and_finish(events)
	return events


func _execute_skill(actor: UnitInstance, actor_ref: Dictionary, skill: ActionSkillData, own: SquadData,
		foes: SquadData, order: TacticalOrder.Order, target_index: int, events: Array[Dictionary]) -> void:
	if skill.effect == ActionSkillData.Effect.HEAL:
		CombatResolver._heal(actor, actor_ref, skill, own, foes, state, events)
		SkillMath.apply_ally_buff(skill, own, state)
		return
	if skill.effect == ActionSkillData.Effect.BUFF:
		events.append({"type": "buff", "side": actor_ref["side"], "index": actor_ref["index"], "skill": skill.display_name})
		SkillMath.apply_ally_buff(skill, own, state)
		CombatResolver._drain_all(foes, skill.enemy_morale_drain, CombatResolver._other(actor_ref["side"]), events)
		return
	for _hit: int in skill.hits:
		var targets: Array[int] = []
		if _needs_enemy_target(skill) and target_index >= 0 \
				and target_index < foes.units.size() and foes.units[target_index].is_alive():
			targets.append(target_index)
		else:
			targets = CombatTargeting.pick_targets(skill, foes, order)
		for tidx: int in targets:
			CombatResolver._strike(actor, actor_ref, skill, own, foes, tidx, order, state, events)
	SkillMath.apply_ally_buff(skill, own, state)


func _needs_enemy_target(skill: ActionSkillData) -> bool:
	return skill != null and skill.effect != ActionSkillData.Effect.HEAL \
		and skill.effect != ActionSkillData.Effect.BUFF \
		and skill.targeting != ActionSkillData.Targeting.ALL_ENEMIES


func _check_and_finish(events: Array[Dictionary]) -> bool:
	var ending := CombatResolver._check_end(squads["attacker"], squads["defender"], round_index)
	if ending.is_empty():
		return false
	_set_finished(events, ending)
	return true


func _set_finished(events: Array[Dictionary], ending: Dictionary) -> void:
	ending["bonus_resources"] = (state["loot"] as Dictionary).duplicate()
	ending["rounds"] = mini(round_index, MAX_MANUAL_ROUNDS)
	events.append(ending)
	result = ending


static func describe_action(event: Dictionary, actor: UnitInstance, target: UnitInstance, era: EraConfig) -> String:
	var hp_lbl: String = era.hp_label if era else "HP"
	if int(event["heal"]) > 0:
		return "%s usa %s em %s (+%d %s)" % [actor.unit_name, event["skill"], target.unit_name, event["heal"], hp_lbl]
	return "%s usa %s em %s (-%d %s, -%d %s)" % [actor.unit_name, event["skill"], target.unit_name,
		event["damage"], hp_lbl, event["morale_damage"], era.morale_label if era else "Moral"]


static func resolve_location_backdrop(era: EraConfig, context: Dictionary) -> Texture2D:
	var nid: String = String(context.get("node_id", ""))
	if era == null or nid.is_empty():
		return null
	for data: MapNodeData in era.map_nodes:
		if data.node_id == nid:
			return data.location_backdrop
	return null
