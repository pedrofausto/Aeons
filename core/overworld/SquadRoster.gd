class_name SquadRoster
extends RefCounted
## Organização dos batalhões do jogador (lógica pura, sem UI): reserva de unidades
## (WorldState.reserve_units), mover personagens entre batalhão e reserva, escolher o capitão (líder),
## trocar a fileira, recrutar classes liberadas, formar e dissolver batalhões.
## Regra: só se edita um batalhão parado num nó do jogador; nenhum batalhão fica sem unidades.

const RECRUIT_COST: int = 150          # recursos por recruta (nível 1)
const MAX_SQUADS: int = 6
const MAX_RESERVE: int = 24


## Batalhão editável agora (parado num nó do jogador). `moving` vem do token do mapa.
static func can_edit(squad: SquadData, moving: bool = false) -> bool:
	return squad != null and not moving and WorldState.get_node_faction(squad.current_node_id) == "player"


## Unidade do batalhão vai para a reserva (o capitão passa ao próximo; o último fica).
static func to_reserve(squad: SquadData, unit: UnitInstance) -> bool:
	if squad == null or unit not in squad.units or squad.units.size() <= 1 or WorldState.reserve_units.size() >= MAX_RESERVE:
		return false
	squad.units.erase(unit)
	WorldState.reserve_units.append(unit)
	if unit.is_leader:
		unit.is_leader = false
		set_captain(squad, squad.units[0])
	WorldState._notify()
	return true


## Unidade da reserva entra no batalhão na 1ª vaga (colossal precisa da coluna inteira livre).
static func from_reserve(squad: SquadData, unit: UnitInstance) -> bool:
	if squad == null or unit not in WorldState.reserve_units:
		return false
	var slot := _free_slot_for(squad, unit)
	if slot < 0:
		return false
	WorldState.reserve_units.erase(unit)
	unit.slot = slot
	unit.is_leader = false
	squad.units.append(unit)
	WorldState._notify()
	return true


static func _free_slot_for(squad: SquadData, unit: UnitInstance) -> int:
	if unit.class_data != null and unit.class_data.grid_slots >= 2:
		for col: int in 3:
			if squad.get_unit_at(col) == null and squad.get_unit_at(col + 3) == null:
				return col
		return -1
	return squad.first_free_slot()


static func set_captain(squad: SquadData, unit: UnitInstance) -> bool:
	if squad == null or unit not in squad.units or not unit.is_alive():
		return false
	for u: UnitInstance in squad.units:
		u.is_leader = u == unit
	WorldState._notify()
	return true


## Frente (0..2) ↔ trás (3..5), mesma coluna se livre, senão a 1ª vaga da outra fileira.
static func swap_row(squad: SquadData, unit: UnitInstance) -> bool:
	if squad == null or unit not in squad.units or unit.class_data.grid_slots >= 2:
		return false
	var target_row := 1 - unit.get_row()
	var candidates: Array[int] = [target_row * 3 + unit.get_column()]
	for col: int in 3:
		candidates.append(target_row * 3 + col)
	for slot: int in candidates:
		if squad.get_unit_at(slot) == null:
			unit.slot = slot
			WorldState._notify()
			return true
	return false


## Classes que o jogador pode recrutar: as do elenco inicial do ato + as liberadas (unlocked_classes).
static func recruitable_classes() -> Array[UnitClassData]:
	var out: Array[UnitClassData] = []
	var era: EraConfig = WorldState.era_config
	if era == null:
		return out
	var ids: Array[String] = []
	ids.assign(WorldState.unlocked_classes)
	for squad: SquadData in era.starting_squads:
		for u: UnitInstance in squad.units:
			if u.class_data != null and u.class_data.class_id not in ids and u.class_data.grid_slots < 2:
				ids.append(u.class_data.class_id)
	for cls: UnitClassData in era.unit_classes:
		if cls.class_id in ids:
			out.append(cls)
	return out


## Recruta uma unidade de nível 1 para a reserva, pagando RECRUIT_COST. "" = ok, senão o motivo.
static func recruit(cls: UnitClassData, unit_name: String = "") -> String:
	if cls == null or cls not in recruitable_classes():
		return "Classe indisponível"
	if WorldState.resources < RECRUIT_COST:
		return "Recursos insuficientes"
	if WorldState.reserve_units.size() >= MAX_RESERVE:
		return "Reserva cheia"
	WorldState.change_resources(-RECRUIT_COST)
	var label := unit_name if not unit_name.is_empty() else "%s %d" % [cls.display_name, WorldState.reserve_units.size() + 1]
	WorldState.reserve_units.append(UnitInstance.create(cls, label, 1, 0))
	WorldState._notify()
	return ""


## Forma um batalhão com `captain` (da reserva) no nó `node_id` (do jogador). Retorna o batalhão ou null.
static func form_squad(captain: UnitInstance, node_id: String) -> SquadData:
	if captain == null or captain not in WorldState.reserve_units or WorldState.player_squads.size() >= MAX_SQUADS \
			or WorldState.get_node_faction(node_id) != "player":
		return null
	WorldState.reserve_units.erase(captain)
	var squad := SquadData.new()
	squad.squad_id = "batalhao_%d" % (Time.get_ticks_usec() % 1000000)
	squad.display_name = "Batalhão de %s" % captain.unit_name
	squad.faction = "player"
	squad.current_node_id = node_id
	var backline: Array = [UnitClassData.Archetype.RANGED_STEALTH, UnitClassData.Archetype.ARCANE_TECH,
		UnitClassData.Archetype.HEALER_MORAL, UnitClassData.Archetype.BARD_INFLUENCE]
	captain.slot = 4 if captain.class_data.grid_slots < 2 and captain.class_data.archetype in backline else 1
	captain.is_leader = true
	squad.units = [captain]
	WorldState.player_squads.append(squad)
	WorldState._notify()
	EventBus.player_squad_formed.emit(squad)
	return squad


## Dissolve um batalhão: todas as unidades vão para a reserva. Sempre sobra ao menos um batalhão.
static func dissolve(squad: SquadData) -> bool:
	if squad == null or squad not in WorldState.player_squads or WorldState.player_squads.size() <= 1 \
			or WorldState.reserve_units.size() + squad.units.size() > MAX_RESERVE:
		return false
	for u: UnitInstance in squad.units:
		u.is_leader = false
		WorldState.reserve_units.append(u)
	squad.units.clear()
	WorldState.player_squads.erase(squad)
	WorldState._notify()
	return true
