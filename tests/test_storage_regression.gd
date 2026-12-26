extends SceneTree
# godot --headless --path . --script res://tests/test_storage_regression.gd
const Storage = preload("res://scripts/storage/StorageCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original := Saves.current.duplicate(true)
	Saves.current = {}
	var inv := Inventory.new()
	inv.initialize("res://data/items/items_database.json", false)
	assert(not inv.save_blocked)
	var a := {"id": "madeira", "quantity": 11, "quality": "A"}
	var b := {"id": "madeira", "quantity": 5, "quality": "B"}
	inv.inventory[0] = a.duplicate(true)
	inv.inventory[1] = b.duplicate(true)
	var before := inv.inventory.duplicate(true)
	inv._move_or_stack(0, 1)
	assert(inv.inventory[0] == b and inv.inventory[1] == a)
	assert(Storage.conserves_items(before, inv.inventory))
	inv._split_stack(1)
	assert(inv.inventory[1]["quantity"] == 6 and inv.inventory[2]["quantity"] == 5)
	assert(inv.inventory[2]["quality"] == "A")
	inv._organize_inventory()
	assert(Storage.conserves_items(before, inv.inventory))
	assert(inv.add_ground_stack({"id": "madeira", "quantity": 3, "quality": "C"}) == 0)
	assert(inv.inventory[30]["quality"] == "C" and inv.inventory[30]["quantity"] == 3)
	assert(inv.add_ground_stack({"id": "regador_cobre", "quantity": 1, "water": 7, "quality": "test"}) == 0)
	assert(inv.inventory[31]["water"] == 7 and inv.inventory[31]["quality"] == "test")
	var chest := Storage.make_state("bau_reforcado")
	var result := Storage.transfer(chest, "bau_reforcado", inv, true, 30, 3)
	assert(result["ok"] and result["state"]["slots"][0]["quality"] == "C")
	assert(result["inventory"][30].is_empty())
	var limit := inv._max_stack("madeira")
	for i in range(Inventory.SLOT_COUNT): inv.inventory[i] = {"id": "madeira", "quantity": limit, "quality": "A"}
	inv.inventory[0]["quantity"] = limit - 2
	assert(inv.add_ground_stack({"id": "madeira", "quantity": 5, "quality": "B"}) == 5)
	assert(inv.add_ground_stack({"id": "madeira", "quantity": 5, "quality": "A"}) == 3)
	assert(inv.inventory[0]["quantity"] == limit)
	assert(inv.add_item("madeira", 3) == 3)
	Saves.current = original
	print("StorageRegression: testes concluídos.")
	quit()
