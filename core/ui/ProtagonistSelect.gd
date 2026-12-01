class_name ProtagonistSelect
extends Control
## Criação do protagonista: gênero (masculino, feminino, andrógino), traje (4) e cabelo, olhos
## (verde/azul/castanho), cor do traje e postura de vitória. O cabelo oferecido depende do traje
## (AvatarOptions.PROFILES: 16 perfis com arte pintada limpa) e sua cor é fixa em Preto Corvo.
## A pré-visualização 2.5D (AvatarPreview25D) atualiza a cada escolha.
## Puramente estético: nenhuma opção altera atributos.

## Fundo da tela (arte do guerreiro solitário); sem o arquivo, fica a tempestade animada.
const BACKGROUND_PATH := "res://core/ui/art/backgrounds/protagonist_creation_bg.jpg"
const SWATCH_KEYS: Array[String] = ["hair_color", "eye_color", "outfit_color"]
const ROWS: Array[Dictionary] = [
	{"key": "gender", "label": "Gênero", "kind": "buttons"},
	{"key": "hair_style", "label": "Cabelo", "kind": "option"},
	{"key": "eye_color", "label": "Olhos", "kind": "swatches"},
	{"key": "outfit", "label": "Traje", "kind": "buttons"},
	{"key": "outfit_color", "label": "Cor do traje", "kind": "swatches"},
	{"key": "pose", "label": "Postura", "kind": "option"},
]

var _sel: Dictionary = AvatarOptions.default_selection()
var _controls: Dictionary = {}     # key → Array[Button] ou OptionButton
var _value_labels: Dictionary = {}  # key → Label com o nome da opção atual
var _option_maps: Dictionary = {}   # key de OptionButton → índices da tabela na ordem dos itens
var _texture: ImageTexture

@onready var _name_input: LineEdit = %NameInput
@onready var _grid: GridContainer = %OptionsGrid
@onready var _preview: AvatarPreview25D = %AvatarPreview
@onready var _portrait: TextureRect = %PortraitPreview


func _ready() -> void:
	_sel = AvatarOptions.constrain(_sel)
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
	if ResourceLoader.exists(BACKGROUND_PATH):
		%Backdrop.texture = load(BACKGROUND_PATH) as Texture2D
		%Backdrop.visible = true
		%BackdropBase.visible = true
		$StormBackdrop.visible = false
	_flatten(self)
	_refresh()


## Sem caixas: botões e campos planos, texto com contorno escuro para ler sobre a arte.
func _flatten(node: Node) -> void:
	for child: Node in node.get_children():
		if child is Button:
			(child as Button).flat = true
		elif child is LineEdit:
			(child as LineEdit).flat = true
		if child is Label or child is Button or child is LineEdit:
			(child as Control).add_theme_constant_override("outline_size", 4)
			(child as Control).add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.04, 0.9))
		_flatten(child)


## API pública (usada também pelos testes).
func set_choice(key: String, idx: int) -> void:
	if not _sel.has(key):
		return
	_sel[key] = clampi(idx, 0, AvatarOptions.table_for(key).size() - 1)
	_sel = AvatarOptions.constrain(_sel)  # cor do cabelo travada; trocar de traje ajusta o penteado
	_refresh()


## Nomes dos penteados oferecidos para o traje atual, na ordem do seletor.
func get_hair_option_names() -> Array[String]:
	var out: Array[String] = []
	for i: int in AvatarOptions.hair_indices_for(int(_sel["outfit"])):
		out.append(String(AvatarOptions.HAIR_STYLES[i]["name"]))
	return out


func get_selection() -> Dictionary:
	return _sel.duplicate()


func get_preview_texture() -> ImageTexture:
	return _texture


func randomize_selection() -> void:
	for key: String in _sel.keys():
		_sel[key] = randi() % AvatarOptions.table_for(key).size()
	var hairs := AvatarOptions.hair_indices_for(int(_sel["outfit"]))  # sorteia entre os oferecidos
	_sel["hair_style"] = hairs[randi() % hairs.size()]
	_sel = AvatarOptions.constrain(_sel)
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
			# itens preenchidos em _refresh (o cabelo muda com o traje)
			opt.item_selected.connect(func(i: int) -> void:
				set_choice(key, int((_option_maps[key] as Array)[i])))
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
				var col := (table[i] as Dictionary)["color"] as Color
				b.set_meta("icon_on", _swatch_icon(col, true))
				b.set_meta("icon_off", _swatch_icon(col, false))
				b.pressed.connect(set_choice.bind(key, i))
				box.add_child(b)
				sws.append(b)
			var val := Label.new()
			val.add_theme_font_size_override("font_size", 8)
			val.modulate = Color(0.85, 0.82, 0.72)
			box.add_child(val)
			_value_labels[key] = val
			_controls[key] = sws


## Pastilha de cor sem moldura; a selecionada ganha um anel dourado de 1 px.
func _swatch_icon(col: Color, selected: bool) -> Texture2D:
	var img := Image.create(14, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.92, 0.78, 0.36) if selected else Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(1, 1, 12, 10), col)
	return ImageTexture.create_from_image(img)


## Índices da tabela que o seletor oferece (cabelo: só os penteados do traje atual).
func _option_indices(key: String) -> Array[int]:
	if key == "hair_style":
		return AvatarOptions.hair_indices_for(int(_sel["outfit"]))
	var out: Array[int] = []
	for i: int in AvatarOptions.table_for(key).size():
		out.append(i)
	return out


func _refresh() -> void:
	for key: String in _controls.keys():
		var ctrl: Variant = _controls[key]
		var idx := int(_sel[key])
		if ctrl is OptionButton:
			var opt := ctrl as OptionButton
			var indices := _option_indices(key)
			if _option_maps.get(key) != indices:
				_option_maps[key] = indices
				opt.clear()
				var table := AvatarOptions.table_for(key)
				for i: int in indices:
					var entry: Variant = table[i]
					opt.add_item(String(entry) if entry is String else String((entry as Dictionary)["name"]))
			opt.select(indices.find(idx))
		else:
			var btns: Array = ctrl as Array
			for i: int in btns.size():
				var b := btns[i] as Button
				var on := i == idx
				b.set_pressed_no_signal(on)
				if key in SWATCH_KEYS:
					b.icon = b.get_meta("icon_on" if on else "icon_off") as Texture2D
				else:
					b.modulate = Color(1.0, 0.88, 0.45) if on else Color(0.7, 0.7, 0.76)
	for key: String in _value_labels.keys():
		var entry: Dictionary = AvatarOptions.table_for(key)[int(_sel[key])]
		(_value_labels[key] as Label).text = String(entry["name"])
	_texture = AvatarComposer.compose(_sel)
	var poses_path := AvatarOptions.art_path(_sel, "poses")
	if poses_path.is_empty():
		_preview.set_avatar(_texture)
		_preview.set_hair_tint(Color(0, 0, 0, 0))
		HairTint.apply_2d(_portrait, null, Color(0, 0, 0, 0))
		var face := AtlasTexture.new()
		face.atlas = _texture
		face.region = AvatarComposer.face_region(_sel)
		_portrait.texture = face
		return
	# Arte pintada: quadro 0 (parado) da tira de poses, 256 px com pés em y=244.
	_preview.set_avatar(load(poses_path) as Texture2D, 244.0, 214.0, Rect2(0, 0, 256, 256))
	_portrait.texture = load(AvatarOptions.art_path(_sel, "bust")) as Texture2D
	var hair := AvatarOptions.HAIR_COLORS[int(_sel["hair_color"])]["color"] as Color
	_preview.set_hair_tint(hair)
	HairTint.apply_2d(_portrait, _portrait.texture, hair)


## Textura mostrada no palco 2.5D (arte pintada ou avatar procedural).
func get_stage_texture() -> Texture2D:
	var p := AvatarOptions.art_path(_sel, "poses")
	return (load(p) as Texture2D) if not p.is_empty() else _texture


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
