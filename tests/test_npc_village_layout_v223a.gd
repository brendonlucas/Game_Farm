extends SceneTree
## godot --headless --path . --script res://tests/test_npc_village_layout_v223a.gd
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var manager := Node.new()
	manager.add_to_group("map_manager")
	root.add_child(manager)
	var layout := (load("res://scenes/npcs/markers/village_npc_layout.tscn") as PackedScene).instantiate()
	root.add_child(layout)
	var count := 0
	var ok := true
	for marker in layout.get_children():
		if not marker.has_method("marker_data"): continue
		var data: Dictionary = marker.call("marker_data")
		if data.get("kind") != "transition": continue
		var id := str(data["target_map"])
		if id == "path_village_lake": continue # V2.3.1.1: região externa, testada à parte.
		count += 1
		var packed := load("res://scenes/world/village/interiors/%s.tscn" % id) as PackedScene
		if packed == null:
			ok = false
			continue
		var room := packed.instantiate()
		root.add_child(room)
		var found := false
		for point in room.get_children():
			if not point.has_method("marker_data"): continue
			var entry: Dictionary = point.call("marker_data")
			if entry.get("point") == data["target_point"]:
				found = entry.get("target_map") == "village" and entry.get("target_point") == data["point"] and bool(room.call("valid_foot", point.position))
				ok = ok and found
			else:
				ok = ok and bool(room.call("valid_foot", point.position))
		var spawn: Vector2 = room.call("spawn_foot")
		ok = ok and found and bool(room.call("valid_foot", spawn))
		room.free()
	root.remove_child(layout)
	layout.free()
	manager.free()
	if not ok or count != 6: push_error("V2.2.3A: marcador ou interior inválido")
	quit(0 if ok and count == 6 else 1)
