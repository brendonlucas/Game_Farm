extends SceneTree
# godot --headless --path . --script res://tests/test_storage_core.gd
const Storage = preload("res://scripts/storage/StorageCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Placeables = preload("res://scripts/world/PlaceableManager.gd")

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
	var chest := Storage.normalize({}, "bau_madeira", inv)
	var other := Storage.make_state("bau_reforcado")
	assert(chest["slots"].size() == 24 and other["slots"].size() == 48)
	assert(Storage.valid(other, "bau_reforcado", inv))
	assert(Storage.is_empty(chest))
	inv.inventory[0] = {"id": "madeira", "quantity": 80}
	var before := inv.inventory.duplicate(true)
	var result := Storage.transfer(chest, "bau_madeira", inv, true, 0, 30)
	assert(inv.inventory == before and Storage.is_empty(chest))
	chest = _apply(inv, result)
	assert(inv.inventory[0]["quantity"] == 50 and chest["slots"][0]["quantity"] == 30)
	assert(Storage.is_empty(other))
	chest = _apply(inv, Storage.transfer(chest, "bau_madeira", inv, false, 0, 20))
	assert(inv.inventory[0]["quantity"] == 70 and inv.inventory[30].is_empty())
	inv.inventory[1] = {"id": "regador_cobre", "quantity": 1, "water": 7}
	chest = _apply(inv, Storage.transfer(chest, "bau_madeira", inv, true, 1, 1))
	assert(chest["slots"][1]["water"] == 7)
	chest = _apply(inv, Storage.transfer(chest, "bau_madeira", inv, false, 1, 1))
	assert(inv.inventory[30]["water"] == 7)
	# Full chest, with space for only two more wood in one existing stack.
	var limit := inv._max_stack("madeira")
	for i in range(24): chest["slots"][i] = {"id": "madeira", "quantity": limit}
	chest["slots"][23]["quantity"] = limit - 2
	result = Storage.transfer(chest, "bau_madeira", inv, true, 0, 10)
	assert(result["moved"] == 2 and result["remaining"] == 8)
	chest = _apply(inv, result)
	before = inv.inventory.duplicate(true)
	assert(not Storage.transfer(chest, "bau_madeira", inv, true, 0, 1)["ok"])
	assert(inv.inventory == before)
	assert(not Storage.transfer(chest, "bau_madeira", inv, false, -1, 1)["ok"])
	var corrupt := chest.duplicate(true)
	corrupt["slots"][0]["quantity"] = limit + 1
	assert(Storage.normalize(corrupt, "bau_madeira", inv).is_empty())
	# Persist using the actual per-map placeable snapshot, preserving both instances.
	var original := Saves.current.duplicate(true)
	Saves.current = {"id": "storage_test"}
	var placed := Placeables.new()
	placed.world_id = "storage_test"
	placed.map_id = "res://scenes/world/test_map.tscn"
	placed.next_id = 3
	placed.records["1"] = {"id": "1", "item_id": "bau_madeira", "x": 1, "y": 1, "state": chest}
	placed.records["2"] = {"id": "2", "item_id": "bau_reforcado", "x": 2, "y": 1, "state": other}
	assert(placed._commit())
	var roundtrip: Variant = JSON.parse_string(JSON.stringify(Saves.current["placed_object_maps"]))
	var saved: Array = roundtrip[placed.map_id]["objects"]
	assert(saved.size() == 2)
	for entry in saved: assert(Storage.valid(entry["state"], entry["item_id"], inv))
	placed.free()
	Saves.current = original
	print("StorageCore: testes concluídos.")
	quit()
