extends RefCounted
## Atendimento dos novos serviços, separado dos catálogos de itens.
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const SHOP = preload("res://scripts/npcs/NPCShopService.gd")
const BUILD = preload("res://scripts/buildings/BuildingManager.gd")
const ANIMALS = preload("res://scripts/animals/AnimalManager.gd")
const REGISTRY_KEY := "town_hall_registration"
const COUNTERS := {"atelier": "atelier_customer", "town_hall": "town_hall_visitor"}
const STAFF := {"atelier": ["patricia", "astrid"], "town_hall": ["antonio"]}
const ACTIVITY := {"atelier": "work", "town_hall": "administration"}
const SERVICES := [["Loja geral", "luiz"], ["Loja de animais", "elizabeth"], ["Ferraria", "eduardo"], ["Carpintaria", "liza"], ["Loja de pesca", "rodrigo"], ["Taverna", "matilda"], ["Ateliê", "patricia"], ["Prefeitura", "antonio"]]

static func is_service(id: String) -> bool:
	return COUNTERS.has(id)

static func work_slot(id: String, slot: Dictionary, definition: Dictionary) -> bool:
	var work: Dictionary = definition.get("work", {})
	return ACTIVITY.has(id) and slot.get("activity") == ACTIVITY[id] and slot.get("map") == work.get("map") and slot.get("point") == work.get("point") and slot.get("map") == id

static func hours(id: String, definition: Dictionary, ctx: Dictionary) -> String:
	if not SCHEDULE.valid_context(ctx): return "Horário indisponível"
	var agenda := SCHEDULE.agenda(definition, ctx)
	var slots: Array = agenda.get("schedule", [])
	var periods := PackedStringArray()
	for i in range(slots.size()):
		if not work_slot(id, slots[i], definition): continue
		var end := int(slots[i + 1]["minute"]) if i + 1 < slots.size() else 1560
		periods.append("%s–%s" % [SHOP._time_text(int(slots[i]["minute"])), SHOP._time_text(end)])
	return "Sem expediente hoje" if periods.is_empty() else ", ".join(periods)

static func evaluate(id: String, definition: Dictionary, ctx: Dictionary, record: Dictionary, present: bool) -> String:
	if not SCHEDULE.valid_context(ctx) or not is_service(id): return "unavailable"
	var slot := SCHEDULE.goal(definition, ctx)
	if not work_slot(id, slot, definition): return "closed"
	if not present or not work_slot(id, record, definition): return "waiting"
	return "open"

static func _present(id: String, room: Node2D, definition: Dictionary) -> bool:
	var work: Dictionary = definition.get("work", {})
	var actor := NPCManager.active_actor(id) as Node2D
	var marker := NPCManager.find_point(str(work.get("map", "")), str(work.get("point", "")))
	if not is_instance_valid(actor) or not is_instance_valid(marker) or not is_instance_valid(room): return false
	if not room.is_ancestor_of(actor) or not room.is_ancestor_of(marker) or bool(actor.call("is_walking")): return false
	var foot: Vector2 = actor.call("navigation_foot_position")
	return foot.distance_to(marker.global_position) <= SHOP.COUNTER_TOLERANCE

static func status(id: String, ctx: Dictionary, room: Node2D) -> Dictionary:
	if not is_service(id) or not SCHEDULE.valid_context(ctx): return SHOP._result("unavailable", false, "Atendimento indisponível.")
	var staff: Array = STAFF[id]
	var owner := str(staff[0])
	var definition := DB.info(owner)
	var schedule := hours(id, definition, ctx)
	var code := evaluate(id, definition, ctx, NPCManager.state(owner), _present(owner, room, definition))
	if code == "open": return SHOP._result(code, true, "Atendimento disponível. " + schedule, owner)
	# A substituta atende apenas dentro do expediente da titular.
	if code == "waiting" and staff.size() > 1:
		var assistant := str(staff[1])
		var assistant_def := DB.info(assistant)
		if evaluate(id, assistant_def, ctx, NPCManager.state(assistant), _present(assistant, room, assistant_def)) == "open":
			return SHOP._result("open", true, "Atendimento disponível. " + schedule, assistant)
	return SHOP._result(code, false, ("Serviço fechado. " if code == "closed" else "Aguarde o responsável. ") + schedule, owner)

static func registry() -> Dictionary:
	var raw: Variant = Saves.current.get(REGISTRY_KEY, {})
	return raw.duplicate(true) if raw is Dictionary else {}

static func register(world_id: String, ctx: Dictionary, access: Callable) -> String:
	if world_id.is_empty() or world_id != str(Saves.current.get("id", "")) or not SCHEDULE.valid_context(ctx) or not access.is_valid() or not bool(access.call()): return "Atendimento indisponível."
	var name := str(Saves.current.get("name", ""))
	var farm := str(Saves.current.get("farm", ""))
	if name.strip_edges().is_empty() or farm.strip_edges().is_empty(): return "Cadastro da propriedade indisponível."
	Saves.current[REGISTRY_KEY] = {"name": name, "farm": farm, "absolute_day": int(ctx["absolute_day"])}
	return ""

static func date_text(day: int) -> String:
	if day <= 0: return "Ainda não registrado"
	return "%d de %s, ano %d" % [posmod(day - 1, 28) + 1, SCHEDULE.SEASONS[posmod(floori(float(day - 1) / 28.0), 4)], floori(float(day - 1) / 112.0) + 1]

static func farm_text() -> String:
	var lines := PackedStringArray()
	lines.append("Responsável: " + str(Saves.current.get("name", "—")))
	lines.append("Propriedade: " + str(Saves.current.get("farm", "—")))
	lines.append("Último registro: " + date_text(int(registry().get("absolute_day", 0))))
	lines.append("")
	var buildings := BUILD.snapshot()
	for key in ["coop", "barn"]:
		var entry: Dictionary = buildings.get(key, {})
		if not entry.is_empty():
			var line := "%s: %s" % [str(entry["name"]), str(entry["status_name"])]
			if int(entry["level"]) > 0: line += " • Nível %d" % int(entry["level"])
			if bool(entry["upgrading"]): line += " • Melhoria em andamento (%d dias)" % int(entry["upgrade_remaining"])
			elif entry["status"] == "building": line += " • %d dias restantes" % int(entry["days_remaining"])
			lines.append(line)
	var farm := ANIMALS.snapshot()
	if not farm.is_empty():
		var animals: Dictionary = farm.get("animals", {})
		lines.append("Animais registrados: %d" % animals.size())
	return "\n".join(lines)

static func directory_text(ctx: Dictionary) -> String:
	var lines := PackedStringArray()
	for entry in SERVICES:
		var definition := DB.info(str(entry[1]))
		var time := ""
		if entry[1] == "patricia": time = hours("atelier", definition, ctx)
		elif entry[1] == "antonio": time = hours("town_hall", definition, ctx)
		else: time = SHOP.hours(definition, ctx).trim_prefix("Expediente: ")
		lines.append("%s\n%s • %s" % [entry[0], definition.get("name", entry[1]), time])
	return "\n\n".join(lines)
