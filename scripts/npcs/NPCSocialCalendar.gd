extends RefCounted
## Datas recorrentes do calendário de jogo, sem relógio ou estado próprios.
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const DAYS_PER_SEASON := 28
const DAYS_PER_YEAR := DAYS_PER_SEASON * 4
const BIRTHDAY_MULTIPLIER := 3

static func date_from_day(absolute_day: int) -> Dictionary:
	if absolute_day <= 0: return {}
	var year_day := posmod(absolute_day - 1, DAYS_PER_YEAR)
	return {"year": floori(float(absolute_day - 1) / DAYS_PER_YEAR) + 1, "season": SCHEDULE.SEASONS[floori(float(year_day) / DAYS_PER_SEASON)], "day": posmod(year_day, DAYS_PER_SEASON) + 1}

static func valid_birthday(birthday: Dictionary) -> bool:
	var day: Variant = birthday.get("day", 0)
	return (day is int or day is float) and is_finite(float(day)) and floorf(float(day)) == float(day) and int(day) >= 1 and int(day) <= DAYS_PER_SEASON and str(birthday.get("season", "")) in SCHEDULE.SEASONS

static func is_birthday(definition: Dictionary, ctx: Dictionary) -> bool:
	if not SCHEDULE.valid_context(ctx): return false
	var date := date_from_day(int(ctx["absolute_day"]))
	if date.is_empty() or date["season"] != ctx["season"]: return false
	var birthday: Dictionary = definition.get("birthday", {})
	return valid_birthday(birthday) and birthday["season"] == date["season"] and int(birthday["day"]) == int(date["day"])

static func season_entries(definitions: Array[Dictionary], season: String) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	if season not in SCHEDULE.SEASONS: return entries
	for info in definitions:
		var birthday: Dictionary = info.get("birthday", {})
		if not valid_birthday(birthday) or birthday["season"] != season: continue
		entries.append({"id": str(info.get("id", "")), "name": str(info.get("name", "NPC")), "day": int(birthday["day"])})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["day"] != b["day"]: return int(a["day"]) < int(b["day"])
		return str(a["name"]) < str(b["name"]))
	return entries
