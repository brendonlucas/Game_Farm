extends SceneTree
const MAPS = preload("res://scripts/maps/MapManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for id in ["coop", "barn"]:
		var packed := load(MAPS.ROOMS[id]) as PackedScene
		var room := packed.instantiate() as Node2D
		root.add_child(room)
		assert(room.get_meta("building_id") == id)
		assert(room.get("room_name") == ("Galinheiro" if id == "coop" else "Estábulo"))
		assert(room.call("bounds").size == (Vector2(448, 384) if id == "coop" else Vector2(512, 448)))
		assert(room.call("valid_foot", room.call("spawn_foot")))
		assert(not room.call("valid_foot", room.call("exit_zone").get_center()))
		assert((room.get_node("Floor") as TileMapLayer).get_used_cells().size() == (168 if id == "coop" else 224))
		assert(room.has_node("Nest1") == (id == "coop"))
		assert(room.has_node("Stall1") == (id == "barn"))
		var groups := [id + "_animal_spawn", id + "_feeder_access", id + "_water_access", "coop_nest_access" if id == "coop" else "barn_stall_access"]
		for group in groups:
			var markers := get_nodes_in_group(group)
			assert(markers.size() == (1 if group.ends_with("feeder_access") or group.ends_with("water_access") else 4))
			for marker in markers:
				assert(room.call("valid_foot", marker.position))
		room.queue_free()
		await process_frame
	print("Coop and barn interiors: OK")
	quit()
