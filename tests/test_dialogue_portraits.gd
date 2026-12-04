extends RefCounted
## Retratos de diálogo HD (Spec_Retratos_Dialogo_HD_Ogre_Battle): arquivos, ligação nos
## dados com fallback, palco de 2 slots com destaque do falante, fatiamento 4×1 e fundos.

const ACT01 := "res://eras/act_01_tianxu/EraConfig_Act01.tres"
const PORTRAITS: Dictionary = {
	"res://eras/act_01_tianxu/art/portraits/dlg_youxia.png": 128,
	"res://eras/act_01_tianxu/art/portraits/dlg_ji_halberdier.png": 128,
	"res://eras/act_01_tianxu/art/portraits/dlg_fangshi.png": 128,
	"res://eras/act_01_tianxu/art/portraits/dlg_fubing.png": 128,
	"res://eras/act_01_tianxu/art/portraits/dlg_nubing_crossbow.png": 128,
	"res://eras/act_02_occitania/art/portraits/dlg_faydit.png": 128,
	"res://eras/act_01_tianxu/art/portraits/dlg_gao_shen.png": 192,
	"res://eras/act_02_occitania/art/portraits/dlg_abade_arnaut.png": 192,
	"res://eras/act_03_ash_and_steel/art/portraits/dlg_von_krell.png": 192,
	"res://eras/act_04_modern/art/portraits/dlg_diretor_panoptico.png": 192,
	"res://eras/act_05_technocracy/art/portraits/dlg_yaldabaoth.png": 192,
	"res://eras/act_05_technocracy/art/portraits/dlg_athoth.png": 192,
	"res://eras/act_05_technocracy/art/portraits/dlg_eloaiou.png": 192,
	"res://eras/act_05_technocracy/art/portraits/dlg_astaphaios.png": 192,
	"res://eras/act_05_technocracy/art/portraits/dlg_yao.png": 192,
	"res://eras/act_05_technocracy/art/portraits/dlg_sabaoth.png": 192,
	"res://eras/act_05_technocracy/art/portraits/dlg_adonin.png": 192,
	"res://eras/act_05_technocracy/art/portraits/dlg_sabbede.png": 192,
	"res://eras/act_01_tianxu/art/portraits/dlg_protagonist_act01.png": 192,
	"res://eras/act_02_occitania/art/portraits/dlg_protagonist_act02.png": 192,
	"res://eras/act_03_ash_and_steel/art/portraits/dlg_protagonist_act03.png": 192,
	"res://eras/act_04_modern/art/portraits/dlg_protagonist_act04.png": 192,
	"res://eras/act_05_technocracy/art/portraits/dlg_protagonist_act05.png": 192,
}
const PROTAGONIST_SHEETS: Array[String] = [
	"res://eras/act_01_tianxu/art/characters/protagonist/sheet_protagonist_act01_4x4.png",
	"res://eras/act_02_occitania/art/characters/protagonist/sheet_protagonist_act02_4x4.png",
	"res://eras/act_03_ash_and_steel/art/characters/protagonist/sheet_protagonist_act03_4x4.png",
	"res://eras/act_04_modern/art/characters/protagonist/sheet_protagonist_act04_4x4.png",
	"res://eras/act_05_technocracy/art/characters/protagonist/sheet_protagonist_act05_4x4.png",
]


func run(t: Node) -> void:
	var files_ok := true
	var bad := ""
	for path: String in PORTRAITS.keys():
		var tex := load(path) as Texture2D if ResourceLoader.exists(path) else null
		var img: Image = tex.get_image() if tex != null else null
		var size: int = PORTRAITS[path]
		if img == null or img.get_width() != size or img.get_height() != size \
				or img.get_pixel(0, 0).a > 0.01 or not _row_has_pixels(img, size - 1):
			files_ok = false
			bad += path.get_file() + " "
	t.check("dialogue_portraits_files_spec", files_ok, bad)

	EssenceState.reset_all()
	WorldState.reset_visible(1)
	var era := WorldState.load_era(ACT01)
	var youxia: UnitClassData = null
	var fallback_ok := true
	for cls: UnitClassData in era.unit_classes:
		if cls.class_id == "youxia":
			youxia = cls
		elif cls.dialogue_portrait_texture == null and cls.get_dialogue_portrait() != cls.portrait_texture:
			fallback_ok = false
	t.check("class_dialogue_portrait_wired", youxia != null and youxia.get_dialogue_portrait() != null
		and youxia.get_dialogue_portrait().resource_path.ends_with("dlg_youxia.png"))
	t.check("class_dialogue_portrait_fallback", fallback_ok)
	t.check("era_dialogue_portraits_boss", era.dialogue_portraits.has("gao_shen"))
	var boss := load("res://eras/act_01_tianxu/map/boss_chancellor_gao.tres") as ArchonBossData
	t.check("boss_dialogue_portrait_wired", boss != null and boss.dialogue_portrait_texture != null)

	var sheets_ok := true
	for path: String in PROTAGONIST_SHEETS:
		var sheet := load(path) as Texture2D if ResourceLoader.exists(path) else null
		sheets_ok = sheets_ok and sheet != null and sheet.get_width() == 1024 and sheet.get_height() == 1024
	t.check("protagonist_sheets_4x4", sheets_ok)
	var hero: UnitInstance = era.starting_squads[0].get_leader()
	t.check("protagonist_leader_appearance", hero != null and hero.get_anim_sheet() == hero.appearance_sheet
		and hero.appearance_sheet.resource_path.ends_with("sheet_protagonist_act01_4x4.png"))
	var plain := UnitInstance.create(youxia, "x", 1, 0)
	t.check("appearance_fallback_class_sheet", plain.get_anim_sheet() == youxia.anim_sheet_4x4)
	var saved := SaveSerializer._serialize_squad(era.starting_squads[0])
	var back := SaveSerializer._restore_squad(saved)
	t.check("appearance_survives_save", back.get_leader() != null
		and back.get_leader().appearance_sheet == hero.appearance_sheet)

	var stage := DialoguePortraitStage.new()
	t.get_tree().root.add_child(stage)
	await t.get_tree().process_frame
	stage.configure(era)
	var handled := stage.handle_signal("portrait|slot=right|id=gao_shen|expr=neutral", era)
	var ignored := not stage.handle_signal("effect|alignment=5", era)
	t.check("portrait_signal_shows_and_activates", handled and ignored
		and stage.get_portrait("right") != null and stage.get_active() == "right")
	WorldState.player_squads.clear()
	WorldState.player_squads.append(era.starting_squads[0].clone())
	stage.setup_defaults(era, null)
	t.check("protagonist_portrait_default_left", stage.get_portrait("left") != null
		and stage.get_portrait("left").resource_path.ends_with("dlg_protagonist_act01.png"))
	stage.handle_signal("portrait|slot=left|id=youxia", era)
	var left := stage.get_node("LeftSlot") as TextureRect
	var right := stage.get_node("RightSlot") as TextureRect
	await t.get_tree().create_timer(0.3).timeout
	var base_y := 360.0 - era.dialogue_box_margin_bottom - era.dialogue_box_size.y
	t.check("portrait_active_highlight", stage.get_active() == "left" and left.modulate == Color.WHITE
		and right.modulate.r < 0.6 and right.flip_h and not left.flip_h
		and absf(left.position.y + left.size.y + 2.0 - base_y) < 0.5)
	var sheet_img := Image.create(512, 128, false, Image.FORMAT_RGBA8)
	stage.show_portrait("left", ImageTexture.create_from_image(sheet_img), "sorrow")
	var sliced := stage.get_portrait("left") as AtlasTexture
	t.check("portrait_sheet_4x1_sliced", sliced != null and sliced.region == Rect2(256, 0, 128, 128))
	stage.queue_free()

	var trial := (load("res://core/ui/ArchonTrialScreen.tscn") as PackedScene).instantiate()
	t.check("archon_trial_background", (trial.get_node("Backdrop") as TextureRect).texture != null)
	trial.free()
	await t.get_tree().process_frame
	print("DIALOGUE_PORTRAITS_PASS")


func _row_has_pixels(img: Image, y: int) -> bool:
	for x: int in img.get_width():
		if img.get_pixel(x, y).a > 0.5:
			return true
	return false
