extends SceneTree
const DB = preload("res://scripts/economy/ShopDatabase.gd")
const CRAFT = preload("res://scripts/crafting/CraftingManager.gd")
const INV = preload("res://scripts/inventory/InventoryManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _hearts(id: String, hearts: int) -> void:
	var record := NPCManager.state(id)
	record["met"] = true
	record["friendship"] = hearts * 250
	assert(NPCManager._commit(id, record))

func _run() -> void:
	var coverage := {}
	for day in range(1, 50):
		var dish := DB.daily_dish(day)
		var weekday := posmod(day - 1, 7)
		if weekday == 0:
			assert(dish.is_empty())
		else:
			assert(dish in DB.DAILY_DISHES)
			var key := "%d:%s" % [weekday, dish]
			assert(not coverage.has(key))
			coverage[key] = true
	assert(coverage.size() == 42)
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "fishing_tavern_test", "season": "Primavera", "day": 1, "year": 1, "player_stats": {"gold": 10000}}
	Saves.world_changed.emit()
	var inv := INV.new()
	inv.initialize("res://data/items/items_database.json", false)
	assert(Economy.tavern_daily_dish().is_empty())
	assert(Economy.shop_stock("tavern", "omelete") == 0)
	assert("" not in Economy.shop_catalog("tavern")["buy"])
	Saves.current["day"] = 2
	assert(Economy.tavern_daily_dish() == "omelete")
	assert(Economy.shop_stock("tavern", "omelete") == 5)
	assert(Economy.shop_quote_buy("tavern", "milho_cozido") == 0)
	assert(Economy.shop_buy(inv, "tavern", "omelete", 1).is_empty())
	assert(Economy.shop_stock("tavern", "omelete") == 4)
	Saves.current["day"] = 3
	assert(Economy.shop_quote_buy("tavern", "omelete") == 0)
	assert(Economy.shop_stock("tavern", "milho_cozido") == 5)
	assert(Economy.shop_quote_buy("fishing", "vara_pesca_ouro") == 0)
	_hearts("rodrigo", 8)
	assert(Economy.shop_stock("fishing", "vara_pesca_ouro") == 1)
	assert(Economy.shop_stock("fishing", "vara_pesca_diamante") == 0)
	_hearts("rodrigo", 10)
	assert(Economy.shop_stock("fishing", "vara_pesca_diamante") == 1)
	assert(not Economy.tavern_learn_recipe("sopa_peixe", 170).is_empty())
	_hearts("matilda", 6)
	var q := Economy.tavern_recipe_quote("sopa_peixe")
	assert(str(q["error"]).is_empty())
	var gold := Economy.balance()
	assert(not Economy.tavern_learn_recipe("sopa_peixe", int(q["fee"]) + 1).is_empty())
	assert(Economy.balance() == gold)
	var craft := CRAFT.new()
	assert(craft.load_database())
	assert(not craft.is_unlocked(craft.get_recipe("sopa_peixe")))
	assert(Economy.tavern_learn_recipe("sopa_peixe", int(q["fee"])).is_empty())
	assert(Economy.balance() == gold - int(q["fee"]))
	assert(craft.is_unlocked(craft.get_recipe("sopa_peixe")))
	assert(not Economy.tavern_learn_recipe("sopa_peixe", int(q["fee"])).is_empty())
	assert(Economy.balance() == gold - int(q["fee"]))
	assert(craft.is_unlocked(craft.get_recipe("bolo_simples"), {"culinaria": 5}))
	Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
	assert(craft.is_unlocked(craft.get_recipe("sopa_peixe")))
	Saves.current = original
	Saves.world_changed.emit()
	print("V2.6.4: OK")
	quit()
