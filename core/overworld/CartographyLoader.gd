class_name CartographyLoader
extends RefCounted
## Carrega e indexa grafos cartográficos JSON (nós, arestas ponderadas e locomoção).


static func load_json(path: String) -> Dictionary:
	if path.is_empty() or not FileAccess.file_exists(path):
		return {}
	var text: String = FileAccess.get_file_as_string(path)
	if text.is_empty():
		return {}
	var parsed: Variant = JSON.parse_string(text)
	return parsed as Dictionary if parsed is Dictionary else {}


## Constrói índice `"from->to" -> edge_dict` (duplica reverso se `bidirectional == true`)
## e guarda lista única em `_edges_list` para desenho/validação.
static func index_edges(cartography: Dictionary) -> Dictionary:
	var index: Dictionary = {"_edges": []}
	var edges: Array = cartography.get("edges", [])
	for raw_edge: Variant in edges:
		if not (raw_edge is Dictionary):
			continue
		var edge: Dictionary = raw_edge as Dictionary
		var from_id: String = String(edge.get("from", ""))
		var to_id: String = String(edge.get("to", ""))
		if from_id.is_empty() or to_id.is_empty():
			continue
		(index["_edges"] as Array).append(edge)
		index["%s->%s" % [from_id, to_id]] = edge
		if bool(edge.get("bidirectional", true)):
			index["%s->%s" % [to_id, from_id]] = edge
	return index


static func get_edge(edge_index: Dictionary, from_id: String, to_id: String) -> Dictionary:
	var key: String = "%s->%s" % [from_id, to_id]
	return edge_index.get(key, {}) as Dictionary


static func validate_graph(node_ids: Array[String], cartography: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var valid: Dictionary = {}
	for nid: String in node_ids:
		valid[nid] = true
	for raw_node: Variant in cartography.get("nodes", []):
		if raw_node is Dictionary:
			var jid: String = String((raw_node as Dictionary).get("id", ""))
			if not valid.has(jid):
				errors.append("Nó JSON ausente nos .tres: %s" % jid)
	for raw_edge: Variant in cartography.get("edges", []):
		if not (raw_edge is Dictionary):
			continue
		var edge: Dictionary = raw_edge as Dictionary
		var from_id: String = String(edge.get("from", ""))
		var to_id: String = String(edge.get("to", ""))
		if not valid.has(from_id):
			errors.append("Aresta %s 'from' inválido: %s" % [String(edge.get("id", "")), from_id])
		if not valid.has(to_id):
			errors.append("Aresta %s 'to' inválido: %s" % [String(edge.get("id", "")), to_id])
	return errors


static func movement_category(squad: SquadData) -> String:
	if squad == null:
		return "ground"
	if squad.is_airborne():
		return "flying"
	var living: Array[UnitInstance] = squad.get_living_units()
	if living.is_empty():
		return "ground"
	var first_mov: String = living[0].class_data.movement if living[0].class_data != null else "ground"
	if first_mov in ["cavalry", "mechanized", "rail", "naval", "vehicle", "metro_rail", "aerial"]:
		for unit: UnitInstance in living:
			if unit.class_data == null or unit.class_data.movement != first_mov:
				return "ground"
		return first_mov
	return "ground"


static func allows_movement(edge: Dictionary, movement_cat: String) -> bool:
	var allowed: Array = edge.get("allowed_movement", [])
	if allowed.is_empty():
		return true
	if movement_cat in allowed:
		return true
	if movement_cat == "flying" and "aerial" in allowed:
		return true
	if movement_cat == "aerial" and "flying" in allowed:
		return true
	return false


## Fórmula canônica: effective_hours = (base_hours * cost) / speed_modifier
## `flying`/`aerial` ignoram mult > 1.0; ferrovias aliadas 0.65x; metrô aliado 0.6x; dia/noite urbano.
static func effective_hours(
	edge: Dictionary,
	speed_modifier: float,
	is_flying: bool,
	same_faction_origin: bool = false,
	movement_cat: String = "ground",
	time_of_day: String = "day"
) -> float:
	var base_hours: float = maxf(float(edge.get("base_hours", 4.0)), 0.1)
	var mult: float = float(edge.get("movement_cost_multiplier", 1.0))
	var cost: float = minf(mult, 1.0) if is_flying else mult
	if not is_flying and same_faction_origin:
		if bool(edge.get("is_railway", false)) and movement_cat in ["ground", "mechanized"]:
			cost *= 0.65
		elif bool(edge.get("is_metro", false)):
			cost *= 0.6
	var ter: String = String(edge.get("terrain_type", ""))
	if not is_flying and ter in ["expressway", "urban_avenue"] and time_of_day == "day":
		cost *= 1.2
	elif not is_flying and ter == "expressway" and time_of_day == "night":
		cost *= 0.8
	return (base_hours * cost) / maxf(speed_modifier, 0.1)


static func edge_march_speed(token: SquadToken, edge: Dictionary, positions: Dictionary, fallback_speed: float) -> float:
	if edge.is_empty() or not token.is_moving():
		return fallback_speed
	var from_pos: Vector2 = positions.get(token.squad.current_node_id, token.position)
	var to_pos: Vector2 = positions.get(token.path[0], token.position)
	var edge_dist: float = maxf(from_pos.distance_to(to_pos), 40.0)
	var speed_mod: float = token.squad.march_factor(WorldState.time_of_day)
	if token.is_player():
		speed_mod *= WorldState.item_march_multiplier()
	if token.squad.is_patrol():
		speed_mod *= PatrolAI.SPEED_FACTOR
	var same_fac: bool = WorldState.get_node_faction(token.squad.current_node_id) == token.squad.faction
	var mov_cat: String = movement_category(token.squad)
	var is_air: bool = token.squad.is_airborne() or mov_cat == "aerial"
	var hours: float = effective_hours(edge, speed_mod, is_air, same_fac, mov_cat, WorldState.time_of_day)
	return edge_dist / maxf(hours * 0.5, 0.25)
