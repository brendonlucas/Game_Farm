extends SceneTree
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const POP = preload("res://scripts/npcs/NPCVillagePopulation.gd")
const ROUTINE = preload("res://scripts/npcs/routines/CeceRoutine.gd")

func _ctx(day: int, minute: int, weather: String = "Ensolarado") -> Dictionary:
	return {"minute": minute, "absolute_day": day, "season": "Inverno", "weather": weather}

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	assert(DB.validate().is_empty())
	var cece := DB.info("cece")
	assert(DB.initial_state("cece")["map"] == "cece_house")
	assert(SCHEDULE.goal(cece, _ctx(1, 360))["point"] == "cece_home")
	assert(SCHEDULE.goal(cece, _ctx(1, 420))["point"] == "cece_house_flowers")
	assert(SCHEDULE.goal(cece, _ctx(1, 480))["activity"] == "commute_work")
	assert(SCHEDULE.goal(cece, _ctx(1, 539))["activity"] != "work")
	assert(SCHEDULE.goal(cece, _ctx(1, 540))["activity"] == "work")
	assert(SCHEDULE.goal(cece, _ctx(4, 1019))["activity"] == "work")
	assert(SCHEDULE.goal(cece, _ctx(4, 1020))["point"] == "town_square")
	assert(SCHEDULE.goal(cece, _ctx(5, 1020))["point"] == "cece_flowers")
	assert(SCHEDULE.goal(cece, _ctx(5, 1020))["map"] == "lake")
	assert(SCHEDULE.goal(cece, _ctx(6, 840))["map"] == "lake")
	assert(SCHEDULE.goal(cece, _ctx(7, 840, "Neve"))["map"] == "lake")
	assert(POP.route(DB.MAP_LINKS, "general_store", "lake") == ["general_store", "village", "path_village_lake", "lake"])
	assert(POP.route(DB.MAP_LINKS, "lake", "cece_house") == ["lake", "path_village_lake", "village", "cece_house"])
	assert(SCHEDULE.goal(cece, _ctx(5, 1050))["activity"] == "water_flowers")
	assert(SCHEDULE.goal(cece, _ctx(6, 840))["point"] == "cece_flowers")
	assert(SCHEDULE.goal(cece, _ctx(7, 720))["activity"] == "meal")
	assert(SCHEDULE.goal(cece, _ctx(8, 540))["activity"] == "work")
	for day in range(1, 8):
		for minute in range(360, 1561, 10):
			assert(SCHEDULE.goal(cece, _ctx(day, minute, "Tempestade"))["map"] == "cece_house")
			assert(SCHEDULE.goal(cece, _ctx(day, minute, "Chuva")) == SCHEDULE.goal(cece, _ctx(day, minute)))
			if minute >= 1320:
				assert(SCHEDULE.goal(cece, _ctx(day, minute, "Neve"))["activity"] == "sleep")
	assert(SCHEDULE.goal(cece, _ctx(5, 1080, "Neve"))["map"] == "cece_house")
	assert(SCHEDULE.goal(cece, _ctx(6, 900, "Neve"))["map"] == "cece_house")
	assert(SCHEDULE.next_slot(cece, _ctx(1, 540))["minute"] == 1020)
	assert(SCHEDULE.next_slot(cece, _ctx(1, 1320)).is_empty())
	assert(SCHEDULE.goal(DB.info("luiz"), _ctx(1, 540))["activity"] == "work")
	# Cenas fora da árvore: verifica IDs únicos sem acionar a física/relógio.
	var scenes := {"cece_house": "res://scenes/world/village/interiors/cece_house.tscn", "general_store": "res://scenes/world/village/interiors/general_store.tscn", "village": "res://scenes/npcs/markers/village_npc_layout.tscn", "lake": "res://scenes/world/regions/lake.tscn", "path_village_lake": "res://scenes/world/regions/path_village_lake.tscn"}
	var counts := {}
	var markers := {}
	for map_id in scenes:
		var packed := load(str(scenes[map_id])) as PackedScene
		assert(packed != null)
		var room := packed.instantiate()
		var container: Node = room.get_node("NPCPoints") if room.has_node("NPCPoints") else room
		for child in container.get_children():
			if child.has_method("marker_data"):
				var data: Dictionary = child.call("marker_data")
				var key := str(data["map"]) + "/" + str(data["point"])
				counts[key] = int(counts.get(key, 0)) + 1
				markers[key] = data
				if map_id in ["lake", "path_village_lake"]: assert(bool(room.call("valid_foot", child.position)))
		room.free()
	for source in ["village", "path_village_lake", "lake"]:
		for target in DB.MAP_LINKS[source]:
			if target not in ["village", "path_village_lake", "lake"]: continue
			var edge: Dictionary = DB.MAP_LINKS[source][target]
			var key := str(source) + "/" + str(edge["exit"])
			var arrival_key := str(target) + "/" + str(edge["arrival"])
			assert(int(counts.get(key, 0)) == 1 and int(counts.get(arrival_key, 0)) == 1)
			assert(markers[key]["kind"] == "transition" and markers[key]["target_map"] == target and markers[key]["target_point"] == edge["arrival"])
	var agendas: Array = [ROUTINE.WEEKDAY]
	for rule in ROUTINE.RULES: agendas.append(rule["schedule"])
	for agenda in agendas:
		for slot in agenda:
			assert(int(counts.get(str(slot["map"]) + "/" + str(slot["point"]), 0)) == 1)
	print("V2.3.1 Cece: agenda e marcadores OK")
	quit()
