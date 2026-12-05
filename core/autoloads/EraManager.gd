extends Node
## Carregador modular da era ativa: guarda o EraConfig, aplica o Theme de UI e avisa o motor.
## O motor não muda entre atos; só os dados. WorldState.load_era(path) carrega o .tres e delega para cá.
## Registrado antes do WorldState em project.godot (o _ready do WorldState já chama load_era).

signal era_loaded(era_id: int)

## Era ativa. Fonte única: WorldState.era_config (saves e testes gravam direto nele).
var active_era: EraConfig:
	get:
		return WorldState.era_config


func load_era(config: EraConfig) -> void:
	if config == null:
		push_error("EraManager: EraConfig nulo")
		return
	WorldState.era_config = config
	WorldState.current_act = config.act_number
	get_tree().root.theme = config.ui_theme
	get_window().title = "Aeons"
	EventBus.era_loaded.emit(config)
	era_loaded.emit(config.act_number)
