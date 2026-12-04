class_name BattleArena
extends Node2D
## Arena 2.5D Plana Rotacionável 3x2: combate por barras de turno (BattleTurnController + BattleGauge)
## com animações, Combat Forecast e Hitstop. O modo automático (CombatResolver) resolve o resto da luta.

signal closed(result: Dictionary)
@export var step_seconds: float = 0.25
@export var autoplay_order: int = -1                 # >= 0: inicia automático (testes)

var ally_squad: SquadData
var enemy_squad: SquadData
var context: Dictionary = {}
var battle_log: Array[Dictionary] = []
var result: Dictionary = {}
var turn_session: TurnBattleSession
var turns: BattleTurnController
var _cards: Dictionary = {}
var _auto_running: bool = false

@onready var _header: Label = %Header
@onready var _orders_box: HBoxContainer = %OrdersBox
@onready var _status: Label = %Status
@onready var _forecast: Label = %ForecastLabel
@onready var _result_panel: PanelContainer = %ResultPanel
@onready var _result_label: Label = %ResultLabel
@onready var _continue_button: Button = %ContinueButton
@onready var _units_root: Node2D = %Units
@onready var _stage: BattleStage25D = %Stage25D
@onready var _ally_hud: SquadHudPanel = %AllyHud
@onready var _enemy_hud: SquadHudPanel = %EnemyHud

func setup(p_ally: SquadData, p_enemy: SquadData, p_context: Dictionary = {}) -> void:
	ally_squad = p_ally
	enemy_squad = p_enemy
	context = p_context
func _ready() -> void:
	if ally_squad == null:
		_load_demo_squads()
	_result_panel.hide()
	_continue_button.pressed.connect(func() -> void: closed.emit(result))
	%RotateLeftBtn.pressed.connect(func() -> void: _stage.rotate_camera(-1))
	%RotateRightBtn.pressed.connect(func() -> void: _stage.rotate_camera(1))
	turns = BattleTurnController.new()
	add_child(turns)
	_enemy_hud.unit_hovered.connect(func(i: int) -> void: turns.show_forecast(i))
	_enemy_hud.unit_unhovered.connect(func() -> void: _forecast.text = "")
	_enemy_hud.unit_clicked.connect(func(i: int) -> void: turns.click_enemy(i))
	var era: EraConfig = WorldState.era_config
	if era:
		(%UIRoot as Control).theme = era.ui_theme
	%Background.color = era.color_background if era else Color(0.08, 0.08, 0.08)
	var backdrop_art: TextureRect = %BackdropArt
	var loc_tex: Texture2D = TurnBattleSession.resolve_location_backdrop(era, context)
	backdrop_art.texture = loc_tex if loc_tex != null else (era.battle_backdrop if era else null)
	backdrop_art.visible = backdrop_art.texture != null
	_header.text = "%s  ×  %s" % [ally_squad.display_name, enemy_squad.display_name]
	_build_cards()
	_stage.build_squads(ally_squad, enemy_squad, get_player_side())
	_ally_hud.setup(ally_squad, "Aliado", false)
	_enemy_hud.setup(enemy_squad, "Inimigo", true)
	if autoplay_order >= 0:
		_build_order_buttons(era)
		start_battle.call_deferred(autoplay_order as TacticalOrder.Order)
	else:
		if step_seconds > 0.0:
			step_seconds = SaveSystem.get_battle_step_seconds()
		turns.start.call_deferred(self)
	if OS.is_debug_build():
		print("TEST_PASS|battle_arena_boot")
func get_player_side() -> String:
	return String(context.get("player_side", "attacker"))
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: int = (event as InputEventKey).keycode
		if kc == KEY_Q or kc == KEY_E:
			_stage.rotate_camera(-1 if kc == KEY_Q else 1)
		elif not turns.handle_key(kc):
			return
		get_viewport().set_input_as_handled()
		return
	if turns.waiting_start:
		if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
			get_viewport().set_input_as_handled()
			turns.begin()
		return
	if not turns.is_player_turn():
		return
	var foe_side: String = CombatResolver._other(get_player_side())
	if event is InputEventMouseMotion:
		var hover_idx: int = _stage.pick_enemy_at_viewport_pos((event as InputEventMouseMotion).position, foe_side)
		if hover_idx >= 0:
			turns.show_forecast(hover_idx)
		return
	var screen_pos := Vector2(-1, -1)
	if event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		screen_pos = (event as InputEventMouseButton).position
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		screen_pos = (event as InputEventScreenTouch).position
	var picked: int = _stage.pick_enemy_at_viewport_pos(screen_pos, foe_side) if screen_pos.x >= 0.0 else -1
	if picked >= 0:
		get_viewport().set_input_as_handled()
		turns.click_enemy(picked)
# --- API usada pelo BattleTurnController ---
func is_resolving() -> bool:
	return _auto_running or not result.is_empty()
func set_status(text: String) -> void:
	_status.text = text
func set_forecast(text: String) -> void:
	_forecast.text = text
func add_order_button(btn: Button) -> void:
	_orders_box.add_child(btn)
func clear_order_buttons() -> void:
	for child: Node in _orders_box.get_children():
		_orders_box.remove_child(child)
		child.queue_free()
func mark_active(active_key: String, ally_idx: int) -> void:
	var card := _cards.get(active_key) as UnitCardView
	if card != null:
		card.active_turn = true
	_stage.set_highlights(active_key, CombatResolver._other(get_player_side()), false)
	_ally_hud.sync(ally_idx, false)
func mark_targets(on: bool, target_idx: int) -> void:
	for card: UnitCardView in _cards.values():
		card.target_highlighted = false
	var key := "%s:%d" % [get_player_side(), turn_session.get_current_actor_index()] if turn_session != null else ""
	_stage.set_highlights(key, CombatResolver._other(get_player_side()), on)
	_enemy_hud.sync(target_idx, on)
func show_gauges(ally_ratio: float, enemy_ratio: float, active_side: String) -> void:
	_ally_hud.set_gauge(ally_ratio, active_side == get_player_side())
	_enemy_hud.set_gauge(enemy_ratio, not active_side.is_empty() and active_side != get_player_side())
func start_battle(order: TacticalOrder.Order) -> void:
	if _auto_running or not result.is_empty():
		return
	_auto_running = true
	_forecast.text = ""
	clear_order_buttons()
	var attacker: SquadData = ally_squad if get_player_side() == "attacker" else enemy_squad
	var defender: SquadData = enemy_squad if attacker == ally_squad else ally_squad
	battle_log = CombatResolver.resolve(attacker, defender,
		order if attacker == ally_squad else TacticalOrder.Order.NONE,
		order if defender == ally_squad else TacticalOrder.Order.NONE, context)
	await play_events(battle_log)
	finish_with_result(CombatResolver.get_result(battle_log), order)
## Fecha a batalha uma vez só (modo por turnos e automático podem terminar no mesmo quadro).
func finish_with_result(raw_result: Dictionary, order: TacticalOrder.Order) -> void:
	if not result.is_empty():
		return
	result = raw_result.duplicate()
	result["order"] = order
	result["context"] = context
	result["effects"] = BattleConsequences.compute(result, ally_squad, enemy_squad, get_player_side(),
		WorldState.active_flags.merged(EssenceState.decisions))
	var era: EraConfig = WorldState.era_config
	var won: bool = bool((result["effects"] as Dictionary)["player_won"])
	_result_label.text = "%s — %s" % [
		era.get_outcome_label("victory" if won else "defeat") if era else ("Vitória" if won else "Derrota"),
		era.get_outcome_label(String(result["victory_type"])) if era else String(result["victory_type"])]
	_result_panel.show()
	print("BATTLE_RESULT|%s|%s|rounds=%d" % [result["winner"], result["victory_type"], result["rounds"]])
	EventBus.battle_ended.emit(result)
func play_events(events: Array[Dictionary]) -> void:
	for event: Dictionary in events:
		match String(event["type"]):
			"round_start": _status.text = _round_text(event)
			"action":
				var actor_u: UnitInstance = _squad_for(String(event["actor_side"])).units[int(event["actor_index"])]
				var target_u: UnitInstance = _squad_for(String(event["target_side"])).units[int(event["target_index"])]
				await _stage.play_action_fx(actor_u, event, step_seconds)
				var card := _cards.get("%s:%d" % [event["target_side"], event["target_index"]]) as UnitCardView
				if card:
					card.show_values(int(event["target_hp"]), int(event["target_morale"]))
				_ally_hud.sync()
				_enemy_hud.sync()
				_status.text = TurnBattleSession.describe_action(event, actor_u, target_u, WorldState.era_config)
			"leader_fallen": _status.text = "O líder caiu!"
			_: continue
		if step_seconds > 0.0:
			await get_tree().create_timer(step_seconds * 0.5).timeout
func _round_text(event: Dictionary) -> String:
	if not event.has("side"):  # modo automático: rodada clássica
		return "Rodada %d" % int(event["round"])
	return "Rodada %d — %s" % [int(event["round"]), "seu batalhão age" if String(event["side"]) == get_player_side() else "o inimigo age"]
func _squad_for(side: String) -> SquadData:
	return ally_squad if (side == "attacker") == (get_player_side() == "attacker") else enemy_squad
func _build_cards() -> void:
	_cards = UnitCardView.build_squad_cards(_units_root, ally_squad, enemy_squad, get_player_side(), WorldState.era_config)
func sync_all_cards() -> void:
	UnitCardView.sync_all_cards(_cards, ally_squad, enemy_squad, get_player_side())
	_stage.sync_all()
	_ally_hud.sync()
	_enemy_hud.sync()
func _build_order_buttons(era: EraConfig) -> void:
	for order: int in [TacticalOrder.Order.FOCUS_LEADER, TacticalOrder.Order.FOCUS_WEAK,
			TacticalOrder.Order.SPARE, TacticalOrder.Order.DEFEND]:
		var button := Button.new()
		button.text = era.get_order_label(order) if era else str(order)
		button.custom_minimum_size = Vector2(88, 24)
		button.pressed.connect(start_battle.bind(order))
		_orders_box.add_child(button)
func _load_demo_squads() -> void:
	var era: EraConfig = WorldState.era_config
	ally_squad = era.starting_squads[0].clone()
	for node_data: MapNodeData in era.map_nodes:
		if node_data.garrison:
			enemy_squad = node_data.garrison.clone()
			context = {"node_id": node_data.node_id, "player_side": "attacker"}
			return
