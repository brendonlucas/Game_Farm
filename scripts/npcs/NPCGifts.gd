extends RefCounted
## Preferências ocultas; limite independente das conversas. Dia 1 = segunda-feira.
const WEEKLY_LIMIT := 2
const CALENDAR = preload("res://scripts/npcs/NPCSocialCalendar.gd")
const POINTS := {"love": 80, "like": 45, "neutral": 15, "dislike": -20, "hate": -40}
const ALLOWED := ["Fruta", "Cultivo", "Alimento", "Produto animal", "Pesca", "Joia", "Recurso", "Minério", "Barra", "Semente", "Presente"]
const FRIENDSHIP = preload("res://scripts/npcs/NPCFriendship.gd")
const LABELS := {"love": "Adora", "like": "Gosta", "neutral": "Neutro", "dislike": "Não gosta", "hate": "Detesta"}

static func week(day: int) -> int:
	return floori(float(day - 1) / 7.0) if day > 0 else -1

static func valid_record(record: Dictionary) -> bool:
	for key in ["gift_day", "gift_week", "gift_count"]:
		var value: Variant = record.get(key, 0 if key == "gift_count" else -1)
		if not (value is int or value is float) or not is_finite(float(value)) or floorf(float(value)) != float(value): return false
	var day := int(record.get("gift_day", -1))
	var w := int(record.get("gift_week", -1))
	var count := int(record.get("gift_count", 0))
	if count < 0 or count > WEEKLY_LIMIT + 1: return false
	if count == 0 and (day != -1 or w != -1): return false
	if count > 0 and (day <= 0 or week(day) != w): return false
	var known: Variant = record.get("gift_discovered", {})
	if not known is Dictionary: return false
	for item in known:
		if not item is String or not POINTS.has(known[item]): return false
	return true

static func count_this_week(record: Dictionary, day: int) -> int:
	return int(record.get("gift_count", 0)) if week(day) == int(record.get("gift_week", -1)) and day > 0 else 0

static func taste(definition: Dictionary, id: String, category: String) -> String:
	var profile: Dictionary = definition.get("gifts", {})
	var items: Dictionary = profile.get("items", {})
	var categories: Dictionary = profile.get("categories", {})
	var result := str(items.get(id, categories.get(category, "neutral")))
	return result if POINTS.has(result) else "neutral"

static func refusal(record: Dictionary, day: int, item: Dictionary, birthday: bool = false) -> String:
	if record.is_empty() or not valid_record(record) or day <= 0: return "Dados do presente indisponíveis."
	if not bool(record.get("met", false)): return "Conheça o personagem antes de presentear."
	if str(item.get("category", "")) not in ALLOWED: return "Este tipo de item não pode ser presenteado."
	if int(record.get("gift_day", -1)) >= day: return "Já entregou um presente a este NPC hoje."
	if count_this_week(record, day) >= WEEKLY_LIMIT + (1 if birthday else 0): return "Limite de dois presentes nesta semana."
	return ""

static func apply(record: Dictionary, definition: Dictionary, day: int, id: String, item: Dictionary, birthday: bool = false) -> Dictionary:
	if id.is_empty() or not refusal(record, day, item, birthday).is_empty(): return {}
	var result := record.duplicate(true)
	var preference := taste(definition, id, str(item.get("category", "")))
	var previous := int(record.get("friendship", 0))
	result["friendship"] = clampi(previous + int(POINTS[preference]) * (CALENDAR.BIRTHDAY_MULTIPLIER if birthday else 1), 0, maxi(previous, FRIENDSHIP.max_points(record)))
	result["gift_day"] = day
	result["gift_week"] = week(day)
	result["gift_count"] = count_this_week(record, day) + 1
	var discovered: Dictionary = result.get("gift_discovered", {})
	discovered[id] = preference
	result["gift_discovered"] = discovered
	return result

static func discovered(record: Dictionary, preference: String, definition: Dictionary = {}, catalog: Dictionary = {}) -> Array[String]:
	var result: Array[String] = []
	var known: Dictionary = record.get("gift_discovered", {})
	for id in known:
		var actual := str(known[id])
		if not definition.is_empty() and catalog.has(id):
			var item: Dictionary = catalog[id]
			actual = taste(definition, str(id), str(item.get("category", "")))
		if actual == preference: result.append(str(id))
	result.sort()
	return result

static func reaction(definition: Dictionary, preference: String, record: Dictionary = {}, birthday: bool = false) -> String:
	var profile: Dictionary = definition.get("gifts", {})
	var replies: Dictionary = profile.get("replies", {})
	var reply := str(replies.get(preference, "Obrigado pelo presente."))
	var romantic: Dictionary = profile.get("romantic", {})
	var status := str(record.get("romance_status", "single"))
	if preference == "love" and bool(definition.get("romanceable", false)) and romantic.has(status):
		reply = str(romantic[status])
	if birthday:
		var birthday_replies: Dictionary = profile.get("birthday", {})
		if preference in ["love", "like", "neutral"]:
			reply = str(birthday_replies.get("positive", "Você lembrou do meu aniversário!")) + " " + reply
		elif birthday_replies.has("negative"):
			reply = str(birthday_replies["negative"]) + " " + reply
	return reply
