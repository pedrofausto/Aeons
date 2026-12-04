class_name BattleProps25D
extends RefCounted
## Cenário do palco 2.5D a partir dos props pintados da era (eras/<ato>/art/battle_25d/props/): cada PNG
## é um atlas de peças; props_regions.json (tools/art_fix/props_regions.py) dá o retângulo de cada peça.
## Só a borda e o entorno recebem props (piso central livre, ARCHITECTURE §6): pilares de dragão e
## lanternas nos cantos, estandartes e braseiros atrás de cada exército, barricadas e o portão nas
## laterais longas. O piso vira um mosaico das lajotas inteiras do atlas. Sem o JSON: nada muda.

const REGIONS_FILE := "props_regions.json"
## [prop, índice da peça, posição no palco, altura em unidades, luz (alfa 0 = sem luz)]
const LAYOUT: Array = [
	["dragon_pillars", 0, Vector3(4.75, 0, 3.25), 2.1, Color(0, 0, 0, 0)],
	["dragon_pillars", 1, Vector3(-4.75, 0, 3.25), 2.1, Color(0, 0, 0, 0)],
	["dragon_pillars", 2, Vector3(4.75, 0, -3.25), 2.1, Color(0, 0, 0, 0)],
	["dragon_pillars", 3, Vector3(-4.75, 0, -3.25), 2.1, Color(0, 0, 0, 0)],
	["paper_lanterns", 0, Vector3(4.25, 0, 3.55), 1.7, Color(1.0, 0.62, 0.3, 1)],
	["paper_lanterns", 1, Vector3(-4.25, 0, -3.55), 1.7, Color(1.0, 0.62, 0.3, 1)],
	["paper_lanterns", 2, Vector3(-4.25, 0, 3.55), 1.7, Color(1.0, 0.62, 0.3, 1)],
	["paper_lanterns", 0, Vector3(4.25, 0, -3.55), 1.7, Color(1.0, 0.62, 0.3, 1)],
	["war_banners", 1, Vector3(4.95, 0, -1.6), 1.55, Color(0, 0, 0, 0)],
	["war_banners", 2, Vector3(4.95, 0, 1.6), 1.55, Color(0, 0, 0, 0)],
	["war_banners", 2, Vector3(-4.95, 0, -1.6), 1.55, Color(0, 0, 0, 0)],
	["war_banners", 1, Vector3(-4.95, 0, 1.6), 1.55, Color(0, 0, 0, 0)],
	["bronze_braziers_top", 0, Vector3(5.0, 0, 0.0), 0.85, Color(1.0, 0.55, 0.2, 1)],
	["bronze_braziers_top", 1, Vector3(-5.0, 0, 0.0), 0.85, Color(1.0, 0.55, 0.2, 1)],
	["bamboo_barricades", 3, Vector3(-2.2, 0, 3.55), 0.6, Color(0, 0, 0, 0)],
	["bamboo_barricades", 4, Vector3(2.2, 0, 3.55), 0.6, Color(0, 0, 0, 0)],
	["bamboo_barricades", 5, Vector3(-2.4, 0, -3.6), 0.6, Color(0, 0, 0, 0)],
	["crimson_beams", 0, Vector3(1.4, 0, -3.75), 1.15, Color(0, 0, 0, 0)],
]


## Diretório de props da era ativa ("" se não houver mapa de regiões).
static func props_dir(era: EraConfig) -> String:
	if era == null or era.resource_path.is_empty():
		return ""
	var dir := era.resource_path.get_base_dir() + "/art/battle_25d/props/"
	return dir if FileAccess.file_exists(dir + REGIONS_FILE) else ""


static func load_regions(dir: String) -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir + REGIONS_FILE))
	return data as Dictionary if data is Dictionary else {}


## Cria os props como billboards (Y fixo) filhos de `parent`. Devolve quantos foram criados.
static func spawn(parent: Node3D, dir: String) -> int:
	var regions := load_regions(dir)
	var layout: Array = regions.get("_layout", LAYOUT) as Array
	var textures: Dictionary = {}
	var count := 0
	for entry: Array in layout:
		var prop := String(entry[0])
		var rects: Array = regions.get(prop, [])
		var idx := int(entry[1])
		if idx >= rects.size() or not ResourceLoader.exists(dir + prop + ".png"):
			continue
		if not textures.has(prop):
			textures[prop] = load(dir + prop + ".png") as Texture2D
		var r: Array = rects[idx]
		var atlas := AtlasTexture.new()
		atlas.atlas = textures[prop]
		atlas.region = Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3]))
		var spr := Sprite3D.new()
		spr.texture = atlas
		spr.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		spr.shaded = false
		var h := float(entry[3])
		var pos := entry[2] as Vector3 if entry[2] is Vector3 else Vector3(float(entry[2][0]), float(entry[2][1]), float(entry[2][2]))
		spr.pixel_size = h / maxf(float(r[3]), 1.0)
		spr.position = pos + Vector3(0, h * 0.5, 0)
		spr.name = "Prop_%s_%d" % [prop, count]
		parent.add_child(spr)
		var light_col := entry[4] as Color if entry[4] is Color else Color(float(entry[4][0]), float(entry[4][1]), float(entry[4][2]), float(entry[4][3]))
		if light_col.a > 0.0:
			var light := OmniLight3D.new()
			light.light_color = Color(light_col.r, light_col.g, light_col.b)
			light.light_energy = 1.1
			light.omni_range = 4.2
			light.position = pos + Vector3(0, h * 0.75, 0)
			parent.add_child(light)
		count += 1
	return count


## Mosaico do piso com as lajotas inteiras (≈88 px) do atlas stone_floor_tiles, sem as bordas/cantos.
## cols × rows lajotas; escolha determinística (sem RNG) para o piso ser igual em toda batalha.
static func floor_texture(dir: String, cols: int = 8, rows: int = 6) -> Texture2D:
	var rects: Array = load_regions(dir).get("stone_floor_tiles", [])
	var tiles: Array = rects.filter(func(r: Array) -> bool: return int(r[2]) >= 80 and int(r[3]) >= 80)
	if tiles.is_empty() or not ResourceLoader.exists(dir + "stone_floor_tiles.png"):
		return null
	var src := (load(dir + "stone_floor_tiles.png") as Texture2D).get_image()
	src.convert(Image.FORMAT_RGBA8)
	var cell := 88
	var img := Image.create(cols * cell, rows * cell, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.16, 0.15, 0.13))
	for y: int in rows:
		for x: int in cols:
			var r: Array = tiles[(x * 7 + y * 5 + x * y) % tiles.size()]
			var rect := Rect2i(int(r[0]), int(r[1]), mini(int(r[2]), cell), mini(int(r[3]), cell))
			img.blend_rect(src, rect, Vector2i(x * cell, y * cell))
	return ImageTexture.create_from_image(img)
