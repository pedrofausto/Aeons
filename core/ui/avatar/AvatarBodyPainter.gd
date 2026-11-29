class_name AvatarBodyPainter
extends RefCounted
## Corpo nu-base do avatar (pele, rosto, olhos, mãos) e a espada da postura 0.
## Sem diferença de atributos entre gêneros — apenas silhueta.


static func paint_legs(c: PixelCanvas, r: AvatarRig) -> void:
	for y: int in range(int(r.crotch_y) - 1, int(r.ankle_y) + 1):
		var leg := r.leg_at(y)
		c.span(y, leg[0], leg[2], AvatarOptions.SKIN)
		c.span(y, leg[1], leg[2], AvatarOptions.SKIN)


static func paint_torso(c: PixelCanvas, r: AvatarRig) -> void:
	for y: int in range(int(r.chin) - 1, int(r.shoulder_y) + 1):
		c.span(y, r.cx, r.neck, AvatarOptions.SKIN)
	for y: int in range(int(r.shoulder_y), int(r.crotch_y) + 1):
		c.span(y, r.cx, r.torso_half(y), AvatarOptions.SKIN)


static func paint_head(c: PixelCanvas, r: AvatarRig, eye_color: Color, hair_color: Color) -> void:
	var skin := AvatarOptions.SKIN
	var cx := int(r.cx)
	c.ellipse(r.cx, r.head_cy, r.head_rx, r.head_ry, skin)
	# Queixo: masculino mais quadrado, feminino mais fino.
	var jaw_y := int(round(r.head_cy + r.head_ry))
	var jaw_half := 2.0 if r.gender == 0 else (1.0 if r.gender == 1 else 1.5)
	c.span(jaw_y, r.cx, jaw_half, skin)
	# Orelhas.
	c.px(int(round(r.cx - r.head_rx - 0.6)), r.eye_y, skin.darkened(0.15))
	c.px(int(round(r.cx + r.head_rx + 0.6)), r.eye_y, skin.darkened(0.3))
	_paint_eyes(c, r, eye_color, hair_color)
	# Nariz e boca.
	c.px(cx + r.eye_shift, r.eye_y + 2, skin.darkened(0.2))
	var lip := Color(0.70, 0.38, 0.36) if r.gender == 1 else skin.darkened(0.32)
	var mouth_y := r.eye_y + 4 if r.head_ry >= 5.3 else r.eye_y + 3
	c.px(cx - 1 + r.eye_shift, mouth_y, lip)
	c.px(cx + r.eye_shift, mouth_y, lip)
	if r.gender == 0:
		c.px(cx + 2, mouth_y + 1, skin.darkened(0.12))  # sombra do maxilar


static func _paint_eyes(c: PixelCanvas, r: AvatarRig, eye_color: Color, hair_color: Color) -> void:
	var cx := int(r.cx) + r.eye_shift
	var y := r.eye_y
	var lid := Color(0.16, 0.10, 0.09)
	var white := Color(0.95, 0.93, 0.90)
	var brow := hair_color.darkened(0.35)
	var lowered := r.pose == 3
	var sides: Array[int] = [-1, 1]
	for side: int in sides:
		var inner := cx + side * 1
		var mid := cx + side * 2
		var outer := cx + side * 3
		c.px(outer, y - 2, brow)
		c.px(mid, y - 2, brow)
		if r.gender == 0:
			c.px(inner, y - 2, brow)
		c.px(inner, y - 1, lid)
		c.px(mid, y - 1, lid)
		c.px(outer, y - 1, lid)
		if r.gender == 1:
			c.px(outer + side, y - 1, lid)  # cílio
		if lowered:
			# Olhos semicerrados na reverência: íris visível só na linha inferior.
			c.px(mid, y, eye_color)
			c.px(inner, y, eye_color.darkened(0.2))
			c.px(outer, y, white)
			continue
		# Íris de 2 px voltada ao nariz; no "olhar sobre o ombro" ambas miram a direita.
		var white_x := outer
		var iris_x := [mid, inner]
		if r.eye_shift > 0 and side > 0:
			white_x = inner
			iris_x = [mid, outer]
		c.px(white_x, y, white)
		c.px(int(iris_x[0]), y, eye_color.lightened(0.25))
		c.px(int(iris_x[1]), y, eye_color)


## Braço de pele (antebraço visível) — as roupas desenham as mangas por cima.
static func paint_arm(c: PixelCanvas, r: AvatarRig, i: int, base: Color, extra_r: float = 0.0) -> void:
	var arm: Dictionary = r.arms[i]
	var rad := r.limb_r + extra_r
	c.limb(arm["shoulder"] as Vector2, arm["elbow"] as Vector2, rad + 0.3, base)
	c.limb(arm["elbow"] as Vector2, arm["hand"] as Vector2, rad, base)


## Antebraço apenas (mangas curtas / braçadeiras).
static func paint_forearm(c: PixelCanvas, r: AvatarRig, i: int, base: Color, from_t: float, extra_r: float) -> void:
	var arm: Dictionary = r.arms[i]
	var el := arm["elbow"] as Vector2
	var hd := arm["hand"] as Vector2
	c.limb(el.lerp(hd, from_t), el.lerp(hd, 0.82), r.limb_r + extra_r, base)


static func paint_hands(c: PixelCanvas, r: AvatarRig) -> void:
	for i: int in 2:
		var hd := r.arms[i]["hand"] as Vector2
		c.disc(hd.x, hd.y, r.limb_r + 0.4, AvatarOptions.SKIN)
	if r.pose == 3:
		# Punho fechado sobre a palma: dobra dos dedos.
		var h := r.arms[0]["hand"] as Vector2
		c.px(int(round(h.x + 1)), int(round(h.y)), AvatarOptions.SKIN.darkened(0.3))


## Espada cravada no chão diante do corpo (postura 0) — desenhada antes das mãos.
static func paint_planted_sword(c: PixelCanvas, r: AvatarRig) -> void:
	if r.pose != 0:
		return
	var cx := int(r.cx)
	var grip_y := int(round((r.arms[0]["hand"] as Vector2).y))
	c.rect(cx - 1, grip_y - 3, 2, 2, AvatarOptions.GOLD)          # pomo
	c.rect(cx - 1, grip_y - 1, 2, 3, Color(0.30, 0.18, 0.12))     # empunhadura
	c.rect(cx - 4, grip_y + 2, 8, 1, AvatarOptions.GOLD)          # guarda
	for y: int in range(grip_y + 3, AvatarRig.SOLE_Y + 1):
		c.px(cx - 1, y, AvatarOptions.STEEL.lightened(0.25))
		c.px(cx, y, AvatarOptions.STEEL.darkened(0.15))


## Sombreado do busto sobre a roupa (corpo feminino), na cor do tecido.
static func paint_bust_shade(c: PixelCanvas, r: AvatarRig, cloth: Color) -> void:
	if not r.bust:
		return
	var y := int(round(r.chest_y + 1.5))
	var shade := cloth.darkened(0.3)
	for x: int in [-4, -3, -2, 2, 3, 4]:
		c.px(int(r.cx) + x, y, shade)
	c.px(int(r.cx), y - 1, shade)
