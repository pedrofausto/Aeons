class_name MapCamera
extends Camera2D
## Câmera panorâmica 2D para mapas estendidos (pan com mouse/toque/teclado, zoom e limites).

const DRAG_THRESHOLD: float = 8.0
const KEY_PAN_SPEED: float = 900.0
const MIN_ZOOM_FLOOR: float = 0.1
const MAX_ZOOM: float = 1.5
const ZOOM_STEP: float = 1.2

var map_size: Vector2 = Vector2(640, 360)
var _min_zoom: float = 0.25
var _pan_active: bool = false
var _dragging: bool = false
var _drag_distance: float = 0.0
var _touches: Dictionary = {}
var _prev_pinch_dist: float = 0.0


func setup(p_map_size: Vector2, focus_point: Vector2) -> void:
	map_size = p_map_size if p_map_size.x > 0.0 and p_map_size.y > 0.0 else Vector2(640, 360)
	limit_left = 0
	limit_top = 0
	limit_right = int(map_size.x)
	limit_bottom = int(map_size.y)
	_recompute_min_zoom()
	var start_zoom: float = 0.48 if map_size.x > 1000.0 else 1.0
	var z: float = clampf(start_zoom, _min_zoom, MAX_ZOOM)
	zoom = Vector2(z, z)
	focus_world(focus_point)
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_resized):
		vp.size_changed.connect(_on_viewport_resized)


func _on_viewport_resized() -> void:
	_recompute_min_zoom()
	var z: float = clampf(zoom.x, _min_zoom, MAX_ZOOM)
	zoom = Vector2(z, z)
	_clamp_position()


func _recompute_min_zoom() -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		_min_zoom = 0.25
		return
	_min_zoom = maxf(MIN_ZOOM_FLOOR, maxf(vp_size.x / map_size.x, vp_size.y / map_size.y))


func _process(delta: float) -> void:
	if not enabled:
		return
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.y += 1.0
	if dir != Vector2.ZERO:
		position += dir.normalized() * (KEY_PAN_SPEED / maxf(zoom.x, 0.1)) * delta
		_clamp_position()


## Processa eventos de câmera; retorna true se consumiu o evento (scroll/pinça).
func handle_input(event: InputEvent) -> bool:
	if not enabled:
		return false
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_zoom_at_screen_pos(ZOOM_STEP, mb.position)
			return true
		if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_zoom_at_screen_pos(1.0 / ZOOM_STEP, mb.position)
			return true
		if mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
			if mb.pressed:
				_pan_active = true
				_dragging = false
				_drag_distance = 0.0
			else:
				_pan_active = false
	elif event is InputEventMouseMotion and _pan_active:
		var mm := event as InputEventMouseMotion
		_drag_distance += mm.relative.length()
		if _drag_distance >= DRAG_THRESHOLD:
			_dragging = true
			position -= mm.relative / maxf(zoom.x, 0.1)
			_clamp_position()
			return true
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_touches[st.index] = st.position
			if _touches.size() == 1:
				_dragging = false
				_drag_distance = 0.0
			elif _touches.size() == 2:
				_prev_pinch_dist = _pinch_distance()
		else:
			_touches.erase(st.index)
			_prev_pinch_dist = 0.0
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		_touches[sd.index] = sd.position
		if _touches.size() == 2:
			var dist: float = _pinch_distance()
			if _prev_pinch_dist > 1.0 and dist > 1.0:
				_zoom_at_screen_pos(dist / _prev_pinch_dist, _pinch_center())
			_prev_pinch_dist = dist
			_dragging = true
			return true
		if _touches.size() == 1:
			_drag_distance += sd.relative.length()
			if _drag_distance >= DRAG_THRESHOLD:
				_dragging = true
				position -= sd.relative / maxf(zoom.x, 0.1)
				_clamp_position()
				return true
	return false


func was_dragging() -> bool:
	var dragged: bool = _dragging
	_dragging = false
	_drag_distance = 0.0
	return dragged


func zoom_in() -> void:
	_zoom_at_screen_pos(ZOOM_STEP, get_viewport_rect().size * 0.5)


func zoom_out() -> void:
	_zoom_at_screen_pos(1.0 / ZOOM_STEP, get_viewport_rect().size * 0.5)


func focus_world(world_pos: Vector2) -> void:
	position = world_pos
	_clamp_position()


func screen_to_world(screen_pos: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * screen_pos


func _zoom_at_screen_pos(factor: float, screen_pos: Vector2) -> void:
	var before: Vector2 = screen_to_world(screen_pos)
	var next_z: float = clampf(zoom.x * factor, _min_zoom, MAX_ZOOM)
	zoom = Vector2(next_z, next_z)
	var after: Vector2 = screen_to_world(screen_pos)
	position += before - after
	_clamp_position()


func _clamp_position() -> void:
	var half_view: Vector2 = (get_viewport_rect().size * 0.5) / maxf(zoom.x, 0.01)
	if half_view.x * 2.0 >= map_size.x:
		position.x = map_size.x * 0.5
	else:
		position.x = clampf(position.x, half_view.x, map_size.x - half_view.x)
	if half_view.y * 2.0 >= map_size.y:
		position.y = map_size.y * 0.5
	else:
		position.y = clampf(position.y, half_view.y, map_size.y - half_view.y)


func _pinch_distance() -> float:
	var pts: Array = _touches.values()
	return (pts[0] as Vector2).distance_to(pts[1] as Vector2) if pts.size() >= 2 else 0.0


func _pinch_center() -> Vector2:
	var pts: Array = _touches.values()
	return ((pts[0] as Vector2) + (pts[1] as Vector2)) * 0.5 if pts.size() >= 2 else Vector2.ZERO
