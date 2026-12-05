extends Control
## Tela de prólogo histórico-político entre a criação do protagonista e o mapa do ato.

const DATA_PATH := "res://data/act_prologues.json"
const OVERWORLD_PATH := "res://core/overworld/OverworldMap.tscn"
const WORDS_PER_SEC := 9.0
const WORD_FADE_SPAN := 3.0

@onready var _backdrop: TextureRect = $Backdrop
@onready var _title_label: Label = $Panel/VBox/TitleLabel
@onready var _heading_label: Label = $Panel/VBox/HeadingLabel
@onready var _body_label: RichTextLabel = $Panel/VBox/BodyLabel
@onready var _page_label: Label = $Panel/VBox/Footer/PageLabel
@onready var _next_btn: Button = $Panel/VBox/Footer/NextButton
@onready var _skip_btn: Button = $Panel/VBox/Footer/SkipButton
@onready var _curtain: ColorRect = $BlackCurtain

var _slides: Array = []
var _slide_idx: int = 0
var _is_typing: bool = false
var _transitioning: bool = false
var _type_tween: Tween
var _current_words: PackedStringArray = PackedStringArray()


func _ready() -> void:
	_next_btn.pressed.connect(_on_next_pressed)
	_skip_btn.pressed.connect(_go_to_overworld)
	var data := _load_act_prologue(WorldState.current_act)
	if data.is_empty():
		call_deferred("_go_to_overworld")
		return
	_title_label.text = String(data.get("title", ""))
	var bg_path := String(data.get("backdrop", ""))
	if not bg_path.is_empty() and ResourceLoader.exists(bg_path):
		_backdrop.texture = load(bg_path) as Texture2D
	_slides = data.get("slides", []) as Array
	if _slides.is_empty():
		call_deferred("_go_to_overworld")
		return
	_fade_curtain(0.0, 0.5)
	_show_slide(0)


func _input(event: InputEvent) -> void:
	if _transitioning:
		return
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var code := (event as InputEventKey).keycode
		if code == KEY_ESCAPE:
			_go_to_overworld()
			get_viewport().set_input_as_handled()
		elif code == KEY_ENTER or code == KEY_KP_ENTER or code == KEY_SPACE:
			_on_next_pressed()
			get_viewport().set_input_as_handled()
	elif _is_typing and ((event is InputEventMouseButton and (event as InputEventMouseButton).pressed)
			or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed)):
		_finish_typing()
		get_viewport().set_input_as_handled()


func _load_act_prologue(act: int) -> Dictionary:
	if not FileAccess.file_exists(DATA_PATH):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	if not (parsed is Dictionary):
		return {}
	var entry: Variant = (parsed as Dictionary).get(str(act), {})
	return entry as Dictionary if entry is Dictionary else {}


func _show_slide(idx: int) -> void:
	_slide_idx = idx
	var slide: Dictionary = _slides[idx] as Dictionary
	_heading_label.text = String(slide.get("heading", ""))
	_page_label.text = "%d / %d" % [idx + 1, _slides.size()]
	_next_btn.text = "Iniciar Campanha" if idx == _slides.size() - 1 else "Continuar"
	_start_typing(String(slide.get("body", "")))


func _start_typing(body: String) -> void:
	if _type_tween != null and _type_tween.is_valid():
		_type_tween.kill()
	_current_words = body.split(" ", false)
	if _current_words.is_empty():
		_body_label.text = ""
		_is_typing = false
		return
	_is_typing = true
	_render_words(0.0)
	var total := float(_current_words.size())
	var dur := maxf((total + WORD_FADE_SPAN) / WORDS_PER_SEC, 0.35)
	_type_tween = create_tween()
	_type_tween.tween_method(_render_words, 0.0, total + WORD_FADE_SPAN, dur)
	_type_tween.finished.connect(func() -> void:
		_is_typing = false
		_render_words(total + WORD_FADE_SPAN))


func _render_words(progress: float) -> void:
	var parts: PackedStringArray = PackedStringArray()
	for i in _current_words.size():
		var alpha := clampf((progress - float(i)) / WORD_FADE_SPAN, 0.0, 1.0)
		var hex := "%02x" % clampi(int(round(alpha * 255.0)), 0, 255)
		parts.append("[color=#ffffff%s]%s[/color]" % [hex, _current_words[i]])
	_body_label.text = "[center]%s[/center]" % " ".join(parts)


func _finish_typing() -> void:
	if _type_tween != null and _type_tween.is_valid():
		_type_tween.kill()
	_is_typing = false
	_render_words(float(_current_words.size()) + WORD_FADE_SPAN)


func _on_next_pressed() -> void:
	if _transitioning:
		return
	if _is_typing:
		_finish_typing()
		return
	if _slide_idx + 1 < _slides.size():
		_show_slide(_slide_idx + 1)
	else:
		_go_to_overworld()


func _go_to_overworld() -> void:
	if _transitioning:
		return
	_transitioning = true
	var tw := _fade_curtain(1.0, 0.45)
	tw.finished.connect(func() -> void:
		get_tree().change_scene_to_file(OVERWORLD_PATH))


func _fade_curtain(target_alpha: float, duration: float) -> Tween:
	var tw := create_tween()
	tw.tween_property(_curtain, "color:a", target_alpha, duration)
	return tw
