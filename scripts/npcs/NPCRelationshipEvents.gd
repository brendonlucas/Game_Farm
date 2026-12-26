extends RefCounted
## V2.8.1A: regras puras de elegibilidade e conclusão de eventos.
## Compatível com os eventos V1.12 e seus registros relationship_events.
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const FRIENDSHIP = preload("res://scripts/npcs/NPCFriendship.gd")

const SCENE_ACTIONS := ["face", "walk", "camera_focus", "camera_reset", "wait", "player_walk", "player_approach", "npc_approach", "npc_return", "face_pair"]
const TRIGGERS := ["dialogue", "location", "story"]
const ROMANCE_STATES := ["dating", "engaged", "married"]

static func valid_record(record: Dictionary) -> bool:
	var history: Variant = record.get("relationship_events", {})
	if not history is Dictionary: return false
	for key in history:
		if not key is String or str(key).is_empty() or not history[key] is Dictionary: return false
		var entry: Dictionary = history[key]
		if not entry.get("choice") is String or str(entry["choice"]).is_empty(): return false
		var day: Variant = entry.get("day", 0)
		if not (day is int or day is float) or not is_finite(float(day)) or float(day) < 1.0 or floorf(float(day)) != float(day): return false
	return true

static func _matches(event: Dictionary, record: Dictionary, ctx: Dictionary, trigger: String = "dialogue") -> bool:
	if str(event.get("trigger", "dialogue")) != trigger: return false
	if not SCHEDULE.valid_context(ctx) or not valid_record(record) or not bool(record.get("met", false)): return false
	var event_id := str(event.get("id", ""))
	if event_id.is_empty(): return false
	var history: Dictionary = record.get("relationship_events", {})
	if history.has(event_id): return false
	if int(record.get("friendship", 0)) < int(event.get("hearts", 0)) * FRIENDSHIP.POINTS_PER_HEART: return false
	for requirement in event.get("requires", []):
		if not history.has(requirement): return false
	var romance := str(event.get("romance", ""))
	if not romance.is_empty() and romance != str(record.get("romance_status", "single")): return false
	# A campanha ainda não possui provedor de flags. Sem flags explícitas,
	# nenhum evento dependente da história é liberado acidentalmente.
	var story_flags: Variant = ctx.get("story_flags", {})
	for flag in event.get("requires_story_flags", []):
		if story_flags is Dictionary:
			if not bool(story_flags.get(str(flag), false)): return false
		elif story_flags is Array:
			if flag not in story_flags: return false
		else:
			return false
	# Para diálogos, o mapa físico pode vir do ator; caso contrário,
	# preserva o comportamento legado baseado na posição lógica do NPC.
	var map_id := str(ctx.get("player_map", ctx.get("dialogue_map", record.get("map", ""))))
	var point_id := str(ctx.get("npc_point", record.get("point", "")))
	for pair in [["maps", map_id], ["points", point_id], ["seasons", ctx["season"]], ["weather", ctx["weather"]], ["weekdays", SCHEDULE.weekday(ctx)]]:
		var allowed: Array = event.get(pair[0], [])
		if not allowed.is_empty() and pair[1] not in allowed: return false
	var minute := int(ctx["minute"])
	return minute >= int(event.get("start_minute", 360)) and minute <= int(event.get("end_minute", 1560))

static func eligible(definition: Dictionary, record: Dictionary, ctx: Dictionary, trigger: String = "dialogue") -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if trigger not in TRIGGERS: return result
	for item in definition.get("events", []):
		if item is Dictionary and _matches(item, record, ctx, trigger): result.append(item.duplicate(true))
	return result

static func offer(definition: Dictionary, record: Dictionary, ctx: Dictionary, trigger: String = "dialogue") -> Dictionary:
	var result := eligible(definition, record, ctx, trigger)
	return result[0] if not result.is_empty() else {}

static func event_by_id(definition: Dictionary, record: Dictionary, ctx: Dictionary, event_id: String, trigger: String = "dialogue") -> Dictionary:
	if event_id.is_empty() or trigger not in TRIGGERS: return {}
	for item in definition.get("events", []):
		if item is Dictionary and str(item.get("id", "")) == event_id and _matches(item, record, ctx, trigger):
			return item.duplicate(true)
	return {}

static func choice(event: Dictionary, choice_id: String) -> Dictionary:
	for option in event.get("choices", []):
		if str(option.get("id", "")) == choice_id: return option.duplicate(true)
	return {}

static func apply(definition: Dictionary, record: Dictionary, ctx: Dictionary, event_id: String, choice_id: String, trigger: String = "dialogue") -> Dictionary:
	# Não usar offer() aqui: outro evento pode estar elegível antes do ID pedido.
	var event := event_by_id(definition, record, ctx, event_id, trigger)
	if event.is_empty(): return {}
	var option := choice(event, choice_id)
	if option.is_empty(): return {}
	var result := record.duplicate(true)
	var history: Dictionary = result.get("relationship_events", {})
	history[event_id] = {"choice": choice_id, "day": int(ctx["absolute_day"])}
	result["relationship_events"] = history
	var previous := int(record.get("friendship", 0))
	result["friendship"] = clampi(previous + int(option.get("delta", 0)), 0, maxi(previous, FRIENDSHIP.max_points(record)))
	return result

static func completed_titles(definition: Dictionary, record: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var history: Dictionary = record.get("relationship_events", {})
	for event in definition.get("events", []):
		if history.has(event.get("id", "")): result.append(str(event.get("title", event["id"])))
	return result

static func _validate_line_steps(section: Dictionary, id: String, errors: PackedStringArray) -> void:
	var beats: Variant = section.get("line_steps", {})
	if not beats is Dictionary:
		errors.append("Ações entre falas inválidas: " + id)
		return
	for key in beats:
		if not key is String or not key.is_valid_int() or int(key) < 1 or int(key) >= section.get("lines", []).size() or not beats[key] is Array:
			errors.append("Índice de ação entre falas inválido: " + id)
			continue
		for action in beats[key]:
			if not action is Dictionary or str(action.get("type", "")) not in SCENE_ACTIONS:
				errors.append("Ação entre falas inválida: " + id)

static func validate(definition: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	var seen := {}
	for event in definition.get("events", []):
		if not event is Dictionary:
			errors.append("Evento deve ser um dicionário")
			continue
		var id := str(event.get("id", ""))
		if id.is_empty() or seen.has(id): errors.append("ID de evento inválido: " + id)
		if str(event.get("title", "")).is_empty() or event.get("lines", []).is_empty(): errors.append("Evento sem texto: " + id)
		var trigger := str(event.get("trigger", "dialogue"))
		if trigger not in TRIGGERS: errors.append("Gatilho inválido: " + id)
		if bool(event.get("auto_start", false)) and (trigger != "location" or str(event.get("trigger_point", "")).strip_edges().is_empty() or event.get("maps", []).is_empty()):
			errors.append("Gatilho automático exige mapa e marcador: " + id)
		if bool(event.get("auto_on_map_enter", false)) and (trigger != "dialogue" or event.get("maps", []).is_empty() or not bool(event.get("cinematic", false))):
			errors.append("Entrada automática exige evento cinematográfico com mapa: " + id)
		var hearts := int(event.get("hearts", -1))
		if hearts < 0 or hearts > 14 or (hearts > 10 and str(event.get("romance", "")) not in ROMANCE_STATES): errors.append("Corações inválidos: " + id)
		if int(event.get("start_minute", 360)) > int(event.get("end_minute", 1560)): errors.append("Janela de horário inválida: " + id)
		for requirement in event.get("requires", []):
			if not seen.has(requirement): errors.append("Pré-requisito deve vir antes: " + id)
		for flag in event.get("requires_story_flags", []):
			if not flag is String or str(flag).strip_edges().is_empty(): errors.append("Flag narrativa inválida: " + id)
		seen[id] = true
		var options: Array = event.get("choices", [])
		if options.size() < 1 or options.size() > 4: errors.append("Evento precisa de 1 a 4 escolhas: " + id)
		for phase in ["intro_steps", "outro_steps"]:
			for step in event.get(phase, []):
				if not step is Dictionary or str(step.get("type", "")) not in SCENE_ACTIONS:
					errors.append("Ação de cena inválida: " + id + " / " + phase)
		_validate_line_steps(event, id, errors)
		if bool(event.get("auto_nearby", false)) and not bool(event.get("auto_on_map_enter", false)):
			errors.append("Proximidade exige autoentrada: " + id)
		var choice_ids := {}
		for option in options:
			if not option is Dictionary:
				errors.append("Escolha inválida: " + id)
				continue
			var key := str(option.get("id", ""))
			if key.is_empty() or choice_ids.has(key) or str(option.get("text", "")).is_empty() or option.get("lines", []).is_empty() or not option.get("delta") is int: errors.append("Escolha inválida: " + id)
			for step in option.get("outro_steps", []) + option.get("response_steps", []):
				if not step is Dictionary or str(step.get("type", "")) not in SCENE_ACTIONS:
					errors.append("Ação de resposta inválida: " + id)
			_validate_line_steps(option, id, errors)
			choice_ids[key] = true
	return errors
