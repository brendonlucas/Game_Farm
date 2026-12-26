extends RefCounted
## Núcleo de crafting V1.0. Sem autoload, UI ou processamento temporal.
## O chamador futuro fornece a estação validada por interação e o progresso do jogador.

const SHOP_LESSONS = preload("res://scripts/economy/ShopDatabase.gd")
const Professions = preload("res://scripts/crafting/ProfessionProgress.gd")
const InventoryManagerScript = preload("res://scripts/inventory/InventoryManager.gd")
const DATABASE_PATH := "res://data/crafting/recipes_database.json"
const MAX_BATCH := 999
const STATIONS := ["manual", "workbench", "smith", "furnace", "carpentry", "cooking"]
var _recipes: Dictionary = {}
var last_error: String = ""

func _fail(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}

func _positive(value: Variant) -> bool:
	return (value is int or value is float) and value >= 1 and value <= 2147483647 and value == floor(value)

func _item_name(inv: InventoryManagerScript, item_id: String) -> String:
	if inv != null and inv.item_db.has(item_id):
		return str((inv.item_db[item_id] as Dictionary).get("name", item_id))
	return item_id

func load_database(path: String = DATABASE_PATH) -> bool:
	last_error = ""
	if not FileAccess.file_exists(path):
		last_error = "Banco de receitas não encontrado."
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary or parsed.get("schema_version") != 1 or not parsed.get("recipes") is Array:
		last_error = "Banco de receitas inválido."
		return false
	var staged: Dictionary = {}
	for raw in parsed["recipes"]:
		if not raw is Dictionary or not _valid_recipe(raw):
			last_error = "Receita inválida: " + str(raw)
			return false
		var id := str(raw["id"])
		if staged.has(id):
			last_error = "Receita duplicada: " + id
			return false
		staged[id] = raw.duplicate(true)
	_recipes = staged
	return true

func _valid_recipe(r: Dictionary) -> bool:
	if not r.get("id") is String or str(r["id"]).is_empty(): return false
	if not r.get("name") is String or not STATIONS.has(r.get("station")): return false
	if not _positive(r.get("min_station_tier")) or not _positive(r.get("xp")): return false
	if not r.get("skill") is String or not Professions.NAMES.has(r["skill"]): return false
	if not r.get("output") is Dictionary or not r.get("ingredients") is Dictionary: return false
	var output: Dictionary = r["output"]
	var ingredients: Dictionary = r["ingredients"]
	if not output.get("id") is String or str(output["id"]).is_empty() or not _positive(output.get("quantity")): return false
	if ingredients.is_empty(): return false
	for id in ingredients:
		if not id is String or str(id).is_empty() or not _positive(ingredients[id]): return false
	if not r.get("unlock") is Dictionary: return false
	var unlock: Dictionary = r["unlock"]
	if not ["basic", "skill", "learned"].has(unlock.get("type")): return false
	if unlock["type"] == "skill" and not _positive(unlock.get("level")): return false
	if not r.get("duration_seconds") is Dictionary: return false
	if r.get("mode") == "timed":
		if r["station"] != "furnace" or not _positive(r.get("fuel_per_unit")): return false
		var durations: Dictionary = r["duration_seconds"]
		if not durations.has(str(int(r["min_station_tier"]))): return false
		for key in durations:
			if not str(key).is_valid_int() or int(key) < int(r["min_station_tier"]) or not _positive(durations[key]): return false
	elif r.get("mode") == "instant":
		if r["station"] == "furnace" or r.get("fuel_per_unit") != 0 or not r["duration_seconds"].is_empty(): return false
	else:
		return false
	return true

func get_recipe(recipe_id: String) -> Dictionary:
	return _recipes.get(recipe_id, {}).duplicate(true)

func list_recipes(station: String, station_tier: int = 1) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for r in _recipes.values():
		if r["station"] == station and int(r["min_station_tier"]) <= station_tier:
			result.append(r.duplicate(true))
	return result

func is_unlocked(recipe: Dictionary, skill_levels: Dictionary = {}, learned_recipes: Array = []) -> bool:
	var unlock: Dictionary = recipe.get("unlock", {})
	match str(unlock.get("type", "")):
		"basic": return true
		"skill":
			# A aula é alternativa ao nível, somente para as receitas ensinadas por Matilda.
			if recipe.get("station") == "cooking" and SHOP_LESSONS.RECIPE_LESSONS.has(str(recipe.get("id", ""))):
				if (Professions.learned() if learned_recipes.is_empty() else learned_recipes).has(recipe["id"]): return true
			return int(skill_levels.get(recipe["skill"], Professions.level_for(str(recipe["skill"])))) >= int(unlock["level"])
		"learned": return (Professions.learned() if learned_recipes.is_empty() else learned_recipes).has(recipe["id"])
	return false

func get_cost(recipe_id: String, batches: int = 1) -> Dictionary:
	if not _recipes.has(recipe_id) or batches < 1 or batches > MAX_BATCH: return {}
	var r: Dictionary = _recipes[recipe_id]
	var cost: Dictionary = {}
	for id in r["ingredients"]:
		cost[id] = int(r["ingredients"][id]) * batches
	if int(r["fuel_per_unit"]) > 0:
		cost["carvao"] = int(cost.get("carvao", 0)) + int(r["fuel_per_unit"]) * batches
	return cost

func duration_per_unit(recipe_id: String, station_tier: int) -> int:
	var r := get_recipe(recipe_id)
	if r.is_empty() or r["mode"] != "timed" or station_tier < int(r["min_station_tier"]): return 0
	# Níveis futuros herdam o último tempo definido até receberem configuração própria.
	var best_tier := 0
	var duration := 0
	for key in r["duration_seconds"]:
		var tier := int(key)
		if tier <= station_tier and tier > best_tier:
			best_tier = tier
			duration = int(r["duration_seconds"][key])
	return duration

func _context_error(inv: InventoryManagerScript, recipe: Dictionary, station: String, station_tier: int, skill_levels: Dictionary, learned_recipes: Array) -> String:
	if inv == null or inv.save_blocked or inv.inventory.size() != inv.SLOT_COUNT: return "Inventário indisponível."
	if str(Saves.current.get("id", "")) != inv.world_id: return "Inventário de outro mundo."
	if not inv._validate_save(inv.inventory): return "Inventário inválido."
	if recipe.is_empty(): return "Receita não encontrada."
	if recipe["station"] != station or station_tier < int(recipe["min_station_tier"]): return "Estação incompatível."
	if not is_unlocked(recipe, skill_levels, learned_recipes): return Professions.requirement(recipe)
	if not inv.item_db.has(recipe["output"]["id"]): return "Item resultante ainda não cadastrado."
	for id in get_cost(recipe["id"]):
		if not inv.item_db.has(id): return "Ingrediente ainda não cadastrado: " + str(id)
	return ""

func _simulate_instant(inv: InventoryManagerScript, recipe: Dictionary, batches: int) -> Dictionary:
	var slots: Array[Dictionary] = inv.inventory.duplicate(true)
	var cost := get_cost(recipe["id"], batches)
	for id in cost:
		var remaining := int(cost[id])
		for i in range(slots.size()):
			if slots[i].get("id", "") != id: continue
			var removed := mini(remaining, int(slots[i]["quantity"]))
			slots[i]["quantity"] = int(slots[i]["quantity"]) - removed
			if int(slots[i]["quantity"]) == 0: slots[i] = {}
			remaining -= removed
			if remaining == 0: break
		if remaining > 0: return _fail("Materiais insuficientes: " + _item_name(inv, str(id)))
	var output_id := str(recipe["output"]["id"])
	var output_count := int(recipe["output"]["quantity"]) * batches
	var remaining := inv.add_to_slots(slots, output_id, output_count)
	if remaining > 0: return _fail("Espaço insuficiente no inventário.")
	if not inv._validate_save(slots): return _fail("Resultado inválido; fabricação cancelada.")
	return {"ok": true, "reason": "", "slots": slots, "cost": cost, "output_id": output_id, "output_count": output_count, "batches": batches, "skill": recipe["skill"], "xp": int(recipe["xp"]) * batches}

func preview_instant(inv: InventoryManagerScript, recipe_id: String, batches: int = 1, station: String = "manual", station_tier: int = 1, skill_levels: Dictionary = {}, learned_recipes: Array = []) -> Dictionary:
	if batches < 1 or batches > MAX_BATCH: return _fail("Quantidade inválida.")
	var recipe := get_recipe(recipe_id)
	var error := _context_error(inv, recipe, station, station_tier, skill_levels, learned_recipes)
	if not error.is_empty(): return _fail(error)
	if recipe["mode"] != "instant": return _fail("Receita exige processamento temporal.")
	return _simulate_instant(inv, recipe, batches)

func max_instant_batches(inv: InventoryManagerScript, recipe_id: String, station: String = "manual", station_tier: int = 1, skill_levels: Dictionary = {}, learned_recipes: Array = []) -> int:
	var recipe := get_recipe(recipe_id)
	if not _context_error(inv, recipe, station, station_tier, skill_levels, learned_recipes).is_empty(): return 0
	if recipe["mode"] != "instant": return 0
	var upper := MAX_BATCH
	var cost := get_cost(recipe_id)
	for id in cost:
		var count := 0
		for slot in inv.inventory:
			if slot.get("id", "") == id: count += int(slot["quantity"])
		upper = mini(upper, int(floor(float(count) / float(cost[id]))))
	# A remoção de ingredientes pode liberar slots. Por isso, não assumimos monotonicidade.
	for batches in range(upper, 0, -1):
		if _simulate_instant(inv, recipe, batches).get("ok", false): return batches
	return 0

func craft_instant(inv: InventoryManagerScript, recipe_id: String, batches: int = 1, station: String = "manual", station_tier: int = 1, skill_levels: Dictionary = {}, learned_recipes: Array = []) -> Dictionary:
	# Revalida no momento da operação; nenhum await entre verificação e commit.
	var result := preview_instant(inv, recipe_id, batches, station, station_tier, skill_levels, learned_recipes)
	if not result.get("ok", false): return result
	var next_slots: Array[Dictionary] = result["slots"]
	# Preserva a identidade do array compartilhado com a interface.
	for i in range(next_slots.size()): inv.inventory[i] = next_slots[i]
	inv._save_inventory()
	result.erase("slots")
	Professions.award(str(result["skill"]), int(result["xp"]))
	return result
