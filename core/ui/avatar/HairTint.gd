class_name HairTint
extends RefCounted
## Recolore o cabelo da arte pintada do protagonista usando a máscara gerada por
## tools/protagonist_art/build_hair_masks.py (<arte>_hairmask.png ao lado da textura):
## R = é cabelo · G = sombreado relativo. Cor final = cor escolhida × G × 2 (mantém luz e sombra).
## Cor com alfa 0 = sem recoloração (remove o material).

const CANVAS_CODE := """
shader_type canvas_item;
uniform sampler2D hair_mask : filter_nearest;
uniform vec4 hair_color;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec4 m = texture(hair_mask, UV);
	if (m.r > 0.5) {
		c.rgb = clamp(hair_color.rgb * m.g * 2.0, 0.0, 1.0);
	}
	COLOR = c * COLOR;
}
"""

## Sprite3D com material próprio: refaz o billboard Y-fixo, o corte de alfa e o modulate.
const SPATIAL_CODE := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D sprite_tex : source_color, filter_nearest;
uniform sampler2D hair_mask : filter_nearest;
uniform vec4 hair_color : source_color;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		vec4(normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz)), 0.0),
		vec4(0.0, 1.0, 0.0, 0.0),
		vec4(normalize(cross(INV_VIEW_MATRIX[0].xyz, vec3(0.0, 1.0, 0.0))), 0.0),
		MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
		vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
		vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
		vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
		vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}
void fragment() {
	vec4 c = texture(sprite_tex, UV);
	vec4 m = texture(hair_mask, UV);
	if (m.r > 0.5) {
		c.rgb = clamp(hair_color.rgb * m.g * 2.0, 0.0, 1.0);
	}
	c *= COLOR;
	ALBEDO = c.rgb;
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
"""

static var _canvas_shader: Shader
static var _spatial_shader: Shader


## Caminho da máscara de uma textura (AtlasTexture usa o atlas). "" se não houver.
static func mask_path(tex: Texture2D) -> String:
	var base: Texture2D = (tex as AtlasTexture).atlas if tex is AtlasTexture else tex
	if base == null or base.resource_path.is_empty():
		return ""
	var path := base.resource_path.get_basename() + "_hairmask.png"
	return path if ResourceLoader.exists(path) else ""


static func has_mask(tex: Texture2D) -> bool:
	return not mask_path(tex).is_empty()


## TextureRect / Sprite2D.
static func apply_2d(item: CanvasItem, tex: Texture2D, color: Color) -> void:
	if item == null:
		return
	var path := mask_path(tex)
	if color.a <= 0.0 or path.is_empty():
		item.material = null
		return
	if _canvas_shader == null:
		_canvas_shader = Shader.new()
		_canvas_shader.code = CANVAS_CODE
	var mat := ShaderMaterial.new()
	mat.shader = _canvas_shader
	mat.set_shader_parameter("hair_mask", load(path))
	mat.set_shader_parameter("hair_color", color)
	item.material = mat


## Sprite3D (billboard Y-fixo, como em BattleUnit3D e AvatarPreview25D).
static func apply_3d(sprite: Sprite3D, color: Color) -> void:
	if sprite == null:
		return
	var tex := sprite.texture
	var path := mask_path(tex)
	if color.a <= 0.0 or path.is_empty():
		sprite.material_override = null
		return
	if _spatial_shader == null:
		_spatial_shader = Shader.new()
		_spatial_shader.code = SPATIAL_CODE
	var mat := ShaderMaterial.new()
	mat.shader = _spatial_shader
	mat.set_shader_parameter("sprite_tex", (tex as AtlasTexture).atlas if tex is AtlasTexture else tex)
	mat.set_shader_parameter("hair_mask", load(path))
	mat.set_shader_parameter("hair_color", color)
	sprite.material_override = mat
