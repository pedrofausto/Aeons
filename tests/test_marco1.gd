extends RefCounted
## Marco 1 (fundação): EraManager, sinais dos eixos no EventBus, reset_for_new_act, archive_act_outcome,
## has_echo, aeon_resistance_score (inclusive no save), campos novos de EraConfig e CityData.
## Espelha as checagens de core/main_boot.gd para que o CI as rode. Imprime MARCO1_PASS se tudo passar.

const ACT01 := "res://eras/act_01_tianxu/EraConfig_Act01.tres"

var _era_ids: Array[int] = []
var _axis_values: Array[int] = []


func run(t: Node) -> void:
	var before: int = int(t.get("failed"))
	EssenceState.reset_all()
	_check_era_manager(t)
	_check_axes(t)
	_check_essence(t)
	_check_data(t)
	# Restaura o Ato I para as próximas suítes
	EssenceState.reset_all()
	WorldState.reset_visible(1)
	WorldState.load_era(ACT01)
	if int(t.get("failed")) == before:
		print("MARCO1_PASS")


func _check_era_manager(t: Node) -> void:
	var era := EraConfig.new()
	era.act_number = 1
	era.era_slug = "act_01_tianxu"
	era.ui_theme = Theme.new()
	EraManager.era_loaded.connect(_on_era_loaded)
	EraManager.load_era(era)
	EraManager.era_loaded.disconnect(_on_era_loaded)
	t.check("marco1_era_loaded_signal", _era_ids.size() == 1 and _era_ids[0] == 1)
	t.check("marco1_active_era", EraManager.active_era == era and WorldState.era_config == era
		and WorldState.current_act == 1)
	t.check("marco1_theme_applied", (t.get_tree().root as Window).theme == era.ui_theme)
	WorldState.load_era(ACT01)
	t.check("marco1_world_state_delegates", EraManager.active_era == WorldState.era_config
		and EraManager.active_era.era_slug == "act_01_tianxu")


func _check_axes(t: Node) -> void:
	WorldState.reset_for_new_act(1)
	t.check("marco1_reset_for_new_act", WorldState.alignment == 50 and WorldState.popular_support == 50
		and WorldState.doctrine == 0 and WorldState.captured_nodes.is_empty())
	EventBus.alignment_changed.connect(_on_axis)
	EventBus.support_changed.connect(_on_axis)
	EventBus.doctrine_changed.connect(_on_axis)
	WorldState.change_alignment(80)
	WorldState.change_support(-20)
	WorldState.change_doctrine(-300)
	EventBus.alignment_changed.disconnect(_on_axis)
	EventBus.support_changed.disconnect(_on_axis)
	EventBus.doctrine_changed.disconnect(_on_axis)
	t.check("marco1_axes_clamped", WorldState.alignment == 100 and WorldState.popular_support == 30
		and WorldState.doctrine == -100)
	t.check("marco1_axis_signals", str(_axis_values) == "[100, 30, -100]", str(_axis_values))


func _check_essence(t: Node) -> void:
	EssenceState.archive_act_outcome(1, WorldState)
	var record: Dictionary = EssenceState.act_records.get(1, {})
	t.check("marco1_archive_act_outcome", int(record.get("final_alignment", -1)) == 100
		and int(record.get("final_popular_support", -1)) == 30 and int(record.get("final_doctrine", 0)) == -100)
	t.check("marco1_archive_keeps_visible", WorldState.alignment == 100 and WorldState.current_act == 1)
	EssenceState.record_echo("marco1_echo", "ok")
	t.check("marco1_has_echo", EssenceState.has_echo("marco1_echo") and not EssenceState.has_echo("marco1_none"))
	EssenceState.add_resistance_flag("marco1_flag")
	EssenceState.add_resistance_flag("marco1_flag")
	EssenceState.add_resistance_flag("marco1_flag_b")
	t.check("marco1_resistance_score", EssenceState.aeon_resistance_score == 2)
	var saved: Dictionary = SaveSerializer.serialize_essence().duplicate(true)  # como o JSON em disco
	SaveSerializer.restore_essence(saved.duplicate(true))
	t.check("marco1_score_saved", EssenceState.aeon_resistance_score == 2)
	saved.erase("aeon_resistance_score")
	SaveSerializer.restore_essence(saved.duplicate(true))
	t.check("marco1_score_legacy_save", EssenceState.aeon_resistance_score == 2
		and EssenceState.aeon_resistance_flags.size() == 2)
	EssenceState.reset_all()
	t.check("marco1_score_reset", EssenceState.aeon_resistance_score == 0)


func _check_data(t: Node) -> void:
	var act1 := load(ACT01) as EraConfig
	t.check("marco1_era_slug_act1", act1 != null and act1.era_slug == "act_01_tianxu" and not act1.is_virtual_layer)
	var city := CityData.new()
	t.check("marco1_city_data_defaults", city.node_type == CityData.NodeType.CITY
		and city.starting_popular_support == 50 and city.initial_faction == "neutral")
	t.check("marco1_city_data_types", CityData.NodeType.size() == 5
		and CityData.NodeType.LATENCY_RIFT == 4)
	var renderer: String = ProjectSettings.get_setting("rendering/renderer/rendering_method", "")
	t.check("marco1_renderer_setting", renderer == "gl_compatibility", renderer)


func _on_era_loaded(era_id: int) -> void:
	_era_ids.append(era_id)


func _on_axis(value: int) -> void:
	_axis_values.append(value)
