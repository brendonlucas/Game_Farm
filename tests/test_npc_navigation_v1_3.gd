extends SceneTree
const DEMO = preload("res://scenes/tests/npc_navigation_demo.tscn")
const CONTROLLER = preload("res://scripts/npcs/NPCController.gd")
const NAV = preload("res://scripts/npcs/NPCNavigationArea.gd")

func _initialize() -> void:
	_run.call_deferred()

func _wait_walk(actor: CONTROLLER, max_frames: int = 1600) -> bool:
	for i in range(max_frames):
		await physics_frame
		if not actor.is_walking(): return true
	return false

func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_navigation_test"}
	Saves.world_changed.emit()
	var demo := DEMO.instantiate()
	var merchant := demo.get_node("NPCs/Merchant") as CONTROLLER
	var resident := demo.get_node("NPCs/Resident") as CONTROLLER
	merchant.preview_only = false
	merchant.walk_speed = 180.0
	resident.walk_speed = 180.0
	root.add_child(demo)
	await process_frame
	await physics_frame
	assert(merchant.visible and resident.visible)
	assert(not NPCManager.request_walk("test_merchant", "other_map", "town_square"))
	assert(not NPCManager.request_walk("test_merchant", "village", "missing"))
	var start := merchant.global_position
	assert(NPCManager.request_walk("test_merchant", "village", "town_square", "leisure"))
	assert(resident.walk_to_point("garden", "leisure"))
	await physics_frame
	await physics_frame
	assert(merchant.is_walking())
	assert(NPCManager.state("test_merchant")["point"] == "merchant_home")
	var midway := merchant.global_position
	assert(NPCManager.mark_met("test_merchant"))
	assert(merchant.global_position == midway and merchant.is_walking())
	assert(await _wait_walk(merchant))
	assert(merchant.navigation_status == "arrived")
	assert(merchant.global_position.distance_to(demo.get_node("Points/town_square").global_position) < 0.2)
	assert(merchant.global_position.distance_to(start) > 100)
	assert(NPCManager.state("test_merchant")["point"] == "town_square")
	assert(NPCManager.state("test_merchant")["activity"] == "leisure")
	assert(await _wait_walk(resident))
	assert(resident.navigation_status == "arrived")
	assert(NPCManager.state("test_resident")["point"] == "resident_home")
	var reached := merchant.global_position
	assert(NPCManager.request_walk("test_merchant", "village", "blocked_point"))
	assert(await _wait_walk(merchant, 360))
	assert(merchant.navigation_status == "no_path")
	assert(merchant.global_position.distance_to(reached) < 0.2)
	assert(NPCManager.state("test_merchant")["point"] == "town_square")
	assert(NPCManager.request_walk("test_merchant", "village", "merchant_home"))
	await physics_frame
	Saves.current = {"id": "npc_navigation_second_world"}
	Saves.world_changed.emit()
	assert(not merchant.is_walking())
	assert(merchant.global_position.distance_to(start) < 0.2)
	demo.free()
	Saves.current = before
	Saves.world_changed.emit()
	print("NPCs V1.3: OK")
	quit()
