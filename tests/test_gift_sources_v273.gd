extends SceneTree
# Godot --headless --path . --script res://tests/test_gift_sources_v273.gd
const FARM = preload("res://scripts/world/FarmSoil.gd")
const SEASON = preload("res://scripts/world/SeasonRules.gd")
const PROC = preload("res://scripts/processing/ProcessorCore.gd")
const SHOP = preload("res://scripts/economy/ShopDatabase.gd")
const CRAFT = preload("res://scripts/crafting/CraftingManager.gd")
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var farm := FARM.new()
	var craft := CRAFT.new()
	assert(craft.load_database())
	for crop in ["lirio_branco", "flores_campo", "uvas", "algodao", "morango", "grao_cafe", "folha_cha", "arroz"]:
		var seed: String = "semente_" + str(crop)
		var data: Dictionary = FARM.CROPS[seed]
		assert(farm.supports_seed(seed))
		assert(seed in SHOP.SHOPS["agriculture"]["buy"])
		assert(not SEASON.allows(seed, 3))
		var state := {"seed": seed, "age": 0, "regrowing": false, "dead": false}
		assert(farm._crop_stage(state) == 0 and not farm._crop_mature(state))
		state["age"] = int(data["days"])
		assert(farm._crop_stage(state) == 4 and farm._crop_mature(state))
		if int(data["regrow"]) > 0:
			state["regrowing"] = true
			state["age"] = 0
			assert(farm._crop_stage(state) == 5 and not farm._crop_mature(state))
			state["age"] = int(data["regrow"])
			assert(farm._crop_mature(state))
		var recipe := PROC.recipe("gerador_sementes", str(crop))
		assert(recipe["output"] == seed and recipe["max"] == 3)
		assert(PROC.recipe("composteira", str(crop))["output"] == "fertilizante_basico")
	for id in ["espaguete", "torta_maca", "torta_morango", "cafe", "cha", "costela_assada", "lasanha", "risoto_cogumelos", "tecido", "tecido_fino"]:
		assert(craft.get_recipe(str(id))["output"]["id"] == id)
	assert(craft.is_unlocked(craft.get_recipe("cafe"), {"culinaria": 1}))
	assert(not craft.is_unlocked(craft.get_recipe("lasanha"), {"culinaria": 1}, []))
	farm.free()
	print("V2.7.3: OK")
	quit()
