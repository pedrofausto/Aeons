extends Control
## Seta vetorial estilo RPG clássico desenhada via _draw() (sem dependência de glifos de fonte).


func _init() -> void:
	custom_minimum_size = Vector2(14, 16)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var pts := PackedVector2Array([
		Vector2(2.0, 2.0),
		Vector2(11.0, 7.0),
		Vector2(2.0, 12.0),
		Vector2(4.5, 7.0),
	])
	draw_colored_polygon(pts, Color(1.0, 0.98, 0.88, 1.0))
	var loop := PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]])
	draw_polyline(loop, Color(0.95, 0.82, 0.35, 0.95), 1.2, true)
