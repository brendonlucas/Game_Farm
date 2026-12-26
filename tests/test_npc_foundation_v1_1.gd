extends SceneTree
# godot --headless --path . --script res://tests/test_npc_foundation_v1_1.gd
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const POINT = preload("res://scripts/npcs/NPCLocation.gd")
const CONTROLLER = preload("res://scripts/npcs/NPCController.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	assert(DB.validate().is_empty())
	assert(DB.ids().size() == 15)
	Saves.current = {"id": "npc_test_a"}
	Saves.world_changed.emit()
	assert(NPCManager.snapshot().size() == 15)
	assert(not NPCManager.state("test_merchant")["met"])
	assert(NPCManager.mark_met("test_merchant"))
	assert(NPCManager.set_location("test_merchant", "village", "town_square", "leisure"))
	assert(not NPCManager.set_location("test_merchant", "", "", "idle"))
	assert(not NPCManager.mark_met("unknown"))
	var copy := NPCManager.state("test_merchant")
	copy["met"] = false
	assert(NPCManager.state("test_merchant")["met"])
	var saved: Dictionary = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.current = {"id": "npc_test_b"}
	Saves.world_changed.emit()
	assert(not NPCManager.state("test_merchant")["met"])
	Saves.current = saved
	Saves.world_changed.emit()
	assert(NPCManager.state("test_merchant")["met"])
	assert(NPCManager.state("test_merchant")["point"] == "town_square")
	var point := POINT.new()
	point.map_id = "village"
	point.point_id = "town_square"
	point.position = Vector2(120, 80)
	root.add_child(point)
	assert(NPCManager.find_point("village", "town_square") == point)
	var other := POINT.new()
	other.map_id = "general_store"
	other.point_id = "town_square"
	root.add_child(other)
	assert(NPCManager.find_point("village", "town_square") == point)
	var duplicate := POINT.new()
	duplicate.map_id = "village"
	duplicate.point_id = "town_square"
	root.add_child(duplicate)
	assert(NPCManager.find_point("village", "town_square") == null)
	duplicate.free()
	var actor := CONTROLLER.new()
	actor.npc_id = "test_merchant"
	root.add_child(actor)
	actor.refresh()
	assert(actor.visible and actor.global_position == point.global_position)
	assert(NPCManager.set_location("test_merchant", "general_store", "merchant_counter", "work"))
	assert(not actor.visible)
	point.free()
	assert(NPCManager.find_point("village", "town_square") == null)
	actor.free()
	other.free()
	assert(NPCManager.reset_test("test_merchant"))
	assert(not NPCManager.state("test_merchant")["met"])
	Saves.current["npc_system"] = {"version": 99, "characters": {}}
	assert(not NPCManager.mark_met("test_merchant"))
	assert(Saves.current["npc_system"]["version"] == 99)
	Saves.current = before
	Saves.world_changed.emit()
	print("NPCs V1.1: OK")
	quit()
