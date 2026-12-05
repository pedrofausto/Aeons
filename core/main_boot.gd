extends Node
## Cena de verificação do Marco 1 (fundação): carrega uma era de teste do Ato I pelo EraManager, mexe
## nos três eixos do WorldState e arquiva o resultado no EssenceState. Após FRAMES quadros imprime
## MARCO1_PASS|act=1|era=act_01_tianxu|gl_compatibility=OK (ou MARCO1_FAIL|<itens>) e encerra.
## Não é a cena principal do jogo. Rodar: ~/bin/godot-opengl3 --path . res://core/main_boot.tscn

const FRAMES: int = 10
const RENDERER: String = "gl_compatibility"

var _frames: int = 0
var _failures: PackedStringArray = []
var _era_ids: Array[int] = []
var _axis_signals: int = 0


func _ready() -> void:
	var era := EraConfig.new()
	era.act_number = 1
	era.era_slug = "act_01_tianxu"
	era.era_title = "Tianxu"
	era.resource_label = "Prata"
	era.ui_theme = Theme.new()
	EraManager.era_loaded.connect(_on_era_loaded)
	EraManager.load_era(era)
	_check(_era_ids.size() == 1 and _era_ids[0] == 1, "era_loaded")
	_check(EraManager.active_era == era and WorldState.current_act == 1, "active_era")
	_check(get_tree().root.theme == era.ui_theme, "ui_theme")
	_check_world_state()
	_check_essence_state()


func _process(_delta: float) -> void:
	_frames += 1
	if _frames < FRAMES:
		return
	set_process(false)
	_check(_renderer_ok(), "renderer")
	var era: EraConfig = EraManager.active_era
	if _failures.is_empty():
		print("MARCO1_PASS|act=%d|era=%s|gl_compatibility=OK" % [WorldState.current_act, era.era_slug])
	else:
		push_error("MARCO1_FAIL|" + ",".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)


func _check_world_state() -> void:
	WorldState.reset_for_new_act(1)
	_check(WorldState.alignment == 50 and WorldState.popular_support == 50 and WorldState.doctrine == 0, "reset")
	EventBus.alignment_changed.connect(_on_axis)
	EventBus.support_changed.connect(_on_axis)
	EventBus.doctrine_changed.connect(_on_axis)
	WorldState.change_alignment(80)
	WorldState.change_support(-20)
	WorldState.change_doctrine(-300)
	_check(WorldState.alignment == 100, "alignment_clamp")
	_check(WorldState.popular_support == 30, "support")
	_check(WorldState.doctrine == -100, "doctrine_clamp")
	_check(_axis_signals == 3, "axis_signals")
	WorldState.capture_node("marco1_node", "player")
	_check(WorldState.get_node_faction("marco1_node") == "player", "node_captured")


func _check_essence_state() -> void:
	EssenceState.archive_act_outcome(1, WorldState)
	var record: Dictionary = EssenceState.act_records.get(1, {})
	_check(int(record.get("final_alignment", -1)) == 100 and int(record.get("final_doctrine", 0)) == -100, "archive")
	EssenceState.record_echo("marco1_echo", "ok")
	_check(EssenceState.has_echo("marco1_echo") and not EssenceState.has_echo("marco1_none"), "has_echo")
	var score: int = EssenceState.aeon_resistance_score
	EssenceState.add_resistance_flag("marco1_flag")
	EssenceState.add_resistance_flag("marco1_flag")
	_check(EssenceState.aeon_resistance_score == score + 1, "resistance_score")


func _renderer_ok() -> bool:
	var setting: String = ProjectSettings.get_setting("rendering/renderer/rendering_method", "")
	return setting == RENDERER and RenderingServer.get_current_rendering_method() == RENDERER


func _check(ok: bool, label: String) -> void:
	if not ok:
		_failures.append(label)


func _on_era_loaded(era_id: int) -> void:
	_era_ids.append(era_id)


func _on_axis(_value: int) -> void:
	_axis_signals += 1
