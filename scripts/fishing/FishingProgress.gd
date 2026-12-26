extends RefCounted
## V1.7 — progressão independente de pesca, persistida no save existente.
const MAX_LEVEL: int = 20
const KEY := "fishing_progress"
# Ordem dos nós corresponde às três colunas da árvore existente.
const SKILLS := [
	{"id":"precision", "name":"Precisão", "desc":"+8% de área de captura por ponto.", "level":2, "req":"", "max":3},
	{"id":"quick_bite", "name":"Fisgada rápida", "desc":"-5% de espera pela mordida por ponto.", "level":2, "req":"", "max":3},
	{"id":"luck", "name":"Sorte", "desc":"+10% no peso de peixes raros ou melhores por ponto.", "level":2, "req":"", "max":3},
	{"id":"perfect_cast", "name":"Lançamento perfeito", "desc":"Acertar a zona dourada dá bônus nesta pesca.", "level":5, "req":"precision", "max":3},
	{"id":"energy", "name":"Economia", "desc":"-1 de energia por ponto (mínimo 1).", "level":5, "req":"quick_bite", "max":3},
	{"id":"size", "name":"Peixes grandes", "desc":"15% por ponto de chance de sortear um segundo tamanho e manter o maior.", "level":5, "req":"luck", "max":3},
	{"id":"steady_line", "name":"Linha firme", "desc":"-10% de perda de captura por ponto.", "level":9, "req":"perfect_cast", "max":3},
	{"id":"fast_capture", "name":"Captura ágil", "desc":"+8% de velocidade de captura por ponto.", "level":9, "req":"energy", "max":3},
	{"id":"rare_fish", "name":"Peixes raros", "desc":"+15% no peso de épicos e lendários por ponto.", "level":9, "req":"size", "max":3},
]

static func xp_needed(level: int) -> int:
	return 0 if level >= MAX_LEVEL else 60 + (level - 1) * 30

static func snapshot() -> Dictionary:
	var raw: Variant = Saves.current.get(KEY, {})
	var data: Dictionary = raw if raw is Dictionary else {}
	var level := clampi(int(data.get("level", 1)), 1, MAX_LEVEL)
	var ranks: Dictionary = {}
	var stored: Variant = data.get("ranks", {})
	var spent: int = 0
	for skill in SKILLS:
		var id: String = skill["id"]
		var rank_value: int = 0
		if stored is Dictionary and level >= int(skill["level"]) and (str(skill["req"]).is_empty() or int(ranks.get(skill["req"], 0)) > 0):
			rank_value = clampi(int(stored.get(id, 0)), 0, mini(int(skill["max"]), level - 1 - spent))
		ranks[id] = rank_value
		spent += rank_value
	return {"level":level, "xp":clampi(int(data.get("xp", 0)), 0, maxi(0, xp_needed(level)-1)), "points":level-1-spent, "ranks":ranks}

static func rank(id: String) -> int:
	var data := snapshot()
	return int(data["ranks"].get(id, 0))

static func skill_at(index: int) -> Dictionary:
	return SKILLS[index-1] if index > 0 and index <= SKILLS.size() else {}

static func can_buy(index: int) -> bool:
	var skill := skill_at(index)
	if skill.is_empty() or str(Saves.current.get("id", "")).is_empty(): return false
	var data := snapshot()
	var ranks: Dictionary = data["ranks"]
	return int(data["points"]) > 0 and int(data["level"]) >= int(skill["level"]) and int(ranks[skill["id"]]) < int(skill["max"]) and (str(skill["req"]).is_empty() or int(ranks.get(skill["req"], 0)) > 0)

static func buy(index: int) -> bool:
	if not can_buy(index): return false
	var data := snapshot()
	var skill := skill_at(index)
	var ranks: Dictionary = data["ranks"]
	ranks[skill["id"]] = int(ranks[skill["id"]]) + 1
	data["points"] = int(data["points"]) - 1
	Saves.current[KEY] = data
	return true

static func add_xp(amount: int) -> Dictionary:
	var data := snapshot()
	var before: int = data["level"]
	if amount <= 0 or before >= MAX_LEVEL or str(Saves.current.get("id", "")).is_empty():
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
	Saves.current[KEY] = data
	return {"gained":gained, "level":int(data["level"]), "levels":int(data["level"])-before}
