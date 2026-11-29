class_name ArchonBossData
extends Resource
## Ficha de dados (.tres) para chefes de ato e Avatares dos Arcontes.
## Desacopla os dados de cada uma das 5 eras da lógica em ArchonBoss.gd.

enum EraId {
	ACT_1_CHINA = 1,
	ACT_2_OCCITANIA = 2,
	ACT_3_WORLD_WARS = 3,
	ACT_4_MODERN = 4,
	ACT_5_TECHNOCRACY = 5,
}

enum CombatDomain {
	PHYSICAL_WARFARE,       ## Atos I–III: combate corporal, cerco e artilharia
	RESOURCE_AND_SIGNAL,    ## Ato IV: disputa de infraestrutura, dados e narrativa
	VIRTUAL_COGNITIVE,      ## Ato V: combate na rede neural dos Arcontes
}

@export_group("Identidade e Era")
@export var boss_id: StringName = &"act1_chancellor_gao"
@export var display_name: String = "Chanceler Gao Shen"
@export var title_epithet: String = "Guardião do Selo de Ferro"
@export var era_id: EraId = EraId.ACT_1_CHINA
@export var combat_domain: CombatDomain = CombatDomain.PHYSICAL_WARFARE
@export var occupies_double_slot: bool = false ## Ocupa 2 espaços na grade 3x2

@export_group("Atributos Base (HP e Moral)")
@export_range(100, 99999, 10) var max_hp: int = 1200
@export_range(50, 9999, 10) var max_morale: int = 600 ## Zerado pela linha Pacifista
@export_range(1, 500, 1) var attack_power: int = 48
@export_range(1, 500, 1) var arcane_tech_power: int = 42
@export_range(0, 200, 1) var physical_defense: int = 26
@export_range(0, 200, 1) var ideological_defense: int = 22 ## Resistência a ataques de Moral
@export_range(1, 100, 1) var initiative: int = 18

@export_group("Alinhamento e Reação de Doutrina")
@export_range(0, 100, 1) var alignment: int = 20 ## 0 = Controle/Tirania, 100 = Compaixão/Liberdade
@export var counter_revolutionary_mult: float = 1.15
@export var counter_pacifist_mult: float = 1.10
@export var immune_to_morale_break: bool = false

@export_group("Fases de Combate (Limiares)")
@export_range(0.1, 0.9, 0.05) var phase_2_threshold: float = 0.65
@export_range(0.05, 0.6, 0.05) var phase_3_threshold: float = 0.30
## Intensidade da distorção visual/sonora dos Arcontes (sutil no Ato I -> explícita no Ato V)
@export_range(0.0, 1.0, 0.05) var archon_distortion_intensity: float = 0.15

@export_group("Ações Táticas por Fileira e Protocolos")
@export var front_row_action: Dictionary = {
	"id": "iron_decree_strike",
	"name": "Golpe do Selo de Ferro",
	"power_mult": 1.2,
	"morale_damage": 15,
	"target_scope": "front",
	"is_arcane": false,
}

@export var back_row_action: Dictionary = {
	"id": "edict_of_obedience",
	"name": "Édito de Obediência",
	"power_mult": 0.95,
	"morale_damage": 35,
	"target_scope": "all",
	"is_arcane": true,
}

@export var phase_protocols: Array[Dictionary] = [
	{
		"phase": 2,
		"id": "containment_mandate",
		"name": "Mandato de Contenção",
		"power_mult": 1.35,
		"morale_damage": 45,
		"target_scope": "all",
		"is_arcane": true,
		"telegraph_text": "O céu sobre o campo de batalha parece perder o ritmo por um instante...",
	},
	{
		"phase": 3,
		"id": "simulacrum_lock",
		"name": "Selo da Abóbada Fechada",
		"power_mult": 1.65,
		"morale_damage": 70,
		"target_scope": "all",
		"is_arcane": true,
		"telegraph_text": "O tempo congela em um brilho de bronze antinatural.",
	},
]

@export_group("Narrativa, Derrota Falsa e Eco dos Arcontes")
## Nos Atos I–IV, vencer o chefe aciona a 'derrota falsa' dos Arcontes e transfere a essência.
@export var triggers_false_defeat: bool = true
@export var false_defeat_timeline_id: StringName = &"act1_tiandu_eclipse"
@export var true_victory_timeline_id: StringName = &"act5_archon_shattered"
@export var essence_echo_key: StringName = &"echo_act1_heaven_vault"
@export var essence_echo_note: String = "O poder central foi quebrado, mas a abóbada fechou-se antes da libertação."

@export_group("Visual e Áudio (Opcional)")
@export var sprite_texture: Texture2D
@export var normal_map_texture: Texture2D ## Gerado no Laigter para reagir a PointLight2D
@export var dialogue_portrait_texture: Texture2D ## Retrato de diálogo 192×192 (opcional)
@export var accent_light_color: Color = Color(0.95, 0.72, 0.32, 1.0)
@export var phase_shift_light_color: Color = Color(1.0, 0.72, 0.28, 1.0)
@export var boss_music_track_id: StringName = &"bgm_act1_archon"

@export_group("Animação 4x2 (Opcional)")
@export var hframes: int = 4
@export var vframes: int = 2
@export var idle_row: int = 0
@export var attack_row: int = 1
@export var idle_fps: float = 6.0
@export var attack_fps: float = 10.0
@export var attack_impact_frame: int = 2
@export var face_left_in_battle: bool = true
@export_multiline var false_defeat_quote: String = ""


func get_protocol_for_phase(phase_number: int) -> Dictionary:
	for protocol: Dictionary in phase_protocols:
		if int(protocol.get("phase", 0)) == phase_number:
			return protocol
	return {}


func is_valid() -> bool:
	return not boss_id.is_empty() and max_hp > 0 and max_morale > 0
