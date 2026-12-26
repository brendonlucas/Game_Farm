extends SceneTree
# godot --headless --path . --script res://tests/test_shops_v1_3.gd
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "shops_test", "name": "Teste", "farm": "Teste", "player_stats": {"gold": 1000}, "season": "Verão"}
	Saves.world_changed.emit()
	var inv := Inventory.new()
	inv.initialize("res://data/items/items_database.json", false)
	assert(Economy.shop_ids().size() == 6)
	for raw_id in Economy.shop_ids():
		var id := str(raw_id)
		var catalog := Economy.shop_catalog(id)
		for item in catalog["buy"]:
			assert(Economy.buy_price(str(item)) > 0)
			assert((Economy.shop_quote_buy(id, str(item)) > 0) == (Economy.shop_in_season(str(item)) and Economy.shop_unlocked(id, str(item))))
		for item in catalog["sell"]:
			assert(Economy.shop_quote_sell(id, {"id": item}) > 0)
	var catalog_copy := Economy.shop_catalog("agriculture")
	catalog_copy["buy"].clear()
	assert(not Economy.shop_catalog("agriculture")["buy"].is_empty())
	var price := Economy.shop_quote_buy("agriculture", "semente_tomate", 2)
	assert(price == 60)
	assert(Economy.shop_buy(inv, "agriculture", "semente_tomate", 2).is_empty())
	assert(Economy.balance() == 1000 - price and Economy.snapshot()["spent"] == price)
	assert(inv.inventory[Inventory.BACKPACK_COUNT]["quantity"] == 2)
	inv.inventory[0] = {"id": "ovo", "quantity": 3, "animal_quality": "Excelente"}
	inv._save_inventory()
	var expected := inv.inventory[0].duplicate(true)
	assert(Economy.shop_sell(inv, "animals", 0, expected, 2).is_empty())
	assert(Economy.balance() == 1120 and Economy.snapshot()["earned"] == 180)
	assert(inv.inventory[0]["quantity"] == 1 and inv.inventory[0]["animal_quality"] == "Excelente")
	var before := inv.inventory.duplicate(true)
	var gold := Economy.balance()
	assert(not Economy.shop_sell(inv, "animals", 0, expected, 1).is_empty())
	assert(not Economy.shop_sell(inv, "fishing", 0, before[0], 1).is_empty())
	assert(not Economy.shop_sell(inv, "animals", 0, before[0], 2).is_empty())
	assert(not Economy.shop_buy(inv, "invalid", "semente_tomate", 1).is_empty())
	assert(not Economy.shop_buy(inv, "fishing", "semente_tomate", 1).is_empty())
	assert(not Economy.shop_buy(inv, "agriculture", "semente_tomate", 0).is_empty())
	assert(not Economy.shop_buy(inv, "agriculture", "semente_tomate", 9999).is_empty())
	assert(inv.inventory == before and Economy.balance() == gold)
	# A caixa de vendas não é liquidada por transações em lojas.
	assert(Economy.shipping_deposit(inv, 0, before[0], 1).is_empty())
	var shipping := Economy.shipping_snapshot()
	assert(Economy.shop_buy(inv, "carpenter", "madeira", 1).is_empty())
	assert(Economy.shipping_snapshot() == shipping)
	# Falha com inventário cheio é integral, sem compra parcial.
	for i in range(Inventory.SLOT_COUNT): inv.inventory[i] = {"id": "madeira", "quantity": 999}
	inv._save_inventory()
	before = inv.inventory.duplicate(true)
	gold = Economy.balance()
	assert(not Economy.shop_buy(inv, "agriculture", "semente_tomate", 1).is_empty())
	assert(inv.inventory == before and Economy.balance() == gold)
	# Recarga pelo formato JSON de save e isolamento entre mundos.
	Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.world_changed.emit()
	inv.initialize("res://data/items/items_database.json", false)
	assert(Economy.balance() == gold and inv.inventory == before)
	assert(Economy.shipping_snapshot()["total"] == 90)
	Saves.current = {"id": "other_shop_world", "name": "Outro", "farm": "Teste"}
	Saves.world_changed.emit()
	assert(not Economy.shop_sell(inv, "carpenter", 0, before[0], 1).is_empty())
	assert(Economy.balance() == 0)
	Saves.current = original
	Saves.world_changed.emit()
	print("Lojas V1.3: OK")
	quit()
