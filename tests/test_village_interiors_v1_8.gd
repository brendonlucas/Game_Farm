extends SceneTree
## godot --headless --path . --script res://tests/test_village_interiors_v1_8.gd
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var manager := Node.new()
	manager.add_to_group("map_manager")
	root.add_child(manager)
	var ids := {"general_store": "agriculture", "carpentry": "carpenter", "blacksmith": "blacksmith", "animal_shop": "animals", "tavern": "tavern"}
	var ok := true
	for id in ids:
		var scene := load("res://scenes/world/village/interiors/%s.tscn" % id) as PackedScene
		if scene == null:
			ok = false
			continue
		var room := scene.instantiate() as Node2D
		root.add_child(room)
		ok = ok and str(room.get_meta("shop_id")) == ids[id]
		ok = ok and not room.get_node("Camera2D").enabled
		ok = ok and bool(room.call("valid_foot", room.call("spawn_foot")))
		ok = ok and bool(room.call("valid_foot", room.call("customer_point")))
		ok = ok and bool(room.call("valid_foot", room.call("merchant_point")))
		ok = ok and not bool(room.call("valid_foot", Vector2(INF, INF)))
		ok = ok and not bool(room.call("valid_foot", Vector2(0, 0)))
		var zone: Rect2 = room.call("exit_zone")
		ok = ok and bool(room.call("valid_foot", zone.get_center()))
		ok = ok and room.get_node("Boundary").get_child_count() == 4
		room.free()
	manager.free()
	if not ok: push_error("Falha nas cenas comerciais V1.8")
	quit(0 if ok else 1)
