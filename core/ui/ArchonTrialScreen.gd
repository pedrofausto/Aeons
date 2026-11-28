extends Control
## Tela pré-seleção com prólogo filosófico e 7 perguntas sorteadas (1 por domínio).

const BridgeScript := preload("res://core/narrative/archon_trial_bridge.gd")
const ITALIC_FONT := preload("res://core/ui/fonts/LiberationSerif-Italic.ttf")
const DB_TRES_PATH := "res://data/archon_questions_db.tres"
const DB_JSON_PATH := "res://data/archon_questions.json"
const TITLE_SCENE_PATH := "res://core/ui/TitleScreen.tscn"
const PROTAGONIST_SCENE_PATH := "res://core/ui/ProtagonistSelect.tscn"
const WORDS_PER_SEC := 5.5
const WORD_FADE_SPAN := 1.6
const PROLOGUE_TEXT := (
	"A jornada do andarilho é tecida de sombras, percalços e escolhas que pesam "
	+ "sobre o espírito. Antes que o caminho se abra, responde em silêncio: "
	+ "qual será tua resolução diante das provações que a teia da vida te impõe?"
)

@onready var _prompt_label: RichTextLabel = $Panel/Margin/VBox/PromptLabel
@onready var _continue_btn: Button = $Panel/Margin/VBox/ContinueIntroButton
@onready var _choices_box: VBoxContainer = $Panel/Margin/VBox/ChoicesBox
@onready var _back_btn: Button = $Panel/Margin/VBox/BackButton
@onready var _curtain: ColorRect = $BlackCurtain

var _bank: Resource
var _questions: Array = []
var _choice_rows: Array[Dictionary] = []
var _current_idx: int = -1
var _selected_idx: int = -1
var _in_prologue: bool = true
var _is_typing: bool = false
var _transitioning: bool = false
var _type_tween: Tween
var _choice_style: StyleBoxEmpty
var _current_text: String = ""
var _current_words: PackedStringArray = PackedStringArray()


func _ready() -> void:
	randomize()
	_choice_style = _make_empty_button_style()
	_continue_btn.pressed.connect(_on_continue_intro)
	_back_btn.pressed.connect(_on_back_pressed)
	_fade_curtain(0.0, 0.55)
	_bank = _load_bank()
	if _bank != null:
		_questions = _bank.call("draw_seven_archon_trial")
	_show_prologue()


func _process(_delta: float) -> void:
	if _selected_idx >= 0 and _selected_idx < _choice_rows.size():
		var arrow: Label = _choice_rows[_selected_idx]["arrow"] as Label
		arrow.position.x = 2.0 * sin(float(Time.get_ticks_msec()) * 0.008)


func _input(event: InputEvent) -> void:
	if _transitioning:
		return
	if _is_typing:
		var is_skip: bool = false
		if event is InputEventMouseButton:
			is_skip = (event as InputEventMouseButton).pressed
		elif event is InputEventKey:
			var k := event as InputEventKey
			is_skip = k.pressed and not k.echo
		elif event is InputEventScreenTouch:
			is_skip = (event as InputEventScreenTouch).pressed
		if is_skip:
			_finish_typing_immediately()
			get_viewport().set_input_as_handled()
		return
	if _in_prologue or _choice_rows.is_empty():
		return
	var is_w: bool = event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo and (event as InputEventKey).keycode == KEY_W
	var is_s: bool = event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo and (event as InputEventKey).keycode == KEY_S
	if event.is_action_pressed("ui_up") or is_w:
		_set_selected_choice(posmod(_selected_idx - 1, _choice_rows.size()))
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down") or is_s:
		_set_selected_choice(posmod(_selected_idx + 1, _choice_rows.size()))
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept") and _selected_idx >= 0 and _selected_idx < _choice_rows.size():
		var row: Dictionary = _choice_rows[_selected_idx]
		_on_choice_selected(String(row["q_id"]), String(row["key"]))
		get_viewport().set_input_as_handled()


func _load_bank() -> Resource:
	if ResourceLoader.exists(DB_TRES_PATH):
		var loaded := ResourceLoader.load(DB_TRES_PATH)
		if loaded != null:
			return loaded
	return BridgeScript.load_from_json(DB_JSON_PATH)


func _show_prologue() -> void:
	_in_prologue = true
	_clear_choices()
	_choices_box.visible = false
	_continue_btn.visible = false
	_type_text(PROLOGUE_TEXT, func() -> void:
		_continue_btn.modulate.a = 0.0
		_continue_btn.visible = true
		_continue_btn.grab_focus()
		var tw := create_tween()
		tw.tween_property(_continue_btn, "modulate:a", 1.0, 0.25)
	)


func _on_continue_intro() -> void:
	if _transitioning:
		return
	_in_prologue = false
	_continue_btn.visible = false
	_show_question(0)


func _show_question(idx: int) -> void:
	_current_idx = idx
	if _current_idx >= _questions.size():
		_go_to_scene(PROTAGONIST_SCENE_PATH)
		return
	var q: Dictionary = _questions[_current_idx]
	_clear_choices()
	_choices_box.visible = true
	_choices_box.modulate.a = 0.0
	var choices: Array = (q.get("choices", []) as Array).duplicate()
	choices.shuffle()
	var q_id: String = String(q.get("id", ""))
	for i: int in range(choices.size()):
		var row := _create_choice_row(i, q_id, choices[i] as Dictionary)
		_choices_box.add_child(row)
	_type_text(String(q.get("prompt", "")), _reveal_choices)


func _reveal_choices() -> void:
	for row: Dictionary in _choice_rows:
		(row["btn"] as Button).disabled = false
	_set_selected_choice(0)
	var tw := create_tween()
	tw.tween_property(_choices_box, "modulate:a", 1.0, 0.22)


func _make_empty_button_style() -> StyleBoxEmpty:
	var style := StyleBoxEmpty.new()
	style.content_margin_left = 6.0
	style.content_margin_top = 4.0
	style.content_margin_right = 6.0
	style.content_margin_bottom = 4.0
	return style


func _create_choice_row(idx: int, q_id: String, ch: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_theme_constant_override("separation", 6)

	var slot := Control.new()
	slot.custom_minimum_size = Vector2(14, 16)
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(slot)

	var arrow := Label.new()
	arrow.text = "▶"
	arrow.modulate.a = 0.0
	arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arrow.add_theme_font_size_override("font_size", 11)
	arrow.add_theme_color_override("font_color", Color(1.0, 0.88, 0.3, 1.0))
	arrow.add_theme_color_override("font_outline_color", Color(0.15, 0.1, 0.0, 0.95))
	arrow.add_theme_constant_override("outline_size", 2)
	slot.add_child(arrow)

	var btn := Button.new()
	btn.text = String(ch.get("text", ""))
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.disabled = true
	btn.flat = true
	for state_name: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		btn.add_theme_stylebox_override(state_name, _choice_style)
	btn.add_theme_font_override("font", ITALIC_FONT)
	btn.add_theme_font_size_override("font_size", 11)
	btn.add_theme_color_override("font_color", Color(0.98, 0.98, 0.98, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.97, 0.8, 1.0))
	btn.add_theme_color_override("font_focus_color", Color(1.0, 0.97, 0.8, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(0.98, 0.85, 0.55, 1.0))
	btn.add_theme_color_override("font_disabled_color", Color(0.86, 0.84, 0.78, 0.6))
	btn.add_theme_color_override("font_outline_color", Color(0.82, 0.66, 0.2, 0.9))
	btn.add_theme_constant_override("outline_size", 2)
	var key: String = String(ch.get("key", ""))
	btn.mouse_entered.connect(_set_selected_choice.bind(idx))
	btn.focus_entered.connect(_set_selected_choice.bind(idx))
	btn.pressed.connect(_on_choice_selected.bind(q_id, key))
	row.add_child(btn)
	_choice_rows.append({"arrow": arrow, "btn": btn, "q_id": q_id, "key": key})
	return row


func _set_selected_choice(idx: int) -> void:
	if idx < 0 or idx >= _choice_rows.size():
		return
	_selected_idx = idx
	for i: int in range(_choice_rows.size()):
		var arrow: Label = _choice_rows[i]["arrow"] as Label
		arrow.modulate.a = 1.0 if i == idx else 0.0
		arrow.position.x = 0.0
	var active_btn: Button = _choice_rows[idx]["btn"] as Button
	if not active_btn.disabled and not active_btn.has_focus():
		active_btn.grab_focus()


func _type_text(text_content: String, on_done: Callable) -> void:
	if _type_tween != null and _type_tween.is_valid():
		_type_tween.kill()
	_current_text = text_content
	_current_words = text_content.split(" ", false)
	if _current_words.is_empty():
		_is_typing = false
		_prompt_label.text = ""
		on_done.call()
		return
	_is_typing = true
	_update_word_fade(0.0)
	var total_span: float = float(_current_words.size()) + WORD_FADE_SPAN
	var duration: float = maxf(0.45, float(_current_words.size()) / WORDS_PER_SEC)
	_type_tween = create_tween()
	_type_tween.tween_method(_update_word_fade, 0.0, total_span, duration)
	_type_tween.finished.connect(func() -> void:
		_is_typing = false
		_prompt_label.text = "[center]%s[/center]" % _current_text
		on_done.call()
	)


func _update_word_fade(progress: float) -> void:
	var parts := PackedStringArray()
	for i: int in range(_current_words.size()):
		var t: float = clampf((progress - float(i)) / WORD_FADE_SPAN, 0.0, 1.0)
		var alpha: float = t * t * (3.0 - 2.0 * t)
		var alpha_byte: int = clampi(int(roundf(alpha * 255.0)), 0, 255)
		parts.append("[color=#ffffff%02x]%s[/color]" % [alpha_byte, _current_words[i]])
	_prompt_label.text = "[center]%s[/center]" % " ".join(parts)


func _finish_typing_immediately() -> void:
	if _type_tween != null and _type_tween.is_valid():
		_type_tween.kill()
	_prompt_label.text = "[center]%s[/center]" % _current_text
	_is_typing = false
	if _in_prologue:
		_continue_btn.modulate.a = 1.0
		_continue_btn.visible = true
		_continue_btn.grab_focus()
	else:
		_reveal_choices()
		_choices_box.modulate.a = 1.0


func _clear_choices() -> void:
	_selected_idx = -1
	_choice_rows.clear()
	for child: Node in _choices_box.get_children():
		child.queue_free()


func _on_choice_selected(question_id: String, choice_key: String) -> void:
	if _transitioning or _is_typing:
		return
	if _bank != null:
		_bank.call("apply_choice", question_id, choice_key, WorldState, EssenceState)
	_show_question(_current_idx + 1)


func _on_back_pressed() -> void:
	if _transitioning:
		return
	_go_to_scene(TITLE_SCENE_PATH)


func _go_to_scene(path: String) -> void:
	_transitioning = true
	var tw := _fade_curtain(1.0, 0.45)
	tw.finished.connect(func() -> void:
		get_tree().change_scene_to_file(path)
	)


func _fade_curtain(target_alpha: float, duration: float) -> Tween:
	var tw := create_tween()
	tw.tween_property(_curtain, "color:a", target_alpha, duration)
	return tw
