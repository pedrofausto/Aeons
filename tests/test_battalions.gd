extends RefCounted
## Barras de turno (BattleGauge + TurnBattleSession) e organização dos batalhões (SquadRoster).

const ACT01 := "res://eras/act_01_tianxu/EraConfig_Act01.tres"
const ARENA_SCENE := "res://core/combat/BattleArena.tscn"
const MAP_SCENE := "res://core/overworld/OverworldMap.tscn"


func run(t: Node) -> void:
	WorldState.reset_visible(1)
	WorldState.load_era(ACT01)
	var fubing := load("res://eras/act_01_tianxu/classes/fubing.tres") as UnitClassData
	var youxia := load("res://eras/act_01_tianxu/classes/youxia.tres") as UnitClassData

	# --- Barras de turno ---
	var ally := _squad("ally", "player", [UnitInstance.create(youxia, "A", 3, 0, true), UnitInstance.create(fubing, "B", 3, 1)])
	var weak := _squad("weak", "enemy", [UnitInstance.create(fubing, "Recruta", 1, 0, true)])
	var veteran := _squad("vet", "enemy", [UnitInstance.create(fubing, "Veterano", 9, 0, true)])
	t.check("gauge_enemy_rate_grows_with_level", BattleGauge.rate_for(veteran, false) > BattleGauge.rate_for(weak, false))
	var tired := ally.clone()
	for u: UnitInstance in tired.units:
		u.morale = 0
	t.check("gauge_player_rate_uses_status", BattleGauge.rate_for(ally, true) > BattleGauge.rate_for(tired, true))

	var session := TurnBattleSession.new()
	session.setup(ally.clone(), weak.clone(), "attacker")
	t.check("gauge_starts_empty_and_fills", session.needs_fill() and session.tick(0.1).is_empty()
		and session.gauge.ratio("attacker") > 0.0 and session.gauge.ratio("defender") > 0.0)
	var events := session.advance_until_player_turn(true)  # barras ainda enchendo: nada acontece
	t.check("realtime_waits_for_fill", events.is_empty() and session.get_current_actor() == null)
	var side := ""
	for _i: int in 400:
		side = session.tick(0.05)
		if not side.is_empty():
			break
	t.check("full_gauge_starts_phase", not side.is_empty() and session.active_side == side and not session.needs_fill())
	session.advance_until_player_turn(true)
	t.check("phase_reaches_player_or_ends", session.get_current_actor() != null or session.active_side.is_empty() or session.is_finished())

	# Inimigo de nível alto enche mais rápido: age primeiro contra um batalhão lento.
	var slow := _squad("slow", "player", [UnitInstance.create(fubing, "Lento", 1, 0, true)])
	var s2 := TurnBattleSession.new()
	s2.setup(slow.clone(), veteran.clone(), "attacker")
	var ev2 := s2.advance_until_player_turn()
	var first_action: Dictionary = {}
	for e: Dictionary in ev2:
		if String(e["type"]) == "action":
			first_action = e
			break
	t.check("fast_enemy_acts_first", String(first_action.get("actor_side", "")) == "defender", str(first_action))
	var guard := 0
	while not s2.is_finished() and guard < 60:
		guard += 1
		if s2.get_current_actor() != null:
			s2.execute_player_action(0, -1)
		s2.advance_until_player_turn()
	t.check("gauge_battle_terminates", s2.is_finished() and s2.round_index <= TurnBattleSession.MAX_MANUAL_ROUNDS + 1)

	var arena := (load(ARENA_SCENE) as PackedScene).instantiate() as BattleArena
	arena.setup(ally.clone(), weak.clone(), {"player_side": "attacker"})
	t.get_tree().root.add_child(arena)
	arena.step_seconds = 0.5
	await t.get_tree().process_frame
	await t.get_tree().process_frame
	t.check("battle_waits_first_click", arena.turns.waiting_start and (arena.get_node("%OrdersBox") as HBoxContainer).get_child_count() == 0)
	arena.queue_free()
	await t.get_tree().process_frame

	# --- Organização dos batalhões ---
	WorldState.reserve_units.clear()
	WorldState.player_squads.clear()
	var home: String = WorldState.era_config.map_nodes[0].node_id
	WorldState.captured_nodes[home] = "player"
	var main := _squad("main", "player", [UnitInstance.create(youxia, "Capitã", 3, 0, true),
		UnitInstance.create(fubing, "Lanceiro", 2, 1), UnitInstance.create(fubing, "Escudeiro", 2, 3)])
	main.current_node_id = home
	WorldState.player_squads.append(main)
	t.check("roster_editable_at_player_node", not home.is_empty() and SquadRoster.can_edit(main)
		and not SquadRoster.can_edit(main, true))
	var lanceiro := main.units[1]
	t.check("roster_to_reserve", SquadRoster.to_reserve(main, lanceiro) and WorldState.reserve_units.has(lanceiro)
		and main.units.size() == 2)
	t.check("roster_captain_change", SquadRoster.set_captain(main, main.units[1]) and main.get_leader() == main.units[1]
		and main.units.filter(func(u: UnitInstance) -> bool: return u.is_leader).size() == 1)
	var esc := main.units[1]
	var row_before := esc.get_row()
	t.check("roster_swap_row", SquadRoster.swap_row(main, esc) and esc.get_row() != row_before)
	var old_captain := main.get_leader()
	SquadRoster.to_reserve(main, old_captain)
	t.check("roster_captain_passes_on", main.get_leader() != null and main.get_leader().is_leader and not old_captain.is_leader)
	t.check("roster_keeps_last_unit", not SquadRoster.to_reserve(main, main.units[0]) and main.units.size() == 1)
	t.check("roster_from_reserve", SquadRoster.from_reserve(main, lanceiro) and main.units.has(lanceiro)
		and not WorldState.reserve_units.has(lanceiro))
	var formed := SquadRoster.form_squad(old_captain, home)
	t.check("roster_form_squad", formed != null and WorldState.player_squads.size() == 2 and formed.get_leader() == old_captain
		and formed.current_node_id == home)
	t.check("roster_dissolve", SquadRoster.dissolve(formed) and WorldState.player_squads.size() == 1
		and WorldState.reserve_units.has(old_captain) and not SquadRoster.dissolve(main))
	var classes := SquadRoster.recruitable_classes()
	WorldState.resources = SquadRoster.RECRUIT_COST
	var reserve_before := WorldState.reserve_units.size()
	t.check("roster_recruit", not classes.is_empty() and SquadRoster.recruit(classes[0]).is_empty()
		and WorldState.reserve_units.size() == reserve_before + 1 and WorldState.resources == 0
		and not SquadRoster.recruit(classes[0]).is_empty())
	var saved := SaveSerializer.serialize_world()
	WorldState.reserve_units.clear()
	SaveSerializer.restore_world(saved)
	t.check("reserve_survives_save", WorldState.reserve_units.size() == reserve_before + 1)

	# --- Comando por teclado no mapa: Tab seleciona, setas miram um vizinho, Enter marcha e despausa ---
	WorldState.reset_visible(1)
	WorldState.load_era(ACT01)
	var map := (load(MAP_SCENE) as PackedScene).instantiate() as OverworldMap
	map.auto_tick = false
	t.get_tree().root.add_child(map)
	await t.get_tree().process_frame
	map.commander.handle_key(_key(KEY_TAB))
	var tok := map.selected_token
	var aimed := ""
	for kc: int in [KEY_RIGHT, KEY_LEFT, KEY_UP, KEY_DOWN]:
		map.commander.handle_key(_key(kc))
		aimed = map.commander.cursor_node
		if not aimed.is_empty():
			break
	var origin: MapNode = map.nodes[tok.squad.current_node_id] if tok != null else null
	t.check("keyboard_aims_neighbor", origin != null and origin.data.neighbors.has(aimed) and (map.nodes[aimed] as MapNode).targeted)
	t.check("keyboard_enter_marches", map.commander.handle_key(_key(KEY_ENTER)) and tok.is_moving()
		and not WorldState.is_paused and map.commander.first_order_given and map.commander.cursor_node.is_empty())
	map.queue_free()
	await t.get_tree().process_frame
	WorldState.reset_visible(1)
	WorldState.load_era(ACT01)
	print("BATTALIONS_PASS")


func _key(kc: int) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.keycode = kc as Key
	ev.pressed = true
	return ev


func _squad(id: String, faction: String, units: Array[UnitInstance]) -> SquadData:
	var sq := SquadData.new()
	sq.squad_id = id
	sq.display_name = id
	sq.faction = faction
	sq.units = units
	return sq
