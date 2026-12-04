class_name AvatarOptions
extends RefCounted
## Tabelas canônicas de aparência do protagonista (puramente estéticas — nenhum atributo muda).
## Toda opção vale para os 3 gêneros: o desenho se adapta ao corpo escolhido (AvatarRig).

const GENDERS: Array[Dictionary] = [
	{"id": "masculino", "name": "Masculino"},
	{"id": "feminino", "name": "Feminino"},
	{"id": "androgino", "name": "Andrógino"},
]

## Proporções por corpo (pixels do quadro 64×104; ~8 cabeças, sem chibi).
const BODIES: Array[Dictionary] = [
	{"height": 88, "head_rx": 4.6, "shoulder": 10.5, "chest": 9.5, "waist": 7.0, "hip": 7.5, "limb": 1.6, "neck": 2.4, "bust": 0},
	{"height": 85, "head_rx": 4.2, "shoulder": 8.5, "chest": 8.0, "waist": 5.5, "hip": 8.0, "limb": 1.3, "neck": 1.8, "bust": 1},
	{"height": 87, "head_rx": 4.4, "shoulder": 9.3, "chest": 8.4, "waist": 6.2, "hip": 7.0, "limb": 1.4, "neck": 2.0, "bust": 0},
]

## Curto, Espetado + 5 variações longas + Coque Alto = 8 estilos (tabela completa: índices salvos e
## avatar procedural dependem dela; o que a criação oferece é só o que está em MODELS).
const HAIR_STYLES: Array[Dictionary] = [
	{"id": "curto", "name": "Curto"},
	{"id": "espetado", "name": "Espetado"},
	{"id": "longo_solto", "name": "Longo Solto"},
	{"id": "rabo_de_cavalo", "name": "Rabo de Cavalo"},
	{"id": "coque", "name": "Coque com Grampo"},
	{"id": "tranca", "name": "Trança Longa"},
	{"id": "meio_preso", "name": "Meio-Preso"},
	{"id": "coque_longo", "name": "Coque Alto"},
]

const HAIR_COLORS: Array[Dictionary] = [
	{"id": "preto", "name": "Preto Corvo", "color": Color(0.11, 0.10, 0.12)},
	{"id": "castanho", "name": "Castanho", "color": Color(0.36, 0.22, 0.13)},
	{"id": "ruivo", "name": "Ruivo Acobreado", "color": Color(0.66, 0.30, 0.14)},
	{"id": "loiro", "name": "Loiro Trigo", "color": Color(0.84, 0.70, 0.40)},
	{"id": "prata", "name": "Prata", "color": Color(0.72, 0.73, 0.78)},
	{"id": "branco", "name": "Branco Neve", "color": Color(0.93, 0.92, 0.89)},
]

## Arte pintada v2 (core/ui/art/protagonist_v2/<gênero>/<modelo>/<cabelo>_<olhos>_<peça>.png): cor do
## cabelo e dos olhos já pintadas em cada arquivo, sem recoloração. gênero → traje → penteado → modelo.
const ART_ROOT := "res://core/ui/art/protagonist_v2/"
const MODELS: Dictionary = {
	"masculino": {
		"artista_marcial": {"coque_longo": "martial", "rabo_de_cavalo": "martial_rabo_de_cavalo"},
		"robe_general": {"coque_longo": "robe", "longo_solto": "robe_longo_solto"},
		"armadura_completa": {"coque_longo": "armor", "tranca": "armor_tranca"},
		"hanfu_jade": {"meio_preso": "robe_meio_preso"},
	},
	"feminino": {
		"artista_marcial": {"rabo_de_cavalo": "martial"},
		"robe_general": {"longo_solto": "robe"},
		"armadura_completa": {"tranca": "armor"},
		"hanfu_jade": {"meio_preso": "jade"},
	},
}
## Índices oferecidos (GENDERS, HAIR_COLORS) e nome de arquivo de cada cor (cabelo e olhos).
const OFFERED_GENDERS: Array[int] = [0, 1]
const OFFERED_HAIR_COLORS: Array[int] = [0, 1]
const HAIR_FILE: Dictionary = {"preto": "preto", "castanho": "marrom"}

const EYE_COLORS: Array[Dictionary] = [
	{"id": "verde", "name": "Verde", "color": Color(0.20, 0.62, 0.30)},
	{"id": "azul", "name": "Azul", "color": Color(0.22, 0.46, 0.88)},
	{"id": "castanho", "name": "Castanho", "color": Color(0.45, 0.27, 0.12)},
]

const OUTFITS: Array[Dictionary] = [
	{"id": "artista_marcial", "name": "Artista Marcial"},
	{"id": "robe_general", "name": "Robe de General"},
	{"id": "armadura_completa", "name": "Armadura de Batalha"},
	{"id": "hanfu_jade", "name": "Hanfu de Jade"},
]

const OUTFIT_COLORS: Array[Dictionary] = [
	{"id": "carmesim", "name": "Carmesim", "color": Color(0.62, 0.13, 0.14)},
	{"id": "jade", "name": "Jade", "color": Color(0.17, 0.50, 0.38)},
	{"id": "indigo", "name": "Índigo", "color": Color(0.20, 0.24, 0.52)},
	{"id": "ocre", "name": "Ocre Imperial", "color": Color(0.80, 0.58, 0.17)},
	{"id": "grafite", "name": "Grafite", "color": Color(0.24, 0.25, 0.28)},
	{"id": "marfim", "name": "Marfim", "color": Color(0.86, 0.82, 0.70)},
]

## Mantém os nomes já gravados em saves antigos.
const VICTORY_POSES: Array[String] = [
	"Espada Cravada em Silêncio",
	"Mão Erguida ao Céu",
	"Olhar Sobre o Ombro",
	"Reverência Serena",
]

const SKIN: Color = Color(0.87, 0.69, 0.55)
const OUTLINE: Color = Color(0.07, 0.06, 0.08)
const GOLD: Color = Color(0.86, 0.68, 0.26)
const STEEL: Color = Color(0.58, 0.60, 0.64)


## Seleção padrão (índices nas tabelas acima).
static func default_selection() -> Dictionary:
	return {"gender": 0, "hair_style": 7, "hair_color": 0, "eye_color": 2, "outfit": 0, "outfit_color": 0, "pose": 0}


static func table_for(key: String) -> Array:
	match key:
		"gender": return GENDERS
		"hair_style": return HAIR_STYLES
		"hair_color": return HAIR_COLORS
		"eye_color": return EYE_COLORS
		"outfit": return OUTFITS
		"outfit_color": return OUTFIT_COLORS
		"pose": return VICTORY_POSES
	return []


## Garante índices válidos (seleção vinda de save antigo ou corrompido).
static func sanitize(sel: Dictionary) -> Dictionary:
	var out := default_selection()
	for key: String in out.keys():
		var size := table_for(key).size()
		out[key] = clampi(int(sel.get(key, out[key])), 0, size - 1)
	return out


static func _models_for(gender: int, outfit: int) -> Dictionary:
	var g := String(GENDERS[clampi(gender, 0, GENDERS.size() - 1)]["id"])
	var o := String(OUTFITS[clampi(outfit, 0, OUTFITS.size() - 1)]["id"])
	return (MODELS.get(g, {}) as Dictionary).get(o, {}) as Dictionary


## Índices de HAIR_STYLES oferecidos para gênero + traje, na ordem da tabela.
static func hair_indices_for(outfit: int, gender: int = 0) -> Array[int]:
	var ids := _models_for(gender, outfit)
	var out: Array[int] = []
	for i: int in HAIR_STYLES.size():
		if ids.has(String(HAIR_STYLES[i]["id"])):
			out.append(i)
	return out


## Índices oferecidos por linha da criação (cabelo depende de gênero e traje).
static func offered_indices(key: String, sel: Dictionary) -> Array[int]:
	var out: Array[int] = []
	match key:
		"gender": out.assign(OFFERED_GENDERS)
		"hair_color": out.assign(OFFERED_HAIR_COLORS)
		"hair_style": out = hair_indices_for(int(sel.get("outfit", 0)), int(sel.get("gender", 0)))
		_:
			for i: int in table_for(key).size():
				out.append(i)
	return out


## Seleção dentro da arte existente: gênero e cor do cabelo só entre os oferecidos e, se o penteado
## não existe para gênero + traje, o primeiro dele (trocar de traje mantém o penteado se existir lá).
static func constrain(sel: Dictionary) -> Dictionary:
	var s := sanitize(sel)
	for key: String in ["gender", "hair_color"]:
		var ok := offered_indices(key, s)
		if not ok.has(int(s[key])):
			s[key] = ok[0]
	var hairs := hair_indices_for(int(s["outfit"]), int(s["gender"]))
	if not hairs.is_empty() and not hairs.has(int(s["hair_style"])):
		s["hair_style"] = hairs[0]
	return s


## Perfis oferecidos (gênero × traje × penteado) como seleções mínimas.
static func offered_profiles() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for g: int in OFFERED_GENDERS:
		for o: int in OUTFITS.size():
			for h: int in hair_indices_for(o, g):
				out.append({"gender": g, "outfit": o, "hair_style": h})
	return out


## Caminho da arte pintada v2 para a seleção ("" se não existir). kind: poses|4x4|bust.
static func art_path(sel: Dictionary, kind: String) -> String:
	var s := constrain(sel)
	var model := String(_models_for(s["gender"], s["outfit"]).get(String(HAIR_STYLES[s["hair_style"]]["id"]), ""))
	if model.is_empty():
		return ""
	var hair := String(HAIR_FILE.get(String(HAIR_COLORS[s["hair_color"]]["id"]), "preto"))
	var path := "%s%s/%s/%s_%s_%s.png" % [ART_ROOT, GENDERS[s["gender"]]["id"], model, hair,
		EYE_COLORS[s["eye_color"]]["id"], kind]
	return path if ResourceLoader.exists(path) else ""


## Cor de cabelo para HairTint a partir do perfil. A arte v2 já vem pintada (alfa 0 = sem recolorir);
## só saves antigos, com sheet de core/ui/art/protagonist/ e máscara, ainda recolorem.
static func profile_hair_tint(profile: Dictionary) -> Color:
	var sheet := String(profile.get("battle_sheet", ""))
	if sheet.is_empty() or sheet.begins_with(ART_ROOT):
		return Color(0, 0, 0, 0)
	for entry: Dictionary in HAIR_COLORS:
		if String(entry["id"]) == String(profile.get("hair_color", "")):
			return entry["color"] as Color
	return Color(0, 0, 0, 0)


## Perfil gravado em EssenceState.protagonist_profile (aditivo; chaves antigas preservadas).
static func to_profile(p_name: String, sel: Dictionary) -> Dictionary:
	var s := constrain(sel)
	return {
		"name": p_name,
		"silhouette_id": s["gender"],
		"gender": String(GENDERS[s["gender"]]["id"]),
		"hair_style": String(HAIR_STYLES[s["hair_style"]]["id"]),
		"hair_color": String(HAIR_COLORS[s["hair_color"]]["id"]),
		"eye_color": String(EYE_COLORS[s["eye_color"]]["name"]),
		"outfit": String(OUTFITS[s["outfit"]]["id"]),
		"outfit_color": String(OUTFIT_COLORS[s["outfit_color"]]["id"]),
		"victory_pose": VICTORY_POSES[s["pose"]],
		"appearance": s,
		"battle_sheet": art_path(s, "4x4"),  # "" = sem arte pintada (fica a da classe)
		"portrait": art_path(s, "bust"),
	}


## Recupera a seleção de um perfil salvo (vazio → padrão).
static func from_profile(profile: Dictionary) -> Dictionary:
	if profile.get("appearance") is Dictionary:
		return constrain(profile["appearance"] as Dictionary)
	var s := default_selection()
	s["gender"] = int(profile.get("silhouette_id", 0))
	return constrain(s)
