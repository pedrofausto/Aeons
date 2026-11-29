extends RefCounted
## Testes das melhorias de jogabilidade (Fases 1, 2 e 3):
## 1) Navegação toque/clique + ícones de cidades/nós no mapa
## 2) Fundos e NPCs próprios por local (Interlúdio, Batalha e LocationRoom)
## 3) Combate por turnos com escolha de ação e alvo por personagem

const ACT01 := "res://eras/act_01_tianxu/EraConfig_Act01.tres"
const ACT02 := "res://eras/act_02_occitania/EraConfig_Act02.tres"
const MAP_SCENE := "res://core/overworld/OverworldMap.tscn"
const ROOM_SCENE := "res://core/interlude/InterludeRoom.tscn"
const ARENA_SCENE := "res://core/combat/BattleArena.tscn"


func run(t: Node) -> void:
	EssenceState.reset_all()
	WorldState.reset_visible(1)
	var era1 := WorldState.load_era(ACT01)
	var era2 := load(ACT02) as EraConfig

	var nodes_ok: bool = era1.map_nodes.size() == 19 and era2.map_nodes.size() == 16
	for nd: MapNodeData in era1.map_nodes + era2.map_nodes:
		if nd.map_icon == null or nd.location_backdrop == null:
			nodes_ok = false
	t.check("all_nodes_have_pixel_icons_and_backdrops", nodes_ok)

	WorldState.set_flag("liberated_linhai")
	var map := (load(MAP_SCENE) as PackedScene).instantiate() as OverworldMap
	map.auto_tick = false
	t.get_tree().root.add_child(map)
	await t.get_tree().process_frame
	var linhai_node: MapNode = map.nodes["linhai"]
	t.check("map_node_uses_sprite2d", linhai_node._sprite != null and linhai_node._sprite.texture != null)

	map.camera.focus_world((map.nodes["aldeia_terracos"] as MapNode).position)
	await t.get_tree().process_frame
	var screen_pos: Vector2 = map.get_canvas_transform() * (map.nodes["aldeia_terracos"] as MapNode).position
	var touch_down := InputEventScreenTouch.new()
	touch_down.pressed = true
	touch_down.position = screen_pos
	map._unhandled_input(touch_down)
	var touch_up := InputEventScreenTouch.new()
	touch_up.pressed = false
	touch_up.position = screen_pos
	map._unhandled_input(touch_up)
	t.check("touch_moves_squad_and_unpauses", map.selected_token.path == ["aldeia_terracos"] and not WorldState.is_paused)

	var director: EncounterDirector = map.get_node("%EncounterDirector")
	director.open_location("linhai")
	await t.get_tree().process_frame
	t.check("location_room_opens_with_backdrop", director.active_location != null and not map.visible
		and (director.active_location.get_node("%Backdrop") as TextureRect).texture == linhai_node.data.location_backdrop)
	director.active_location.call("_on_rest")
	director.active_location.emit_signal("closed")
	await t.get_tree().process_frame
	t.check("location_room_closes_cleanly", director.active_location == null and map.visible)
	map.queue_free()
	await t.get_tree().process_frame

	var room := (load(ROOM_SCENE) as PackedScene).instantiate()
	room.call("setup", "res://eras/act_01_tianxu/dialogues/o_caminho_do_templo.dtl", "Templo", "templo_bambu")
	t.get_tree().root.add_child(room)
	await t.get_tree().process_frame
	t.check("interlude_uses_location_backdrop", room.get_node("%Backdrop").get_child_count() >= 2)
	t.get_node("/root/Dialogic").call("end_timeline", true)
	room.queue_free()
	await t.get_tree().process_frame

	var fubing := load("res://eras/act_01_tianxu/classes/fubing.tres") as UnitClassData
	var daoshi := load("res://eras/act_01_tianxu/classes/daoshi_healer.tres") as UnitClassData
	var ally := SquadData.new()
	ally.squad_id = "ally_turn"
	ally.faction = "player"
	ally.units = [UnitInstance.create(fubing, "Líder", 4, 0, true), UnitInstance.create(daoshi, "Curandeiro", 4, 4, false)]
	var foe := SquadData.new()
	foe.squad_id = "foe_turn"
	foe.faction = "enemy"
	foe.units = [UnitInstance.create(fubing, "Inimigo A", 1, 0, true), UnitInstance.create(fubing, "Inimigo B", 1, 1, false)]

	var session := TurnBattleSession.new()
	session.setup(ally.clone(), foe.clone(), "attacker", {"node_id": "forte_regencia"})
	session.advance_until_player_turn()
	var actor: UnitInstance = session.get_current_actor()
	var actions := session.get_available_actions(actor)
	t.check("turn_session_lists_class_actions", actor != null and actions.size() >= 3)
	var foe_b_hp_before: int = (session.squads["defender"] as SquadData).units[1].hp
	session.execute_player_action(0, 1)
	t.check("turn_session_hits_chosen_target", (session.squads["defender"] as SquadData).units[1].hp < foe_b_hp_before)

	var arena := (load(ARENA_SCENE) as PackedScene).instantiate() as BattleArena
	arena.step_seconds = 0.0
	arena.autoplay_order = -1
	arena.setup(ally.clone(), foe.clone(), {"node_id": "templo_bambu", "player_side": "attacker"})
	t.get_tree().root.add_child(arena)
	await t.get_tree().process_frame
	await t.get_tree().process_frame
	t.check("battle_arena_turn_ui_ready", arena.get_node("%OrdersBox").get_child_count() >= 3
		and (arena.get_node("%BackdropArt") as TextureRect).texture != null)
	arena.queue_free()
	await t.get_tree().process_frame

	WorldState.reset_visible(1)
	WorldState.load_era(ACT01)
	print("GAMEPLAY_UPGRADES_PASS")
