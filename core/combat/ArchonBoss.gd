class_name ArchonBoss
extends Node2D
## Controlador de combate 2D para chefes de ato (grade 4x2, HP e Moral, Derrota Falsa nos Atos I-IV).

enum BossState { IDLE, TELEGRAPHING, ACTING, PHASE_TRANSITION, DEFEATED }

enum DefeatOutcome {
	NONE,
	HP_SHATTERED,       ## Derrota pela força (Linha Revolucionária)
	MORALE_BROKEN,      ## Rendição / colapso de legitimidade (Linha Pacifista)
	FALSE_DEFEAT_ARCHON,
}

signal stats_changed(current_hp: int, max_hp: int, current_morale: int, max_morale: int)
signal phase_changed(new_phase: int, distortion_level: float)
signal protocol_telegraphed(protocol_data: Dictionary)
signal action_executed(action_data: Dictionary, computed_hp_damage: int, computed_morale_damage: int)
signal attack_impact_reached(action_data: Dictionary)
signal simulacrum_glitch_triggered(intensity: float, era_id: int)
signal false_defeat_triggered(era_id: int, timeline_id: StringName, essence_echo: Dictionary)
signal boss_defeated(outcome: DefeatOutcome, essence_echo: Dictionary)

@export var boss_data: ArchonBossData
@export var sprite_node_path: NodePath = ^"Sprite2D"
@export var aura_light_path: NodePath = ^"AuraLight2D"

var current_hp: int = 0
var current_morale: int = 0
var current_phase: int = 1
var current_state: BossState = BossState.IDLE
var pending_protocol: Dictionary = {}
var turn_counter: int = 0
var _sprite: Sprite2D = null
var _aura_light: PointLight2D = null
var _base_position: Vector2 = Vector2.ZERO
var _anim_timer: float = 0.0
var _anim_col: int = 0
var _impact_fired: bool = false
var _active_action: Dictionary = {}

func _ready() -> void:
	_base_position = position
	_sprite = get_node_or_null(sprite_node_path) as Sprite2D
	_aura_light = get_node_or_null(aura_light_path) as PointLight2D
	if boss_data != null:
		initialize(boss_data)

func initialize(data: ArchonBossData) -> void:
	assert(data != null and data.is_valid(), "ArchonBoss requer um ArchonBossData válido.")
	boss_data = data
	current_hp = boss_data.max_hp
	current_morale = boss_data.max_morale
	current_phase = 1
	current_state = BossState.IDLE
	pending_protocol = {}
	turn_counter = 0
	_anim_timer = 0.0
	_anim_col = 0
	_apply_visual_setup()
	stats_changed.emit(current_hp, boss_data.max_hp, current_morale, boss_data.max_morale)

func _process(delta: float) -> void:
	if _sprite == null or boss_data == null:
		return
	var cols: int = maxi(1, boss_data.hframes)
	match current_state:
		BossState.IDLE, BossState.PHASE_TRANSITION:
			_step_loop_row(delta, boss_data.idle_row, boss_data.idle_fps, cols)
		BossState.DEFEATED:
			_step_loop_row(delta, boss_data.idle_row, boss_data.idle_fps * 0.5, cols)
		BossState.TELEGRAPHING:
			_step_loop_row(delta, boss_data.idle_row, boss_data.idle_fps * 1.5, cols)
		BossState.ACTING:
			_step_attack_row(delta, cols)

func _step_loop_row(delta: float, row: int, fps: float, cols: int) -> void:
	var frame_dur: float = 1.0 / maxf(fps, 0.5)
	_anim_timer += delta
	if _anim_timer >= frame_dur:
		_anim_timer -= frame_dur
		_anim_col = (_anim_col + 1) % cols
		_set_sheet_frame(row, _anim_col, cols)

func _step_attack_row(delta: float, cols: int) -> void:
	var frame_dur: float = 1.0 / maxf(boss_data.attack_fps, 1.0)
	_anim_timer += delta
	if _anim_timer < frame_dur:
		return
	_anim_timer -= frame_dur
	if not _impact_fired and _anim_col >= clampi(boss_data.attack_impact_frame, 0, cols - 1):
		_impact_fired = true
		attack_impact_reached.emit(_active_action)
	_anim_col += 1
	if _anim_col >= cols:
		_anim_col = 0
		current_state = BossState.IDLE
		_set_sheet_frame(boss_data.idle_row, 0, cols)
	else:
		_set_sheet_frame(boss_data.attack_row, _anim_col, cols)

func _set_sheet_frame(row: int, col: int, cols: int) -> void:
	var total: int = maxi(1, _sprite.hframes * _sprite.vframes)
	_sprite.frame = clampi(row * cols + col, 0, total - 1)

## Aplica dano físico/arcano (HP) e/ou ideológico (Moral).
func apply_damage(raw_hp_damage: int, raw_morale_damage: int = 0, is_arcane: bool = false, player_doctrine: int = 0, player_alignment: int = 50) -> Dictionary:
	if current_state == BossState.DEFEATED or boss_data == null:
		return {"hp_dealt": 0, "morale_dealt": 0, "defeated": true}
	var defense: int = boss_data.ideological_defense if is_arcane else boss_data.physical_defense
	var hp_dealt: int = maxi(1, raw_hp_damage - int(defense * 0.5)) if raw_hp_damage > 0 else 0
	var morale_dealt: int = 0
	if raw_morale_damage > 0 and not boss_data.immune_to_morale_break:
		var pacifist_bonus: float = 1.0 + clampf(float(-player_doctrine) / 200.0, 0.0, 0.35)
		morale_dealt = maxi(1, int(round((raw_morale_damage - boss_data.ideological_defense * 0.35) * pacifist_bonus)))
	current_hp = maxi(0, current_hp - hp_dealt)
	current_morale = maxi(0, current_morale - morale_dealt)
	_play_hit_feedback(hp_dealt > 0, morale_dealt > 0)
	stats_changed.emit(current_hp, boss_data.max_hp, current_morale, boss_data.max_morale)
	if current_hp <= 0:
		_handle_defeat(DefeatOutcome.HP_SHATTERED, player_doctrine, player_alignment)
		return {"hp_dealt": hp_dealt, "morale_dealt": morale_dealt, "defeated": true}
	if current_morale <= 0 and not boss_data.immune_to_morale_break:
		_handle_defeat(DefeatOutcome.MORALE_BROKEN, player_doctrine, player_alignment)
		return {"hp_dealt": hp_dealt, "morale_dealt": morale_dealt, "defeated": true}
	_evaluate_phase_transition()
	return {"hp_dealt": hp_dealt, "morale_dealt": morale_dealt, "defeated": false}

## Executa a ação do chefe na rodada do combate 3x2.
func execute_turn(is_in_front_row: bool, player_doctrine: int = 0, player_alignment: int = 50) -> Dictionary:
	if current_state == BossState.DEFEATED or boss_data == null:
		return {}
	turn_counter += 1
	current_state = BossState.ACTING
	var chosen_action: Dictionary
	if not pending_protocol.is_empty():
		chosen_action = pending_protocol.duplicate(true)
		pending_protocol.clear()
		if boss_data.archon_distortion_intensity > 0.0:
			simulacrum_glitch_triggered.emit(boss_data.archon_distortion_intensity * float(current_phase) * 0.5, boss_data.era_id)
	else:
		chosen_action = boss_data.front_row_action.duplicate(true) if is_in_front_row else boss_data.back_row_action.duplicate(true)
	var is_arcane: bool = bool(chosen_action.get("is_arcane", false))
	var base_power: float = float(boss_data.arcane_tech_power if is_arcane else boss_data.attack_power)
	var doctrine_mult: float = boss_data.counter_revolutionary_mult if player_doctrine > 25 else (boss_data.counter_pacifist_mult if player_doctrine < -25 else 1.0)
	var phase_scaling: float = 1.0 + float(current_phase - 1) * 0.15
	var alignment_gap: float = absf(float(player_alignment - boss_data.alignment)) / 100.0
	var computed_hp_damage: int = maxi(1, int(round(base_power * float(chosen_action.get("power_mult", 1.0)) * phase_scaling * doctrine_mult)))
	var computed_morale_damage: int = int(round(float(chosen_action.get("morale_damage", 0)) * (1.0 + alignment_gap * 0.25)))
	_active_action = chosen_action
	action_executed.emit(chosen_action, computed_hp_damage, computed_morale_damage)
	if _sprite != null and is_inside_tree():
		_anim_timer = 0.0
		_anim_col = 0
		_impact_fired = false
		_set_sheet_frame(boss_data.attack_row, 0, maxi(1, boss_data.hframes))
	else:
		current_state = BossState.IDLE
	return {"action": chosen_action, "hp_damage": computed_hp_damage, "morale_damage": computed_morale_damage, "phase": current_phase, "turn": turn_counter}

func get_effective_vitality_ratio() -> float:
	if boss_data == null or boss_data.max_hp <= 0:
		return 0.0
	var hp_ratio: float = float(current_hp) / float(boss_data.max_hp)
	if boss_data.immune_to_morale_break or boss_data.max_morale <= 0:
		return hp_ratio
	return minf(hp_ratio, float(current_morale) / float(boss_data.max_morale))

func _evaluate_phase_transition() -> void:
	var ratio: float = get_effective_vitality_ratio()
	var target_phase: int = current_phase
	if current_phase < 3 and ratio <= boss_data.phase_3_threshold:
		target_phase = 3
	elif current_phase < 2 and ratio <= boss_data.phase_2_threshold:
		target_phase = 2
	if target_phase == current_phase:
		return
	current_phase = target_phase
	current_state = BossState.PHASE_TRANSITION
	var distortion: float = clampf(boss_data.archon_distortion_intensity * (float(current_phase) / 2.0), 0.0, 1.0)
	_update_distortion_shader(distortion)
	if _aura_light != null:
		_aura_light.color = boss_data.phase_shift_light_color
		_aura_light.energy = 2.0
	phase_changed.emit(current_phase, distortion)
	simulacrum_glitch_triggered.emit(distortion, boss_data.era_id)
	var protocol: Dictionary = boss_data.get_protocol_for_phase(current_phase)
	if not protocol.is_empty():
		pending_protocol = protocol
		current_state = BossState.TELEGRAPHING
		protocol_telegraphed.emit(protocol)
	else:
		current_state = BossState.IDLE

func _handle_defeat(raw_outcome: DefeatOutcome, player_doctrine: int, player_alignment: int) -> void:
	current_state = BossState.DEFEATED
	var essence_echo: Dictionary = {
		"boss_id": boss_data.boss_id, "era_id": boss_data.era_id,
		"echo_key": boss_data.essence_echo_key, "echo_note": boss_data.essence_echo_note,
		"defeat_method": "morale_broken" if raw_outcome == DefeatOutcome.MORALE_BROKEN else "hp_shattered",
		"player_doctrine": player_doctrine, "player_alignment": player_alignment, "turns_taken": turn_counter,
	}
	_record_echo_in_essence_state(essence_echo)
	if boss_data.triggers_false_defeat:
		simulacrum_glitch_triggered.emit(1.0, boss_data.era_id)
		false_defeat_triggered.emit(boss_data.era_id, boss_data.false_defeat_timeline_id, essence_echo)
		boss_defeated.emit(DefeatOutcome.FALSE_DEFEAT_ARCHON, essence_echo)
	else:
		boss_defeated.emit(raw_outcome, essence_echo)

func _record_echo_in_essence_state(essence_echo: Dictionary) -> void:
	var essence_state: Node = get_node_or_null("/root/EssenceState")
	if essence_state != null and essence_state.has_method("record_archon_echo"):
		essence_state.call("record_archon_echo", essence_echo)

func _apply_visual_setup() -> void:
	if _sprite != null and boss_data.sprite_texture != null:
		if boss_data.normal_map_texture != null:
			var canvas_tex := CanvasTexture.new()
			canvas_tex.diffuse_texture = boss_data.sprite_texture
			canvas_tex.normal_texture = boss_data.normal_map_texture
			_sprite.texture = canvas_tex
		else:
			_sprite.texture = boss_data.sprite_texture
		_sprite.hframes = maxi(1, boss_data.hframes)
		_sprite.vframes = maxi(1, boss_data.vframes)
		_sprite.flip_h = boss_data.face_left_in_battle
		_set_sheet_frame(boss_data.idle_row, 0, _sprite.hframes)
	if _aura_light != null:
		_aura_light.color = boss_data.accent_light_color
		_aura_light.energy = 1.15
	_update_distortion_shader(0.0)

func _update_distortion_shader(intensity: float) -> void:
	var mat := _sprite.material as ShaderMaterial if _sprite != null else null
	if mat != null:
		mat.set_shader_parameter("glitch_intensity", intensity)

func _play_hit_feedback(took_hp: bool, took_morale: bool) -> void:
	if _sprite == null or not is_inside_tree():
		return
	var flash_color: Color = Color(1.0, 0.88, 0.5, 1.0) if (took_hp and took_morale) else (Color(1.0, 0.45, 0.45, 1.0) if took_hp else Color(0.55, 0.9, 1.0, 1.0))
	var tween: Tween = create_tween()
	tween.tween_property(_sprite, "modulate", flash_color, 0.06)
	tween.parallel().tween_property(self, "position", _base_position + Vector2(6.0, 0.0), 0.05)
	tween.tween_property(self, "position", _base_position, 0.08)
	tween.parallel().tween_property(_sprite, "modulate", Color.WHITE, 0.12)
