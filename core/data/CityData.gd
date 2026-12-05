class_name CityData
extends Resource
## Cidade/nó conquistável no formato enxuto do Marco 1 (província, renda diária, apoio inicial e
## timeline de liberação). O mapa jogável ainda usa MapNodeData (grafo, guarnição, cerco); CityData é
## o contrato de dados de província para as eras novas. Só dados: nenhuma lógica aqui.

enum NodeType { CITY, FORTRESS, PORT, SERVER_NODE, LATENCY_RIFT }

@export var node_id: String = ""
@export var display_name: String = ""
@export var province_name: String = ""
@export var node_type: NodeType = NodeType.CITY
@export var daily_resource_yield: int = 10                    # moeda do ato por dia sob controle aliado
@export var initial_faction: String = "neutral"               # "player" | "enemy" | "neutral"
@export_range(0, 100) var starting_popular_support: int = 50
@export_file("*.dtl") var liberation_dialogic_timeline: String = ""
