class_name PixelCanvas
extends RefCounted
## Tela de pixel-art em memória com primitivas simples (spans, elipses, membros) e
## contorno final — base do avatar procedural do protagonista.

var image: Image
var width: int
var height: int


func _init(p_width: int, p_height: int) -> void:
	width = p_width
	height = p_height
	image = Image.create(width, height, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))


func px(x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < width and y < height:
		image.set_pixel(x, y, c)


func is_filled(x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= width or y >= height:
		return false
	return image.get_pixel(x, y).a > 0.5


func rect(x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy: int in range(y, y + h):
		for xx: int in range(x, x + w):
			px(xx, yy, c)


## Linha horizontal centrada em cx com meia-largura `half`; borda direita sombreada
## (luz vinda da esquerda) e 1 pixel de brilho à esquerda.
func span(y: int, cx: float, half: float, base: Color, shade_ratio: float = 0.28) -> void:
	var x0 := int(round(cx - half))
	var x1 := int(round(cx + half))
	var shade_from := x1 - maxi(1, int(round((x1 - x0) * shade_ratio)))
	for x: int in range(x0, x1 + 1):
		var c := base
		if x > shade_from:
			c = base.darkened(0.28)
		elif x == x0 and x1 - x0 >= 4:
			c = base.lightened(0.12)
		px(x, y, c)


## Span entre duas coordenadas (útil para formas assimétricas).
func span_range(y: int, x0: float, x1: float, base: Color) -> void:
	var cx := (x0 + x1) * 0.5
	span(y, cx, (x1 - x0) * 0.5, base)


func ellipse(cx: float, cy: float, rx: float, ry: float, base: Color, shaded: bool = true) -> void:
	for y: int in range(int(floor(cy - ry)), int(ceil(cy + ry)) + 1):
		var dy := (y - cy) / maxf(ry, 0.01)
		if absf(dy) > 1.0:
			continue
		var half := rx * sqrt(1.0 - dy * dy)
		if shaded:
			span(y, cx, half, base)
		else:
			for x: int in range(int(round(cx - half)), int(round(cx + half)) + 1):
				px(x, y, base)


## Disco cheio (sem sombreamento) — juntas, mãos, tranças.
func disc(cx: float, cy: float, r: float, c: Color) -> void:
	ellipse(cx, cy, r, r, c, false)


## Segmento grosso de a até b (braços, pernas, lâminas). Sombra no lado direito.
func limb(a: Vector2, b: Vector2, radius: float, base: Color) -> void:
	var steps := int(maxf(a.distance_to(b) * 2.0, 1.0))
	var shade := base.darkened(0.25)
	for i: int in range(steps + 1):
		var p := a.lerp(b, float(i) / steps)
		for y: int in range(int(floor(p.y - radius)), int(ceil(p.y + radius)) + 1):
			for x: int in range(int(floor(p.x - radius)), int(ceil(p.x + radius)) + 1):
				var d := Vector2(x, y).distance_to(p)
				if d <= radius + 0.15:
					px(x, y, shade if x > p.x + radius * 0.35 else base)


## Linha fina de 1 pixel (costuras, frisos, grampos).
func line(a: Vector2, b: Vector2, c: Color) -> void:
	var steps := int(maxf(absf(b.x - a.x), absf(b.y - a.y)))
	for i: int in range(steps + 1):
		var p := a.lerp(b, float(i) / maxf(steps, 1))
		px(int(round(p.x)), int(round(p.y)), c)


## Triângulo cheio apontando de base (b0..b1) até a ponta `tip` (espetos de cabelo).
func spike(b0: Vector2, b1: Vector2, tip: Vector2, c: Color) -> void:
	var steps := int(maxf(b0.distance_to(b1) * 2.0, 1.0))
	for i: int in range(steps + 1):
		line(b0.lerp(b1, float(i) / steps), tip, c)


## Contorno escuro de 1 pixel ao redor de tudo que foi desenhado (estilo pixel-art).
func outline(c: Color) -> void:
	var src := image.duplicate() as Image
	for y: int in height:
		for x: int in width:
			if src.get_pixel(x, y).a > 0.5:
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx := x + o.x
				var ny := y + o.y
				if nx >= 0 and ny >= 0 and nx < width and ny < height and src.get_pixel(nx, ny).a > 0.5:
					image.set_pixel(x, y, c)
					break


func to_texture() -> ImageTexture:
	return ImageTexture.create_from_image(image)
