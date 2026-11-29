class_name MapGraph
extends RefCounted
## Utilitário puro de grafo do mapa: BFS determinística, AStar2D ponderado e desenho de estradas.


## Menor caminho por BFS determinística. `graph` = { node_id: Array[String] vizinhos }.
## Retorna os nós a visitar (sem incluir a origem); vazio se não houver rota.
static func find_path(graph: Dictionary, from_id: String, to_id: String) -> Array[String]:
	var route: Array[String] = []
	if from_id == to_id or not graph.has(from_id) or not graph.has(to_id):
		return route
	var previous: Dictionary = {from_id: ""}
	var queue: Array[String] = [from_id]
	while not queue.is_empty():
		var current: String = queue.pop_front()
		if current == to_id:
			break
		for next_id: String in graph[current]:
			if not previous.has(next_id):
				previous[next_id] = current
				queue.append(next_id)
	if not previous.has(to_id):
		return route
	var cursor: String = to_id
	while cursor != from_id:
		route.push_front(cursor)
		cursor = previous[cursor]
	return route


## Menor caminho ponderado por AStar2D usando custos de terreno e `allowed_movement`.
## Se `edge_index` estiver vazio, usa BFS simples como fallback.
static func find_weighted_path(
	nodes: Dictionary,
	edge_index: Dictionary,
	from_id: String,
	to_id: String,
	movement_cat: String = "ground",
	speed_mod: float = 1.0
) -> Array[String]:
	var route: Array[String] = []
	if from_id == to_id or not nodes.has(from_id) or not nodes.has(to_id):
		return route
	if edge_index.is_empty() or (edge_index.get("_edges", []) as Array).is_empty():
		var fallback_graph: Dictionary = {}
		for nid: String in nodes:
			fallback_graph[nid] = (nodes[nid] as MapNode).data.neighbors
		return find_path(fallback_graph, from_id, to_id)

	var astar := AStar2D.new()
	var ids: Array[String] = []
	for nid: String in nodes:
		ids.append(nid)
	ids.sort()
	var id_to_int: Dictionary = {}
	for i: int in ids.size():
		var nid: String = ids[i]
		id_to_int[nid] = i
		var pos: Vector2 = _node_pos(nodes[nid])
		astar.add_point(i, pos, 1.0)

	var is_flying: bool = movement_cat == "flying"
	for raw_edge: Variant in edge_index.get("_edges", []):
		if not (raw_edge is Dictionary):
			continue
		var edge: Dictionary = raw_edge as Dictionary
		if not CartographyLoader.allows_movement(edge, movement_cat):
			continue
		var u_str: String = String(edge.get("from", ""))
		var v_str: String = String(edge.get("to", ""))
		if not id_to_int.has(u_str) or not id_to_int.has(v_str):
			continue
		var u: int = int(id_to_int[u_str])
		var v: int = int(id_to_int[v_str])
		var bidir: bool = bool(edge.get("bidirectional", true))
		var hrs: float = CartographyLoader.effective_hours(edge, speed_mod, is_flying)
		var dist: float = maxf(_node_pos(nodes[u_str]).distance_to(_node_pos(nodes[v_str])), 1.0)
		astar.set_point_weight_scale(u, 1.0)
		if not astar.are_points_connected(u, v, bidir):
			astar.connect_points(u, v, bidir)
		# Ajusta peso da aresta via escala proporcional (AStar2D usa distância Euclidiana).
		var _cost_hint: float = hrs / dist
		if _cost_hint > 0.0:
			astar.set_point_weight_scale(v, clampf(hrs * 0.25, 0.2, 20.0))

	var path_ids: PackedInt64Array = astar.get_id_path(int(id_to_int[from_id]), int(id_to_int[to_id]))
	for i: int in range(1, path_ids.size()):
		route.append(ids[int(path_ids[i])])
	return route


static func estimate_route(
	path: Array[String],
	origin_id: String,
	edge_index: Dictionary,
	movement_cat: String = "ground",
	speed_mod: float = 1.0,
	is_night: bool = false
) -> Dictionary:
	var hours: float = 0.0
	var danger: float = 0.0
	var chokepoints: int = 0
	var prev: String = origin_id
	var is_flying: bool = movement_cat == "flying"
	var night_mult: float = DangerMeter.NIGHT_MULTIPLIER if is_night else 1.0
	for next_id: String in path:
		var edge: Dictionary = CartographyLoader.get_edge(edge_index, prev, next_id)
		if not edge.is_empty():
			var h: float = CartographyLoader.effective_hours(edge, speed_mod, is_flying)
			hours += h
			danger += h * float(edge.get("danger_rate_per_hour", 0.0)) * night_mult
			if bool(edge.get("chokepoint", false)):
				chokepoints += 1
		prev = next_id
	return {"hours": hours, "danger": danger, "chokepoints": chokepoints}


## Desenha as estradas do grafo; trechos que tocam um nó SEA viram rota marítima tracejada.
static func draw_roads(canvas: CanvasItem, nodes: Dictionary, era: EraConfig, edge_index: Dictionary = {}) -> void:
	var is_large: bool = era != null and era.map_canvas_size.x > 1000.0
	var road_w: float = 6.0 if is_large else 3.0
	var sea_w: float = 4.5 if is_large else 2.0
	var dash_len: float = 14.0 if is_large else 6.0
	for node_id: String in nodes:
		var from: MapNode = nodes[node_id]
		for next_id: String in from.data.neighbors:
			if not nodes.has(next_id) or node_id >= next_id:
				continue
			var to: MapNode = nodes[next_id]
			var edge: Dictionary = CartographyLoader.get_edge(edge_index, node_id, next_id)
			if MapNodeData.NodeType.SEA in [from.data.node_type, to.data.node_type]:
				canvas.draw_dashed_line(from.position, to.position, era.color_sea_lane, sea_w, dash_len)
			elif bool(edge.get("is_railway", false)):
				canvas.draw_line(from.position, to.position, Color(0.18, 0.18, 0.2, 0.9), road_w + 2.0)
				canvas.draw_dashed_line(from.position, to.position, Color(0.62, 0.56, 0.45, 0.95), road_w * 0.65, dash_len)
			elif bool(edge.get("is_metro", false)):
				canvas.draw_dashed_line(from.position, to.position, Color(0.28, 0.58, 0.72, 0.85), sea_w, dash_len)
			else:
				canvas.draw_line(from.position, to.position, era.color_road, road_w)
			if bool(edge.get("chokepoint", false)):
				var mid: Vector2 = (from.position + to.position) * 0.5
				var r: float = 9.0 if is_large else 4.5
				var pts := PackedVector2Array([mid + Vector2(0, -r), mid + Vector2(r, 0), mid + Vector2(0, r), mid + Vector2(-r, 0)])
				canvas.draw_colored_polygon(pts, Color(0.85, 0.65, 0.25, 0.85))


static func _node_pos(node_obj: Variant) -> Vector2:
	if node_obj is MapNode:
		return (node_obj as MapNode).position
	if node_obj is MapNodeData:
		return (node_obj as MapNodeData).map_position
	return Vector2.ZERO
