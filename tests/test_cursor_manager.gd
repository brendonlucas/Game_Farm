extends SceneTree
const Manager = preload("res://autoload/CursorManager.gd")

func _initialize() -> void:
	assert(Manager.TEXTURES.size() == 30)
	assert(Manager.HOTSPOTS.size() == 30)
	for key in Manager.TEXTURES:
		assert(Manager.valid_cursor(key))
		assert(Manager.TEXTURES[key].get_size() == Vector2(32, 32))
		var point: Vector2 = Manager.HOTSPOTS[key]
		assert(Rect2(0, 0, 32, 32).has_point(point))
	var candidates: Array = [
		{"cursor": "axe", "scope": "world", "priority": 10, "order": 1},
		{"cursor": "chest", "scope": "world", "priority": 20, "order": 2},
		{"cursor": "point", "scope": "ui", "priority": 0, "order": 3},
		{"cursor": "unknown", "scope": "world", "priority": 999, "order": 4},
	]
	assert(Manager.select_cursor(candidates, false, false) == "chest")
	assert(Manager.select_cursor(candidates, true, false) == "point")
	assert(Manager.select_cursor(candidates, false, true) == "default")
	assert(Manager.select_cursor(candidates, true, true) == "point")
	candidates.append({"cursor": "drag", "scope": "overlay", "priority": -1, "order": 5})
	assert(Manager.select_cursor(candidates, true, false) == "drag")
	assert(Manager.select_cursor(candidates, false, false) == "drag")
	assert(Manager.select_cursor([], false, false) == "default")
	var tie: Array = [{"cursor": "axe", "priority": 2, "order": 1}, {"cursor": "pickaxe", "priority": 2, "order": 2}]
	assert(Manager.select_cursor(tie, false, false) == "pickaxe")
	print("Cursor V1.1: prioridades, fallback e assets OK")
	quit()
