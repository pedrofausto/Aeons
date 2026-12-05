class_name EraConfig
extends Resource
## Tema UI, paleta, vocabulário, regras extras e lista de nós/unidades de uma era.

@export var act_number: int = 1
@export var era_slug: String = ""                      # pasta da era, ex.: "act_01_tianxu"
@export var is_virtual_layer: bool = false            # camada virtual (Atos IV–V)
@export var era_title: String = ""
@export var window_title: String = ""
@export var ui_theme: Theme
@export var palette_shader: ShaderMaterial                      # Pós-processo de paleta (opcional)
@export_enum("PHYSICAL_WAR", "RESOURCE_NETWORK", "VIRTUAL_COGNITIVE")
var reality_layer: String = "PHYSICAL_WAR"
@export_enum("camp", "clandestine_physical", "ephemeral_metaphysical")
var interlude_style: String = "camp"

@export_group("Vocabulário da UI")
@export var resource_label: String = "Ouro"          # "Ouro" | "Capital" | "Dados" | "Sinal"
@export var hp_label: String = "HP"                  # "HP" | "Sigilo" | "Sinal"
@export var morale_label: String = "Moral"           # "Moral" | "Credibilidade" | "Lucidez"
@export var alignment_label: String = "Alinhamento"
@export var support_label: String = "Apoio Popular"
@export var doctrine_label: String = "Doutrina"
@export var day_label: String = "Dia"
@export var time_of_day_labels: Dictionary = {"day": "☀", "night": "☾"}
## Rótulos das ordens táticas, na ordem de TacticalOrder.Order (NONE, FOCUS_LEADER, FOCUS_WEAK, SPARE, DEFEND).
@export var order_labels: PackedStringArray = ["Sem Ordem", "Focar Líder", "Focar Fraco", "Poupar/Render", "Defender"]
## Rótulos de desfecho do combate (chaves: victory, defeat, annihilation, morale_break, timeout).
@export var outcome_labels: Dictionary = {
	"victory": "Vitória", "defeat": "Derrota",
	"annihilation": "Aniquilação", "morale_break": "Rendição por Moral", "timeout": "Retirada",
}

@export_group("Paleta")
@export var color_player: Color = Color(0.85, 0.7, 0.35)
@export var color_enemy: Color = Color(0.75, 0.2, 0.2)
@export var color_neutral: Color = Color(0.55, 0.55, 0.55)
@export var color_background: Color = Color(0.08, 0.09, 0.08)
@export var color_road: Color = Color(0.45, 0.4, 0.3)
@export var color_sea_lane: Color = Color(0.35, 0.55, 0.65)  # Rotas marítimas (nós SEA)

@export_group("Interlúdio (Dialogic, resolução lógica 640x360)")
@export var interlude_backdrop: PackedScene     # Cenário da era (paralaxe); o core só traz céu e lanterna
@export var dialogue_font_size: int = 9
@export var dialogue_box_size: Vector2 = Vector2(520, 70)
@export var dialogue_box_margin_bottom: int = 8
## Retratos de personagens nomeados fora de uma classe fixa (speaker_id → Texture2D).
@export var dialogue_portraits: Dictionary = {}

@export_group("Regras Extras")
@export var enable_siege_water_rule: bool = false    # Ato II (Carcassonne)
@export var enable_offmap_artillery: bool = false    # Ato III (Grandes Guerras)
@export var enable_network_hack: bool = false        # Atos IV-V
@export var dissolve_interlude_shader: Shader        # Ato V (Encontros efêmeros)

@export_group("Conteúdo")
@export var map_nodes: Array[MapNodeData] = []
@export var unit_classes: Array[UnitClassData] = []
@export var starting_squads: Array[SquadData] = []
@export var enemy_patrols: Array[SquadData] = []       # Esquadrões com patrol_route
@export var encounter_tables: Array[Resource] = []     # EncounterTable por província/região
@export var item_catalog: Array[ItemData] = []         # Itens da era (nomes para a UI)
@export var max_roaming_squads: int = 2

@export_group("Ritmo de XP")
@export var xp_per_victory: int = 45
@export var xp_per_defeat: int = 15
@export var xp_per_level_gap: int = 0      # Bônus por nível médio do inimigo acima do jogador
@export var victory_text: String = ""

@export_group("Clímax e Derrota Falsa")
@export var protagonist_name: String = ""                   # Registrado em EssenceState.act_records
@export_file("*.dtl") var climax_timelines: Array[String] = []  # Tocadas em ordem ao vencer o ato
@export var false_defeat_id: String = ""                    # Ex.: "act2_montsegur_pyre"
@export_multiline var chronicle_end_text: String = ""        # Tela final quando ainda não há próximo ato
@export var act_record_fields: Dictionary = {}               # campo -> "echo:<chave>" | "flag:<flag>"
@export var recruit_message: String = "%s se junta à %s."        # (recrutado, esquadrão)
@export var item_message: String = "Obtido: %s"
@export var promotion_title: String = "Promoções"
@export var promotion_requires: String = "requer %s (você tem %d)"
@export var promotion_consumes: String = "consome 1 %s (você tem %d)"
@export var promotion_doctrine: String = "requer %s entre %+d e %+d"
@export var promotion_forbidden: String = "recusa a promoção nesta região"
@export var close_label: String = "Fechar"
@export var siege_thirst_message: String = "Sede em %s."
@export var siege_preaching_message: String = "Pregação sob as muralhas de %s."
@export var siege_surrender_message: String = "%s se rende intacta."
@export var equipment_title: String = "Equipamentos"
@export var equipment_button_label: String = "⚔ Equipar"
@export_file("*.tres") var next_era_config: String = ""

@export_group("Artes de Cenário (opcionais)")
@export var map_texture: Texture2D
@export var map_canvas_size: Vector2 = Vector2(640, 360)
@export_file("*.json") var cartography_json_path: String = ""
@export var battle_backdrop: Texture2D


func get_item_name(item_id: String) -> String:
	for item: ItemData in item_catalog:
		if item.item_id == item_id:
			return item.display_name
	return item_id


func get_order_label(order: int) -> String:
	return order_labels[order] if order >= 0 and order < order_labels.size() else str(order)


func get_outcome_label(key: String) -> String:
	return String(outcome_labels.get(key, key))


func color_for_faction(faction_id: String) -> Color:
	match faction_id:
		"player":
			return color_player
		"enemy":
			return color_enemy
	return color_neutral
