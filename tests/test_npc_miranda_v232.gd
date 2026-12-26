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
	assert(SHOP.owners("agriculture", true) == ["luiz"])
	assert(SHOP.owners("animals", true) == ["elizabeth"])
	assert(SHOP.owners("fishing", true) == ["rodrigo"])
	assert(SHOP.owners("agriculture") == ["test_merchant"])
	var paths := {"miranda_house": "res://scenes/world/village/interiors/miranda_house.tscn", "fishing_shop": "res://scenes/world/village/interiors/fishing_shop.tscn", "forest": "res://scenes/world/regions/forest.tscn", "beach": "res://scenes/world/regions/beach.tscn", "village": "res://scenes/npcs/markers/village_npc_layout.tscn", "general_store": "res://scenes/world/village/interiors/general_store.tscn", "animal_shop": "res://scenes/world/village/interiors/animal_shop.tscn", "tavern": "res://scenes/world/village/interiors/tavern.tscn"}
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
	for id in ["julia", "luiz", "elizabeth", "rodrigo"]:
		var definition := DB.info(id)
		assert(definition["home"]["map"] == "miranda_house")
		for day in range(1, 8):
			for weather in SCHEDULE.WEATHER:
				for minute in range(360, 1561, 10):
					var goal := SCHEDULE.goal(definition, _ctx(day, minute, weather))
					assert(markers.has(str(goal["map"]) + "/" + str(goal["point"])))
					if weather == "Tempestade": assert(goal["map"] == "miranda_house")
	assert(POP.route(DB.MAP_LINKS, "miranda_house", "fishing_shop") == ["miranda_house", "village", "beach", "fishing_shop"])
	assert(POP.route(DB.MAP_LINKS, "forest", "miranda_house") == ["forest", "village", "miranda_house"])
	assert(SCHEDULE.goal(DB.info("luiz"), _ctx(6, 540))["activity"] == "work")
	assert(SCHEDULE.goal(DB.info("cece"), _ctx(6, 540))["activity"] != "work")
	assert(SCHEDULE.goal(DB.info("elizabeth"), _ctx(4, 840))["activity"] == "socialize")
	assert(SCHEDULE.goal(DB.info("rodrigo"), _ctx(7, 540))["activity"] == "fishing")
	print("V2.3.2 — agendas e destinos Miranda OK")
	quit()
