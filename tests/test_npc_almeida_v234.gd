extends SceneTree
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const POP = preload("res://scripts/npcs/NPCVillagePopulation.gd")

func _initialize() -> void:
	_run.call_deferred()

func _ctx(day: int, minute: int, weather: String = "Ensolarado") -> Dictionary:
	return {"absolute_day": day, "minute": minute, "weather": weather, "season": "Primavera"}

func _run() -> void:
	assert(DB.validate().is_empty())
	assert(POP.route(DB.MAP_LINKS, "atelier", "mountain") == ["atelier", "village", "forest", "mountain"])
	var paths := {"almeida_house": "res://scenes/world/village/interiors/almeida_house.tscn", "atelier": "res://scenes/world/village/interiors/atelier.tscn", "mountain": "res://scenes/world/regions/mountain.tscn", "forest": "res://scenes/world/regions/forest.tscn", "village": "res://scenes/npcs/markers/village_npc_layout.tscn", "tavern": "res://scenes/world/village/interiors/tavern.tscn"}
	var markers := {}
	for map_id in paths:
		var packed := load(str(paths[map_id])) as PackedScene
		assert(packed != null)
		var room := packed.instantiate()
		var parent: Node = room.get_node("NPCPoints") if room.has_node("NPCPoints") else room
		for child in parent.get_children():
			if not child.has_method("marker_data"): continue
			var data: Dictionary = child.call("marker_data")
			var key := str(data["map"]) + "/" + str(data["point"])
			assert(not markers.has(key))
			markers[key] = data
		room.free()
	for id in ["astrid", "patricia"]:
		var definition := DB.info(id)
		for day in range(1, 8):
			for weather in SCHEDULE.WEATHER:
				for minute in range(360, 1561, 10):
					var goal := SCHEDULE.goal(definition, _ctx(day, minute, weather))
					assert(markers.has(str(goal["map"]) + "/" + str(goal["point"])))
					if weather == "Tempestade": assert(goal["map"] == "almeida_house")
	for day in [2, 4, 6]:
		assert(SCHEDULE.goal(DB.info("astrid"), _ctx(day, 1020))["point"] == "astrid_lookout")
		assert(SCHEDULE.goal(DB.info("astrid"), _ctx(day, 1020, "Chuva"))["point"] == "astrid_music")
	assert(SCHEDULE.goal(DB.info("astrid"), _ctx(5, 1140))["point"] == "astrid_tavern")
	assert(SCHEDULE.goal(DB.info("patricia"), _ctx(4, 840))["point"] == "patricia_guest")
	assert(SCHEDULE.goal(DB.info("elizabeth"), _ctx(4, 840))["point"] == "elizabeth_guest")
	print("V2.3.4 — agendas e destinos Almeida OK")
	quit()
