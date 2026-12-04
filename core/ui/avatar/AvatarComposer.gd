class_name AvatarComposer
extends RefCounted
## Monta o avatar do protagonista em camadas a partir de uma seleção de AvatarOptions
## e devolve um ImageTexture 64×104 (pés em y = 101), pronto para Sprite3D ou TextureRect.

static var _cache: Dictionary = {}


static func compose(sel: Dictionary) -> ImageTexture:
	var s := AvatarOptions.sanitize(sel)
	var key := "%d-%d-%d-%d-%d-%d-%d" % [s["gender"], s["hair_style"], s["hair_color"], s["eye_color"], s["outfit"], s["outfit_color"], s["pose"]]
	if _cache.has(key):
		return _cache[key] as ImageTexture
	var tex := compose_image(s).to_texture()
	if _cache.size() > 64:
		_cache.clear()
	_cache[key] = tex
	return tex


static func compose_image(s: Dictionary) -> PixelCanvas:
	var rig := AvatarRig.build(int(s["gender"]), int(s["pose"]))
	var hair_style := int(s["hair_style"])
	var hair := AvatarOptions.HAIR_COLORS[int(s["hair_color"])]["color"] as Color
	var eyes := AvatarOptions.EYE_COLORS[int(s["eye_color"])]["color"] as Color
	var outfit := int(s["outfit"]) if int(s["outfit"]) < 3 else 0  # hanfu de jade: corte do artista marcial
	var cloth := AvatarOptions.OUTFIT_COLORS[int(s["outfit_color"])]["color"] as Color
	var c := PixelCanvas.new(AvatarRig.FRAME_W, AvatarRig.FRAME_H)
	AvatarHairPainter.paint_back(c, rig, hair_style, hair)
	AvatarOutfitPainter.paint_back(c, rig, outfit, cloth)
	AvatarBodyPainter.paint_legs(c, rig)
	AvatarBodyPainter.paint_torso(c, rig)
	AvatarOutfitPainter.paint_lower(c, rig, outfit, cloth)
	AvatarOutfitPainter.paint_torso(c, rig, outfit, cloth)
	AvatarBodyPainter.paint_head(c, rig, eyes, hair)
	AvatarHairPainter.paint_front(c, rig, hair_style, hair)
	AvatarBodyPainter.paint_planted_sword(c, rig)
	AvatarOutfitPainter.paint_sleeves(c, rig, outfit, cloth)
	AvatarBodyPainter.paint_hands(c, rig)
	c.outline(AvatarOptions.OUTLINE)
	return c


## Recorte do rosto (para o retrato ampliado na tela de criação).
static func face_region(sel: Dictionary) -> Rect2:
	var s := AvatarOptions.sanitize(sel)
	var rig := AvatarRig.build(int(s["gender"]), int(s["pose"]))
	var size := 22.0
	return Rect2(rig.cx - size * 0.5, rig.top - 5.0, size, size)
