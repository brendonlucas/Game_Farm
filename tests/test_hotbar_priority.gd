extends SceneTree
# godot --headless --path . --script res://tests/test_hotbar_priority.gd
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Core = preload("res://scripts/crafting/CraftingManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _reset(inv: Inventory) -> void:
	inv.inventory.clear()
	for i in range(Inventory.SLOT_COUNT): inv.inventory.append({})

func _run() -> void:
	var inv := Inventory.new()
	inv._load_database()
	assert(inv.item_db.has("madeira"))
	var first := Inventory.BACKPACK_COUNT
	_reset(inv)
	assert(inv._add_item("madeira", 1) == 0)
	assert(inv.inventory[first] == {"id": "madeira", "quantity": 1})
	_reset(inv)
	inv.inventory[3] = {"id": "madeira", "quantity": 1}
	assert(inv._add_item("madeira", 2) == 0)
	assert(inv.inventory[3]["quantity"] == 3 and inv.inventory[first].is_empty())
	var limit := inv._max_stack("madeira")
	inv.inventory[3]["quantity"] = limit
	assert(inv._add_item("madeira", 1) == 0)
	assert(inv.inventory[first]["quantity"] == 1)
	_reset(inv)
	for i in range(first, Inventory.SLOT_COUNT): inv.inventory[i] = {"id": "madeira", "quantity": limit}
	assert(inv._add_item("pedra", 1) == 0)
	assert(inv.inventory[0]["id"] == "pedra")
	# Full inventory: return the remainder unchanged.
	for i in range(Inventory.SLOT_COUNT): inv.inventory[i] = {"id": "madeira", "quantity": limit}
	var before := inv.inventory.duplicate(true)
	assert(inv._add_item("pedra", 5) == 5 and inv.inventory == before)
	# Craft previews and committed crafts share the same insertion algorithm.
	_reset(inv)
	inv.inventory[0] = {"id": "madeira", "quantity": 10}
	var core := Core.new()
	assert(core.load_database())
	var preview := core._simulate_instant(inv, core.get_recipe("graveto"), 1)
	assert(preview.get("ok", false))
	assert(preview["slots"][first]["id"] == "graveto")
	assert(inv.inventory[first].is_empty())
	# Individual watering cans preserve water when collected from ground.
	_reset(inv)
	inv.world_id = str(Saves.current.get("id", ""))
	var original: Dictionary = Saves.current.duplicate(true)
	assert(inv.add_ground_stack({"id": "regador_cobre", "quantity": 1, "water": 7}) == 0)
	assert(inv.inventory[first]["water"] == 7)
	Saves.current = original
	# Demo layout stays as before, without overwriting items with starter tools.
	_reset(inv)
	inv._add_demo_items()
	assert(inv.inventory[0]["id"] == "madeira")
	assert(inv.inventory[first]["id"] == "machado_cobre")
	print("HotbarPriority: testes concluídos.")
	quit()
