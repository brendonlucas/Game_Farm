extends RefCounted
## Base compartilhada para as árvores existentes. Pesca conserva seu save e suas regras.
const Fishing = preload("res://scripts/fishing/FishingProgress.gd")
const KEYS := ["farm", "combat", "mining", "fishing"]
const NAMES := ["Fazenda", "Combate", "Mineração", "Pesca"]
const MAX_LEVEL := 20
const SAVE_KEY := "skill_tree_progress"

static func xp_needed(level: int) -> int:
	return Fishing.xp_needed(level)

static func required_level(index: int) -> int:
	return 1 if index <= 0 else 3 + floori(float(index - 1) / 3.0)

static func snapshot(category: int) -> Dictionary:
	if category == 3: return Fishing.snapshot()
	var raw: Variant = Saves.current.get(SAVE_KEY, {})
	var trees: Dictionary = raw if raw is Dictionary else {}
	var stored: Variant = trees.get(KEYS[category], {}) if category >= 0 and category < 3 else {}
	var data: Dictionary = stored if stored is Dictionary else {}
	var level := clampi(int(data.get("level", 1)), 1, MAX_LEVEL)
	var ranks: Dictionary = {}
	var previous: Variant = data.get("ranks", {})
	var spent := 0
	for i in range(1, 10):
		var key := str(i)
		var value := 0
		if previous is Dictionary and level >= required_level(i) and (i <= 3 or int(ranks.get(str(i - 3), 0)) > 0):
			value = clampi(int(previous.get(key, 0)), 0, mini(3, level - 1 - spent))
		ranks[key] = value
		spent += value
	return {"level":level, "xp":clampi(int(data.get("xp", 0)), 0, maxi(0, xp_needed(level)-1)), "points":level-1-spent, "ranks":ranks}

static func _store(category: int, data: Dictionary) -> void:
	var raw: Variant = Saves.current.get(SAVE_KEY, {})
	var trees: Dictionary = raw.duplicate(true) if raw is Dictionary else {}
	trees[KEYS[category]] = data
	Saves.current[SAVE_KEY] = trees

# Reembolso conserva nível/EXP; reset completo restaura somente a árvore escolhida.
static func reset(category: int, refund_only: bool = false) -> bool:
	if category < 0 or category >= KEYS.size() or str(Saves.current.get("id", "")).is_empty(): return false
	var data := snapshot(category)
	for key in data["ranks"]: data["ranks"][key] = 0
	if not refund_only:
		data["level"] = 1
		data["xp"] = 0
	data["points"] = int(data["level"]) - 1
	if category == 3:
		Saves.current[Fishing.KEY] = data
	else:
		_store(category, data)
	return true

static func can_buy(category: int, index: int) -> bool:
	if category == 3: return Fishing.can_buy(index)
	if category < 0 or category >= 3 or index < 1 or index > 9 or str(Saves.current.get("id", "")).is_empty(): return false
	var data := snapshot(category)
	var ranks: Dictionary = data["ranks"]
	return int(data["points"]) > 0 and int(data["level"]) >= required_level(index) and int(ranks[str(index)]) < 3 and (index <= 3 or int(ranks.get(str(index - 3), 0)) > 0)

static func buy(category: int, index: int) -> bool:
	if category == 3: return Fishing.buy(index)
	if not can_buy(category, index): return false
	var data := snapshot(category)
	var ranks: Dictionary = data["ranks"]
	ranks[str(index)] = int(ranks[str(index)]) + 1
	data["points"] = int(data["points"]) - 1
	_store(category, data)
	return true

static func rank(category: int, index: int) -> int:
	var data := snapshot(category)
	if category == 3:
		var skill := Fishing.skill_at(index)
		return int(data["ranks"].get(skill.get("id", ""), 0))
	return int(data["ranks"].get(str(index), 0))

static func add_xp(category: int, amount: int) -> Dictionary:
	if category == 3: return Fishing.add_xp(amount)
	var data := snapshot(category)
	var before: int = data["level"]
	if category < 0 or category >= 3 or amount <= 0 or before >= MAX_LEVEL or str(Saves.current.get("id", "")).is_empty():
		return {"gained":0, "level":before, "levels":0}
	var remaining := amount
	var gained := 0
	while remaining > 0 and int(data["level"]) < MAX_LEVEL:
		var take := mini(remaining, xp_needed(int(data["level"])) - int(data["xp"]))
		data["xp"] = int(data["xp"]) + take
		remaining -= take
		gained += take
		if int(data["xp"]) >= xp_needed(int(data["level"])):
			data["xp"] = 0
			data["level"] = int(data["level"]) + 1
			data["points"] = int(data["points"]) + 1
	_store(category, data)
	return {"gained":gained, "level":int(data["level"]), "levels":int(data["level"])-before}
