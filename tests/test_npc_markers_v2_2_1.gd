extends SceneTree
const BASE := "res://scenes/npcs/markers/"

func _initialize() -> void:
	_run.call_deferred()

func _marker(file: String, point: String) -> Marker2D:
	var scene := load(BASE + file + ".tscn") as PackedScene
	assert(scene != null)
	var marker := scene.instantiate() as Marker2D
	assert(marker != null)
	marker.set("map_id", "marker_test")
	marker.set("point_id", point)
	return marker

func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	var point := _marker("npc_point", "garden")
	root.add_child(point)
	assert(point.is_in_group("npc_location_points"))
	assert(NPCManager.find_point("marker_test", "garden") == point)
	assert(point.call("marker_data")["kind"] == "point")
	var duplicate := _marker("npc_point", "garden")
	root.add_child(duplicate)
	assert(NPCManager.find_point("marker_test", "garden") == null)
	duplicate.free()
	assert(NPCManager.find_point("marker_test", "garden") == point)
	var activity := _marker("npc_activity", "flowers")
	activity.set("activity_id", "water_flowers")
	activity.set("facing", "down")
	activity.set("capacity", 2)
	root.add_child(activity)
	var data: Dictionary = activity.call("marker_data")
	assert(data["kind"] == "activity" and data["activity"] == "water_flowers")
	assert(data["facing"] == "down" and data["capacity"] == 2)
	assert(NPCManager.find_point("marker_test", "flowers") == activity)
	var transition := _marker("npc_transition", "door")
	assert(not transition.call("_get_configuration_warnings").is_empty())
	transition.set("target_map_id", "house_test")
	transition.set("target_point_id", "entrance")
	root.add_child(transition)
	data = transition.call("marker_data")
	assert(data["kind"] == "transition" and data["target_map"] == "house_test")
	assert(data["target_point"] == "entrance")
	assert(transition.call("_get_configuration_warnings").is_empty())
	assert(NPCManager.find_point("marker_test", "door") == transition)
	var scene := load(BASE + "npc_navigation_area.tscn") as PackedScene
	assert(scene != null)
	var area := scene.instantiate() as Node2D
	area.set("map_id", "marker_test")
	area.set("bounds", Rect2(0, 0, 160, 160))
	root.add_child(area)
	assert(area.is_in_group("npc_navigation_areas"))
	assert(area.call("_get_configuration_warnings").is_empty())
	area.set("bounds", Rect2(0, 0, 0, 0))
	assert(not area.call("_get_configuration_warnings").is_empty())
	area.free()
	transition.free()
	activity.free()
	point.free()
	assert(NPCManager.find_point("marker_test", "garden") == null)
	assert(Saves.current == before)
	print("NPC V2.2.1: marcadores OK")
	quit()
