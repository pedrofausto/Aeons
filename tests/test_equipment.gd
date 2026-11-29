extends RefCounted
## Testes de integração do kit de personagens/objetos: ItemData, UnitInstance, artes e UI.

const ACT01 := "res://eras/act_01_tianxu/EraConfig_Act01.tres"
const ACT02 := "res://eras/act_02_occitania/EraConfig_Act02.tres"
const MAP_SCENE := "res://core/overworld/OverworldMap.tscn"
const CREATION_SCENE := "res://core/ui/CharacterCreationTest.tscn"

const ACT1_ITEMS: Array[String] = [
	"obj_a1_bronze_ji", "obj_a1_jade_seal", "obj_a1_bamboo_scroll",
	"obj_a1_lacquer_armor_crimson", "obj_a1_lacquer_armor_iron", "obj_a1_reserve_armor",
]
const ACT2_ITEMS: Array[String] = [
	"obj_a2_occitania_broadsword", "obj_a2_cathar_codex", "obj_a2_monastic_codex",
	"obj_a2_crusader_shield", "obj_a2_pilgrim_cloak_brown", "obj_a2_faydit_cloak_green",
]


func run(t: Node) -> void:
	EssenceState.reset_all()
	WorldState.reset_visible(1)
	var era1 := WorldState.load_era(ACT01)
	var era2 := load(ACT02) as EraConfig
	t.check("era_backdrops_present", era1 != null and era1.map_texture != null and era1.battle_backdrop != null
		and era2 != null and era2.map_texture != null and era2.battle_backdrop != null)
	var sprites_ok: bool = era1.unit_classes.size() == 21 and era2.unit_classes.size() == 24
	for cls: UnitClassData in era1.unit_classes + era2.unit_classes:
		if cls.sprite_texture == null or cls.portrait_texture == null:
			sprites_ok = false
	t.check("act1_act2_classes_have_sprites_and_portraits", sprites_ok)

	var a1_ok: bool = true
	for id: String in ACT1_ITEMS:
		var item := load("res://eras/act_01_tianxu/items/%s.tres" % id) as ItemData
		if item == null or item.icon_texture == null or not item.is_equippable():
			a1_ok = false
	t.check("kit_act1_items_loaded_with_icons", a1_ok)

	var a2_ok: bool = true
	for id: String in ACT2_ITEMS:
		var item := load("res://eras/act_02_occitania/items/%s.tres" % id) as ItemData
		if item == null or item.icon_texture == null or not item.is_equippable():
			a2_ok = false
	t.check("kit_act2_items_loaded_with_icons", a2_ok)

	var fubing := load("res://eras/act_01_tianxu/classes/fubing.tres") as UnitClassData
	var fangshi := load("res://eras/act_01_tianxu/classes/fangshi.tres") as UnitClassData
	var ji := load("res://eras/act_01_tianxu/items/obj_a1_bronze_ji.tres") as ItemData
	var armor := load("res://eras/act_01_tianxu/items/obj_a1_lacquer_armor_crimson.tres") as ItemData
	var scroll := load("res://eras/act_01_tianxu/items/obj_a1_bamboo_scroll.tres") as ItemData

	var unit := UnitInstance.create(fubing, "Teste", 1, 0, true, 50, 50)
	var mage := UnitInstance.create(fangshi, "Mago", 1, 3, false, 50, 50)
	t.check("equip_archetype_restriction", not mage.equip_item(ji) and unit.equip_item(ji))
	t.check("equip_stat_bonuses", unit.get_attack() == fubing.attack + 8 and unit.get_defense() == fubing.defense + 2)
	t.check("equip_armor_and_alignment", unit.equip_item(armor) and unit.get_max_hp() == fubing.max_hp + 25)
	t.check("equip_alignment_shift", unit.equip_item(scroll) and unit.alignment == 55 and unit.get_charisma() == 56)

	var squad := SquadData.new()
	squad.units = [unit]
	var cloned := squad.clone()
	t.check("squad_clone_preserves_equipment", cloned.units[0].get_equipped_items().size() == 2)

	var removed: ItemData = unit.unequip_slot(ItemData.SlotType.WEAPON_OR_TOOL)
	t.check("unequip_restores_stats", removed == ji and unit.get_attack() == fubing.attack)

	WorldState.reset_visible(1)
	WorldState.load_era(ACT01)
	WorldState.add_item(ji)
	var map := (load(MAP_SCENE) as PackedScene).instantiate() as OverworldMap
	map.auto_tick = false
	t.get_tree().root.add_child(map)
	await t.get_tree().process_frame
	var map_art := map.get_node("%MapArt") as Sprite2D
	var hud: OverworldHUD = map.get_node("%HUD")
	var equip_btn: Button = map.get_node("%EquipButton")
	var player_token: SquadToken = map.selected_token
	t.check("overworld_map_art_and_equip_btn", map_art.visible and map_art.texture != null and equip_btn.visible)
	t.check("overworld_token_has_leader_sprite", player_token != null and player_token._sprite != null and player_token._sprite.texture != null)
	hud.equipment_panel.open()
	var first_unit: UnitInstance = WorldState.player_squads[0].units[0]
	hud.equipment_panel._equip(first_unit, ji)
	t.check("equipment_panel_equips_from_inventory", first_unit.equipped_weapon == ji and not WorldState.has_item("obj_a1_bronze_ji"))
	hud.equipment_panel._unequip(first_unit, ItemData.SlotType.WEAPON_OR_TOOL)
	t.check("equipment_panel_unequips_to_inventory", first_unit.equipped_weapon == null and WorldState.has_item("obj_a1_bronze_ji"))
	map.queue_free()
	await t.get_tree().process_frame

	var ui := (load(CREATION_SCENE) as PackedScene).instantiate() as CharacterCreationTest
	t.get_tree().root.add_child(ui)
	await t.get_tree().process_frame
	ui.select_class_index(0)
	ui.set_row(1)
	var equipped_ok: bool = ui.equip_preview_item(ji)
	var spr_prev: TextureRect = ui.get_node("%SpritePreview")
	var por_prev: TextureRect = ui.get_node("%PortraitPreview")
	t.check("character_creation_ui_flow", equipped_ok and ui.get_preview_unit().slot == 3
		and ui.get_preview_unit().equipped_weapon == ji
		and spr_prev.texture != null and por_prev.texture != null)
	ui.queue_free()
	await t.get_tree().process_frame

	WorldState.reset_visible(1)
	WorldState.load_era(ACT01)
	print("EQUIPMENT_KIT_PASS")
