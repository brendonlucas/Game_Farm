extends RefCounted
## V1.6: expediente e presença física, sem modificar Economy ou os saves.
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const COUNTER_TOLERANCE := 2.0
const POPULATION = preload("res://scripts/npcs/NPCVillagePopulation.gd")

static func owners(catalog: String, managed: bool = false) -> Array[String]:
	var result: Array[String] = []
	if catalog.is_empty(): return result
	for id in DB.ids():
		# Demos antigas usam comerciantes de teste; a partida usa o elenco real.
		if POPULATION.is_real(id) != managed: continue
		var definition := DB.info(id)
		if str(definition.get("shop", "")) == catalog and not bool(definition.get("shop_assistant", false)): result.append(id)
	return result

static func _work_slot(slot: Dictionary, work: Dictionary) -> bool:
	return not work.is_empty() and slot.get("activity") == "work" and slot.get("map") == work.get("map") and slot.get("point") == work.get("point")

static func _time_text(minute: int) -> String:
	var time := posmod(minute, 1440)
	return "%02d:%02d" % [floori(float(time) / 60.0), time % 60]

static func hours(definition: Dictionary, ctx: Dictionary) -> String:
	var agenda := SCHEDULE.agenda(definition, ctx)
	if agenda.is_empty(): return "Horário indisponível"
	var slots: Array = agenda["schedule"]
	var work: Dictionary = definition.get("work", {})
	var periods := PackedStringArray()
	for i in range(slots.size()):
		if not _work_slot(slots[i], work): continue
		var end := int(slots[i + 1]["minute"]) if i + 1 < slots.size() else 1560
		periods.append("%s–%s" % [_time_text(int(slots[i]["minute"])), _time_text(end)])
	return "Sem expediente hoje" if periods.is_empty() else "Expediente: " + ", ".join(periods)

static func _result(code: String, allowed: bool, message: String, owner: String = "") -> Dictionary:
	return {"code": code, "can_trade": allowed, "message": message, "owner": owner}

## Regra pura: usada tanto pela partida quanto por testes, sem consultar cena ou save.
static func evaluate(definition: Dictionary, ctx: Dictionary, record: Dictionary, present: bool) -> Dictionary:
	var work: Dictionary = definition.get("work", {})
	if not SCHEDULE.valid_context(ctx) or not DB.valid_destination(str(work.get("map", "")), str(work.get("point", ""))):
		return _result("unavailable", false, "Atendimento indisponível.")
	var goal := SCHEDULE.goal(definition, ctx)
	if not _work_slot(goal, work):
		return _result("closed", false, "Loja fechada. " + hours(definition, ctx) + ".")
	if record.get("map") != work.get("map") or record.get("point") != work.get("point") or record.get("activity") != "work" or not present:
		return _result("waiting", false, "Aguarde o comerciante chegar ao balcão. " + hours(definition, ctx) + ".")
	return _result("open", true, "Atendimento disponível. " + hours(definition, ctx) + ".")

## Catálogos ainda sem responsável mantêm atendimento provisório (V1.9).
## A existência do registro lógico não é suficiente para autorizar comércio.
static func status(catalog: String, ctx: Dictionary, room: Node = null) -> Dictionary:
	if catalog.is_empty(): return _result("unavailable", false, "Comércio indisponível.")
	if is_instance_valid(room) and NPCManager.population_active() and POPULATION.OWNERS.has(catalog) and DB.info(str(POPULATION.OWNERS[catalog])).get("schedule", []).is_empty() and room.get_node_or_null("NPCNavigationArea") != null:
		var merchant_id := str(POPULATION.OWNERS[catalog])
		var placement: Array = POPULATION.PLACEMENTS[merchant_id]
		var merchant_state := NPCManager.state(merchant_id)
		var merchant_actor := NPCManager.active_actor(merchant_id) as Node2D
		var work_marker := NPCManager.find_point(str(placement[0]), str(placement[1]))
		var merchant_present: bool = is_instance_valid(merchant_actor) and is_instance_valid(work_marker) and room.is_ancestor_of(merchant_actor) and room.is_ancestor_of(work_marker)
		if merchant_present:
			var feet: Vector2 = merchant_actor.call("navigation_foot_position")
			merchant_present = not bool(merchant_actor.call("is_walking")) and feet.distance_to(work_marker.global_position) <= COUNTER_TOLERANCE
		var can_trade: bool = merchant_present and merchant_state.get("map") == placement[0] and merchant_state.get("point") == placement[1] and merchant_state.get("activity") == "work"
		return _result("open" if can_trade else "waiting", can_trade, "Atendimento disponível (provisório)." if can_trade else "Aguarde o comerciante chegar ao balcão.", merchant_id)
	var ids := owners(catalog, NPCManager.population_active())
	if ids.is_empty(): return _result("provisional", true, "Atendimento provisório, sem comerciante cadastrado.")
	if ids.size() != 1: return _result("unavailable", false, "Mais de um responsável cadastrado; revise a loja.")
	var id := ids[0]
	var result := _status_for(id, ctx, room)
	# Assistentes não estendem o expediente do titular e não alteram as demos.
	if not NPCManager.population_active() or str(result.get("code")) != "waiting": return result
	for assistant_id in DB.ids():
		if not POPULATION.is_real(assistant_id): continue
		var assistant := DB.info(assistant_id)
		if not bool(assistant.get("shop_assistant", false)) or str(assistant.get("shop", "")) != catalog: continue
		var alternative := _status_for(assistant_id, ctx, room)
		if bool(alternative.get("can_trade", false)): return alternative
	return result

static func _status_for(id: String, ctx: Dictionary, room: Node) -> Dictionary:
	var definition := DB.info(id)
	var work: Dictionary = definition.get("work", {})
	var actor := NPCManager.active_actor(id) as Node2D
	var point := NPCManager.find_point(str(work.get("map", "")), str(work.get("point", "")))
	var present := is_instance_valid(actor) and is_instance_valid(point)
	if present:
		var feet: Vector2 = actor.call("navigation_foot_position") if actor.has_method("navigation_foot_position") else actor.global_position
		present = not bool(actor.call("is_walking")) and feet.distance_to(point.global_position) <= COUNTER_TOLERANCE
		if is_instance_valid(room): present = present and room.is_ancestor_of(actor) and room.is_ancestor_of(point)
	var result := evaluate(definition, ctx, NPCManager.state(id), present)
	result["owner"] = id
	return result
