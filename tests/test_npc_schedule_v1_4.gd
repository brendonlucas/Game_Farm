extends SceneTree
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const DEMO = preload("res://scenes/tests/npc_schedule_demo.tscn")
const CONTROLLER = preload("res://scripts/npcs/NPCController.gd")

func _initialize() -> void:
	_run.call_deferred()

func _ctx(minute: int, day: int = 1, season: String = "Primavera", weather: String = "Ensolarado") -> Dictionary:
	return {"minute": minute, "absolute_day": day, "season": season, "weather": weather}

func _wait_for(id: String, map_id: String, point: String, ctx: Dictionary, max_frames: int = 2400) -> bool:
	for i in range(max_frames):
		await physics_frame
		if i % 10 == 0: NPCManager.tick_schedules(ctx)
		var record := NPCManager.state(id)
		if record.get("map") == map_id and record.get("point") == point: return true
	return false

func _run() -> void:
	var merchant := DB.info("test_merchant")
	var resident := DB.info("test_resident")
	assert(DB.validate().is_empty())
	assert(SCHEDULE.goal(merchant, _ctx(479))["point"] == "merchant_home")
	assert(SCHEDULE.goal(merchant, _ctx(480))["point"] == "merchant_counter")
	assert(SCHEDULE.goal(merchant, _ctx(1500))["point"] == "merchant_home")
	assert(SCHEDULE.goal(merchant, _ctx(360, 2))["activity"] == "home")
	assert(SCHEDULE.goal(merchant, _ctx(600, 7))["agenda"] == "domingo")
	assert(SCHEDULE.goal(merchant, _ctx(600, 7, "Primavera", "Tempestade"))["agenda"] == "tempestade")
	assert(SCHEDULE.goal(resident, _ctx(600, 85, "Inverno"))["point"] == "resident_home")
	assert(SCHEDULE.goal(resident, _ctx(720, 85, "Inverno"))["point"] == "town_square")
	assert(SCHEDULE.goal(resident, _ctx(720, 85, "Inverno", "Neve"))["agenda"] == "mau_tempo")
	assert(SCHEDULE.goal(resident, _ctx(0)).is_empty())
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_schedule_test"}
	Saves.world_changed.emit()
	assert(NPCManager.mark_met("test_merchant"))
	NPCManager.tick_schedules(_ctx(600))
	assert(NPCManager.state("test_merchant")["map"] == "general_store")
	assert(NPCManager.state("test_resident")["point"] == "town_square")
	NPCManager.set_schedules_enabled(false)
	NPCManager.tick_schedules(_ctx(360))
	assert(NPCManager.state("test_merchant")["map"] == "general_store")
	NPCManager.set_schedules_enabled(true)
	NPCManager.tick_schedules(_ctx(360))
	assert(NPCManager.state("test_merchant")["point"] == "merchant_home")
	assert(NPCManager.state("test_merchant")["met"])
	var demo := DEMO.instantiate()
	demo.set("manual_test", true)
	var outside := demo.get_node("NPCs/MerchantVillage") as CONTROLLER
	var inside := demo.get_node("NPCs/MerchantStore") as CONTROLLER
	outside.walk_speed = 180.0
	inside.walk_speed = 180.0
	root.add_child(demo)
	await process_frame
	await physics_frame
	assert(outside.visible and not inside.visible)
	var work := _ctx(480)
	NPCManager.tick_schedules(work)
	assert(outside.is_walking() and outside.pending_point() == "general_store_door")
	assert(NPCManager.state("test_merchant")["point"] == "merchant_home")
	assert(await _wait_for("test_merchant", "general_store", "merchant_counter", work))
	assert(inside.visible and not outside.visible)
	assert(NPCManager.state("test_merchant")["activity"] == "work")
	var evening := _ctx(1080)
	NPCManager.tick_schedules(evening)
	assert(inside.is_walking() and inside.pending_point() == "store_entrance")
	assert(await _wait_for("test_merchant", "village", "town_square", evening))
	assert(outside.visible and not inside.visible)
	assert(NPCManager.state("test_merchant")["met"])
	# Recarregar a cópia mantém a última chegada e os relacionamentos.
	var saved: Dictionary = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.current = saved
	Saves.world_changed.emit()
	assert(NPCManager.state("test_merchant")["point"] == "town_square")
	demo.free()
	Saves.current = before
	Saves.world_changed.emit()
	print("NPCs V1.4: OK")
	quit()
