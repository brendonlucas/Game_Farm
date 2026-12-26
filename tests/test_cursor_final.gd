extends SceneTree
const Manager = preload("res://autoload/CursorManager.gd")

func _initialize() -> void:
	assert(Manager.TEXTURES.size() == 30)
	assert(Manager.ANIMATED.size() == 3)
	for key in Manager.ANIMATED:
		assert(Manager.animation_frame(key, 0.0) == 0)
		assert(Manager.animation_frame(key, 0.23) == 1)
		assert(Manager.animation_frame(key, 0.45) == 2)
		assert(Manager.animation_frame(key, 0.67) == 3)
		assert(Manager.animation_frame(key, 0.89) == 0)
		var frames: Array = Manager.ANIMATED[key]
		var original: Image = frames[0].get_image()
		for texture in frames:
			assert(texture.get_size() == Vector2(32, 32))
			var frame: Image = texture.get_image()
			for y in range(32):
				for x in range(32):
					assert(is_equal_approx(original.get_pixel(x, y).a, frame.get_pixel(x, y).a))
					if y < 14 or x < 13: assert(original.get_pixel(x, y) == frame.get_pixel(x, y))
	assert(Manager.animation_frame("default", 4.0) == 0)
	var panel := Panel.new()
	var button := Button.new()
	var child := Label.new()
	panel.add_child(button)
	button.add_child(child)
	assert(not Manager.interactive_control(panel))
	assert(Manager.interactive_control(child))
	var slider := HSlider.new()
	assert(Manager.interactive_control(slider))
	panel.free()
	slider.free()
	var candidates: Array = [{"cursor": "axe", "scope": "world", "priority": 10}, {"cursor": "pickup", "scope": "world", "priority": 100}, {"cursor": "point", "scope": "ui", "priority": 10}]
	assert(Manager.select_cursor(candidates, false, false) == "pickup")
	assert(Manager.select_cursor(candidates, true, false) == "point")
	assert(Manager.select_cursor(candidates, false, true) == "default")
	print("Cursor V1.6: quadros, hotspot, HUD passivo e prioridades OK")
	quit()
