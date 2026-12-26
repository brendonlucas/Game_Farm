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
	assert(SHOP.owners("blacksmith", true) == ["eduardo"])
	assert(POP.route(DB.MAP_LINKS, "macedo_house", "lake") == ["macedo_house", "village", "path_village_lake", "lake"])
	var paths := {"macedo_house": "res://scenes/world/village/interiors/macedo_house.tscn", "blacksmith": "res://scenes/world/village/interiors/blacksmith.tscn", "tavern": "res://scenes/world/village/interiors/tavern.tscn", "carpentry": "res://scenes/world/village/interiors/carpentry.tscn", "forest": "res://scenes/world/regions/forest.tscn", "lake": "res://scenes/world/regions/lake.tscn", "village": "res://scenes/npcs/markers/village_npc_layout.tscn"}
	var markers := {}
	for map_id in paths:
		var scene := load(str(paths[map_id])) as PackedScene
		assert(scene != null)
		var room := scene.instantiate()
		var parent: Node = room.get_node("NPCPoints") if room.has_node("NPCPoints") else room
		for child in parent.get_children():
			if not child.has_method("marker_data"): continue
			var data: Dictionary = child.call("marker_data")
			var key := str(data["map"]) + "/" + str(data["point"])
			assert(not markers.has(key))
			markers[key] = data
		room.free()
	for id in ["luna", "eduardo"]:
		var definition := DB.info(id)
		for day in range(1, 8):
			for weather in SCHEDULE.WEATHER:
				for minute in range(360, 1561, 10):
					var goal := SCHEDULE.goal(definition, _ctx(day, minute, weather))
					assert(markers.has(str(goal["map"]) + "/" + str(goal["point"])))
					if weather == "Tempestade": assert(goal["map"] == "macedo_house")
	var owner := DB.info("eduardo")
	assert(SHOP.hours(owner, _ctx(1, 540)) == "Expediente: 09:00–12:00, 13:00–18:00")
	assert(SHOP.hours(owner, _ctx(6, 540)) == "Expediente: 09:00–12:00")
	assert(SHOP.hours(owner, _ctx(7, 540)) == "Sem expediente hoje")
	assert(SCHEDULE.goal(DB.info("luna"), _ctx(6, 540))["map"] == "forest")
	assert(SCHEDULE.goal(DB.info("eduardo"), _ctx(7, 840))["point"] == "eduardo_fishing")
	assert(SHOP.evaluate(DB.info("luna"), _ctx(1, 540), {"map": "blacksmith", "point": "luna_work", "activity": "work"}, true)["can_trade"])
	assert(not SHOP.evaluate(DB.info("luna"), _ctx(1, 720), {"map": "blacksmith", "point": "luna_work", "activity": "work"}, true)["can_trade"])
	print("V2.3.3 — agendas e destinos Macedo OK")
	quit()
