extends SceneTree
# godot --headless --path . --script res://tests/test_storage_persistence.gd
const Storage = preload("res://scripts/storage/StorageCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Placeables = preload("res://scripts/world/PlaceableManager.gd")
const SaveScript = preload("res://autoload/SaveManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "storage_test", "name": "Teste", "farm": "Teste"}
	var inv := Inventory.new()
	inv.initialize("res://data/items/items_database.json", false)
	inv.inventory[0] = {"id": "madeira", "quantity": 11, "quality": "test"}
	inv._split_stack(0)
	assert(inv.inventory[0]["quantity"] == 6 and inv.inventory[1]["quantity"] == 5)
	assert(inv.inventory[1]["quality"] == "test")
	var chest := Storage.make_state("bau_madeira")
	chest["name"] = "Minérios"
	chest["color"] = "#6297cc"
	chest["slots"][0] = {"id": "madeira", "quantity": 12.0}
	chest["slots"][1] = {"id": "regador_cobre", "quantity": 1.0, "water": 7.0}
	var loaded := Storage.normalize(chest, "bau_madeira", inv)
	assert(loaded["slots"][0]["quantity"] is int)
	assert(loaded["slots"][1]["water"] is int)
	assert(not Storage.is_empty(loaded))
	var invalid := chest.duplicate(true)
	invalid["slots"][0]["quantity"] = 12.5
	assert(Storage.normalize(invalid, "bau_madeira", inv).is_empty())
	var map := Placeables.new()
	map.world_id = inv.world_id
	map.map_id = "res://scenes/world/test_map.tscn"
	map.next_id = 3
	map.storage_inventory._load_database()
	map.records["1"] = {"id": "1", "item_id": "bau_madeira", "x": 4, "y": 4, "state": loaded}
	map.records["2"] = {"id": "2", "item_id": "bau_reforcado", "x": 5, "y": 4, "state": Storage.make_state("bau_reforcado")}
	var second: Dictionary = map.records["2"].duplicate(true)
	var result := Storage.transfer(loaded, "bau_madeira", inv, false, 1, 1)
	assert(result["ok"])
	var bad := result.duplicate(true)
	bad["inventory"][30]["water"] = 8
	var snapshot := Saves.current.duplicate(true)
	assert(not map._apply_chest_result("1", null, inv, bad)["ok"])
	assert(Saves.current == snapshot and map.records["1"]["state"] == loaded)
	assert(map._apply_chest_result("1", null, inv, result)["ok"])
	assert(inv.inventory[30]["water"] == 7 and map.records["1"]["state"]["slots"][1].is_empty())
	assert(map.records["2"] == second)
	assert(Saves.current["inventory"] == inv.inventory)
	var next := Storage.transfer(map.records["1"]["state"], "bau_madeira", inv, true, 0, 3)
	assert(next["ok"])
	var current_state: Dictionary = map.records["1"]["state"].duplicate(true)
	Saves.current[map.SAVE_KEY] = "invalid"
	assert(not map._apply_chest_result("1", null, inv, next)["ok"])
	assert(map.records["1"]["state"] == current_state and inv.inventory[0]["quantity"] == 6)
	Saves.current.erase(map.SAVE_KEY)
	assert(map._commit(inv.inventory))
	var disk := SaveScript.new()
	disk.storage_dir = "user://storage_test_%d_%d" % [Time.get_ticks_usec(), randi()]
	disk.current = Saves.current.duplicate(true)
	assert(disk.save_current() == OK)
	assert(disk.load_world("storage_test"))
	Saves.current = disk.current.duplicate(true)
	var reloaded := Inventory.new()
	reloaded.initialize("res://data/items/items_database.json", false)
	assert(reloaded.inventory[30]["water"] == 7 and reloaded.inventory[1]["quality"] == "test")
	var entries: Array = disk.current[map.SAVE_KEY][map.map_id]["objects"]
	for entry in entries:
		var state := Storage.normalize(entry["state"], entry["item_id"], reloaded)
		assert(not state.is_empty())
		if entry["id"] == "1":
			assert(state["name"] == "Minérios" and state["color"] == "#6297cc")
			assert(state["slots"][0]["quantity"] == 12 and state["slots"][0]["quantity"] is int)
		else:
			assert(Storage.is_empty(state) and state["slots"].size() == 48)
	assert(disk.delete_world("storage_test") == OK)
	assert(DirAccess.remove_absolute(disk.storage_dir) == OK)
	disk.free()
	map.free()
	Saves.current = original
	print("StoragePersistence: testes concluídos.")
	quit()
