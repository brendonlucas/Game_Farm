extends SceneTree
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const POP = preload("res://scripts/npcs/NPCVillagePopulation.gd")
const SHOP = preload("res://scripts/npcs/NPCShopService.gd")

func _initialize() -> void:
	_run.call_deferred()

func _ctx(day: int, minute: int, weather: String = "Ensolarado") -> Dictionary:
	return {"absolute_day": day, "minute": minute, "weather": weather, "season": "Primavera"}

func _run() -> void:
	assert(DB.validate().is_empty())
	assert(POP.route(DB.MAP_LINKS, "carvalho_house", "beach") == ["carvalho_house", "village", "beach"])
	var scenes := {"carvalho_house": "res://scenes/world/village/interiors/carvalho_house.tscn", "carpentry": "res://scenes/world/village/interiors/carpentry.tscn", "village": "res://scenes/npcs/markers/village_npc_layout.tscn", "tavern": "res://scenes/world/village/interiors/tavern.tscn", "beach": "res://scenes/world/regions/beach.tscn"}
	var markers := {}
	for map_id in scenes:
		var packed := load(str(scenes[map_id])) as PackedScene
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
	for id in ["matheus", "liza"]:
		var definition := DB.info(id)
		for day in range(1, 15):
			for weather in SCHEDULE.WEATHER:
				for minute in range(360, 1561, 10):
					var goal := SCHEDULE.goal(definition, _ctx(day, minute, weather))
					assert(markers.has(str(goal["map"]) + "/" + str(goal["point"])))
					if weather == "Tempestade": assert(goal["map"] == "carvalho_house")
	assert(SCHEDULE.goal(DB.info("matheus"), _ctx(7, 540))["point"] == "matheus_fishing")
	assert(SCHEDULE.goal(DB.info("matheus"), _ctx(14, 540))["point"] == "matheus_couple_walk")
	assert(SCHEDULE.goal(DB.info("liza"), _ctx(3, 840))["point"] == "liza_construction")
	assert(SHOP.owners("carpenter", true) == ["liza"])
	var liza := DB.info("liza")
	var state := {"map": "carpentry", "point": "carpentry_counter", "activity": "work"}
	assert(bool(SHOP.evaluate(liza, _ctx(1, 900), state, true)["can_trade"]))
	assert(not bool(SHOP.evaluate(liza, _ctx(3, 900), state, true)["can_trade"]))
	assert(not bool(SHOP.evaluate(liza, _ctx(1, 900), state, false)["can_trade"]))
	print("V2.3.5 — rotinas e atendimento Carvalho OK")
	quit()
