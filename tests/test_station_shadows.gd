extends SceneTree
# godot --headless --path . --script res://tests/test_station_shadows.gd
const Placeables = preload("res://scripts/world/PlaceableManager.gd")
func _initialize() -> void:
	var count := 0
	for id in Placeables.DEFINITIONS:
		var definition: Dictionary = Placeables.DEFINITIONS[id]
		var cells: Vector2i = definition["cells"]
		for scale_factor in [1.0, 2.0]:
			var rect := Rect2(Vector2(100, 200), Vector2(cells) * 16.0 * float(scale_factor))
			var area := Placeables._station_shadow_rect(id, rect)
			if definition.has("body") or id in ["bau_madeira", "bau_reforcado"]:
				assert(area.has_area())
				assert(is_equal_approx(area.get_center().x, Placeables._body_rect(id, rect).get_center().x))
				assert(area.end.y > rect.end.y)
				assert(area.position.y < rect.end.y)
			else:
				assert(not area.has_area())
		if definition.has("body") or id in ["bau_madeira", "bau_reforcado"]: count += 1
	assert(count == 14)
	print("Station shadows: OK")
	quit()
