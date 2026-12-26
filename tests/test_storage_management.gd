extends SceneTree
# godot --headless --path . --script res://tests/test_storage_management.gd
const Storage = preload("res://scripts/storage/StorageCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _apply(inv: Inventory, result: Dictionary) -> Dictionary:
	assert(result.get("ok", false), str(result))
	for i in range(inv.inventory.size()): inv.inventory[i] = result["inventory"][i]
	return result["state"]

func _clear(inv: Inventory) -> void:
	for i in range(inv.inventory.size()): inv.inventory[i] = {}

func _run() -> void:
	var inv := Inventory.new()
	inv._load_database()
	for i in range(Inventory.SLOT_COUNT): inv.inventory.append({})
	var chest := Storage.make_state("bau_madeira")
	chest["slots"][0] = {"id": "madeira", "quantity": 10}
	inv.inventory[0] = {"id": "madeira", "quantity": 20}
	inv.inventory[1] = {"id": "pedra", "quantity": 12}
	inv.inventory[30] = {"id": "madeira", "quantity": 5}
	var before := inv.inventory.duplicate(true)
	var chest_before := chest.duplicate(true)
	var result := Storage.manage(chest, "bau_madeira", inv, "similar")
	assert(inv.inventory == before and chest == chest_before)
	assert(result["moved"] == 20)
	chest = _apply(inv, result)
	assert(chest["slots"][0]["quantity"] == 30)
	assert(inv.inventory[1]["quantity"] == 12 and inv.inventory[30]["quantity"] == 5)
	chest = _apply(inv, Storage.manage(chest, "bau_madeira", inv, "deposit"))
	assert(chest["slots"][1]["id"] == "pedra" and inv.inventory[1].is_empty())
	assert(inv.inventory[30] == before[30])
	chest = _apply(inv, Storage.manage(chest, "bau_madeira", inv, "collect"))
	assert(Storage.is_empty(chest) and inv.inventory[30]["quantity"] == 35)
	assert(inv.inventory[31]["id"] == "pedra")
	# Deposit into a chest with just two units of free capacity.
	_clear(inv)
	var limit := inv._max_stack("madeira")
	for i in range(24): chest["slots"][i] = {"id": "madeira", "quantity": limit}
	chest["slots"][23]["quantity"] = limit - 2
	inv.inventory[0] = {"id": "madeira", "quantity": 10}
	result = Storage.manage(chest, "bau_madeira", inv, "deposit")
	assert(result["moved"] == 2 and result["remaining"] == 8)
	chest = _apply(inv, result)
	assert(inv.inventory[0]["quantity"] == 8)
	assert(not Storage.manage(chest, "bau_madeira", inv, "deposit")["ok"])
	# Collect into a full inventory with limited capacity in an existing stack.
	for i in range(Inventory.SLOT_COUNT): inv.inventory[i] = {"id": "madeira", "quantity": limit}
	inv.inventory[0]["quantity"] = limit - 3
	result = Storage.manage(chest, "bau_madeira", inv, "collect")
	assert(result["moved"] == 3 and result["remaining"] == 24 * limit - 3)
	chest = _apply(inv, result)
	assert(inv.inventory[0]["quantity"] == limit)
	# Organization preserves item metadata, merges compatible stacks, and leaves player intact.
	chest = Storage.make_state("bau_reforcado")
	chest["slots"][2] = {"id": "madeira", "quantity": 10}
	chest["slots"][7] = {"id": "madeira", "quantity": 20}
	chest["slots"][12] = {"id": "regador_cobre", "quantity": 1, "water": 7}
	chest["slots"][20] = {"id": "regador_cobre", "quantity": 1, "water": 9}
	before = inv.inventory.duplicate(true)
	chest = _apply(inv, Storage.manage(chest, "bau_reforcado", inv, "sort"))
	assert(inv.inventory == before)
	var used: Array = chest["slots"].filter(func(stack): return not stack.is_empty())
	assert(used.size() == 3 and chest["slots"][3].is_empty())
	var wood := 0
	var waters: Array = []
	for stack in used:
		if stack["id"] == "madeira": wood += int(stack["quantity"])
		else: waters.append(stack["water"])
	waters.sort()
	assert(wood == 30 and waters == [7, 9])
	assert(not Storage.manage(chest, "bau_reforcado", inv, "invalid")["ok"])
	print("StorageManagement: testes concluídos.")
	quit()
