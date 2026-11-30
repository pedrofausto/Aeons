class_name DialoguePortraitStage
extends Control
## Palco de retratos de diálogo (Spec_Retratos_Dialogo_HD_Ogre_Battle §2.2): 2 slots
## simétricos ancorados logo acima da caixa do Dialogic. O falante ativo fica claro e
## avança 4 px rumo ao centro; o ouvinte escurece. Folhas 4×1 são fatiadas por expressão.
## Sinal das timelines: [signal arg="portrait|slot=left|id=aimeric|expr=resolve"].

const PREFIX := "portrait|"
const EXPRESSIONS: Array[String] = ["neutral", "stern", "sorrow", "resolve"]
const DIM := Color(0.55, 0.55, 0.60, 1.0)
const MAX_HEIGHT := 150.0
const SIDE_MARGIN := 24.0

var _slots: Dictionary = {}  # "left"/"right" → TextureRect
var _active: String = ""
var _base_y: float = 282.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for slot: String in ["left", "right"]:
		var rect := TextureRect.new()
		rect.name = slot.capitalize() + "Slot"
		rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		rect.flip_h = slot == "right"  # retratos olham à direita; o slot direito espelha
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rect.visible = false
		add_child(rect)
		_slots[slot] = rect

## Base dos retratos = topo da caixa de diálogo da era (resolução lógica 640×360).
func configure(era: EraConfig) -> void:
	if era != null:
		_base_y = 360.0 - float(era.dialogue_box_margin_bottom) - era.dialogue_box_size.y

## Protagonista à esquerda e guardião/NPC do local à direita (quando houver retrato).
func setup_defaults(era: EraConfig, node_data: MapNodeData) -> void:
	configure(era)
	var leader: UnitInstance = WorldState.player_squads[0].get_leader() if not WorldState.player_squads.is_empty() else null
	var hero := resolve_portrait("protagonist", era)  # retrato HD do protagonista do ato
	if hero == null and leader != null and leader.class_data != null:
		hero = leader.class_data.get_dialogue_portrait()
	show_portrait("left", hero)
	if node_data != null:
		show_portrait("right", node_data.location_npc_portrait)
	set_active("left" if get_portrait("right") == null else "right")

func show_portrait(slot: String, tex: Texture2D, expr: String = "neutral") -> void:
	var rect := _slots.get(slot) as TextureRect
	if rect == null:
		return
	rect.texture = _slice(tex, expr)
	rect.visible = rect.texture != null
	if rect.visible:
		var src: Vector2 = rect.texture.get_size()
		rect.size = src * minf(1.0, MAX_HEIGHT / maxf(src.y, 1.0))
		_apply_highlight(false)

func get_portrait(slot: String) -> Texture2D:
	var rect := _slots.get(slot) as TextureRect
	return rect.texture if rect != null and rect.visible else null

func set_active(slot: String) -> void:
	_active = slot
	_apply_highlight(true)

func get_active() -> String:
	return _active

## Trata um sinal "portrait|..." da timeline. Devolve true se o sinal era de retrato.
func handle_signal(argument: String, era: EraConfig) -> bool:
	if not argument.begins_with(PREFIX):
		return false
	var args := InterludeController.parse_effects("effect|" + argument.substr(PREFIX.length()))
	var slot: String = String(args.get("slot", "right"))
	if args.has("id"):
		show_portrait(slot, resolve_portrait(String(args["id"]), era), String(args.get("expr", "neutral")))
	set_active(slot)
	return true

## id → retrato: EraConfig.dialogue_portraits, depois class_id de uma classe da era.
static func resolve_portrait(id: String, era: EraConfig) -> Texture2D:
	if era == null or id.is_empty():
		return null
	if era.dialogue_portraits.has(id):
		return era.dialogue_portraits[id] as Texture2D
	for cls: UnitClassData in era.unit_classes:
		if String(cls.class_id) == id:
			return cls.get_dialogue_portrait()
	return null

func _slice(tex: Texture2D, expr: String) -> Texture2D:
	if tex == null or tex.get_width() < tex.get_height() * 4:
		return tex
	var frame_w: int = tex.get_width() / 4
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = Rect2(maxi(EXPRESSIONS.find(expr), 0) * frame_w, 0, frame_w, tex.get_height())
	return atlas

func _apply_highlight(animate: bool) -> void:
	for slot: String in _slots.keys():
		var rect := _slots[slot] as TextureRect
		if not rect.visible:
			continue
		var on := float(slot == _active)
		var home_x: float = SIDE_MARGIN if slot == "left" else 640.0 - SIDE_MARGIN - rect.size.x
		var target := Vector2(home_x + (4.0 if slot == "left" else -4.0) * on, _base_y - rect.size.y - 2.0 * on)
		var tint: Color = Color.WHITE if on > 0.0 else DIM
		if not animate or not is_inside_tree():
			rect.position = target; rect.modulate = tint
			continue
		var tw := create_tween().set_parallel(true).set_ease(Tween.EASE_OUT)
		tw.tween_property(rect, "position", target, 0.15)
		tw.tween_property(rect, "modulate", tint, 0.15)
