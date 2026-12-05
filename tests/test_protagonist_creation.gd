extends RefCounted
## Criação de protagonista: avatar procedural (fallback) compõe em todas as combinações; a tela oferece
## gênero × traje × penteado (AvatarOptions.MODELS, 11 modelos) × cabelo preto/marrom × 3 olhos, todos
## com arte pintada v2 já colorida (sem HairTint); o perfil é gravado de forma aditiva.

const SCENE := "res://core/ui/ProtagonistSelect.tscn"


func run(t: Node) -> void:
	t.check("avatar_tables_sizes", AvatarOptions.GENDERS.size() == 3 and AvatarOptions.HAIR_STYLES.size() == 8
		and AvatarOptions.EYE_COLORS.size() == 3 and AvatarOptions.OUTFITS.size() == 4)
	var eye_names: Array[String] = []
	for e: Dictionary in AvatarOptions.EYE_COLORS:
		eye_names.append(String(e["name"]))
	t.check("avatar_eye_colors_canon", eye_names == ["Verde", "Azul", "Castanho"], str(eye_names))

	var all_ok := true
	var bad := ""
	for g: int in 3:
		for h: int in AvatarOptions.HAIR_STYLES.size():
			for o: int in 3:
				for p: int in 4:
					var sel := {"gender": g, "hair_style": h, "hair_color": 0, "eye_color": 0, "outfit": o, "outfit_color": 0, "pose": p}
					var img: Image = AvatarComposer.compose_image(sel).image
					if img.get_width() != AvatarRig.FRAME_W or img.get_height() != AvatarRig.FRAME_H or not _row_has_pixels(img, AvatarRig.SOLE_Y):
						all_ok = false
						bad = "%d-%d-%d-%d" % [g, h, o, p]
	t.check("avatar_all_combinations_compose", all_ok, bad)

	var base := AvatarOptions.default_selection()
	base["hair_style"] = 0  # procedural: penteado com desenho, para a cor do cabelo aparecer
	var base_bytes := AvatarComposer.compose_image(base).image.get_data()
	var changes_ok := true
	var unchanged := ""
	for key: String in base.keys():
		var alt := base.duplicate()
		alt[key] = (int(base[key]) + 1) % AvatarOptions.table_for(key).size()
		if AvatarComposer.compose_image(alt).image.get_data() == base_bytes:
			changes_ok = false
			unchanged += key + " "
	t.check("avatar_every_option_changes_preview", changes_ok, unchanged)

	var eyes_visible := true
	for g: int in 3:
		for e: int in 3:
			var sel := base.duplicate()
			sel["gender"] = g
			sel["eye_color"] = e
			var col := AvatarOptions.EYE_COLORS[e]["color"] as Color
			if not _has_color(AvatarComposer.compose_image(sel).image, col):
				eyes_visible = false
	t.check("avatar_eye_color_visible_all_genders", eyes_visible)

	var screen := (load(SCENE) as PackedScene).instantiate() as ProtagonistSelect
	t.get_tree().root.add_child(screen)
	await t.get_tree().process_frame
	var row_keys: Array[String] = []
	for row: Dictionary in ProtagonistSelect.ROWS:
		row_keys.append(String(row["key"]))
	t.check("creation_rows", row_keys == ["gender", "outfit", "hair_style", "hair_color", "eye_color", "pose"], str(row_keys))

	# Toda combinação oferecida tem busto, poses e folha 4×4 pintados (11 modelos × 2 cabelos × 3 olhos).
	var offered := AvatarOptions.offered_profiles()
	var art_ok := true
	var missing := ""
	var combos := 0
	for prof: Dictionary in offered:
		for hc: int in AvatarOptions.OFFERED_HAIR_COLORS:
			for ec: int in AvatarOptions.EYE_COLORS.size():
				var sel := prof.duplicate()
				sel["hair_color"] = hc
				sel["eye_color"] = ec
				combos += 1
				for kind: String in ["poses", "4x4", "bust"]:
					var path := AvatarOptions.art_path(sel, kind)
					if path.is_empty() or not path.begins_with(AvatarOptions.ART_ROOT):
						art_ok = false
						missing = "%s %s" % [str(sel), kind]
	t.check("offered_profiles_have_v2_art", offered.size() == 11 and combos == 66 and art_ok, missing)

	# Caminhos: cabelo castanho → arquivo "marrom"; olhos pelo id; Jade masculino usa o corpo do Manto.
	var p_f := AvatarOptions.art_path({"gender": 1, "outfit": 2, "hair_style": 5, "hair_color": 1, "eye_color": 1}, "bust")
	var p_m := AvatarOptions.art_path({"gender": 0, "outfit": 3, "hair_style": 6, "hair_color": 0, "eye_color": 0}, "4x4")
	t.check("v2_paths", p_f.ends_with("protagonist_v2/feminino/armor/marrom_azul_bust.png")
		and p_m.ends_with("protagonist_v2/masculino/robe_meio_preso/preto_verde_4x4.png"), p_f + " | " + p_m)

	# Penteados por gênero + traje; trocar de traje mantém o penteado quando ele existe lá.
	screen.set_choice("gender", 0)
	screen.set_choice("outfit", 0)
	t.check("male_martial_hair_options", screen.get_hair_option_names() == ["Rabo de Cavalo", "Coque Alto"],
		str(screen.get_hair_option_names()))
	screen.set_choice("hair_style", 3)
	screen.set_choice("outfit", 3)  # Jade masculino só tem Meio-Preso
	t.check("outfit_change_adjusts_hair", int(screen.get_selection()["hair_style"]) == 6)
	screen.set_choice("outfit", 1)
	screen.set_choice("hair_style", 2)
	screen.set_choice("gender", 1)  # Manto feminino também é Longo Solto: mantém
	t.check("gender_change_keeps_hair_when_offered", int(screen.get_selection()["hair_style"]) == 2
		and screen.get_hair_option_names() == ["Longo Solto"])

	# Andrógino e cores de cabelo sem arte não são aceitos; a escolha volta a um valor oferecido.
	screen.set_choice("gender", 2)
	screen.set_choice("hair_color", 4)
	t.check("unoffered_choices_constrained", AvatarOptions.OFFERED_GENDERS.has(int(screen.get_selection()["gender"]))
		and AvatarOptions.OFFERED_HAIR_COLORS.has(int(screen.get_selection()["hair_color"])))

	# Cada escolha de cor troca a arte mostrada (cores já pintadas, sem shader de recoloração).
	screen.set_choice("gender", 0)
	screen.set_choice("outfit", 2)
	screen.set_choice("hair_style", 5)
	screen.set_choice("hair_color", 0)
	screen.set_choice("eye_color", 2)
	var portrait := screen.get_node("%PortraitPreview") as TextureRect
	var bust_a := portrait.texture.resource_path
	var stage_a := screen.get_stage_texture().resource_path
	screen.set_choice("hair_color", 1)
	var bust_b := portrait.texture.resource_path
	screen.set_choice("eye_color", 1)
	var bust_c := portrait.texture.resource_path
	t.check("color_choices_swap_painted_art", bust_a.ends_with("armor_tranca/preto_castanho_bust.png")
		and stage_a.ends_with("armor_tranca/preto_castanho_poses.png")
		and bust_b.ends_with("marrom_castanho_bust.png") and bust_c.ends_with("marrom_azul_bust.png")
		and portrait.material == null, bust_a + " " + bust_b + " " + bust_c)

	var hero := AvatarOptions.to_profile("Teste", screen.get_selection())
	t.check("protagonist_profile_additive", hero.has("name") and hero.has("silhouette_id")
		and hero.has("eye_color") and hero.has("victory_pose") and hero["gender"] == "masculino"
		and hero["outfit"] == "armadura_completa" and hero["hair_style"] == "tranca" and hero["eye_color"] == "Azul"
		and String(hero["battle_sheet"]).ends_with("armor_tranca/marrom_azul_4x4.png")
		and String(hero["portrait"]).ends_with("armor_tranca/marrom_azul_bust.png")
		and AvatarOptions.from_profile(hero) == screen.get_selection())
	t.check("v2_sheet_not_tinted", AvatarOptions.profile_hair_tint(hero).a == 0.0
		and AvatarOptions.profile_hair_tint({"battle_sheet": "res://core/ui/art/protagonist/martial/hair_curto_4x4.png",
			"hair_color": "preto"}) == AvatarOptions.HAIR_COLORS[0]["color"])

	var random_ok := true
	for _n: int in 40:
		screen.randomize_selection()
		var rsel := screen.get_selection()
		random_ok = random_ok and not AvatarOptions.art_path(rsel, "4x4").is_empty()
	t.check("randomize_stays_in_offered_profiles", random_ok)
	var legacy := AvatarOptions.from_profile({"appearance": {"outfit": 1, "hair_style": 1, "hair_color": 2, "eye_color": 0, "gender": 2}})
	t.check("legacy_profile_constrained", int(legacy["gender"]) == 0 and int(legacy["hair_color"]) == 0
		and int(legacy["eye_color"]) == 0 and not AvatarOptions.art_path(legacy, "bust").is_empty())
	screen.queue_free()
	await t.get_tree().process_frame
	WorldState.current_act = 1
	var prologue := (load("res://core/ui/ActPrologueScreen.tscn") as PackedScene).instantiate()
	t.add_child(prologue)
	await t.get_tree().process_frame
	prologue.call("_finish_typing")
	prologue.call("_on_next_pressed")
	t.check("act1_prologue_slides", prologue.get("_slides").size() == 4 and int(prologue.get("_slide_idx")) == 1)
	prologue.queue_free()
	await t.get_tree().process_frame
	print("PROTAGONIST_CREATION_PASS")


func _row_has_pixels(img: Image, y: int) -> bool:
	for x: int in img.get_width():
		if img.get_pixel(x, y).a > 0.5:
			return true
	return false


func _has_color(img: Image, col: Color) -> bool:
	for y: int in img.get_height():
		for x: int in img.get_width():
			var p := img.get_pixel(x, y)  # RGBA8 quantiza: tolerância de ~1/255
			if absf(p.r - col.r) < 0.01 and absf(p.g - col.g) < 0.01 and absf(p.b - col.b) < 0.01:
				return true
	return false
