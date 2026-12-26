extends RefCounted
## V1.8 — XP acumulado por profissão; o nível é derivado, nunca duplicado no save.
const SAVE_KEY := "profession_xp"
const MAX_LEVEL := 20
const MAX_XP := 10450
const NAMES := {"fabricacao": "Fabricação", "metalurgia": "Metalurgia", "ferraria": "Ferraria", "carpintaria": "Carpintaria", "culinaria": "Culinária", "criacao_animais": "Criação de animais"}
const ICONS := {"fabricacao": "bancada_trabalho", "metalurgia": "fornalha_1", "ferraria": "ferreiro_1", "carpintaria": "carpintaria", "culinaria": "estacao_culinaria", "criacao_animais": "ovo"}

static func icon_path(skill: String) -> String:
	if skill == "criacao_animais": return "res://assets/items/animal_products/ovo.png"
	return "res://assets/items/crafting/" + str(ICONS.get(skill, "bancada_trabalho")) + ".png"

static func threshold(level: int) -> int:
	var steps := clampi(level, 1, MAX_LEVEL) - 1
	return steps * 100 + 25 * steps * (steps - 1)

static func describe(total: int) -> Dictionary:
	total = clampi(total, 0, MAX_XP)
	var level := 1
	while level < MAX_LEVEL and total >= threshold(level + 1):
		level += 1
	return {"level": level, "total": total, "xp": total - threshold(level), "needed": threshold(level + 1) - threshold(level) if level < MAX_LEVEL else 0}

static func total_for(skill: String) -> int:
	var data: Variant = Saves.current.get(SAVE_KEY, {})
	if not data is Dictionary: return 0
	var raw: Variant = data.get(skill, 0)
	if not (raw is int or raw is float) or not is_finite(float(raw)): return 0
	return int(clampf(float(raw), 0.0, float(MAX_XP)))

static func status(skill: String) -> Dictionary:
	return describe(total_for(skill))

static func level_for(skill: String) -> int:
	return int(status(skill)["level"])

static func learned() -> Array:
	var raw: Variant = Saves.current.get("learned_recipes", [])
	return raw if raw is Array else []

static func requirement(recipe: Dictionary) -> String:
	var unlock: Dictionary = recipe.get("unlock", {})
	var skill := str(recipe.get("skill", ""))
	if unlock.get("type") == "skill":
		return "Requer %s Nv. %d (atual: %d)." % [NAMES.get(skill, skill), int(unlock.get("level", 1)), level_for(skill)]
	return "Receita não aprendida."

static func award(skill: String, xp: int, notify: bool = true) -> void:
	if not NAMES.has(skill) or xp <= 0 or str(Saves.current.get("id", "")).is_empty(): return
	var old := status(skill)
	var next := describe(mini(MAX_XP, int(old["total"]) + xp))
	var gained := int(next["total"]) - int(old["total"])
	if gained <= 0: return
	var raw: Variant = Saves.current.get(SAVE_KEY, {})
	var data: Dictionary = raw.duplicate(true) if raw is Dictionary else {}
	data[skill] = next["total"]
	Saves.current[SAVE_KEY] = data
	if notify:
		Saves.profession_progressed.emit(skill, gained, int(old["level"]), int(next["level"]))
