class_name AvatarHairPainter
extends RefCounted
## 7 estilos de cabelo (Curto, Espetado e 5 longos), em duas camadas:
## `paint_back` (atrás do corpo) e `paint_front` (sobre o rosto). Todos usam os
## marcos do AvatarRig, então servem igualmente aos 3 gêneros.


static func paint_back(c: PixelCanvas, r: AvatarRig, style: int, col: Color) -> void:
	match style:
		2:  # Longo solto: cortina até o meio das costas.
			_curtain(c, r, r.shoulder_y + r.hh * 1.4, r.head_rx + 1.5, r.head_rx + 3.2, col)
		3:  # Rabo de cavalo: cai do alto da cabeça para a direita da tela.
			var root := Vector2(r.cx + r.head_rx - 0.5, r.top + 2.5)
			var mid := Vector2(r.cx + r.head_rx + 2.6, r.shoulder_y)
			var tip := Vector2(r.cx + r.head_rx + 2.0, r.shoulder_y + r.hh * 1.2)
			c.limb(root, mid, 2.0, col)
			c.limb(mid, tip, 1.4, col)
			c.disc(tip.x, tip.y + 1.0, 0.8, col.darkened(0.2))
		6:  # Meio-preso: comprimento até o peito.
			_curtain(c, r, r.chest_y + 2.0, r.head_rx + 1.2, r.head_rx + 2.2, col)


static func paint_front(c: PixelCanvas, r: AvatarRig, style: int, col: Color) -> void:
	var tight := style == 3 or style == 4  # penteados presos deixam a testa livre
	_cap(c, r, col, r.eye_y - (4 if tight else 3))
	match style:
		0:
			_fringe(c, r, col, [-3, -2, -1, 0, 1], 0)
			_sideburns(c, r, col, r.eye_y)
		1:
			_spikes(c, r, col)
			_sideburns(c, r, col, r.eye_y - 1)
		2:
			_center_part(c, r, col)
			_front_lock(c, r, col, -1, r.shoulder_y + r.hh * 0.9, 1.2)
			_front_lock(c, r, col, 1, r.shoulder_y + r.hh * 0.9, 1.2)
		3:
			c.rect(int(round(r.cx + r.head_rx - 1.5)), int(round(r.top + 1.5)), 2, 2, Color(0.15, 0.10, 0.08))
			_front_lock(c, r, col, -1, r.chin + 1.0, 0.7)
		4:
			c.ellipse(r.cx, r.top - 1.5, 3.0, 2.5, col)
			c.line(Vector2(r.cx - 5, r.top - 3), Vector2(r.cx + 5, r.top), AvatarOptions.GOLD)
			c.px(int(r.cx) + 5, int(r.top) - 1, AvatarOptions.GOLD.lightened(0.3))
			_sideburns(c, r, col, r.eye_y - 1)
		5:
			_fringe(c, r, col, [0, 1, 2, 3], 0)
			_braid(c, r, col)
		6:
			c.disc(r.cx, r.top - 1.0, 1.7, col)
			_fringe(c, r, col, [-2, -1, 1, 2], 0)
			_front_lock(c, r, col, -1, r.chin + 3.0, 0.7)
			_front_lock(c, r, col, 1, r.chin + 3.0, 0.7)


## Calota que cobre o topo da cabeça até `brow_y`.
static func _cap(c: PixelCanvas, r: AvatarRig, col: Color, brow_y: int) -> void:
	var rx := r.head_rx + 0.9
	var ry := r.head_ry + 0.9
	for y: int in range(int(floor(r.head_cy - ry)), brow_y + 1):
		var dy := (y - r.head_cy) / ry
		if absf(dy) > 1.0:
			continue
		c.span(y, r.cx, rx * sqrt(1.0 - dy * dy), col)


static func _fringe(c: PixelCanvas, r: AvatarRig, col: Color, xs: Array, extra: int) -> void:
	var y := r.eye_y - 2 + extra
	for x: Variant in xs:
		c.px(int(r.cx) + int(x), y, col.darkened(0.12))


static func _sideburns(c: PixelCanvas, r: AvatarRig, col: Color, to_y: int) -> void:
	for y: int in range(r.eye_y - 3, to_y + 1):
		c.px(int(round(r.cx - r.head_rx)), y, col)
		c.px(int(round(r.cx + r.head_rx)), y, col.darkened(0.28))


static func _spikes(c: PixelCanvas, r: AvatarRig, col: Color) -> void:
	var t := r.top
	var tips: Array[Vector2] = [
		Vector2(r.cx - 4.5, t - 2.5), Vector2(r.cx - 1.8, t - 5.0), Vector2(r.cx + 1.4, t - 4.5),
		Vector2(r.cx + 4.2, t - 2.5), Vector2(r.cx + r.head_rx + 2.6, t + 3.0), Vector2(r.cx - r.head_rx - 2.4, t + 3.5),
	]
	for i: int in tips.size():
		var tip := tips[i]
		var shade := col if tip.x <= r.cx else col.darkened(0.22)
		var base_y := t + 2.5
		c.spike(Vector2(tip.x - 2.0, base_y), Vector2(tip.x + 2.0, base_y), tip, shade)
	# Mechas pontudas caindo na testa.
	c.spike(Vector2(r.cx - 3, r.eye_y - 4), Vector2(r.cx - 1, r.eye_y - 4), Vector2(r.cx - 2.5, r.eye_y - 2), col)
	c.spike(Vector2(r.cx + 1, r.eye_y - 4), Vector2(r.cx + 3, r.eye_y - 4), Vector2(r.cx + 2.5, r.eye_y - 2), col.darkened(0.2))


static func _center_part(c: PixelCanvas, r: AvatarRig, col: Color) -> void:
	c.px(int(r.cx), int(r.top) + 1, col.lightened(0.25))
	_sideburns(c, r, col, r.eye_y + 2)


## Mecha frontal descendo da têmpora (lado -1 = esquerda da tela).
static func _front_lock(c: PixelCanvas, r: AvatarRig, col: Color, side: int, end_y: float, rad: float) -> void:
	var a := Vector2(r.cx + side * (r.head_rx + 0.3), r.eye_y - 2.0)
	var b := Vector2(r.cx + side * (r.head_rx + 1.3), end_y)
	c.limb(a, b, rad, col if side < 0 else col.darkened(0.15))


static func _curtain(c: PixelCanvas, r: AvatarRig, end_y: float, half_top: float, half_bot: float, col: Color) -> void:
	var y0 := int(r.head_cy) - 2
	var y1 := int(end_y)
	for y: int in range(y0, y1 + 1):
		var t := float(y - y0) / maxf(y1 - y0, 1)
		c.span(y, r.cx, lerpf(half_top, half_bot, t), col.darkened(0.12))
	# Pontas irregulares.
	for x: int in range(int(r.cx - half_bot), int(r.cx + half_bot) + 1, 2):
		c.px(x, y1 + 1, col.darkened(0.2))


## Trança sobre o ombro à esquerda da tela, até a cintura.
static func _braid(c: PixelCanvas, r: AvatarRig, col: Color) -> void:
	_sideburns(c, r, col, r.eye_y + 1)
	var start := Vector2(r.cx - r.head_rx - 0.4, r.eye_y + 1.0)
	var finish := Vector2(r.cx - r.head_rx + 1.0, r.waist_y - 2.0)
	var links := 8
	for i: int in links:
		var p := start.lerp(finish, float(i) / (links - 1))
		var wob := 0.6 if i % 2 == 0 else -0.6
		c.ellipse(p.x + wob, p.y, 1.5 - i * 0.06, 1.3, col if i % 2 == 0 else col.darkened(0.18))
	c.px(int(round(finish.x)), int(round(finish.y)) + 2, AvatarOptions.GOLD)
	c.px(int(round(finish.x)), int(round(finish.y)) + 3, col.darkened(0.25))
