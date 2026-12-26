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
	assert(POP.route(DB.MAP_LINKS, "antonio_house", "matilda_house") == ["antonio_house", "village", "tavern", "matilda_house"])
	var paths := {"matilda_house": "res://scenes/world/village/interiors/matilda_house.tscn", "antonio_house": "res://scenes/world/village/interiors/antonio_house.tscn", "town_hall": "res://scenes/world/village/interiors/town_hall.tscn", "tavern": "res://scenes/world/village/interiors/tavern.tscn", "village": "res://scenes/npcs/markers/village_npc_layout.tscn"}
	var markers := {}
	for map_id in paths:
		var packed := load(str(paths[map_id])) as PackedScene
		assert(packed != null)
		var room := packed.instantiate()
		for child in room.get_children():
			if not child.has_method("marker_data"): continue
			var data: Dictionary = child.call("marker_data")
			var key := str(data["map"]) + "/" + str(data["point"])
			assert(not markers.has(key))
			markers[key] = data
		room.free()
	for id in ["matilda", "antonio"]:
		var definition := DB.info(id)
		for day in range(1, 8):
			for weather in SCHEDULE.WEATHER:
				for minute in range(360, 1561, 10):
					var goal := SCHEDULE.goal(definition, _ctx(day, minute, weather))
					assert(markers.has(str(goal["map"]) + "/" + str(goal["point"])))
					if id == "matilda":
						assert((goal["activity"] == "work") == (day != 1 and weather != "Tempestade" and minute >= 1020 and minute < 1440))
	assert(SHOP.owners("tavern", true) == ["matilda"])
	var matilda := DB.info("matilda")
	var record := {"map": "tavern", "point": "tavern_counter", "activity": "work"}
	assert(bool(SHOP.evaluate(matilda, _ctx(2, 1020), record, true)["can_trade"]))
	assert(not bool(SHOP.evaluate(matilda, _ctx(2, 1440), record, true)["can_trade"]))
	assert(not bool(SHOP.evaluate(matilda, _ctx(1, 1080), record, true)["can_trade"]))
	assert(not bool(SHOP.evaluate(matilda, _ctx(2, 1080), record, false)["can_trade"]))
	assert(SCHEDULE.goal(DB.info("antonio"), _ctx(2, 780))["point"] == "antonio_store_visit")
	assert(SCHEDULE.goal(DB.info("antonio"), _ctx(5, 1440))["point"] == "antonio_lounge")
	print("V2.3.6 — agendas, marcadores e expediente OK")
	quit()
