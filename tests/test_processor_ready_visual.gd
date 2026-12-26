extends SceneTree
const Badge = preload("res://scripts/processing/ProcessorReadyVisual.gd")
const Tools = preload("res://scripts/player/ToolController.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var click := InputEventMouseButton.new()
	click.pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	assert(not Tools.is_processor_insert_event(click))
	click.shift_pressed = true
	assert(Tools.is_processor_insert_event(click))
	click.button_index = MOUSE_BUTTON_RIGHT
	assert(not Tools.is_processor_insert_event(click))
	click.shift_pressed = false
	assert(not Tools.is_processor_insert_event(click))
	click.shift_pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = false
	assert(not Tools.is_processor_insert_event(click))
	var inv := Inventory.new()
	inv._load_database()
	var badge := Badge.new()
	root.add_child(badge)
	badge.setup(Vector2(0, -30), 1.0)
	assert(not badge.visible)
	badge.set_products({"geleia_maca": 2, "geleia_manga": 3}, inv.item_db, 0.0)
	assert(badge.visible and badge.shown_id == "geleia_maca")
	assert(badge.icon.texture != null and badge.amount.text == "2")
	badge.update_visual(Badge.CYCLE_SECONDS + 0.01)
	assert(badge.shown_id == "geleia_manga" and badge.amount.text == "3")
	badge.set_products({"geleia_manga": 1}, inv.item_db, 2.0)
	assert(badge.visible and badge.amount.text == "1")
	badge.set_products({}, inv.item_db, 3.0)
	assert(not badge.visible)
	badge.set_products({"queijo": 4}, inv.item_db, 4.0)
	assert(badge.visible and badge.shown_id == "queijo" and badge.amount.text == "4")
	badge.free()
	print("Processor ready visual and gesture: OK")
	quit()
