extends SceneTree
const Manager = preload("res://scripts/world/PlaceableManager.gd")
const Visual = preload("res://scripts/world/DecorVisual.gd")
func _initialize() -> void:
	assert(Manager._gate_vertical(1 | 4))
	assert(not Manager._gate_vertical(2 | 8))
	assert(not Manager._gate_vertical(0))
	for id in ["cerca_madeira", "cerca_reforcada"]:
		for mask in range(16):
			assert(Visual.fence_texture(id, mask, false, false).get_size() == Vector2(32, 48))
	for vertical in [true, false]:
		for opened in [true, false]:
			assert(Visual.fence_texture("portao_madeira", 0, opened, vertical).get_size() == Vector2(32, 48))
	assert(Manager._body_rect("cama_solteiro", Rect2(0, 0, 16, 32)).size == Vector2(14, 28))
	assert(Manager._body_rect("tocha", Rect2(0, 0, 16, 16)).size == Vector2(5, 4))
	for scale_factor in [1.0, 2.0, 3.0]:
		var cell := Rect2(Vector2(48, 64), Vector2.ONE * 16.0 * scale_factor)
		var pivot := Manager._fence_sort_origin(cell)
		assert(pivot == cell.get_center())
		for axis in [false, true]:
			var body := Manager._gate_body_rect(cell, axis)
			assert(body.get_center().is_equal_approx(pivot))
			assert(is_equal_approx(body.size.y if axis else body.size.x, cell.size.x))
	for axis in [false, true]:
		for frame in range(Visual.GATE_FRAMES):
			assert(Visual.gate_texture(axis, frame).get_size() == Vector2(32, 48))
	assert(Visual.GATE_ART.get_size() == Vector2(448, 48))
	print("Geometria de decoração: OK")
	quit()
