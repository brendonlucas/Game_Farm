extends SceneTree
# godot --headless --path . --script res://tests/test_processor_final.gd
const Core = preload("res://scripts/processing/ProcessorCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _apply(inv: Inventory, result: Dictionary) -> Dictionary:
	assert(result.get("ok", false), str(result))
	for i in range(inv.inventory.size()): inv.inventory[i] = result["inventory"][i]
	return result["state"]

func _count(inv: Inventory, id: String) -> int:
	var count: int = 0
	for stack in inv.inventory:
		if stack.get("id") == id: count += int(stack["quantity"])
	return count

func _run() -> void:
	var inv := Inventory.new()
	inv._load_database()
	var checked: int = 0
	for machine in Core.MACHINES:
		for recipe in Core.recipes(machine):
			inv.inventory.clear()
			for i in range(Inventory.SLOT_COUNT): inv.inventory.append({})
			var input_id: String = str(recipe["input"])
			var output_id: String = str(recipe["output"])
			var cost: int = int(recipe["cost"])
			var duration: float = float(recipe["seconds"])
			inv.inventory[30] = {"id": input_id, "quantity": cost * 3}
			var state: Dictionary = {}
			for i in range(cost * 3):
				state = _apply(inv, Core.enqueue(state, machine, inv, input_id, 1, 30))
				assert(_count(inv, input_id) + Core.pending(state) == cost * 3)
			assert(state["queue"].size() == 3)
			var expected: int = int(state["queue"][0]["output_quantity"])
			state = Core.advance(state, machine, inv, duration * 0.4)
			state = JSON.parse_string(JSON.stringify(state))
			assert(Core.valid(state, machine, inv))
			state = _apply(inv, Core.cancel(state, machine, inv))
			assert(_count(inv, input_id) == cost * 2 and Core.pending(state) == cost)
			state = Core.advance(state, machine, inv, duration * 0.61)
			assert(Core.ready_count(state) == expected and Core.pending(state) == 0)
			state = _apply(inv, Core.collect(state, machine, inv))
			assert(state.is_empty() and _count(inv, output_id) == expected)
			checked += 1
	assert(checked == 40)
	print("OK: 40 receitas, inserção unitária, conservação, JSON, cancelamento e coleta")
	quit()
