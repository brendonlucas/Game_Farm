extends SceneTree
# godot --headless --path . --script res://tests/test_coop_interior_v1_2_5_1.gd
const COOP = preload("res://scenes/world/interiors/coop.tscn")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var room := COOP.instantiate() as Node2D
	root.add_child(room)
	await process_frame
	assert(room.call("bounds") == Rect2(0, 0, 448, 384))
	assert(room.call("valid_foot", room.call("spawn_foot")))
	assert(room.call("valid_foot", Vector2(100, 100)))
	assert(not room.call("valid_foot", Vector2(40, 60)))
	assert(not room.call("valid_foot", Vector2(38, 270)))
	assert(not room.call("valid_foot", Vector2(410, 276)))
	assert(not room.call("valid_foot", Vector2(224, 268)))
	assert(not room.call("valid_foot", Vector2(224, 362)))
	assert((room.get_node("Floor") as TileMapLayer).get_used_cells().size() == 168)
	assert(get_nodes_in_group("coop_nest_access").size() == 4)
	assert(get_nodes_in_group("coop_animal_spawn").size() == 4)
	for group in ["coop_nest_access", "coop_animal_spawn", "coop_feeder_access", "coop_water_access"]:
		for marker in get_nodes_in_group(group):
			assert(room.call("valid_foot", marker.position))
	room.queue_free()
	await process_frame
	assert(get_nodes_in_group("coop_nest_access").is_empty())
	print("Coop interior: OK")
	quit()
