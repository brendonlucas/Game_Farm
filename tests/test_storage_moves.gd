extends SceneTree
# godot --headless --path . --script res://tests/test_storage_moves.gd
const Storage = preload("res://scripts/storage/StorageCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _apply(inv: Inventory, result: Dictionary) -> Dictionary:
	assert(result.get("ok", false))
	for i in range(inv.inventory.size()): inv.inventory[i] = result["inventory"][i]
	return result["state"]

func _run() -> void:
	var inv := Inventory.new()
	inv._load_database()
	for i in range(Inventory.SLOT_COUNT): inv.inventory.append({})
	var chest := Storage.make_state("bau_madeira")
	inv.inventory[0] = {"id": "madeira", "quantity": 40}
	var before := inv.inventory.duplicate(true)
	var result := Storage.move_slot(chest, "bau_madeira", inv, true, 0, false, 5, 15)
	assert(inv.inventory == before and Storage.is_empty(chest))
	chest = _apply(inv, result)
	assert(inv.inventory[0]["quantity"] == 25 and chest["slots"][5]["quantity"] == 15)
	chest = _apply(inv, Storage.move_slot(chest, "bau_madeira", inv, false, 5, false, 6, 5))
	assert(chest["slots"][5]["quantity"] == 10 and chest["slots"][6]["quantity"] == 5)
	chest = _apply(inv, Storage.move_slot(chest, "bau_madeira", inv, false, 6, false, 5, 5))
	assert(chest["slots"][5]["quantity"] == 15 and chest["slots"][6].is_empty())
	inv.inventory[30] = {"id": "regador_cobre", "quantity": 1, "water": 9}
	assert(not Storage.move_slot(chest, "bau_madeira", inv, false, 5, true, 30, 5)["ok"])
	chest = _apply(inv, Storage.move_slot(chest, "bau_madeira", inv, false, 5, true, 30, 15))
	assert(chest["slots"][5]["water"] == 9 and inv.inventory[30]["quantity"] == 15)
	chest = _apply(inv, Storage.move_slot(chest, "bau_madeira", inv, false, 5, true, 31, 1))
	assert(inv.inventory[31]["water"] == 9 and chest["slots"][5].is_empty())
	var limit := inv._max_stack("madeira")
	chest["slots"][0] = {"id": "madeira", "quantity": limit - 2}
	result = Storage.move_slot(chest, "bau_madeira", inv, true, 0, false, 0, 10)
	assert(result["moved"] == 2 and result["remaining"] == 8)
	chest = _apply(inv, result)
	assert(inv.inventory[0]["quantity"] == 23)
	assert(not Storage.move_slot(chest, "bau_madeira", inv, true, 0, false, 0, 1)["ok"])
	assert(not Storage.move_slot(chest, "bau_madeira", inv, true, 0, true, 0, 1)["ok"])
	assert(not Storage.move_slot(chest, "bau_madeira", inv, true, 0, false, 24, 1)["ok"])
	print("StorageMoves: testes concluídos.")
	quit()
