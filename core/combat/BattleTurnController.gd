class_name BattleTurnController
extends Node
## Turnos por barra (BattleGauge) na BattleArena: as barras só começam a encher depois do primeiro clique
## (ou Enter); quem enche age — o inimigo sozinho, o jogador escolhendo ação e alvo de cada unidade.
## Mouse: botões de ação + clique no inimigo (palco ou painel). Teclado: 1–4 ação · ←/→/Tab alvo ·
## Enter/Espaço confirma · Esc cancela · A automático. `_busy` impede ações durante animações.

var arena: BattleArena
var session: TurnBattleSession
var waiting_start: bool = false      # barras paradas até o jogador clicar/apertar Enter
var _busy: bool = false
var _filling: bool = false
var _selected_action: int = -1
var _target: int = -1


func start(p_arena: BattleArena) -> void:
	arena = p_arena
	if arena.is_resolving():  # modo automático já começou (testes): sem sessão paralela
		return
	session = TurnBattleSession.new()
	var player_side := arena.get_player_side()
	var attacker: SquadData = arena.ally_squad if player_side == "attacker" else arena.enemy_squad
	var defender: SquadData = arena.enemy_squad if attacker == arena.ally_squad else arena.ally_squad
	session.setup(attacker, defender, player_side, arena.context)
	arena.turn_session = session
	_sync_gauges()
	if _realtime():
		waiting_start = true
		arena.set_status("Clique ou aperte Enter para começar — as barras de turno enchem pela agilidade e moral")
		return
	await _continue_phase()


func _realtime() -> bool:
	return arena.step_seconds > 0.0


func begin() -> void:
	if not waiting_start:
		return
	waiting_start = false
	await _continue_phase()


func is_player_turn() -> bool:
	return not _busy and session != null and not session.is_finished() and session.get_current_actor() != null


func _process(delta: float) -> void:
	if session == null or not _filling or session.is_finished():
		return
	var side := session.tick(delta)
	_sync_gauges()
	if not side.is_empty():
		_filling = false
		_continue_phase()


func _continue_phase() -> void:
	if arena.is_resolving():
		return
	_busy = true
	_reset_ui()
	await arena.play_events(session.advance_until_player_turn(_realtime()))
	arena.sync_all_cards()
	_sync_gauges()
	_busy = false
	if session.is_finished():
		arena.finish_with_result(session.get_result(), TacticalOrder.Order.NONE)
		return
	var actor := session.get_current_actor()
	if actor == null:
		arena.set_status("Barras de turno enchendo…")
		_filling = true
		return
	_selected_action = -1
	_target = -1
	var key := "%s:%d" % [session.player_side, session.get_current_actor_index()]
	arena.mark_active(key, session.get_current_actor_index())
	arena.set_status("Turno de %s (%s) — escolha uma ação (1–%d)" % [actor.unit_name, actor.class_data.display_name,
		session.get_available_actions(actor).size()])
	_populate_buttons(actor)


func _populate_buttons(actor: UnitInstance) -> void:
	var actions := session.get_available_actions(actor)
	for i: int in actions.size():
		var act: Dictionary = actions[i]
		var btn := Button.new()
		btn.text = "%d %s" % [i + 1, String(act["label"])]
		btn.custom_minimum_size = Vector2(74, 24)
		btn.mouse_entered.connect(func() -> void: show_forecast(-1, i))
		btn.pressed.connect(choose_action.bind(i))
		arena.add_order_button(btn)
	var auto_btn := Button.new()
	auto_btn.text = "A ⚡ Auto"
	auto_btn.custom_minimum_size = Vector2(52, 24)
	auto_btn.pressed.connect(_auto)
	arena.add_order_button(auto_btn)


## Ação escolhida (botão ou tecla). Com alvo único: marca o 1º inimigo vivo e espera clique/Enter.
func choose_action(action_idx: int) -> void:
	if not is_player_turn():
		return
	var actions := session.get_available_actions(session.get_current_actor())
	if action_idx < 0 or action_idx >= actions.size():
		return
	var act: Dictionary = actions[action_idx]
	if bool(act["needs_target"]) and _selected_action != action_idx:
		_selected_action = action_idx
		_target = _next_target(-1, 1)
		arena.mark_targets(true, _target)
		show_forecast(_target, action_idx)
		arena.set_status("%s: clique num inimigo, ou ←/→ e Enter (clicar de novo ataca o alvo marcado)" % String(act["label"]))
		return
	await run_action(action_idx, -1 if _selected_action != action_idx else _target)


func click_enemy(target_idx: int) -> void:
	if not is_player_turn() or not _alive_foe(target_idx):
		return
	await run_action(_selected_action if _selected_action >= 0 else 0, target_idx)


func run_action(action_idx: int, target_idx: int) -> void:
	if not is_player_turn():
		return
	_busy = true
	_reset_ui()
	await arena.play_events(session.execute_player_action(action_idx, target_idx))
	_busy = false
	await _continue_phase()


func show_forecast(target_idx: int, action_override: int = -1) -> void:
	if not is_player_turn():
		return
	var a_idx := action_override if action_override >= 0 else maxi(_selected_action, 0)
	arena.set_forecast(CombatForecast.format(CombatForecast.compute(session, a_idx, target_idx), WorldState.era_config))


func handle_key(kc: int) -> bool:
	if waiting_start and (kc == KEY_ENTER or kc == KEY_KP_ENTER or kc == KEY_SPACE):
		begin()
		return true
	if not is_player_turn():
		return false
	if kc >= KEY_1 and kc <= KEY_9:
		choose_action(kc - KEY_1)
	elif kc == KEY_A:
		_auto()
	elif _selected_action >= 0 and kc in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_TAB]:
		_target = _next_target(_target, -1 if kc in [KEY_LEFT, KEY_UP] else 1)
		arena.mark_targets(true, _target)
		show_forecast(_target)
	elif _selected_action >= 0 and kc in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		run_action(_selected_action, _target)
	elif kc == KEY_ESCAPE and _selected_action >= 0:
		_selected_action = -1
		arena.mark_targets(false, -1)
		arena.set_forecast("")
	else:
		return false
	return true


func _auto() -> void:
	if is_player_turn():
		_filling = false
		_busy = true
		arena.start_battle(TacticalOrder.Order.NONE)


func _next_target(from: int, step: int) -> int:
	var foes: SquadData = session.squads[CombatResolver._other(session.player_side)]
	var n := foes.units.size()
	for k: int in range(1, n + 1):
		var idx := posmod(from + step * k, n) if from >= 0 else posmod(k - 1 if step > 0 else n - k, n)
		if _alive_foe(idx):
			return idx
	return -1


func _alive_foe(idx: int) -> bool:
	var foes: SquadData = session.squads[CombatResolver._other(session.player_side)]
	return idx >= 0 and idx < foes.units.size() and foes.units[idx].is_alive()


func _reset_ui() -> void:
	arena.set_forecast("")
	arena.mark_targets(false, -1)
	arena.clear_order_buttons()


func _sync_gauges() -> void:
	if session != null:
		arena.show_gauges(session.gauge.ratio(session.player_side),
			session.gauge.ratio(CombatResolver._other(session.player_side)), session.active_side)
