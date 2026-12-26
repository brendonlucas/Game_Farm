extends RefCounted
## Prioridade maior vence. Regras cumulativas; nenhuma condição significa fallback.
const PLAYER_TOPICS = preload("res://scripts/npcs/NPCPlayerTopics.gd")
const PLAYER_SELECTOR = preload("res://scripts/npcs/NPCPlayerDialogueSelector.gd")
const CECE_DIALOGUES = preload("res://scripts/npcs/dialogues/CeceDialogues.gd")
const JULIA_DIALOGUES = preload("res://scripts/npcs/dialogues/JuliaDialogues.gd")
const LUNA_DIALOGUES = preload("res://scripts/npcs/dialogues/LunaDialogues.gd")
const ASTRID_DIALOGUES = preload("res://scripts/npcs/dialogues/AstridDialogues.gd")
const EDUARDO_DIALOGUES = preload("res://scripts/npcs/dialogues/EduardoDialogues.gd")
const PATRICIA_DIALOGUES = preload("res://scripts/npcs/dialogues/PatriciaDialogues.gd")
const LUIZ_DIALOGUES = preload("res://scripts/npcs/dialogues/LuizDialogues.gd")
const ELIZABETH_DIALOGUES = preload("res://scripts/npcs/dialogues/ElizabethDialogues.gd")
const MATILDA_DIALOGUES = preload("res://scripts/npcs/dialogues/MatildaDialogues.gd")
const ANTONIO_DIALOGUES = preload("res://scripts/npcs/dialogues/AntonioDialogues.gd")
const RODRIGO_DIALOGUES = preload("res://scripts/npcs/dialogues/RodrigoDialogues.gd")
const MATHEUS_DIALOGUES = preload("res://scripts/npcs/dialogues/MatheusDialogues.gd")
const LIZA_DIALOGUES = preload("res://scripts/npcs/dialogues/LizaDialogues.gd")
const ROMANCE = preload("res://scripts/npcs/NPCRomance.gd")
const CALENDAR = preload("res://scripts/npcs/NPCSocialCalendar.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const PERSONALITY = preload("res://scripts/npcs/NPCPersonality.gd")
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const LINES := {

	"test_merchant": [
		{"id": "merchant_intro", "priority": 100, "met": false, "lines": ["Olá! Ainda não nos conhecemos, não é? Sou o comerciante da loja geral.", "Se precisar de sementes ou materiais para a fazenda, pode contar comigo."]},
		{"id": "merchant_storm", "priority": 60, "weather": ["Tempestade"], "lines": ["Que tempestade! Espero que esteja tudo bem na sua fazenda.", "Hoje é melhor ficar em um lugar protegido."]},
		{"id": "merchant_winter", "priority": 50, "seasons": ["Inverno"], "lines": ["O inverno é uma boa época para planejar as plantações do próximo ano."]},
		{"id": "merchant_rain", "priority": 45, "weather": ["Chuva"], "lines": ["Com essa chuva, pelo menos você não precisa regar as plantações hoje!"]},
		{"id": "merchant_friend", "priority": 40, "min_friendship": 250, "lines": ["Que bom ver você de novo! Como estão as coisas na fazenda?", "É sempre bom conversar um pouco com um amigo."]},
		{"id": "merchant_sunday", "priority": 30, "weekdays": [6], "lines": ["Hoje é meu dia de folga. Até um comerciante precisa descansar!"]},
		{"id": "merchant_work", "priority": 25, "activities": ["work"], "lines": ["Estou organizando os produtos da loja. Espero que encontre tudo o que precisa."]},
		{"id": "merchant_evening", "priority": 20, "from_minute": 1080, "lines": ["O dia passou rápido. Gosto de aproveitar o fim da tarde para descansar."]},
		{"id": "merchant_repeat", "priority": 10, "same_day": true, "lines": ["Nos vemos por aí! Tenha um bom dia."]},
		{"id": "merchant_default", "priority": 0, "lines": ["Como vão as coisas na fazenda?", "Espero que a colheita seja boa nesta estação."]}
	],
	"test_resident": [
		{"id": "resident_intro", "priority": 100, "met": false, "lines": ["Oi! Você é a pessoa que se mudou para a fazenda, certo?", "Seja bem-vindo à vila. Gosto de passear pela praça quando o tempo está agradável."]},
		{"id": "resident_storm", "priority": 60, "weather": ["Tempestade"], "lines": ["Os trovões estão bem fortes hoje. Prefiro ficar em casa até passarem."]},
		{"id": "resident_snow", "priority": 55, "weather": ["Neve"], "lines": ["A neve deixa a vila tão silenciosa. É bonita, mas faz muito frio lá fora."]},
		{"id": "resident_rain", "priority": 50, "weather": ["Chuva"], "lines": ["Gosto de ouvir a chuva batendo na janela. Hoje vou ficar mais por aqui."]},
		{"id": "resident_winter", "priority": 45, "seasons": ["Inverno"], "lines": ["Estou esperando a parte mais quente do dia para dar uma volta."]},
		{"id": "resident_friend", "priority": 40, "min_friendship": 250, "lines": ["Ah, é você! Sempre fico feliz quando a gente consegue conversar.", "Um dia quero conhecer melhor a sua fazenda."]},
		{"id": "resident_evening", "priority": 20, "from_minute": 1080, "lines": ["A vila fica tão tranquila quando o sol se põe."]},
		{"id": "resident_repeat", "priority": 10, "same_day": true, "lines": ["Até mais! Espero que aproveite o dia."]},
		{"id": "resident_default", "priority": 0, "lines": ["O ar aqui na vila é tão agradável.", "Você já teve tempo de explorar os arredores?"]}
	]
}

static func _matches(rule: Dictionary, record: Dictionary, ctx: Dictionary) -> bool:
	if rule.has("met") and bool(record.get("met", false)) != bool(rule["met"]): return false
	if int(record.get("friendship", 0)) < int(rule.get("min_friendship", 0)): return false
	if rule.has("activities") and str(record.get("activity", "")) not in rule["activities"]: return false
	var valid := SCHEDULE.valid_context(ctx)
	for key in ["weather", "seasons", "weekdays", "from_minute", "until_minute", "same_day"]:
		if rule.has(key) and not valid: return false
	if rule.has("weather") and ctx["weather"] not in rule["weather"]: return false
	if rule.has("seasons") and ctx["season"] not in rule["seasons"]: return false
	if rule.has("weekdays") and SCHEDULE.weekday(ctx) not in rule["weekdays"]: return false
	if rule.has("from_minute") and int(ctx["minute"]) < int(rule["from_minute"]): return false
	if rule.has("until_minute") and int(ctx["minute"]) >= int(rule["until_minute"]): return false
	if rule.has("same_day") and (int(record.get("last_dialogue_day", -1)) == int(ctx["absolute_day"])) != bool(rule["same_day"]): return false
	return true

static func select(id: String, record: Dictionary, ctx: Dictionary) -> Dictionary:
	if record.is_empty() or DB.info(id).is_empty(): return {}
	# NPCs de teste conservam o banco legado; o elenco principal tem bancos individuais.
	var bank := _individual_bank(id)
	if not bank.is_empty(): return PLAYER_SELECTOR.select(bank, record, ctx, DB.info(id))
	# A apresentação ainda tem prioridade. A fala especial só ocorre uma vez no dia.
	if bool(record.get("met", false)) and CALENDAR.is_birthday(DB.info(id), ctx) and int(record.get("last_dialogue_day", -1)) != int(ctx["absolute_day"]):
		var lines: Array = DB.info(id).get("birthday_lines", ["Hoje é meu aniversário! Que bom ver você."])
		if not lines.is_empty(): return {"id": "birthday_" + id, "priority": 90, "lines": lines.duplicate()}
	var chosen := {}
	var priority := -2147483648
	if ROMANCE.partnered(record) and ROMANCE.available(DB.info(id)) and bool(record.get("met", false)):
		var profile: Dictionary = DB.info(id).get("romance_lines", {})
		var lines: Array = profile.get("dating", [])
		if ROMANCE.married(record): lines = DB.info(id).get("marriage_lines", {}).get("married", ["Que bom ver você em casa!"])
		elif ROMANCE.engaged(record): lines = ["Estou feliz por estarmos noivos. Vamos preparar nosso casamento com calma."]
		if not lines.is_empty():
			chosen = {"id": str(record.get("romance_status", "dating")) + "_" + id, "priority": 42, "lines": lines.duplicate()}
			priority = 42
	for entry in LINES.get(id, []):
		if int(entry.get("priority", 0)) > priority and _matches(entry, record, ctx):
			chosen = entry
			priority = int(entry.get("priority", 0))
	return chosen.duplicate(true)

static func _individual_bank(id: String) -> Array:
	match id:
		"cece": return CECE_DIALOGUES.ENTRIES
		"julia": return JULIA_DIALOGUES.ENTRIES
		"luna": return LUNA_DIALOGUES.ENTRIES
		"astrid": return ASTRID_DIALOGUES.ENTRIES
		"eduardo": return EDUARDO_DIALOGUES.ENTRIES
		"patricia": return PATRICIA_DIALOGUES.ENTRIES
		"luiz": return LUIZ_DIALOGUES.ENTRIES
		"elizabeth": return ELIZABETH_DIALOGUES.ENTRIES
		"matilda": return MATILDA_DIALOGUES.ENTRIES
		"antonio": return ANTONIO_DIALOGUES.ENTRIES
		"rodrigo": return RODRIGO_DIALOGUES.ENTRIES
		"matheus": return MATHEUS_DIALOGUES.ENTRIES
		"liza": return LIZA_DIALOGUES.ENTRIES
	return []

static func validate() -> PackedStringArray:
	var errors := PLAYER_TOPICS.validate()
	for id in DB.ids():
		var bank := _individual_bank(id)
		if not bank.is_empty():
			for error in PLAYER_SELECTOR.validate(bank, bool(DB.info(id).get("romanceable", false))): errors.append(id + ": " + error)
			continue
		var seen := {}
		var fallback := false
		for entry in LINES.get(id, []):
			var key := str(entry.get("id", ""))
			if key.is_empty() or seen.has(key): errors.append(id + ": ID inválido ou duplicado")
			seen[key] = true
			var lines: Array = entry.get("lines", [])
			if lines.is_empty(): errors.append(id + ": sem falas")
			for line in lines:
				if not line is String or str(line).strip_edges().is_empty(): errors.append(id + ": fala vazia")
			if not entry.has("met") and not entry.has("min_friendship") and not entry.has("activities") and not entry.has("weather") and not entry.has("seasons") and not entry.has("weekdays") and not entry.has("from_minute") and not entry.has("until_minute") and not entry.has("same_day"): fallback = true
			if entry.has("expressions"):
				if entry["expressions"].size() != lines.size(): errors.append(id + ": expressões incompatíveis")
				for expression in entry["expressions"]:
					if expression not in ["happy", "angry", "sad", "serious", "shy"]: errors.append(id + ": expressão inválida")
		if not fallback: errors.append(id + ": falta fallback")
	return errors

## Mantém a conversa normal como padrão e só oferece assuntos após a apresentação.
static func topics(id: String, record: Dictionary) -> Array[String]:
	if not bool(record.get("met", false)): return []
	if PLAYER_TOPICS.has_profile(id): return PLAYER_TOPICS.available_topics(id, record, DB.info(id))
	return PERSONALITY.topic_ids(DB.info(id))

static func select_topic(id: String, record: Dictionary, ctx: Dictionary, topic: String) -> Dictionary:
	if PLAYER_TOPICS.has_profile(id): return PLAYER_TOPICS.select(id, record, ctx, DB.info(id), topic)
	return PERSONALITY.select_topic(DB.info(id), record, ctx, topic)

static func has_individual_topics(id: String) -> bool:
	return PLAYER_TOPICS.has_profile(id)

static func topic_label(topic: String) -> String:
	return str(PLAYER_TOPICS.LABELS.get(topic, PERSONALITY.topic_label(topic)))
