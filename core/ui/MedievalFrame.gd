class_name MedievalFrame
extends Control
## Moldura leve de aspecto medieval desenhada por código: filete duplo em bronze,
## losangos nos cantos e, opcionalmente, um divisor vertical com remate em losango.
## Fica por cima do conteúdo (mouse ignorado) e se adapta a qualquer tamanho.

@export var line_color: Color = Color(0.70, 0.55, 0.30, 0.85)
@export var inner_color: Color = Color(0.70, 0.55, 0.30, 0.35)
@export var inset: float = 3.0
@export var divider_x: float = -1.0  ## posição do divisor vertical (px); < 0 = sem divisor


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r.grow(-1.0), line_color, false, 1.0)
	draw_rect(r.grow(-inset - 1.0), inner_color, false, 1.0)
	for corner: Vector2 in [Vector2(0, 0), Vector2(size.x, 0), Vector2(0, size.y), size]:
		var c := corner + Vector2(signf(size.x * 0.5 - corner.x), signf(size.y * 0.5 - corner.y)) * (inset + 1.0)
		_diamond(c, 3.5)
	if divider_x > 0.0:
		var top := inset + 10.0
		var bottom := size.y - inset - 10.0
		draw_line(Vector2(divider_x, top), Vector2(divider_x, bottom), inner_color, 1.0)
		_diamond(Vector2(divider_x, top), 2.5)
		_diamond(Vector2(divider_x, bottom), 2.5)
		_diamond(Vector2(divider_x, (top + bottom) * 0.5), 2.0)


func _diamond(center: Vector2, radius: float) -> void:
	var pts := PackedVector2Array([
		center + Vector2(0, -radius), center + Vector2(radius, 0),
		center + Vector2(0, radius), center + Vector2(-radius, 0),
	])
	draw_colored_polygon(pts, line_color)
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.12, 0.09, 0.05, 0.9), 1.0)
