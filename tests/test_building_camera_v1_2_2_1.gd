extends SceneTree
# godot --headless --path . --script res://tests/test_building_camera_v1_2_2_1.gd
const Placement = preload("res://scripts/buildings/BuildingPlacement.gd")

func _initialize() -> void:
	var bounds := Rect2(100, 200, 2000, 1500)
	var screen := Vector2(800, 600)
	assert(Placement.bounded_center(Vector2(0, 0), bounds, screen, 1.0) == Vector2(500, 500))
	assert(Placement.bounded_center(Vector2(9999, 9999), bounds, screen, 1.0) == Vector2(1700, 1400))
	assert(Placement.bounded_center(Vector2(900, 900), bounds, screen, 1.0) == Vector2(900, 900))
	assert(Placement.bounded_center(Vector2.ZERO, bounds, screen, 0.5) == Vector2(900, 800))
	assert(Placement.bounded_center(Vector2.ZERO, bounds, screen, 0.2) == bounds.get_center())
	assert(Placement.bounded_center(Vector2.ZERO, Rect2(-100, -200, 200, 1600), screen, 1.0) == Vector2(0, 100))
	print("Limites da câmera de construção: OK")
	quit()
