extends SceneTree
# godot --headless --path . --script res://tests/test_shipping_v1_1.gd
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Places = preload("res://scripts/world/PlaceableManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "shipping_test", "name": "Teste", "farm": "Teste", "player_stats": {"gold": 100}}
	Saves.world_changed.emit()
	var inv := Inventory.new()
	inv.initialize("res://data/items/items_database.json", false)
	inv.inventory[0] = {"id": "ovo", "quantity": 5, "animal_quality": "Superior"}
	inv.inventory[1] = {"id": "ovo", "quantity": 2, "animal_quality": "Excelente"}
	assert(Places.DEFINITIONS["caixa_vendas"]["station"] == "shipping")
	assert(not Economy.can_ship({"id": "regador_cobre", "quantity": 1}))
	assert(Economy.shipping_deposit(inv, 0, inv.inventory[0].duplicate(true), 3).is_empty())
	assert(inv.inventory[0]["quantity"] == 2 and Economy.balance() == 100)
	assert(Economy.shipping_deposit(inv, 1, inv.inventory[1].duplicate(true), 2).is_empty())
	var state := Economy.shipping_snapshot()
	assert(state["items"].size() == 2 and state["total"] == 405)
	assert(not Economy.shipping_deposit(inv, 0, {"id": "ovo", "quantity": 99}, 1).is_empty())
	assert(Economy.shipping_withdraw(inv, 0, state["items"][0], 1).is_empty())
	assert(inv.inventory[0]["quantity"] == 3)
	assert(Economy.shipping_snapshot()["total"] == 330)
	# Saves antigos e recarga JSON, sem alterar qualidade.
	Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.world_changed.emit()
	inv.initialize("res://data/items/items_database.json", false)
	assert(Economy.shipping_snapshot()["total"] == 330 and inv.inventory[0]["quantity"] == 3)
	state = Economy.shipping_snapshot()
	for i in range(Inventory.SLOT_COUNT): inv.inventory[i] = {"id": "madeira", "quantity": 1}
	var full := inv.inventory.duplicate(true)
	assert(not Economy.shipping_withdraw(inv, 1, state["items"][1], 1).is_empty())
	assert(inv.inventory == full and Economy.shipping_snapshot() == state)
	assert(Economy.settle_shipping(1) == 330)
	assert(Economy.balance() == 430 and Economy.shipping_snapshot()["items"].is_empty())
	assert(Saves.current[Economy.LAST_SHIPPING_KEY]["total"] == 330)
	assert(Economy.settle_shipping(1) == 0 and Economy.balance() == 430)
	Saves.current[Economy.SHIPPING_KEY] = [{"id": "ovo", "quantity": -1}]
	assert(not Economy.shipping_snapshot()["ok"])
	assert(Economy.settle_shipping(2) == 0 and Saves.current[Economy.SHIPPING_KEY][0]["quantity"] == -1)
	Saves.current = {"id": "other_shipping_world", "name": "Outro", "farm": "Teste"}
	Saves.world_changed.emit()
	assert(Economy.shipping_snapshot()["total"] == 0 and Economy.balance() == 0)
	assert(not Economy.shipping_deposit(inv, 0, full[0], 1).is_empty())
	Saves.current = original
	Saves.world_changed.emit()
	print("Caixa de vendas V1.1: OK")
	quit()
