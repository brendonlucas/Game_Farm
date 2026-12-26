extends RefCounted
## V1.7: resolução pura de personalidade e assuntos. Não concede amizade.
const TOPICS := {"farm": "Fazenda", "nature": "Natureza", "trade": "Comércio", "gossip": "Fofocas", "personal": "Vida pessoal"}
const TRAITS := ["sociability", "patience"]
const AFFINITIES := [-2, -1, 0, 1, 2]

static func profile(definition: Dictionary) -> Dictionary:
	var data: Variant = definition.get("personality_profile", {})
	return data.duplicate(true) if data is Dictionary else {}

static func topic_ids(definition: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var interests: Dictionary = profile(definition).get("topics", {})
	for key in TOPICS:
		if interests.has(key): result.append(str(key))
	return result

static func topic_label(topic: String) -> String:
	return str(TOPICS.get(topic, topic))

static func affinity_label(score: int) -> String:
	match score:
		2: return "Adora"
		1: return "Gosta"
		0: return "Neutro"
		-1: return "Não gosta"
		-2: return "Detesta"
	return "Indefinido"

static func select_topic(definition: Dictionary, record: Dictionary, ctx: Dictionary, topic: String) -> Dictionary:
	if record.is_empty() or not bool(record.get("met", false)) or not TOPICS.has(topic): return {}
	var data := profile(definition)
	var interests: Dictionary = data.get("topics", {})
	var entry: Dictionary = interests.get(topic, {})
	if entry.is_empty(): return {}
	var affinity := int(entry.get("affinity", 0))
	var traits: Dictionary = data.get("traits", {})
	var reaction := "positive" if affinity > 0 else ("negative" if affinity < 0 else "neutral")
	var lines: Array = entry.get("lines", [])
	var replies: Dictionary = data.get("replies", {})
	var same_day := int(ctx.get("absolute_day", -1)) > 0 and int(record.get("last_dialogue_day", -2)) == int(ctx.get("absolute_day", -1))
	# Não mascara uma rejeição explícita de um assunto; ocupa a conversa positiva/neutra.
	if affinity >= 0:
		if str(record.get("activity", "")) == "work" and topic != "trade" and (int(traits.get("patience", 50)) < 60 or same_day):
			reaction = "busy"
		elif topic == "personal" and int(traits.get("sociability", 50)) < 60 and int(record.get("friendship", 0)) < 250:
			reaction = "reserved"
		elif same_day and int(traits.get("patience", 50)) < 60:
			reaction = "brief"
		elif topic == "personal" and int(record.get("friendship", 0)) >= 250 and replies.has("close"):
			reaction = "close"
		if replies.has(reaction): lines = replies[reaction]
	if lines.is_empty(): return {}
	return {"id": "personality_topic_" + topic, "topic": topic, "reaction": reaction, "affinity": affinity, "lines": lines.duplicate(true)}

static func validate(definition: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	var data := profile(definition)
	# Perfis opcionais: NPCs antigos/novos sem perfil conservam diálogos normais.
	if data.is_empty(): return errors
	var traits: Variant = data.get("traits")
	if not traits is Dictionary:
		errors.append("traços inválidos")
	else:
		for key in TRAITS:
			var value: Variant = traits.get(key)
			if not value is int or int(value) < 0 or int(value) > 100: errors.append("traço inválido: " + key)
	var topics: Variant = data.get("topics")
	if not topics is Dictionary or topics.is_empty():
		errors.append("assuntos inválidos")
	else:
		for key in topics:
			var entry: Variant = topics[key]
			if not TOPICS.has(key) or not entry is Dictionary:
				errors.append("assunto inválido: " + str(key))
				continue
			if not entry.get("affinity") is int or entry.get("affinity") not in AFFINITIES or not _valid_lines(entry.get("lines")):
				errors.append("preferência ou falas inválidas: " + str(key))
	var replies: Variant = data.get("replies")
	if not replies is Dictionary:
		errors.append("reações inválidas")
	else:
		for key in ["busy", "reserved", "brief", "close"]:
			if not _valid_lines(replies.get(key)): errors.append("reação inválida: " + key)
	return errors

static func _valid_lines(value: Variant) -> bool:
	if not value is Array or value.is_empty(): return false
	for line in value:
		if not line is String or str(line).strip_edges().is_empty(): return false
	return true
