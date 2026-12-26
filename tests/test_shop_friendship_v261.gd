extends SceneTree
const INV = preload("res://scripts/inventory/InventoryManager.gd")
const SHOP_DATA = preload("res://scripts/economy/ShopDatabase.gd")

func _initialize() -> void:
	_run.call_deferred()

func _set_hearts(id: String, hearts: int) -> void:
	var record := NPCManager.state(id)
	record["met"] = true
	record["friendship"] = hearts * 250
	assert(NPCManager._commit(id, record))

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "shop_friendship_test", "season": "Verão", "player_stats": {"gold": 10000}}
	Saves.world_changed.emit()
	var inv := INV.new()
	inv.initialize("res://data/items/items_database.json", false)
	assert(Economy.shop_unit_price("agriculture", "semente_tomate") == 30)
	assert(Economy.shop_quote_buy("agriculture", "espantalho") == 0)
	assert(Economy.shop_max_buy(inv, "agriculture", "espantalho") == 0)
	var before := Saves.current.duplicate(true)
	assert(not Economy.shop_buy(inv, "agriculture", "espantalho", 1).is_empty())
	assert(Saves.current == before)
	_set_hearts("cece", 10)
	assert(Economy.shop_discount("agriculture") == 0)
	for h in range(11):
		_set_hearts("luiz", h)
		assert(Economy.shop_discount("agriculture") == SHOP_DATA.discount(h))
		assert(Economy.shop_unlocked("agriculture", "espantalho") == (h >= 4))
		assert(Economy.shop_unlocked("agriculture", "gerador_sementes") == (h >= 8))
	assert(Economy.shop_unit_price("agriculture", "semente_tomate") == 26)
	var gold := Economy.balance()
	var quote := Economy.shop_quote_buy("agriculture", "espantalho", 2)
	assert(quote == 2 * Economy.shop_unit_price("agriculture", "espantalho"))
	var unchanged := Saves.current.duplicate(true)
	var unchanged_slots := inv.inventory.duplicate(true)
	assert(not Economy.shop_buy(inv, "agriculture", "espantalho", 2, quote + 1).is_empty())
	assert(Saves.current == unchanged and inv.inventory == unchanged_slots)
	assert(Economy.shop_buy(inv, "agriculture", "espantalho", 2, quote).is_empty())
	assert(Economy.balance() == gold - quote)
	assert(Economy.shop_stock("agriculture", "espantalho") == 0)
	_set_hearts("luiz", 0)
	_set_hearts("luiz", 10)
	assert(Economy.shop_stock("agriculture", "espantalho") == 0)
	Economy.restock_shops()
	assert(Economy.shop_stock("agriculture", "espantalho") == 2)
	_set_hearts("elizabeth", 10)
	assert(Economy.shop_unit_price("animals", "ovo") == 150)
	assert(Economy.shop_unit_price("animals", "leite") == 240)
	assert(Economy.shop_quote_sell("animals", {"id": "ovo"}) == 60)
	assert(inv.add_to_slots(inv.inventory, "ovo", 2) == 0)
	var egg_slot := -1
	for i in range(inv.inventory.size()):
		if inv.inventory[i].get("id", "") == "ovo": egg_slot = i
	assert(egg_slot >= 0)
	var egg := inv.inventory[egg_slot].duplicate(true)
	var sale := Economy.shop_quote_sell("animals", egg, 1)
	var sale_before := Saves.current.duplicate(true)
	var slots_before := inv.inventory.duplicate(true)
	assert(not Economy.shop_sell(inv, "animals", egg_slot, egg, 1, sale + 1).is_empty())
	assert(Saves.current == sale_before and inv.inventory == slots_before)
	assert(Economy.shop_sell(inv, "animals", egg_slot, egg, 1, sale).is_empty())
	Saves.current["season"] = "Primavera"
	assert(Economy.shop_quote_buy("agriculture", "semente_tomate") == 0)
	Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.world_changed.emit()
	assert(Economy.shop_discount("agriculture") == 15)
	Saves.current = original
	Saves.world_changed.emit()
	print("Lojas V2.6.1/2: OK")
	quit()
