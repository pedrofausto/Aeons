class_name SquadCommander
extends Node
## Comando dos batalhões no mapa (clique/toque ou teclado). O mundo fica parado até a 1ª ordem do
## jogador: Espaço não despausa antes disso (`first_order_given`).
## Mouse/toque: clicar num batalhão aliado seleciona; clicar num nó manda marchar (e despausa).
## Teclado: Tab/Shift+Tab troca o batalhão · ←/→/↑/↓ escolhe o nó vizinho na direção (a câmera fica
## no WASD) · Enter confirma a marcha · Esc cancela a mira · Espaço pausa (depois da 1ª ordem).

var map: OverworldMap
var first_order_given: bool = false
var cursor_node: String = ""          # nó mirado pelo teclado ("" = sem mira)


func setup(p_map: OverworldMap) -> void:
	map = p_map


func player_tokens() -> Array[SquadToken]:
	var out: Array[SquadToken] = []
	for token: SquadToken in map.tokens:
		if token.is_player():
			out.append(token)
	return out


func select(token: SquadToken) -> void:
	if map.selected_token:
		map.selected_token.selected = false
	map.selected_token = token
	token.selected = true
	set_cursor("")


## Ordem de marcha do jogador (clique ou Enter): libera o mundo e despausa.
func issue_order(token: SquadToken, node_id: String) -> bool:
	if token == null or not map.order_move(token, node_id):
		return false
	first_order_given = true
	set_cursor("")
	if WorldState.is_paused:
		WorldState.set_paused(false)
	return true


func toggle_pause() -> void:
	if not first_order_given and WorldState.is_paused:
		map.show_banner("Selecione um batalhão e clique num destino (ou Tab, setas e Enter) para começar", 3.0)
		return
	WorldState.set_paused(not WorldState.is_paused)


func handle_click(point: Vector2) -> void:
	for token: SquadToken in map.tokens:
		if token.is_player() and token.contains_point(point):
			select(token)
			return
	var tok := map.selected_token
	for node_id: String in map.nodes:
		if (map.nodes[node_id] as MapNode).contains_point(point) and tok:
			if tok.squad.current_node_id == node_id and not tok.is_moving() and WorldState.get_node_faction(node_id) == "player":
				map.open_location(node_id)
			else:
				issue_order(tok, node_id)
			return


func handle_key(event: InputEventKey) -> bool:
	var kc := event.keycode
	match kc:
		KEY_TAB:
			_cycle(-1 if event.shift_pressed else 1)
		KEY_ENTER, KEY_KP_ENTER:
			if cursor_node.is_empty() or map.selected_token == null:
				return false
			if not issue_order(map.selected_token, cursor_node):
				map.show_banner("Sem caminho até esse destino", 2.0)
		KEY_ESCAPE:
			if cursor_node.is_empty():
				return false
			set_cursor("")
		KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN:
			_aim({KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT, KEY_UP: Vector2.UP, KEY_DOWN: Vector2.DOWN}[kc])
		_:
			return false
	return true


func _cycle(step: int) -> void:
	var list := player_tokens()
	if list.is_empty():
		return
	var idx := list.find(map.selected_token)
	select(list[posmod(idx + step, list.size())])
	if map.camera != null:
		map.camera.focus_world(map.selected_token.position)
	map.show_banner(map.selected_token.squad.display_name, 1.2)


## Mira o nó vizinho mais alinhado com a direção, a partir do nó mirado (ou do nó atual do batalhão).
func _aim(dir: Vector2) -> void:
	var tok := map.selected_token
	if tok == null:
		_cycle(1)
		tok = map.selected_token
		if tok == null:
			return
	var origin_id := cursor_node if not cursor_node.is_empty() else tok.squad.current_node_id
	var origin: MapNode = map.nodes.get(origin_id)
	if origin == null:
		return
	var best := ""
	var best_score := -INF
	for nid: String in origin.data.neighbors:
		var node: MapNode = map.nodes.get(nid)
		if node == null:
			continue
		var v := (node.position - origin.position).normalized()
		var score := v.dot(dir)
		if score > 0.2 and score > best_score:
			best_score = score
			best = nid
	if best.is_empty():
		return
	set_cursor(best)
	if map.camera != null:
		map.camera.focus_world((map.nodes[best] as MapNode).position)
	map.show_banner("Destino: %s — Enter para marchar" % (map.nodes[best] as MapNode).data.display_name, 1.5)


func set_cursor(node_id: String) -> void:
	if not cursor_node.is_empty() and map.nodes.has(cursor_node):
		(map.nodes[cursor_node] as MapNode).set_targeted(false)
	cursor_node = node_id
	if not node_id.is_empty() and map.nodes.has(node_id):
		(map.nodes[node_id] as MapNode).set_targeted(true)
