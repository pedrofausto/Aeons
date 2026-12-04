class_name MapNode
extends Node2D
## Nó capturável do mapa com sprite pixel-art arquitetural (ou fallback vetorial) e indicador de facção.

const BASE_RADIUS: float = 17.0
const BASE_HIT_RADIUS: float = 22.0

var data: MapNodeData
var faction: String = "neutral"
var world_scale: float = 1.0
var _label: Label
var _sprite: Sprite2D
var targeted: bool = false   # mira do teclado (SquadCommander)


func setup(p_data: MapNodeData, p_faction: String) -> void:
	data = p_data
	position = data.map_position
	var era: EraConfig = WorldState.era_config
	world_scale = 2.0 if (era != null and era.map_canvas_size.x > 1000.0) else 1.0
	var rad: float = BASE_RADIUS * world_scale
	if data.map_icon != null:
		_sprite = Sprite2D.new()
		_sprite.texture = data.map_icon
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.scale = Vector2(world_scale, world_scale)
		_sprite.position = Vector2(0.0, -4.0 * world_scale)
		add_child(_sprite)
	_label = Label.new()
	_label.text = data.display_name
	_label.add_theme_font_size_override("font_size", int(9 * world_scale))
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", int(3 * world_scale))
	add_child(_label)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var lbl_w: float = 180.0 * world_scale
	var lbl_h: float = 14.0 * world_scale
	_label.size = Vector2(lbl_w, lbl_h)
	match data.label_side:
		"above": _label.position = Vector2(-lbl_w * 0.5, -rad - 17.0 * world_scale)
		"left":
			_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			_label.position = Vector2(-rad - lbl_w - 3.0 * world_scale, -7.0 * world_scale)
		"right":
			_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			_label.position = Vector2(rad + 3.0 * world_scale, -7.0 * world_scale)
		_: _label.position = Vector2(-lbl_w * 0.5, rad + 3.0 * world_scale)
	set_faction(p_faction)


func set_faction(p_faction: String) -> void:
	faction = p_faction
	queue_redraw()


func set_targeted(value: bool) -> void:
	targeted = value
	queue_redraw()


func contains_point(world_point: Vector2) -> bool:
	return world_point.distance_to(position) <= BASE_HIT_RADIUS * world_scale


func _draw() -> void:
	if data == null:
		return
	var era: EraConfig = WorldState.era_config
	var color: Color = era.color_for_faction(faction) if era else Color.GRAY
	var s: float = world_scale
	var rad: float = BASE_RADIUS * s
	if targeted:
		draw_arc(Vector2.ZERO, rad + 6.0 * s, 0.0, TAU, 32, Color(1.0, 0.9, 0.35), 2.5 * s)
	if _sprite != null:
		draw_circle(Vector2(0.0, 9.0 * s), 12.0 * s, Color(0, 0, 0, 0.38))
		draw_arc(Vector2(0.0, 9.0 * s), 12.0 * s, 0.0, TAU, 24, color, 1.5 * s)
		draw_circle(Vector2(13.0 * s, 8.0 * s), 4.5 * s, color)
		draw_arc(Vector2(13.0 * s, 8.0 * s), 4.5 * s, 0.0, TAU, 12, Color.BLACK, 1.0 * s)
		return
	draw_circle(Vector2.ZERO, rad + 2.0 * s, Color(0, 0, 0, 0.55))
	draw_circle(Vector2.ZERO, rad, color.darkened(0.45))
	draw_arc(Vector2.ZERO, rad, 0.0, TAU, 32, color, 2.0 * s)
	draw_circle(Vector2.ZERO, 6.0 * s, color)
