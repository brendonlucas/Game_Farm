extends RefCounted
## Resolução pura, sem relógio próprio, cenas ou save. Regras substituem a agenda inteira.
const SEASONS := ["Primavera", "Verão", "Outono", "Inverno"]
const WEATHER := ["Ensolarado", "Chuva", "Tempestade", "Neve"]

static func context_from_clock(clock: Node) -> Dictionary:
	if not is_instance_valid(clock) or not clock.has_method("absolute_day") or not clock.has_method("season_name"): return {}
	return {"minute": int(clock.get("minute_of_day")), "absolute_day": int(clock.call("absolute_day")), "season": str(clock.call("season_name")), "weather": str(clock.get("weather"))}

static func valid_context(ctx: Dictionary) -> bool:
	return int(ctx.get("minute", -1)) >= 360 and int(ctx.get("minute", -1)) <= 1560 and int(ctx.get("absolute_day", 0)) > 0 and str(ctx.get("season", "")) in SEASONS and str(ctx.get("weather", "")) in WEATHER

static func weekday(ctx: Dictionary) -> int:
	return posmod(int(ctx.get("absolute_day", 1)) - 1, 7)

static func _matches(rule: Dictionary, ctx: Dictionary) -> bool:
	var days: Array = rule.get("weekdays", [])
	var seasons: Array = rule.get("seasons", [])
	var climates: Array = rule.get("weather", [])
	var parity := int(rule.get("week_parity", -1))
	var week := floori(float(int(ctx.get("absolute_day", 1)) - 1) / 7.0)
	return (parity < 0 or posmod(week, 2) == parity) and (days.is_empty() or weekday(ctx) in days) and (seasons.is_empty() or ctx["season"] in seasons) and (climates.is_empty() or ctx["weather"] in climates)

static func agenda(definition: Dictionary, ctx: Dictionary) -> Dictionary:
	if not valid_context(ctx): return {}
	var chosen: Array = definition.get("schedule", [])
	var name := "default"
	var priority := -2147483648
	for rule in definition.get("schedule_rules", []):
		if _matches(rule, ctx) and int(rule.get("priority", 0)) > priority:
			priority = int(rule.get("priority", 0))
			chosen = rule.get("schedule", [])
			name = str(rule.get("id", "rule"))
	return {"id": name, "schedule": chosen.duplicate(true)}

static func goal(definition: Dictionary, ctx: Dictionary) -> Dictionary:
	var selected := agenda(definition, ctx)
	if selected.is_empty(): return {}
	var slot := {}
	for entry in selected["schedule"]:
		if int(entry["minute"]) <= int(ctx["minute"]): slot = entry.duplicate(true)
	if slot.is_empty(): return {}
	slot["agenda"] = selected["id"]
	return slot


static func activity_label(activity: String) -> String:
	return str({"idle": "Parado", "home": "Em casa", "work": "Trabalhando", "water_flowers": "Cuidando das flores", "reading": "Lendo", "leisure": "Passeando", "rest": "Descansando", "meal": "Almoçando", "sleep": "Dormindo", "travel": "Em trânsito", "commute_work": "A caminho do trabalho / aguardando horário", "commute_leisure": "A caminho do lazer / aguardando horário", "walking": "Caminhando", "interacting": "Conversando", "investigate": "Investigando", "socialize": "Socializando", "fishing": "Pescando", "animal_care": "Cuidando dos animais", "training": "Treinando com espada", "explore": "Explorando", "craft_accessories": "Fabricando acessórios", "sewing": "Costurando", "music": "Tocando violão / compondo", "stargazing": "Observando as estrelas", "gardening": "Cuidando do jardim", "embroidery": "Bordando", "cooking": "Cozinhando", "woodcarving": "Trabalhando com madeira", "design": "Desenhando projetos", "construction": "Trabalhando na obra", "inspect_construction": "Inspecionando obra", "cards": "Jogando cartas", "prepare_drinks": "Preparando bebidas", "prepare_event": "Preparando o evento", "closing": "Fechando a taverna", "shopping": "Fazendo compras", "music_listen": "Ouvindo música", "administration": "Administrando a vila", "inspect_commerce": "Visitando comércio"}.get(activity, activity))

static func next_slot(definition: Dictionary, ctx: Dictionary) -> Dictionary:
	var selected := agenda(definition, ctx)
	if selected.is_empty(): return {}
	for entry in selected["schedule"]:
		if int(entry["minute"]) > int(ctx["minute"]): return entry.duplicate(true)
	return {}
