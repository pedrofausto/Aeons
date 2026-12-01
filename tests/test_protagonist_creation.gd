extends RefCounted
## Criação de protagonista: 3 gêneros × 7 cabelos × 3 trajes × 4 posturas compõem
## um avatar válido; cada opção altera a pré-visualização; perfil é gravado de forma aditiva.
## A tela oferece só os 16 perfis (traje × penteado) com arte limpa e a cor do cabelo é travada.

const SCENE := "res://core/ui/ProtagonistSelect.tscn"


func run(t: Node) -> void:
	t.check("avatar_tables_sizes", AvatarOptions.GENDERS.size() == 3 and AvatarOptions.HAIR_STYLES.size() == 7
		and AvatarOptions.EYE_COLORS.size() == 3 and AvatarOptions.OUTFITS.size() == 4)
	var eye_names: Array[String] = []
	for e: Dictionary in AvatarOptions.EYE_COLORS:
		eye_names.append(String(e["name"]))
	t.check("avatar_eye_colors_canon", eye_names == ["Verde", "Azul", "Castanho"], str(eye_names))

	var all_ok := true
	var bad := ""
	for g: int in 3:
		for h: int in 7:
			for o: int in 3:
				for p: int in 4:
					var sel := {"gender": g, "hair_style": h, "hair_color": 0, "eye_color": 0, "outfit": o, "outfit_color": 0, "pose": p}
					var img: Image = AvatarComposer.compose_image(sel).image
					if img.get_width() != AvatarRig.FRAME_W or img.get_height() != AvatarRig.FRAME_H or not _row_has_pixels(img, AvatarRig.SOLE_Y):
						all_ok = false
						bad = "%d-%d-%d-%d" % [g, h, o, p]
	t.check("avatar_all_combinations_compose", all_ok, bad)

	var base := AvatarOptions.default_selection()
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
	var before := screen.get_preview_texture()
	screen.set_choice("outfit", 2)
	screen.set_choice("gender", 1)
	t.check("protagonist_select_updates_preview", screen.get_preview_texture() != before
		and screen.get_selection()["outfit"] == 2 and screen.get_selection()["gender"] == 1)
	var profile := AvatarOptions.to_profile("Teste", screen.get_selection())
	t.check("protagonist_profile_additive", profile.has("name") and profile.has("silhouette_id")
		and profile.has("eye_color") and profile.has("victory_pose") and profile["gender"] == "feminino"
		and profile["outfit"] == "armadura_completa" and AvatarOptions.from_profile(profile) == AvatarOptions.sanitize(screen.get_selection()))
	var offered := AvatarOptions.offered_profiles()
	var art_ok := true
	for prof: Dictionary in offered:
		for kind: String in ["poses", "4x4", "bust"]:
			art_ok = art_ok and not AvatarOptions.art_path(prof, kind).is_empty()
	t.check("offered_profiles_have_painted_art", offered.size() == 16 and art_ok
		and AvatarOptions.art_path({"outfit": 2, "hair_style": 0}, "poses").contains("/armor/")
		and AvatarOptions.art_path({"outfit": 1, "hair_style": 0}, "poses").contains("/robe/"))
	screen.set_choice("outfit", 0)
	screen.set_choice("hair_style", 5)
	var stage_tex := screen.get_stage_texture()
	var hero := AvatarOptions.to_profile("Teste", screen.get_selection())
	t.check("jade_offers_only_clean_styles", str(AvatarOptions.hair_indices_for(3)) == "[0, 6]"
		and AvatarOptions.art_path({"outfit": 3, "hair_style": 3}, "4x4").contains("/jade/")
		and AvatarOptions.art_path({"outfit": 3, "hair_style": 5}, "4x4").is_empty())
	t.check("martial_art_in_preview_and_profile", stage_tex != null and stage_tex.resource_path.ends_with("hair_tranca_poses.png")
		and String(hero["battle_sheet"]).ends_with("hair_tranca_4x4.png"))
	var masks_ok := true
	for prof: Dictionary in offered:
		for kind: String in ["poses", "4x4", "bust"]:
			var art := load(AvatarOptions.art_path(prof, kind)) as Texture2D
			masks_ok = masks_ok and HairTint.has_mask(art)
	t.check("hair_masks_all_offered_profiles", masks_ok)
	screen.set_choice("hair_color", 2)  # travada: a escolha volta para Preto Corvo
	t.check("hair_color_locked", int(screen.get_selection()["hair_color"]) == AvatarOptions.LOCKED_HAIR_COLOR
		and AvatarOptions.HAIR_COLORS[AvatarOptions.LOCKED_HAIR_COLOR]["id"] == "preto")
	var portrait := screen.get_node("%PortraitPreview") as TextureRect
	var tint_mat := portrait.material as ShaderMaterial
	t.check("hair_tint_applied_in_creation", tint_mat != null
		and tint_mat.get_shader_parameter("hair_color") == AvatarOptions.HAIR_COLORS[0]["color"])
	var tinted := AvatarOptions.to_profile("Teste", screen.get_selection())
	t.check("hair_tint_from_profile", AvatarOptions.profile_hair_tint(tinted) == AvatarOptions.HAIR_COLORS[0]["color"]
		and tinted["hair_color"] == "preto" and AvatarOptions.profile_hair_tint({"hair_color": "ruivo"}).a == 0.0)
	HairTint.apply_2d(portrait, portrait.texture, Color(0, 0, 0, 0))
	t.check("hair_tint_cleared_procedural", portrait.material == null)

	# Cabelo oferecido depende do traje; trocar de traje mantém o penteado quando ele existe lá.
	screen.set_choice("outfit", 3)
	screen.set_choice("hair_style", 6)
	var jade_hairs := screen.get_hair_option_names()
	t.check("jade_hair_options", jade_hairs.size() == 2 and jade_hairs[0] == "Curto" and jade_hairs[1] == "Meio-Preso")
	screen.set_choice("outfit", 2)  # Armadura não tem Meio-Preso: cai no primeiro penteado dela
	var armor_sel := screen.get_selection()
	t.check("outfit_change_adjusts_hair", int(armor_sel["hair_style"]) == 0 and screen.get_hair_option_names().size() == 4)
	screen.set_choice("outfit", 0)
	screen.set_choice("hair_style", 4)
	screen.set_choice("outfit", 1)  # Coque existe no Manto: mantém
	t.check("outfit_change_keeps_hair_when_offered", int(screen.get_selection()["hair_style"]) == 4)
	var random_ok := true
	for _n: int in 40:
		screen.randomize_selection()
		var rsel := screen.get_selection()
		random_ok = random_ok and AvatarOptions.hair_indices_for(int(rsel["outfit"])).has(int(rsel["hair_style"])) \
			and int(rsel["hair_color"]) == AvatarOptions.LOCKED_HAIR_COLOR
	t.check("randomize_stays_in_offered_profiles", random_ok)
	var legacy := AvatarOptions.from_profile({"appearance": {"outfit": 1, "hair_style": 1, "hair_color": 2}})
	t.check("legacy_profile_constrained", int(legacy["outfit"]) == 1 and int(legacy["hair_style"]) == 0
		and int(legacy["hair_color"]) == 0)
	screen.queue_free()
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
