extends SceneTree
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Visual = preload("res://scripts/world/StationVisual.gd")
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var inv := Inventory.new()
	inv._load_database()
	for id in Visual.FURNACES:
		var holder := Node2D.new()
		root.add_child(holder)
		var sprite := Sprite2D.new()
		sprite.texture = load("res://assets/world/placeables/stations/" + id + ".png") as Texture2D
		holder.add_child(sprite)
		var effect := Visual.new()
		effect.setup(id, sprite)
		holder.add_child(effect)
		assert(not effect.furnace_light.enabled)
		effect.update_furnace(1.0, {"pending": 1, "ready": 0}, 0.5, 0.8)
		assert(effect.furnace_light.enabled and effect.furnace_light.energy > 0.5)
		var night: float = effect.furnace_light.energy
		effect.update_furnace(1.0, {"pending": 1, "ready": 0}, 0.1, 0.0)
		assert(effect.furnace_light.energy < night)
		effect.update_furnace(1.1, {"pending": 0, "ready": 3}, 0.1, 0.8)
		assert(effect.furnace_light.enabled and effect.fire_intensity < 1.0)
		effect.update_furnace(2.0, {"pending": 0, "ready": 3}, 1.0, 0.8)
		assert(not effect.furnace_light.enabled and is_zero_approx(effect.furnace_light.energy))
		var products := Visual.furnace_products({"pending": 0, "ready": 3, "output_id": "barra_cobre"})
		effect.set_processor_products(products, inv.item_db, 2.0)
		assert(effect.product_badge.visible and effect.product_badge.icon.texture != null)
		assert(effect.product_badge.amount.text == "3" and not effect.badge.visible)
		var changed: float = effect.product_badge.changed_at
		for i in range(20):
			effect.set_processor_products(products, inv.item_db, 2.0 + float(i) / 60.0)
			assert(effect.product_badge.changed_at == changed)
		effect.set_processor_products(Visual.furnace_products({"ready": 1, "output_id": "barra_cobre"}), inv.item_db, 3.0)
		assert(effect.product_badge.amount.text == "1")
		effect.set_processor_products(Visual.furnace_products({}), inv.item_db, 4.0)
		assert(not effect.product_badge.visible)
		holder.free()
	assert(Visual.fire_light_level(1.0, 0.8, 1.0, true) > Visual.fire_light_level(1.0, 0.8, 1.0, false))
	print("FurnaceLight: OK")
	quit()
