extends RefCounted
## Seleção determinística de bancos individuais. Sem RNG nem mutação durante a prévia.
## O gerenciador registra o histórico somente após a conclusão da conversa.
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const CALENDAR = preload("res://scripts/npcs/NPCSocialCalendar.gd")
const HISTORY_LIMIT := 8
const STATUSES := ["single", "dating", "engaged", "married"]

static func recent(record: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var raw: Variant = record.get("dialogue_history", [])
	if raw is Array:
		for value in raw:
			if value is String and not value.is_empty():
				result.erase(value)
				result.append(value)
	var last: Variant = record.get("last_dialogue_id", "")
	if last is String and not last.is_empty():
		result.erase(last)
		result.append(last)
	while result.size() > HISTORY_LIMIT: result.pop_front()
	return result

static func remember(record: Dictionary, dialogue_id: String) -> Array[String]:
	var history := recent(record)
	history.erase(dialogue_id)
	history.append(dialogue_id)
	while history.size() > HISTORY_LIMIT: history.pop_front()
	return history

static func matches(entry: Dictionary, record: Dictionary, ctx: Dictionary, definition: Dictionary) -> bool:
	if bool(entry.get("met", true)) != bool(record.get("met", false)): return false
	var status := str(record.get("romance_status", "single")) if bool(definition.get("romanceable", true)) else "single"
	if entry.has("statuses") and status not in entry["statuses"]: return false
	if int(record.get("friendship", 0)) < int(entry.get("min_friendship", 0)): return false
	if entry.has("maps") and str(ctx.get("dialogue_map", record.get("map", ""))) not in entry["maps"]: return false
	if entry.has("activities") and str(record.get("activity", "")) not in entry["activities"]: return false
	for key in ["weather", "seasons", "weekdays", "from_minute", "until_minute", "same_day", "min_absence", "max_absence", "birthday"]:
		if entry.has(key) and not SCHEDULE.valid_context(ctx): return false
	if entry.has("weather") and ctx["weather"] not in entry["weather"]: return false
	if entry.has("seasons") and ctx["season"] not in entry["seasons"]: return false
	if entry.has("weekdays") and SCHEDULE.weekday(ctx) not in entry["weekdays"]: return false
	if entry.has("from_minute") and int(ctx["minute"]) < int(entry["from_minute"]): return false
	if entry.has("until_minute") and int(ctx["minute"]) >= int(entry["until_minute"]): return false
	if entry.has("birthday") and CALENDAR.is_birthday(definition, ctx) != bool(entry["birthday"]): return false
	if entry.has("same_day") and (int(record.get("last_dialogue_day", -1)) == int(ctx["absolute_day"])) != bool(entry["same_day"]): return false
	if entry.has("min_absence") or entry.has("max_absence"):
		var last_day := int(record.get("last_dialogue_day", -1))
		if last_day <= 0: return false
		var absence := int(ctx["absolute_day"]) - last_day
		if absence < int(entry.get("min_absence", 0)) or absence > int(entry.get("max_absence", 2147483647)): return false
	return true

static func select(entries: Array, record: Dictionary, ctx: Dictionary, definition: Dictionary) -> Dictionary:
	var history := recent(record)
	var eligible: Array[Dictionary] = []
	for entry in entries:
		if matches(entry, record, ctx, definition): eligible.append(entry)
	if eligible.is_empty(): return {}
	# Apresentação e aniversário são prioritários mesmo se estiverem no histórico.
	for entry in eligible:
		if not bool(entry.get("met", true)) or bool(entry.get("birthday", false)): return entry.duplicate(true)
	# Entre as falas inéditas/recentes, prioriza as mais específicas. Se todas foram
	# usadas, recupera a menos recente (nunca depende de números aleatórios).
	var best := {}
	var best_priority := -2147483648
	var oldest := 2147483647
	var fallback := {}
	for entry in eligible:
		var index := history.find(str(entry["id"]))
		var priority := int(entry.get("priority", 0))
		if index < 0 and priority > best_priority:
			best = entry
			best_priority = priority
		elif index >= 0 and index < oldest:
			fallback = entry
			oldest = index
	return (fallback if best.is_empty() else best).duplicate(true)

static func validate(entries: Array, romanceable: bool = true) -> PackedStringArray:
	var errors := PackedStringArray()
	var allowed_statuses: Array = STATUSES if romanceable else ["single"]
	var seen := {}
	var defaults := {}
	var intro := false
	for entry in entries:
		var id := str(entry.get("id", ""))
		if id.is_empty() or seen.has(id): errors.append("ID inválido ou repetido: " + id)
		seen[id] = true
		var lines: Array = entry.get("lines", [])
		var expressions: Array = entry.get("expressions", [])
		if lines.is_empty() or lines.size() != expressions.size(): errors.append(id + ": falas/expressões incompatíveis")
		for line in lines:
			if not line is String or str(line).strip_edges().is_empty(): errors.append(id + ": fala vazia")
		for expression in expressions:
			if expression not in ["happy", "shy", "sad", "serious", "angry"]: errors.append(id + ": expressão inválida")
		if not bool(entry.get("met", true)):
			intro = true
			continue
		var statuses: Array = entry.get("statuses", [])
		if statuses.size() != 1 or statuses[0] not in allowed_statuses:
			errors.append(id + ": estado romântico obrigatório e exclusivo")
			continue
		var conditional := false
		for key in ["min_friendship", "maps", "activities", "weather", "seasons", "weekdays", "from_minute", "until_minute", "same_day", "min_absence", "max_absence", "birthday"]:
			if entry.has(key): conditional = true
		if not conditional: defaults[statuses[0]] = true
	if not intro: errors.append("Apresentação ausente")
	for status in allowed_statuses:
		if not defaults.has(status): errors.append("Fallback ausente: " + status)
	return errors
