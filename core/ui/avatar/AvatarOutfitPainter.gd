class_name AvatarOutfitPainter
extends RefCounted
## 3 trajes (Artista Marcial, Robe de General, Armadura de Batalha) tingidos pela cor
## escolhida. Cada traje é desenhado sobre os marcos do AvatarRig, então "veste"
## igualmente os corpos masculino, feminino e andrógino.

const LEATHER: Color = Color(0.14, 0.11, 0.10)
const WRAP: Color = Color(0.90, 0.87, 0.80)


## Camada atrás de tudo (capa da armadura).
static func paint_back(c: PixelCanvas, r: AvatarRig, outfit: int, col: Color) -> void:
	if outfit != 2:
		return
	var y0 := int(r.shoulder_y)
	var y1 := int(r.knee_y + r.hh * 0.7)
	for y: int in range(y0, y1 + 1):
		var t := float(y - y0) / (y1 - y0)
		c.span(y, r.cx, lerpf(r.shoulder - 1.0, r.shoulder + 3.0, t), col.darkened(0.25))


static func paint_lower(c: PixelCanvas, r: AvatarRig, outfit: int, col: Color) -> void:
	match outfit:
		0:
			var pants := col.darkened(0.55)
			for y: int in range(int(r.crotch_y) - 1, int(r.ankle_y) - 1):
				var leg := r.leg_at(y)
				c.span(y, leg[0], leg[2] + 0.9, pants)
				c.span(y, leg[1], leg[2] + 0.9, pants)
			for y: int in range(int(r.ankle_y) - 2, int(r.ankle_y) + 1):
				var leg := r.leg_at(y)
				c.span(y, leg[0], leg[2] + 0.3, WRAP)
				c.span(y, leg[1], leg[2] + 0.3, WRAP)
			_shoes(c, r, LEATHER)
		1:
			_shoes(c, r, LEATHER)
			var y0 := int(r.waist_y)
			var y1 := int(r.ankle_y)
			for y: int in range(y0, y1 + 1):
				var t := float(y - y0) / (y1 - y0)
				c.span(y, r.cx, lerpf(r.hip + 0.8, r.hip + 5.0, t), col)
			c.line(Vector2(r.cx, y0), Vector2(r.cx, y1), AvatarOptions.GOLD)
			c.span(y1, r.cx, r.hip + 5.0, AvatarOptions.GOLD.darkened(0.1), 0.2)
		2:
			for y: int in range(int(r.knee_y) - 1, int(r.ankle_y) + 1):
				var leg := r.leg_at(y)
				c.span(y, leg[0], leg[2] + 0.7, AvatarOptions.STEEL)
				c.span(y, leg[1], leg[2] + 0.7, AvatarOptions.STEEL)
			_shoes(c, r, LEATHER)
			var skirt_end := int(r.knee_y + 2)
			for y: int in range(int(r.waist_y), skirt_end + 1):
				c.span(y, r.cx, r.hip + 1.5, col)
			_lamellar_block(c, r.cx, r.hip + 2.5, int(r.waist_y) + 1, int(r.knee_y) - 3)
			c.line(Vector2(r.cx, r.waist_y + 2), Vector2(r.cx, r.knee_y - 3), AvatarOptions.STEEL.darkened(0.45))


static func paint_torso(c: PixelCanvas, r: AvatarRig, outfit: int, col: Color) -> void:
	var y0 := int(r.shoulder_y)
	match outfit:
		0:
			for y: int in range(y0, int(r.hip_y) + 3):
				c.span(y, r.cx, r.torso_half(y) + 0.6, col)
			AvatarBodyPainter.paint_bust_shade(c, r, col)
			c.line(Vector2(r.cx - r.neck - 1, y0), Vector2(r.cx + 2, r.chest_y + 2), col.lightened(0.45))
			c.line(Vector2(r.cx + r.neck + 1, y0), Vector2(r.cx + 1, r.chest_y - 1), col.lightened(0.3))
			for y: int in range(int(r.waist_y), int(r.waist_y) + 3):
				c.span(y, r.cx, r.torso_half(y) + 0.8, Color(0.10, 0.10, 0.12))
			c.line(Vector2(r.cx + r.waist - 1, r.waist_y + 3), Vector2(r.cx + r.waist, r.waist_y + 7), Color(0.10, 0.10, 0.12))
		1:
			for y: int in range(y0, int(r.waist_y) + 1):
				c.span(y, r.cx, r.torso_half(y) + 0.8, col)
			AvatarBodyPainter.paint_bust_shade(c, r, col)
			for y: int in range(y0 - 1, y0 + 3):
				c.span(y, r.cx, r.shoulder + 1.5 - (y0 - y) * 0.8, col.darkened(0.35))
			c.span(y0 + 3, r.cx, r.shoulder + 1.0, AvatarOptions.GOLD, 0.2)
			c.line(Vector2(r.cx - r.neck - 1, y0 + 3), Vector2(r.cx, r.chest_y + 3), AvatarOptions.GOLD)
			c.line(Vector2(r.cx + r.neck + 1, y0 + 3), Vector2(r.cx, r.chest_y + 3), AvatarOptions.GOLD)
			c.line(Vector2(r.cx, r.chest_y + 3), Vector2(r.cx, r.waist_y), AvatarOptions.GOLD)
			c.span(int(r.waist_y), r.cx, r.waist + 1.2, LEATHER)
			c.span(int(r.waist_y) + 1, r.cx, r.waist + 1.2, LEATHER)
			c.rect(int(r.cx) - 1, int(r.waist_y), 2, 2, Color(0.30, 0.72, 0.52))
		2:
			for y: int in range(int(r.chin), y0 + 1):
				c.span(y, r.cx, r.neck + 1.2, col)
			for y: int in range(y0, int(r.waist_y) + 2):
				c.span(y, r.cx, r.torso_half(y) + 0.8, AvatarOptions.STEEL)
			_lamellar_rows(c, r, y0 + 2, int(r.waist_y) + 1)
			c.ellipse(r.cx, r.chest_y + 0.5, 2.2, 2.0, AvatarOptions.GOLD)
			c.ellipse(r.cx, r.chest_y + 0.5, 1.4, 1.2, AvatarOptions.STEEL.lightened(0.35), false)
			c.span(int(r.waist_y) - 1, r.cx, r.waist + 1.2, col.darkened(0.2), 0.2)


## Mangas por cima dos braços de pele (chamado depois do cabelo frontal).
static func paint_sleeves(c: PixelCanvas, r: AvatarRig, outfit: int, col: Color) -> void:
	for i: int in 2:
		var arm: Dictionary = r.arms[i]
		var sh := arm["shoulder"] as Vector2
		var el := arm["elbow"] as Vector2
		var hd := arm["hand"] as Vector2
		AvatarBodyPainter.paint_arm(c, r, i, AvatarOptions.SKIN)
		match outfit:
			0:
				c.limb(sh, el, r.limb_r + 0.6, col)
				c.limb(el, el.lerp(hd, 0.45), r.limb_r + 0.5, col)
				c.limb(el.lerp(hd, 0.7), el.lerp(hd, 0.82), r.limb_r + 0.2, WRAP)
			1:
				c.limb(sh, el, r.limb_r + 1.2, col)
				c.limb(el, el.lerp(hd, 0.82), r.limb_r + 2.0, col)
				var cuff := el.lerp(hd, 0.82)
				c.disc(cuff.x, cuff.y, r.limb_r + 1.6, AvatarOptions.GOLD)
			2:
				c.limb(sh, el, r.limb_r + 0.4, col)
				AvatarBodyPainter.paint_forearm(c, r, i, AvatarOptions.STEEL, 0.2, 0.8)
				c.disc(el.x, el.y, r.limb_r + 0.9, AvatarOptions.STEEL.darkened(0.15))
		if outfit == 2:
			c.ellipse(sh.x, sh.y - 0.5, 3.0, 2.4, AvatarOptions.STEEL.lightened(0.1))
			c.span(int(round(sh.y + 1.8)), sh.x, 2.4, col, 0.2)


static func _shoes(c: PixelCanvas, r: AvatarRig, col: Color) -> void:
	var leg := r.leg_at(r.ankle_y)
	for x_center: float in [leg[0], leg[1]]:
		for y: int in range(int(r.ankle_y) + 1, AvatarRig.SOLE_Y + 1):
			c.span(y, x_center, 2.0, col)


## Escamas lamelares: linhas horizontais escuras a cada 2 px com rebites alternados.
static func _lamellar_rows(c: PixelCanvas, r: AvatarRig, y0: int, y1: int) -> void:
	var dark := AvatarOptions.STEEL.darkened(0.4)
	for y: int in range(y0, y1 + 1, 2):
		var half := r.torso_half(y) + 0.3
		for x: int in range(int(r.cx - half), int(r.cx + half) + 1):
			if c.is_filled(x, y):
				c.px(x, y, dark if (x + y) % 3 != 0 else AvatarOptions.STEEL.lightened(0.2))


static func _lamellar_block(c: PixelCanvas, cx: float, half: float, y0: int, y1: int) -> void:
	for y: int in range(y0, y1 + 1):
		c.span(y, cx, half, AvatarOptions.STEEL)
		if (y - y0) % 2 == 1:
			for x: int in range(int(cx - half), int(cx + half) + 1):
				c.px(x, y, AvatarOptions.STEEL.darkened(0.4) if x % 2 == 0 else AvatarOptions.STEEL.darkened(0.15))
