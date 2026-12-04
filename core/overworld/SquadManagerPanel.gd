class_name SquadManagerPanel
extends PanelContainer
## Painel "Batalhões": escolhe o batalhão, vê a grade 3×2 (frente/trás), troca capitão e fileira, manda
## unidades para a reserva e de volta, recruta classes liberadas e forma/dissolve batalhões.
## Toda a regra fica em SquadRoster; aqui só a interface. Tecla B abre/fecha (OverworldHUD).

signal roster_changed

var _squad_idx: int = 0
var _unit: UnitInstance              # selecionada (do batalhão ou da reserva)
var _list: VBoxContainer
var _msg: Label


func _ready() -> void:
	visible = false
	custom_minimum_size = Vector2(520, 0)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(508, 250)  # cabe a grade + reserva curta; reserva longa rola
	add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 4)
	scroll.add_child(_list)


func open() -> void:
	var sb := StyleBoxFlat.new()  # fundo opaco (o do tema é textura translúcida: o mapa vazava atrás do texto)
	sb.bg_color = Color(0.09, 0.075, 0.06)
	sb.border_color = Color(0.78, 0.62, 0.32)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.set_content_margin_all(7)
	add_theme_stylebox_override("panel", sb)
	_unit = null
	_msg = null
	var map := _map()
	if map != null and map.selected_token != null:
		_squad_idx = maxi(0, WorldState.player_squads.find(map.selected_token.squad))
	rebuild()
	visible = true


func toggle() -> void:
	if visible:
		visible = false
	else:
		open()


func current_squad() -> SquadData:
	if WorldState.player_squads.is_empty():
		return null
	_squad_idx = clampi(_squad_idx, 0, WorldState.player_squads.size() - 1)
	return WorldState.player_squads[_squad_idx]


func rebuild(message: String = "") -> void:
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var squad := current_squad()
	var editable := SquadRoster.can_edit(squad, _is_moving(squad))
	_label("Batalhões — clique numa unidade e escolha a ação", 10)
	var tabs := HBoxContainer.new()
	for i: int in WorldState.player_squads.size():
		var sq: SquadData = WorldState.player_squads[i]
		tabs.add_child(_button("%s%s (%d)" % ["▶ " if i == _squad_idx else "", sq.display_name, sq.units.size()],
			_select_squad.bind(i)))
	_list.add_child(tabs)
	if squad == null:
		return
	if not editable:
		_label("Em marcha ou fora de nó aliado: pare num nó do jogador para editar este batalhão.", 8)
	for row: int in 2:
		var line := HBoxContainer.new()
		var tag := Label.new()
		tag.text = "Frente" if row == 0 else "Trás"
		tag.custom_minimum_size = Vector2(40, 0)
		tag.add_theme_font_size_override("font_size", 8)
		line.add_child(tag)
		for col: int in 3:
			var u := squad.get_unit_at(row * 3 + col)
			var txt := "—" if u == null else "%s%s\n%s Nv%d" % ["★" if u.is_leader else "", u.unit_name, u.class_data.display_name, u.level]
			var b := _button(txt, _pick.bind(u), u == null)
			b.custom_minimum_size = Vector2(132, 30)
			if u != null and u == _unit:
				b.modulate = Color(1.0, 0.88, 0.45)
			line.add_child(b)
		_list.add_child(line)
	var in_squad := _unit != null and _unit in squad.units
	var acts := HBoxContainer.new()
	acts.add_child(_button("★ Capitão", _do.bind("captain"), not (editable and in_squad)))
	acts.add_child(_button("⇅ Fileira", _do.bind("row"), not (editable and in_squad)))
	acts.add_child(_button("→ Reserva", _do.bind("to_reserve"), not (editable and in_squad)))
	acts.add_child(_button("✖ Dissolver", _do.bind("dissolve"), not editable or WorldState.player_squads.size() <= 1))
	_list.add_child(acts)
	_label("Reserva (%d/%d)" % [WorldState.reserve_units.size(), SquadRoster.MAX_RESERVE], 9)
	var flow := HFlowContainer.new()
	for u: UnitInstance in WorldState.reserve_units:
		var b := _button("%s — %s Nv%d" % [u.unit_name, u.class_data.display_name, u.level], _pick.bind(u))
		if u == _unit:
			b.modulate = Color(1.0, 0.88, 0.45)
		flow.add_child(b)
	_list.add_child(flow)
	var in_reserve := _unit != null and _unit in WorldState.reserve_units
	var racts := HBoxContainer.new()
	racts.add_child(_button("← Ao batalhão", _do.bind("from_reserve"), not (editable and in_reserve)))
	racts.add_child(_button("⚑ Novo batalhão (capitão)", _do.bind("form"), not (editable and in_reserve)))
	_list.add_child(racts)
	var rec := HBoxContainer.new()
	var opt := OptionButton.new()
	for cls: UnitClassData in SquadRoster.recruitable_classes():
		opt.add_item(cls.display_name)
		opt.set_item_metadata(opt.item_count - 1, cls)
	rec.add_child(opt)
	var do_recruit := func() -> void:
		if opt.selected >= 0:
			var why := SquadRoster.recruit(opt.get_item_metadata(opt.selected) as UnitClassData)
			_changed("Recruta na reserva." if why.is_empty() else why)
	rec.add_child(_button("Recrutar (%d)" % SquadRoster.RECRUIT_COST, do_recruit, opt.item_count == 0))
	_list.add_child(rec)
	_msg = _label(message, 8)
	_msg.modulate = Color(1.0, 0.85, 0.5)
	_list.add_child(_button(WorldState.era_config.close_label if WorldState.era_config else "Fechar", func() -> void: visible = false))
	reset_size()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)


func _select_squad(i: int) -> void:
	_squad_idx = i
	_unit = null
	rebuild()


func _pick(u: UnitInstance) -> void:
	_unit = u
	rebuild()


func _do(action: String) -> void:
	var squad := current_squad()
	var ok := false
	var msg := ""
	match action:
		"captain":
			ok = SquadRoster.set_captain(squad, _unit)
			msg = "%s agora é o capitão." % _unit.unit_name if ok else "Capitão precisa estar vivo."
		"row":
			ok = SquadRoster.swap_row(squad, _unit)
			msg = "" if ok else "Sem vaga na outra fileira."
		"to_reserve":
			ok = SquadRoster.to_reserve(squad, _unit)
			msg = "" if ok else "O batalhão precisa de ao menos uma unidade (ou a reserva está cheia)."
		"from_reserve":
			ok = SquadRoster.from_reserve(squad, _unit)
			msg = "" if ok else "Sem vaga na grade 3×2 (colossos ocupam a coluna inteira)."
		"form":
			var formed := SquadRoster.form_squad(_unit, squad.current_node_id)
			ok = formed != null
			if ok:
				_squad_idx = WorldState.player_squads.find(formed)
			msg = "Novo batalhão formado." if ok else "Limite de %d batalhões." % SquadRoster.MAX_SQUADS
		"dissolve":
			var tok := _token_for(squad)
			ok = SquadRoster.dissolve(squad)
			if ok and tok != null:
				_map().remove_token(tok)
			msg = "Batalhão dissolvido: unidades na reserva." if ok else "Não foi possível dissolver."
	if ok:
		_unit = null if action in ["to_reserve", "from_reserve", "form", "dissolve"] else _unit
	_changed(msg)


func _changed(msg: String) -> void:
	var map := _map()
	if map != null:
		for tok: SquadToken in map.tokens:
			if tok.is_player():
				tok.refresh_look()
	roster_changed.emit()
	rebuild(msg)


func _is_moving(squad: SquadData) -> bool:
	var tok := _token_for(squad)
	return tok != null and tok.is_moving()


func _token_for(squad: SquadData) -> SquadToken:
	var map := _map()
	if map == null or squad == null:
		return null
	for tok: SquadToken in map.tokens:
		if tok.squad == squad:
			return tok
	return null


func _map() -> OverworldMap:
	return get_tree().current_scene as OverworldMap if is_inside_tree() else null


func _label(text: String, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_list.add_child(l)
	return l


func _button(text: String, cb: Callable, disabled: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.disabled = disabled
	b.add_theme_font_size_override("font_size", 8)
	b.pressed.connect(cb)
	return b
