class_name ProtagonistSelect
extends Control
## Criação do protagonista: gênero (masculino, feminino, andrógino), cabelo (7 estilos),
## cor do cabelo, olhos (verde/azul/castanho), traje (3) e sua cor, e postura de vitória.
## A pré-visualização 2.5D (AvatarPreview25D) atualiza a cada escolha.
## Puramente estético: nenhuma opção altera atributos.

const SWATCH_KEYS: Array[String] = ["hair_color", "eye_color", "outfit_color"]
const ROWS: Array[Dictionary] = [
	{"key": "gender", "label": "Gênero", "kind": "buttons"},
	{"key": "hair_style", "label": "Cabelo", "kind": "option"},
	{"key": "hair_color", "label": "Cor do cabelo", "kind": "swatches"},
	{"key": "eye_color", "label": "Olhos", "kind": "swatches"},
	{"key": "outfit", "label": "Traje", "kind": "buttons"},
	{"key": "outfit_color", "label": "Cor do traje", "kind": "swatches"},
	{"key": "pose", "label": "Postura", "kind": "option"},
]

var _sel: Dictionary = AvatarOptions.default_selection()
var _controls: Dictionary = {}     # key → Array[Button] ou OptionButton
var _value_labels: Dictionary = {}  # key → Label com o nome da opção atual
var _texture: ImageTexture

@onready var _name_input: LineEdit = %NameInput
@onready var _grid: GridContainer = %OptionsGrid
@onready var _preview: AvatarPreview25D = %AvatarPreview
@onready var _portrait: TextureRect = %PortraitPreview


func _ready() -> void:
	if not EssenceState.protagonist_profile.is_empty():
		_sel = AvatarOptions.from_profile(EssenceState.protagonist_profile)
		_name_input.text = String(EssenceState.protagonist_profile.get("name", _name_input.text))
	for row: Dictionary in ROWS:
		_build_row(String(row["key"]), String(row["label"]), String(row["kind"]))
	%RotateLeft.pressed.connect(func() -> void: _preview.rotate_camera(-1))
	%RotateRight.pressed.connect(func() -> void: _preview.rotate_camera(1))
	%RandomButton.pressed.connect(randomize_selection)
	%BackButton.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://core/ui/TitleScreen.tscn"))
	%StartButton.pressed.connect(_on_start_pressed)
	_refresh()


## API pública (usada também pelos testes).
func set_choice(key: String, idx: int) -> void:
	if not _sel.has(key):
		return
	_sel[key] = clampi(idx, 0, AvatarOptions.table_for(key).size() - 1)
	_refresh()


func get_selection() -> Dictionary:
	return _sel.duplicate()


func get_preview_texture() -> ImageTexture:
	return _texture


func randomize_selection() -> void:
	for key: String in _sel.keys():
		_sel[key] = randi() % AvatarOptions.table_for(key).size()
	_refresh()


func _build_row(key: String, label_text: String, kind: String) -> void:
	var lbl := Label.new()
	lbl.text = label_text
	lbl.add_theme_font_size_override("font_size", 9)
	lbl.custom_minimum_size = Vector2(70, 0)
	_grid.add_child(lbl)
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_child(box)
	var table := AvatarOptions.table_for(key)
	match kind:
		"option":
			var opt := OptionButton.new()
			opt.add_theme_font_size_override("font_size", 9)
			opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			for entry: Variant in table:
				opt.add_item(String(entry) if entry is String else String((entry as Dictionary)["name"]))
			opt.item_selected.connect(func(i: int) -> void: set_choice(key, i))
			box.add_child(opt)
			_controls[key] = opt
		"buttons":
			var btns: Array[Button] = []
			for i: int in table.size():
				var b := Button.new()
				b.text = String((table[i] as Dictionary)["name"])
				b.add_theme_font_size_override("font_size", 8)
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				b.toggle_mode = true
				b.pressed.connect(set_choice.bind(key, i))
				box.add_child(b)
				btns.append(b)
			_controls[key] = btns
		"swatches":
			var sws: Array[Button] = []
			for i: int in table.size():
				var b := Button.new()
				b.custom_minimum_size = Vector2(20, 16)
				b.toggle_mode = true
				b.tooltip_text = String((table[i] as Dictionary)["name"])
				b.icon = _swatch_icon((table[i] as Dictionary)["color"] as Color)
				b.pressed.connect(set_choice.bind(key, i))
				box.add_child(b)
				sws.append(b)
			var val := Label.new()
			val.add_theme_font_size_override("font_size", 8)
			val.modulate = Color(0.85, 0.82, 0.72)
			box.add_child(val)
			_value_labels[key] = val
			_controls[key] = sws


func _swatch_icon(col: Color) -> Texture2D:
	var img := Image.create(12, 10, false, Image.FORMAT_RGBA8)
	img.fill(col)
	for x: int in 12:
		img.set_pixel(x, 0, col.lightened(0.3))
		img.set_pixel(x, 9, col.darkened(0.4))
	return ImageTexture.create_from_image(img)


func _refresh() -> void:
	for key: String in _controls.keys():
		var ctrl: Variant = _controls[key]
		var idx := int(_sel[key])
		if ctrl is OptionButton:
			(ctrl as OptionButton).select(idx)
		else:
			var btns: Array = ctrl as Array
			for i: int in btns.size():
				var b := btns[i] as Button
				var on := i == idx
				b.set_pressed_no_signal(on)
				if not (key in SWATCH_KEYS):
					b.modulate = Color(1.0, 0.88, 0.45) if on else Color(0.7, 0.7, 0.76)
	for key: String in _value_labels.keys():
		var entry: Dictionary = AvatarOptions.table_for(key)[int(_sel[key])]
		(_value_labels[key] as Label).text = String(entry["name"])
	_texture = AvatarComposer.compose(_sel)
	_preview.set_avatar(_texture)
	var face := AtlasTexture.new()
	face.atlas = _texture
	face.region = AvatarComposer.face_region(_sel)
	_portrait.texture = face


func _on_start_pressed() -> void:
	var chosen_name := _name_input.text.strip_edges()
	if chosen_name.is_empty():
		chosen_name = "Shen Yue"
	EssenceState.protagonist_profile = AvatarOptions.to_profile(chosen_name, _sel)
	if WorldState.era_config == null:
		WorldState.reset_visible(1)
		var start_era: String = ProjectSettings.get_setting(WorldState.START_ERA_SETTING, "res://eras/act_01_tianxu/EraConfig_Act01.tres")
		WorldState.load_era(start_era)
	get_tree().change_scene_to_file("res://core/overworld/OverworldMap.tscn")
