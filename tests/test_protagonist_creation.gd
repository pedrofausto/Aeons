extends RefCounted
## Criação de protagonista: 3 gêneros × 7 cabelos × 3 trajes × 4 posturas compõem
## um avatar válido; cada opção altera a pré-visualização; perfil é gravado de forma aditiva.

const SCENE := "res://core/ui/ProtagonistSelect.tscn"


func run(t: Node) -> void:
	t.check("avatar_tables_sizes", AvatarOptions.GENDERS.size() == 3 and AvatarOptions.HAIR_STYLES.size() == 7
		and AvatarOptions.EYE_COLORS.size() == 3 and AvatarOptions.OUTFITS.size() == 3)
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
