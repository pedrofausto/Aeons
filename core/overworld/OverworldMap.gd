class_name OverworldMap
extends Node2D
## Mapa em tempo real com pausa tática (Space), câmera panorâmica, grafo ponderado e DangerMeter.

const BASE_COLLISION_DISTANCE: float = 15.0
const REST_PERCENT_PER_DAY: int = 10

@export var march_speed: float = 55.0
@export var seconds_per_day: float = 6.0
@export var auto_tick: bool = true

var nodes: Dictionary = {}
var tokens: Array[SquadToken] = []
var selected_token: SquadToken
var cartography: Dictionary = {}
var edge_index: Dictionary = {}
var world_scale: float = 1.0
var _day_timer: float = 0.0
var commander := SquadCommander.new()
var _disengaged: Dictionary = {}   # pares aliado|inimigo recém-saídos de batalha: sem nova colisão até se afastarem

@onready var _roads: Node2D = %Roads
@onready var _nodes_root: Node2D = %Nodes
@onready var _tokens_root: Node2D = %Tokens
@onready var _hud: OverworldHUD = %HUD
@onready var _director: EncounterDirector = %EncounterDirector
@onready var spawner: RoamingSquadSpawner = %RoamingSquadSpawner
@onready var siege_rule: SiegeWaterRule = %SiegeWaterRule
@onready var camera: MapCamera = %MapCamera
@onready var danger_meter: DangerMeter = %DangerMeter

func _ready() -> void:
	var era: EraConfig = WorldState.era_config
	(%Background as ColorRect).color = era.color_background
	world_scale = 2.0 if era.map_canvas_size.x > 1000.0 else 1.0
	var map_art := %MapArt as Sprite2D
	map_art.texture = era.map_texture
	map_art.visible = era.map_texture != null
	if era.map_texture != null and era.map_texture.get_size().x > 0.0:
		map_art.scale = era.map_canvas_size / era.map_texture.get_size()
	cartography = CartographyLoader.load_json(era.cartography_json_path)
	edge_index = CartographyLoader.index_edges(cartography)
	_hud.pause_pressed.connect(toggle_pause)
	_hud.debug_transition_pressed.connect(_on_debug_transition)
	danger_meter.ambush_triggered.connect(func(tok: SquadToken, _e: Dictionary) -> void: danger_meter.spawn_ambush_if_ready(self, tok))
	commander.setup(self)
	add_child(commander)
	_director.setup(self)
	spawner.setup(self)
	siege_rule.setup(self)
	_build_map(era)
	camera.setup(era.map_canvas_size, selected_token.position if selected_token else era.map_canvas_size * 0.5)
	_roads.draw.connect(_draw_roads)
	_roads.queue_redraw()
	_hud.show_banner("" if not era.map_nodes.is_empty() else era.era_title)
	WorldState.set_paused(true)
	_hud.refresh()
	_director.check_liberations.call_deferred()
	if OS.is_debug_build():
		print("TEST_PASS|overworld_boot|nodes=%d|tokens=%d" % [nodes.size(), tokens.size()])

func _build_map(era: EraConfig) -> void:
	var fresh_act: bool = WorldState.captured_nodes.is_empty()
	for data: MapNodeData in era.map_nodes:
		if fresh_act:
			WorldState.captured_nodes[data.node_id] = data.faction
		var view := MapNode.new()
		_nodes_root.add_child(view)
		view.setup(data, WorldState.get_node_faction(data.node_id))
		nodes[data.node_id] = view
		if data.garrison and WorldState.get_node_faction(data.node_id) == "enemy":
			var garrison := data.garrison.clone()
			garrison.current_node_id = data.node_id
			spawn_token(garrison)
	if fresh_act:
		for patrol: SquadData in era.enemy_patrols:
			spawn_token(patrol.clone())
		WorldState.player_squads.clear()
		for template: SquadData in era.starting_squads:
			WorldState.player_squads.append(template.clone())
		if WorldState.current_act == 1 and EssenceState.protagonist_profile.has("name") and not WorldState.player_squads.is_empty():
			var leader: UnitInstance = WorldState.player_squads[0].get_leader()
			if leader != null:
				leader.unit_name = String(EssenceState.protagonist_profile["name"])
				var art := String(EssenceState.protagonist_profile.get("battle_sheet", ""))
				leader.appearance_sheet = load(art) as Texture2D if ResourceLoader.exists(art) else leader.appearance_sheet
				leader.appearance_hair_color = AvatarOptions.profile_hair_tint(EssenceState.protagonist_profile)
	for squad: SquadData in WorldState.player_squads:
		spawn_token(squad)
	for token: SquadToken in tokens:
		if token.is_player():
			commander.select(token)
			break

func spawn_token(squad: SquadData) -> SquadToken:
	var token := SquadToken.new()
	_tokens_root.add_child(token)
	token.setup(squad, nodes[squad.current_node_id].position)
	token.arrived.connect(_on_token_arrived)
	tokens.append(token)
	return token

func _unhandled_input(event: InputEvent) -> void:
	if _is_busy():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_SPACE:
			toggle_pause()
			get_viewport().set_input_as_handled()
		elif commander.handle_key(event as InputEventKey):
			get_viewport().set_input_as_handled()
	elif camera != null and camera.handle_input(event):
		get_viewport().set_input_as_handled()
	else:
		var click_pos: Vector2 = Vector2(-1, -1)
		if event is InputEventMouseButton and not event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			click_pos = (event as InputEventMouseButton).position
		elif event is InputEventScreenTouch and not (event as InputEventScreenTouch).pressed:
			click_pos = (event as InputEventScreenTouch).position
		if click_pos.x >= 0.0 and (camera == null or not camera.was_dragging()):
			commander.handle_click(camera.screen_to_world(click_pos) if camera else click_pos)
			get_viewport().set_input_as_handled()

func toggle_pause() -> void:  # Espaço/botão: antes da 1ª ordem o SquadCommander mantém o mundo parado
	if not _is_busy():
		commander.toggle_pause()

func open_location(node_id: String) -> void:
	_director.open_location(node_id)

func order_move(token: SquadToken, target_id: String) -> bool:
	var origin: String = token.path[0] if token.is_moving() else token.squad.current_node_id
	var route: Array[String] = MapGraph.find_weighted_path(nodes, edge_index, origin, target_id,
		CartographyLoader.movement_category(token.squad), token.squad.march_factor(WorldState.time_of_day))
	if route.is_empty() and origin != target_id:
		return false
	if origin != token.squad.current_node_id or token.is_moving():
		route.push_front(origin)
	token.set_path(route)
	return true

func _process(delta: float) -> void:
	if auto_tick:
		step(delta)

func step(delta: float) -> void:
	if WorldState.is_paused or _is_busy():
		return
	var positions: Dictionary = {}
	for node_id: String in nodes:
		positions[node_id] = (nodes[node_id] as MapNode).position
	for token: SquadToken in tokens.duplicate():
		if token.squad.is_patrol() and not token.is_moving():
			token.set_path(PatrolAI.next_leg(token.squad, _graph()))
		var edge: Dictionary = CartographyLoader.get_edge(edge_index, token.squad.current_node_id, token.path[0]) if token.is_moving() else {}
		var fallback: float = token.march_speed(march_speed * world_scale, _terrain_ahead(token))
		token.advance(delta, CartographyLoader.edge_march_speed(token, edge, positions, fallback), positions)
		if token.is_player() and not edge.is_empty() and danger_meter != null:
			danger_meter.accumulate(token, edge, delta, WorldState.time_of_day)
		if _is_busy():
			return
	_check_collisions()
	_day_timer += delta
	if _day_timer >= seconds_per_day * 0.5:
		WorldState.set_time_of_day("night")
	if _day_timer >= seconds_per_day:
		_day_timer -= seconds_per_day
		_on_new_day()

func _on_new_day() -> void:
	WorldState.advance_day()
	WorldState.change_resources(get_daily_net_income())
	for token: SquadToken in tokens:
		if token.is_player() and not token.is_moving() and WorldState.get_node_faction(token.squad.current_node_id) == "player":
			token.squad.rest(REST_PERCENT_PER_DAY)
	EventBus.tick_advanced.emit(WorldState.day_count)

func get_daily_net_income() -> int:
	var income: int = 0
	for node_id: String in nodes:
		if WorldState.get_node_faction(node_id) == "player":
			income += (nodes[node_id] as MapNode).data.gold_per_tick * WorldState.income_pct(node_id) / 100
	var upkeep: int = 0
	for squad: SquadData in WorldState.player_squads:
		upkeep += squad.daily_upkeep()
	return income - upkeep

func _check_collisions() -> void:
	var dist_limit: float = BASE_COLLISION_DISTANCE * world_scale
	for ally: SquadToken in tokens:
		if not ally.is_player():
			continue
		for foe: SquadToken in tokens:
			if foe.squad.faction != "enemy":
				continue
			var pair := "%d|%d" % [ally.get_instance_id(), foe.get_instance_id()]
			var dist := ally.get_anchor().distance_to(foe.get_anchor())
			if _disengaged.has(pair):  # sem reengate em laço logo após a batalha (travava o mapa)
				if dist > dist_limit * 1.6:
					_disengaged.erase(pair)
				continue
			if dist <= dist_limit:
				_director.start_battle(ally, foe)
				return

func disengage(ally: SquadToken, foe: SquadToken) -> void:  # EncounterDirector, ao fechar a batalha
	_disengaged["%d|%d" % [ally.get_instance_id(), foe.get_instance_id()]] = true

func _on_token_arrived(token: SquadToken, node_id: String) -> void:
	if not token.is_player() or WorldState.get_node_faction(node_id) == "player":
		return
	for other: SquadToken in tokens:
		if other.squad.faction == "enemy" and other.squad.current_node_id == node_id:
			return
	capture(node_id, token.squad)

func capture(node_id: String, liberator: SquadData = null) -> void:
	if liberator and WorldState.get_node_faction(node_id) != "player":
		WorldState.change_support(liberator.liberation_bonus())
	WorldState.capture_node(node_id, "player")
	(nodes[node_id] as MapNode).set_faction("player")
	_director.check_liberations()
	_director.check_victory()

func _terrain_ahead(token: SquadToken) -> String:
	var next_id: String = token.path[0] if token.is_moving() else token.squad.current_node_id
	return (nodes[next_id] as MapNode).data.terrain if nodes.has(next_id) else "plains"
func _graph() -> Dictionary:
	var graph: Dictionary = {}
	for node_id: String in nodes:
		graph[node_id] = (nodes[node_id] as MapNode).data.neighbors
	return graph
func _is_busy() -> bool:
	return _director.is_busy()
func _draw_roads() -> void:
	MapGraph.draw_roads(_roads, nodes, WorldState.era_config, edge_index)
func remove_token(token: SquadToken) -> void:
	tokens.erase(token)
	if selected_token == token:
		selected_token = null
	token.queue_free()
func on_encounter_resolved() -> void:
	_director.check_victory()
	_hud.refresh()
func show_banner(text: String, seconds: float = 0.0) -> void:
	_hud.show_banner(text, seconds)
func _on_debug_transition() -> void:
	if not _is_busy():
		EssenceState.archive_act_and_reset_visible(WorldState.current_act)
		get_tree().reload_current_scene()
