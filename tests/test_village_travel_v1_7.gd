extends SceneTree
## godot --headless --path . --script res://tests/test_village_travel_v1_7.gd
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var packed := load("res://scenes/world/village.tscn") as PackedScene
	if packed == null:
		push_error("Cena da vila ausente")
		quit(1)
		return
	var village := packed.instantiate() as Node2D
	village.set("preview_mode", false)
	root.add_child(village)
	var valid := true
	valid = valid and not village.get_node("Camera2D").enabled
	valid = valid and village.get_node("MapBoundary").get_child_count() == 4
	valid = valid and village.call("bounds") == Rect2(0, 0, 2048, 1536)
	valid = valid and bool(village.call("valid_foot", village.call("spawn_foot")))
	valid = valid and bool(village.call("valid_foot", village.call("farm_gate")))
	valid = valid and not bool(village.call("valid_foot", Vector2(-10, 20)))
	valid = valid and not bool(village.call("valid_foot", Vector2(INF, INF)))
	valid = valid and not bool(village.call("valid_foot", Vector2(1392, 16)))
	valid = valid and bool(village.call("valid_foot", Vector2(1392, 752)))
	valid = valid and bool(village.call("valid_foot", Vector2(1360, 1200)))
	village.free()
	if not valid: push_error("Falha na geometria ou no modo integrado da vila")
	quit(0 if valid else 1)
