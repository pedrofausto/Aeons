class_name AvatarPreview25D
extends SubViewportContainer
## Mini-palco 2.5D da criação de personagem: o mesmo estilo da Arena Plana
## (piso 3D plano de pedra, sprite 2D em billboard cilíndrico, sombra no chão,
## câmera rotacionável com Q / E ou arrastando o mouse).

const ANGLE_STEP_DEG: float = 45.0
const SPRITE_HEIGHT_M: float = 1.7
const FLOOR_TEX: String = "res://eras/act_01_tianxu/art/battle_25d/props/stone_floor_tiles.png"
const FLOOR_NORMAL: String = "res://eras/act_01_tianxu/art/battle_25d/props/stone_floor_tiles_n.png"

var _viewport: SubViewport
var _pivot: Node3D
var _sprite: Sprite3D
var _yaw_deg: float = 20.0
var _dragging: bool = false
var _time: float = 0.0


func _ready() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	_viewport.msaa_3d = Viewport.MSAA_DISABLED
	add_child(_viewport)
	_build_world()
	_build_floor()
	_build_sprite()
	_build_camera()


## sole_y = linha dos pés no quadro; figure_h = altura do corpo em px (padrão: avatar procedural).
## region (opcional) recorta um quadro de uma tira de poses.
func set_avatar(tex: Texture2D, sole_y: float = AvatarRig.SOLE_Y, figure_h: float = AvatarRig.SOLE_Y - 4.0,
		region: Rect2 = Rect2()) -> void:
	if _sprite == null:
		return
	_sprite.texture = tex
	_sprite.region_enabled = region.has_area()
	_sprite.region_rect = region
	var h: float = region.size.y if region.has_area() else tex.get_size().y
	_sprite.pixel_size = SPRITE_HEIGHT_M / figure_h
	# Pés (linha sole_y do quadro) exatamente sobre o piso y = 0.
	_sprite.position.y = (h * 0.5 - sole_y) * -_sprite.pixel_size


## Recolore o cabelo da arte pintada (HairTint); alfa 0 remove.
func set_hair_tint(color: Color) -> void:
	HairTint.apply_3d(_sprite, color)


func rotate_camera(step_dir: int) -> void:
	_yaw_deg += float(step_dir) * ANGLE_STEP_DEG
	if _pivot == null:
		return
	var tw := create_tween()
	tw.tween_property(_pivot, "rotation_degrees:y", _yaw_deg, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func get_yaw_deg() -> float:
	return _yaw_deg


func _process(delta: float) -> void:
	if _sprite == null:
		return
	_time += delta
	# Respiração sutil (escala vertical ±0,8%).
	_sprite.scale = Vector3(1.0, 1.0 + sin(_time * 2.2) * 0.008, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key := (event as InputEventKey).keycode
		if key == KEY_Q:
			rotate_camera(-1)
			get_viewport().set_input_as_handled()
		elif key == KEY_E:
			rotate_camera(1)
			get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_dragging = (event as InputEventMouseButton).pressed
	elif event is InputEventMouseMotion and _dragging and _pivot != null:
		_yaw_deg += (event as InputEventMouseMotion).relative.x * 0.6
		_pivot.rotation_degrees.y = _yaw_deg


func _build_world() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.58, 0.55, 0.62)
	e.ambient_light_energy = 0.9
	env.environment = e
	_viewport.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, 30.0, 0.0)
	sun.light_energy = 0.9
	_viewport.add_child(sun)


func _build_floor() -> void:
	var disc := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.05
	cyl.bottom_radius = 1.12
	cyl.height = 0.16
	cyl.radial_segments = 24
	disc.mesh = cyl
	disc.position.y = -0.08
	var mat := StandardMaterial3D.new()
	if ResourceLoader.exists(FLOOR_TEX):
		mat.albedo_texture = load(FLOOR_TEX) as Texture2D
		if ResourceLoader.exists(FLOOR_NORMAL):
			mat.normal_enabled = true
			mat.normal_texture = load(FLOOR_NORMAL) as Texture2D
		mat.uv1_scale = Vector3(0.8, 0.8, 1.0)
	else:
		mat.albedo_color = Color(0.32, 0.30, 0.28)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	disc.material_override = mat
	_viewport.add_child(disc)
	var shadow := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.9, 0.5)
	shadow.mesh = quad
	shadow.rotation_degrees.x = -90.0
	shadow.position.y = 0.012
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.0, 0.0, 0.0, 0.45)
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.material_override = smat
	_viewport.add_child(shadow)


func _build_sprite() -> void:
	_sprite = Sprite3D.new()
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.shaded = false
	_viewport.add_child(_sprite)


func _build_camera() -> void:
	_pivot = Node3D.new()
	_pivot.position = Vector3(0.0, 0.85, 0.0)
	_pivot.rotation_degrees = Vector3(-22.0, _yaw_deg, 0.0)
	_viewport.add_child(_pivot)
	var cam := Camera3D.new()
	cam.fov = 32.0
	cam.position = Vector3(0.0, 0.0, 4.6)
	_pivot.add_child(cam)
	cam.current = true
