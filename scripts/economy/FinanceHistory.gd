extends RefCounted
## Dados agregados por dia: sem crescimento por número de transações.
const SEASONS := ["Primavera", "Verão", "Outono", "Inverno"]
const DAYS := 28

static func absolute_day(world: Dictionary) -> int:
	return (clampi(int(world.get("year", 1)), 1, 9999) - 1) * DAYS * 4 + maxi(0, SEASONS.find(str(world.get("season", "Primavera")))) * DAYS + clampi(int(world.get("day", 1)), 1, DAYS)

static func date_text(day: int) -> String:
	var n := maxi(0, day - 1)
	return "%02d %s / Ano %d" % [n % DAYS + 1, SEASONS[floori(float(n) / DAYS) % 4], floori(float(n) / (DAYS * 4)) + 1]

static func _add(groups: Dictionary, category: String, value: int) -> void:
	groups[category] = int(groups.get(category, 0)) + value

static func record(raw: Variant, day: int, before: int, amount: int, income: bool, category: String, breakdown: Dictionary = {}) -> Dictionary:
	var history: Dictionary = raw.duplicate() if raw is Dictionary else {}
	if day <= 0 or amount <= 0: return history
	var key := str(day)
	var previous: Variant = history.get(key, {})
	var row: Dictionary = previous.duplicate(true) if previous is Dictionary else {}
	var earned: int = int(row.get("earned", 0))
	var spent: int = int(row.get("spent", 0))
	var incoming: Dictionary = row.get("income", {})
	var outgoing: Dictionary = row.get("expenses", {})
	if income:
		earned += amount
		var sum := 0
		var valid := not breakdown.is_empty()
		for name in breakdown:
			var value := int(breakdown[name])
			if value <= 0 or value > amount - sum:
				valid = false
				break
			sum += value
		if valid and sum == amount:
			for name in breakdown: _add(incoming, str(name), int(breakdown[name]))
		else: _add(incoming, category, amount)
	else:
		spent += amount
		_add(outgoing, category, amount)
	history[key] = {"earned": earned, "spent": spent, "income": incoming, "expenses": outgoing, "opening": int(row.get("opening", before)), "closing": before + (amount if income else -amount)}
	return history

static func summarize(raw: Variant, today: int, period: int = 0) -> Dictionary:
	var result := {"earned": 0, "spent": 0, "net": 0, "income": {}, "expenses": {}, "days": []}
	if not raw is Dictionary: return result
	var first := maxi(1, today - period + 1) if period > 0 else 1
	var dates: Array[int] = []
	for key in raw:
		if not str(key).is_valid_int(): continue
		var day := int(key)
		if day < first or (period > 0 and day > today): continue
		if not raw[key] is Dictionary: continue
		dates.append(day)
	dates.sort()
	dates.reverse()
	for day in dates:
		var row: Dictionary = raw[str(day)]
		var earned := int(row.get("earned", 0))
		var spent := int(row.get("spent", 0))
		result["earned"] += earned
		result["spent"] += spent
		for kind in ["income", "expenses"]:
			var groups: Dictionary = row.get(kind, {})
			for category in groups: _add(result[kind], str(category), int(groups[category]))
		result["days"].append({"day": day, "earned": earned, "spent": spent, "net": earned - spent, "opening": int(row.get("opening", 0)), "closing": int(row.get("closing", 0))})
	result["net"] = int(result["earned"]) - int(result["spent"])
	return result
