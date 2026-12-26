extends SceneTree
# godot --headless --path . --script res://tests/test_compost_and_icon_shadow.gd
const Core = preload("res://scripts/processing/ProcessorCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Farm = preload("res://scripts/world/FarmSoil.gd")
const Shadow = preload("res://scripts/ui/ItemIconShadow.gd")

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
	inv.inventory[30] = {"id": "fibra", "quantity": 5}
	inv.inventory[31] = {"id": "tomate", "quantity": 5}
	assert(Core.recipes("composteira").size() == 24)
	var state := _apply(inv, Core.enqueue({}, "composteira", inv, "fibra", 4, 30))
	state = _apply(inv, Core.enqueue(state, "composteira", inv, "tomate", 5, 31))
	assert(Core.pending(state) == 9 and Core.is_active(state))
	state = Core.advance(state, "composteira", inv, 45.0)
	assert(state["ready"]["fertilizante_basico"] == 2 and Core.pending(state) == 4)
	var restored: Dictionary = JSON.parse_string(JSON.stringify(state))
	assert(Core.valid(restored, "composteira", inv))
	state = _apply(inv, Core.enqueue(restored, "composteira", inv, "fibra", 1, 30))
	state = Core.advance(state, "composteira", inv, 30.0)
	assert(state["ready"]["fertilizante_basico"] == 3)
	state = _apply(inv, Core.collect(state, "composteira", inv))
	assert(state.is_empty())
	var farm := Farm.new()
	var cell := Vector2i(4, 5)
	farm.fertilized[cell] = true
	assert(farm._fertilized_growth(cell, 0, 4) == 2)
	assert(not farm.fertilized.has(cell))
	assert(farm._fertilized_growth(cell, 2, 4) == 3)
	farm.fertilized[cell] = true
	assert(farm._fertilized_growth(cell, 3, 4) == 4 and farm.fertilized.has(cell))
	farm.free()
	var icon := TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	root.add_child(icon)
	icon.size = Vector2(40, 40)
	icon.texture = load(str(inv.item_db["fertilizante_basico"]["icon"])) as Texture2D
	Shadow.sync(icon)
	Shadow.sync(icon)
	var effect := icon.get_node("ItemIconShadow") as TextureRect
	assert(icon.get_child_count() == 1 and effect.texture == icon.texture)
	assert(effect.show_behind_parent and effect.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	assert(effect.visible and effect.offset_left == 2.0)
	icon.texture = null
	Shadow.sync(icon)
	assert(not effect.visible and effect.texture == null)
	icon.queue_free()
	print("OK: composteira, bônus de crescimento e sombra de ícones")
	quit()
