extends SceneTree
# godot --headless --path . --script res://tests/test_compost_batches.gd
const Core = preload("res://scripts/processing/ProcessorCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _apply(inv: Inventory, result: Dictionary) -> Dictionary:
	assert(result.get("ok", false), str(result))
	for i in range(inv.inventory.size()): inv.inventory[i] = result["inventory"][i]
	return result["state"]

func _run() -> void:
	var inv := Inventory.new()
	inv._load_database()
	for i in range(Inventory.SLOT_COUNT): inv.inventory.append({})
	inv.inventory[30] = {"id": "abobora", "quantity": 49}
	var state: Dictionary = {}
	# Quatro cliques na interface, cada um insere um lote de cinco.
	for i in range(4):
		assert(Core.batch_capacity(state, "composteira", "abobora", int(inv.inventory[30]["quantity"])) == 4 - i)
		var needed := Core.batch_materials(state, "composteira", "abobora", 1)
		assert(needed == 5)
		state = _apply(inv, Core.enqueue(state, "composteira", inv, "abobora", needed))
		assert(Core.pending(state) == (i + 1) * 5)
		assert(state["queue"].size() == i + 1)
		assert(Core.reserved_for(state, "abobora") == 0)
		assert(int(inv.inventory[30]["quantity"]) == 49 - (i + 1) * 5)
		if i == 0: state = Core.advance(state, "composteira", inv, 10.0)
		assert(is_equal_approx(float(state["elapsed"]), 10.0))
	assert(Core.batch_capacity(state, "composteira", "abobora", 29) == 0)
	assert(not Core.enqueue(state, "composteira", inv, "abobora", 1)["ok"])
	state = JSON.parse_string(JSON.stringify(state))
	for i in range(4):
		state = Core.advance(state, "composteira", inv, 35.0 if i == 0 else 45.0)
		assert(Core.ready_count(state) == (i + 1) * 2)
		assert(Core.pending(state) == 20 - (i + 1) * 5)
	assert(not Core.is_active(state))
	state = _apply(inv, Core.collect(state, "composteira", inv))
	assert(state.is_empty())
	# Compatibilidade com reservas antigas e futuro clique unitário da hotbar.
	for i in range(3): state = _apply(inv, Core.enqueue(state, "composteira", inv, "abobora", 1))
	assert(Core.reserved_for(state, "abobora") == 3 and not Core.is_active(state))
	assert(Core.batch_materials(state, "composteira", "abobora", 1) == 2)
	state = _apply(inv, Core.enqueue(state, "composteira", inv, "abobora", 2))
	assert(Core.pending(state) == 5 and state["queue"].size() == 1)
	assert(Core.reserved_for(state, "abobora") == 0)
	state = Core.advance(state, "composteira", inv, 45.0)
	assert(Core.ready_count(state) == 2)
	print("OK: cliques sucessivos, quatro lotes, oito adubos, reservas antigas e save")
	quit()
