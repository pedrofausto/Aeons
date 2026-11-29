class_name DangerMeter
extends Node
## Acumula risco de emboscada (`0..100`) durante a marcha em arestas (+25% à noite).

signal ambush_triggered(token: SquadToken, edge: Dictionary)

const NIGHT_MULTIPLIER: float = 1.25
const HOURS_PER_SECOND: float = 2.0

var values: Dictionary = {}
var _ambush_count: int = 0


func reset_all() -> void:
	values.clear()
	_ambush_count = 0


func get_value(squad_id: String) -> float:
	return float(values.get(squad_id, 0.0))


func get_ambush_count() -> int:
	return _ambush_count


static func effective_danger_rate(
	edge: Dictionary,
	time_of_day: String,
	movement_cat: String = "ground",
	power_sabotaged: bool = false,
	jamming_active: bool = false,
	theater_id: String = ""
) -> float:
	var rate: float = float(edge.get("danger_rate_per_hour", 0.0))
	if rate <= 0.0:
		return 0.0
	if bool(edge.get("is_metro", false)):
		return rate
	var ter: String = String(edge.get("terrain_type", ""))
	var monitored: bool = bool(edge.get("surveillance_monitored", false))
	var mult: float = 1.0
	if monitored:
		if time_of_day == "night":
			mult *= 1.35
		if power_sabotaged:
			mult *= 0.70
	elif time_of_day == "night":
		mult *= NIGHT_MULTIPLIER
	if ter == "blind_alleys":
		mult *= 0.65
	if time_of_day == "day" and ter in ["expressway", "urban_avenue"] and movement_cat == "ground":
		mult *= 0.75
	if jamming_active and movement_cat in ["aerial", "flying"] and theater_id in ["th_serra_antenas", "th_distrito_financeiro", "th_datacenters"]:
		mult *= 1.60
	return rate * mult


func accumulate(token: SquadToken, edge: Dictionary, delta: float, time_of_day: String) -> bool:
	if token == null or token.squad == null or edge.is_empty():
		return false
	var mov_cat: String = CartographyLoader.movement_category(token.squad)
	var power_sabotaged: bool = WorldState.get_node_faction("n4_termeletrica") == "player"
	var jamming_active: bool = WorldState.get_node_faction("n4_serra_jamming") == "enemy"
	var rate: float = effective_danger_rate(edge, time_of_day, mov_cat, power_sabotaged, jamming_active)
	if rate <= 0.0:
		return false
	var sid: String = token.squad.squad_id
	var next_val: float = get_value(sid) + rate * (delta * HOURS_PER_SECOND)
	if next_val >= 100.0:
		values[sid] = 0.0
		_ambush_count += 1
		ambush_triggered.emit(token, edge)
		return true
	values[sid] = next_val
	return false


func spawn_ambush_if_ready(map: OverworldMap, token: SquadToken) -> void:
	var era: EraConfig = WorldState.era_config
	if era == null or era.encounter_tables.is_empty() or map._is_busy():
		return
	var node_id: String = token.path[0] if token.is_moving() else token.squad.current_node_id
	var region: String = (map.nodes[node_id] as MapNode).data.region_id if map.nodes.has(node_id) else ""
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([WorldState.current_act, WorldState.day_count, WorldState.time_of_day, _ambush_count])
	for res: Resource in era.encounter_tables:
		var table := res as EncounterTable
		if table == null or (not region.is_empty() and table.region_id != region):
			continue
		var entry: EncounterEntry = table.pick(rng, WorldState.time_of_day, map.spawner.party_level(), region)
		if entry != null:
			var ambush_sq: SquadData = entry.squad.clone()
			ambush_sq.current_node_id = node_id
			ambush_sq.is_roaming = true
			var foe := map.spawn_token(ambush_sq)
			foe.position = token.position
			map._director.start_battle(token, foe)
			return
