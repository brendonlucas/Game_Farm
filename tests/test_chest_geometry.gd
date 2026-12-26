extends SceneTree
# godot --headless --path . --script res://tests/test_chest_geometry.gd
const Placeables = preload("res://scripts/world/PlaceableManager.gd")
func _initialize() -> void:
	var cell := Rect2(100, 200, 32, 32)
	for id in ["bau_madeira", "bau_reforcado"]:
		assert(Placeables.DEFINITIONS[id]["cells"] == Vector2i(1, 1))
		assert(Placeables.DEFINITIONS[id]["visual"] == Vector2(16, 16))
		var body := Placeables._body_rect(id, cell)
		assert(body == Rect2(102, 214, 28, 16))
		assert(cell.encloses(body))
		assert(not body.has_point(Vector2(116, 205)))
		assert(body.has_point(Vector2(116, 225)))
		assert(not body.intersects(Placeables._body_rect(id, Rect2(132, 200, 32, 32))))
		assert(not body.intersects(Placeables._body_rect(id, Rect2(100, 232, 32, 32))))
	assert(Placeables._body_rect("fornalha_1", cell) == Rect2(102, 214, 28, 16))
	print("Chest geometry: OK")
	quit()
