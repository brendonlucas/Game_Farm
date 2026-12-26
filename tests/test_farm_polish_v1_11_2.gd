extends SceneTree
const A = preload("res://scripts/animals/AnimalManager.gd")
const B = preload("res://scripts/buildings/BuildingDatabase.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "farm_polish_test"}
	for id in ["coop", "barn"]:
		assert(A.build(id)["ok"])
		for level in range(1, 4):
			var packed := load("res://scenes/world/interiors/%s.tscn" % id) as PackedScene
			var room := packed.instantiate() as Node2D
			room.set("room_size", B.interior_size(id, level))
			room.set("building_level", level)
			root.add_child(room)
			assert(room.call("valid_foot", room.call("spawn_foot")))
			var markers := get_nodes_in_group(id + "_animal_spawn")
			assert(markers.size() == level * 4)
			for marker in markers:
				assert(room.call("animal_can_walk", marker.position, 13.0 if id == "barn" else 8.0))
			assert(room.call("valid_foot", room.get_node("FeederAccess").position))
			assert(room.call("valid_foot", room.get_node("WaterAccess").position))
			if level == 1:
				var views: Dictionary = room.get("_supply_views")
				for kind in ["food", "water"]:
					assert(views[kind]["amount"] == 0)
					assert(views[kind]["sprite"].texture == views[kind]["dry"])
					assert(A.deposit(id, kind, 1) == 1)
				room.call("refresh_supply_visuals")
				for kind in ["food", "water"]:
					assert(views[kind]["amount"] == 1)
					assert(views[kind]["sprite"].texture == views[kind]["full"])
			room.free()
	Saves.current = original
	print("V1.11.2: interiores e estoque OK")
	quit()
