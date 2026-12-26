extends SceneTree
# godot --headless --path . --script res://tests/test_map_transitions_v1_2_5_0.gd
const MAPS = preload("res://scripts/maps/MapManager.gd")
const BUILDINGS = preload("res://scripts/buildings/BuildingManager.gd")

class TestClock extends Node:
	var indoors := false
	func set_interior(value: bool) -> void:
		indoors = value

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original := Saves.current.duplicate(true)
	Saves.current = {"id": "map_test", "name": "Teste", "farm": "Teste"}
	var world := Node2D.new()
	world.scene_file_path = Saves.DEFAULT_MAP
	root.add_child(world)
	var player := CharacterBody2D.new()
	world.add_child(player)
	player.position = Vector2(200, 300)
	var camera := Camera2D.new()
	camera.name = "Camera2D"
	camera.zoom = Vector2(1.7, 1.7)
	player.add_child(camera)
	var clock := TestClock.new()
	world.add_child(clock)
	var manager := MAPS.new()
	world.add_child(manager)
	manager.setup(world, player, Node.new(), clock)
	await process_frame
	assert(manager.current_map_id() == "farm")
	assert(not manager._enter("coop"))
	assert(BUILDINGS.register_contract("coop")["ok"])
	assert(BUILDINGS.commit_site("coop", Vector2i(10, 10))["ok"])
	assert(not manager._enter("coop"))
	for i in range(3): BUILDINGS.advance_day()
	assert(manager._enter("coop"))
	assert(manager.current_map_id() == "coop" and clock.indoors)
	assert(not manager._enter("coop"))
	assert(Saves.current[MAPS.SAVE_KEY]["id"] == "coop")
	assert(Saves.current["x"] == 200 and Saves.current["y"] == 300)
	assert(manager._room.call("bounds") == Rect2(0, 0, 448, 384))
	var foot := Vector2(100, 100)
	player.global_position = manager._room.to_global(foot) - MAPS.FOOT
	manager.capture_location()
	assert(Saves.current[MAPS.SAVE_KEY]["x"] == 100 and Saves.current[MAPS.SAVE_KEY]["y"] == 100)
	var saved := Saves.current.duplicate(true)
	manager._leave(true)
	assert(manager.current_map_id() == "farm" and not clock.indoors)
	assert(not Saves.current.has(MAPS.SAVE_KEY))
	assert(player.position == Vector2(200, 300))
	assert(camera.zoom.is_equal_approx(Vector2(1.7, 1.7)))
	await process_frame
	Saves.current = saved
	manager._restore_saved()
	assert(manager.inside())
	assert(manager._room.to_local(player.to_global(MAPS.FOOT)).is_equal_approx(foot))
	manager.leave_for_sleep()
	assert(not manager.inside() and not Saves.current.has(MAPS.SAVE_KEY))
	# O sono existente reposiciona o jogador depois de leave_for_sleep.
	manager._controller.free()
	world.queue_free()
	await process_frame
	Saves.current = original
	print("Map transitions: OK")
	quit()
