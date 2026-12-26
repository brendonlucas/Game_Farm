extends SceneTree
const Manager = preload("res://scripts/world/PlaceableManager.gd")
const Visual = preload("res://scripts/world/DecorVisual.gd")

func _initialize() -> void:
	for factor in [1.0, 2.0, 3.0]:
		var rect := Rect2(Vector2(48, 64), Vector2.ONE * 16.0 * factor)
		var visual := Vector2(16, 32) * factor
		var scale_x := visual.x / 32.0
		var body_x := Manager._body_rect("luminaria", rect).get_center().x - rect.get_center().x
		var right := Manager._lamp_visual_shift(rect, visual, false)
		var left := Manager._lamp_visual_shift(rect, visual, true)
		assert(is_equal_approx(right - 9.0 * scale_x, body_x))
		assert(is_equal_approx(left + 9.0 * scale_x, body_x))
		assert(is_equal_approx(right + 9.0 * scale_x - body_x, body_x - (left - 9.0 * scale_x)))
	print("Orientação da luminária: OK")
	quit()
