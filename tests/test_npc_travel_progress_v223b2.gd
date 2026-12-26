extends SceneTree
const TRAVEL = preload("res://scripts/npcs/NPCTravelProgress.gd")

func _initialize() -> void:
	var path: Array = [[100.0, 0.0], [100.0, 100.0]]
	var part := TRAVEL.advance(Vector2.ZERO, path, 125.0)
	assert(TRAVEL.decode(part["position"]).is_equal_approx(Vector2(100, 25)))
	assert(not bool(part["arrived"]))
	assert(path.size() == 2)
	var pause := TRAVEL.advance(TRAVEL.decode(part["position"]), part["path"], 0.0)
	assert(pause["position"] == part["position"])
	var end := TRAVEL.advance(TRAVEL.decode(part["position"]), part["path"], 75.0)
	assert(bool(end["arrived"]))
	assert(TRAVEL.decode(end["position"]).is_equal_approx(Vector2(100, 100)))
	assert(TRAVEL.advance(Vector2.ZERO, [["invalid", 0]], 1.0).is_empty())
	print("NPC travel progress: OK")
	quit()
