extends SceneTree
# godot --headless --path . --script res://tests/test_economy_balance_v1_10.gd
const INV = preload("res://scripts/inventory/InventoryManager.gd")
const PROCESSOR = preload("res://scripts/processing/ProcessorCore.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "balance_test", "season": "Verão", "player_stats": {"gold": 10000}}
	Saves.world_changed.emit()
	assert(Economy.item_ids().size() == 245)
	for kind in ["machado", "picareta", "enxada", "foice", "regador", "espada", "vara_pesca"]:
		var previous := 0
		for tier in ["cobre", "ferro", "ouro", "mithril", "diamante"]:
			var price := Economy.buy_price(kind + "_" + tier)
			assert(price > previous and price <= 6000)
			previous = price
	assert(Economy.buy_price("trigo") < Economy.sell_price({"id": "ovo"}))
	assert(Economy.buy_price("semente_cenoura") == 12)
	assert(Economy.sell_price({"id": "abobora"}) == 85)
	assert(Economy.sell_price({"id": "ovo", "animal_quality": "Excelente"}) == 90)
	assert(Economy.buy_price("ovo") > Economy.sell_price({"id": "maionese"}))
	assert(Economy.buy_price("leite") > Economy.sell_price({"id": "queijo"}))
	assert(Economy.shipping_category("peixe_carpa") == "Pesca")
	assert(Economy.shipping_category("isca_simples") == "Outros")
	var inv := INV.new()
	inv.initialize("res://data/items/items_database.json", false)
	for i in range(INV.SLOT_COUNT): inv.inventory[i] = {"id": "madeira", "quantity": inv._max_stack("madeira")}
	inv._save_inventory()
	assert(Economy.shop_max_buy(inv, "agriculture", "semente_tomate") == 0)
	inv.inventory[0] = {"id": "semente_tomate", "quantity": inv._max_stack("semente_tomate") - 2}
	inv._save_inventory()
	var before: Dictionary = Saves.current.duplicate(true)
	assert(Economy.shop_max_buy(inv, "agriculture", "semente_tomate") == 2)
	assert(Saves.current == before and inv.inventory[0]["quantity"] == inv._max_stack("semente_tomate") - 2)
	assert(Economy.shop_buy(inv, "agriculture", "semente_tomate", 2).is_empty())
	assert(Economy.shop_max_buy(inv, "agriculture", "semente_tomate") == 0)
	assert(Economy.shop_stock("agriculture", "semente_tomate") == 28)
	assert(Economy.balance() == 9940)
	assert(Economy.credit(Economy.MAX_AMOUNT - Economy.balance() - 100, "Teste Dev"))
	var eggs := {"id": "ovo", "quantity": 3, "animal_quality": "Excelente"}
	assert(Economy.shop_max_sell("animals", eggs) == 1)
	assert(Economy.credit(100, "Teste Dev"))
	assert(Economy.shop_max_sell("animals", eggs) == 0)
	assert(Economy.finance_summary()["income"].has("Teste Dev"))
	assert(Economy.shop_max_buy(inv, "agriculture", "semente_cenoura") == 0)
	# Auditoria das rotas: menor custo de compra, incluindo fabricação encadeada.
	var costs := {}
	for shop in Economy.shop_ids():
		for id in Economy.shop_catalog(str(shop))["buy"]:
			costs[id] = float(Economy.buy_price(str(id)))
	var routes: Array = []
	var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/crafting/recipes_database.json"))
	for recipe in parsed["recipes"]:
		var inputs: Dictionary = recipe["ingredients"].duplicate(true)
		var fuel := int(recipe.get("fuel_per_unit", 0))
		if fuel > 0: inputs["carvao"] = int(inputs.get("carvao", 0)) + fuel
		routes.append({"inputs": inputs, "output": recipe["output"]["id"], "quantity": recipe["output"]["quantity"]})
	for machine in PROCESSOR.MACHINES:
		for row in PROCESSOR.recipes(machine):
			var ingredients := {}
			ingredients[row["input"]] = row["cost"]
			routes.append({"inputs": ingredients, "output": row["output"], "quantity": row["max"]})
	for iteration in range(Economy.item_ids().size()):
		var changed := false
		for route in routes:
			var cost := 0.0
			var available := true
			for id in route["inputs"]:
				if not costs.has(id):
					available = false
					break
				cost += float(costs[id]) * float(route["inputs"][id])
			if not available: continue
			cost /= float(route["quantity"])
			var output: String = route["output"]
			if not costs.has(output) or cost < float(costs[output]) - 0.00001:
				costs[output] = cost
				changed = true
		if not changed: break
		assert(iteration < Economy.item_ids().size() - 1)
	for id in costs:
		if Economy.can_ship({"id": id}):
			assert(float(costs[id]) + 0.00001 >= Economy.sell_price({"id": id}), str(id))
	Saves.current = original
	Saves.world_changed.emit()
	print("Economia V1.10: OK")
	quit()
