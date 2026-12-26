extends SceneTree
## Executar no Godot: --headless --path . --script res://tests/test_npc_integration_v237.gd
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const POP = preload("res://scripts/npcs/NPCVillagePopulation.gd")
const SHOP = preload("res://scripts/npcs/NPCShopService.gd")
const CONTROLLER = preload("res://scripts/npcs/NPCController.gd")

func _initialize() -> void:
	assert(DB.validate().is_empty())
	var cast_ids: Array[String] = []
	for id in DB.ids():
		if POP.is_real(id): cast_ids.append(id)
	assert(cast_ids.size() == 13)
	for catalog in ["agriculture", "animals", "blacksmith", "carpenter", "fishing", "tavern"]:
		assert(SHOP.owners(catalog, true).size() == 1)
	for day in range(1, 15):
		for season in SCHEDULE.SEASONS:
			for weather in SCHEDULE.WEATHER:
				var previous := {}
				for minute in range(360, 1560, 10):
					var ctx := {"absolute_day": day, "minute": minute, "season": season, "weather": weather}
					var occupied := {}
					for id in cast_ids:
						var goal := SCHEDULE.goal(DB.DEFINITIONS[id], ctx)
						assert(not goal.is_empty())
						var key := "%s/%s" % [goal["map"], goal["point"]]
						assert(not occupied.has(key))
						occupied[key] = id
						if previous.has(id) and previous[id] != goal["map"]:
							assert(not POP.route(DB.MAP_LINKS, str(previous[id]), str(goal["map"])).is_empty())
						previous[id] = goal["map"]
	# Uma troca de atividade no mesmo destino não perde a rota já calculada.
	var actor := CONTROLLER.new()
	actor.set("_target_id", "counter")
	actor.set("_activity", "commute_work")
	actor.set("_path", PackedVector2Array([Vector2(50, 50), Vector2(70, 50)]))
	assert(actor.update_walk_activity("counter", "work"))
	assert(actor.get("_activity") == "work")
	assert(actor.pending_point() == "counter")
	assert(actor.get("_path").size() == 2)
	assert(not actor.update_walk_activity("different", "sleep"))
	actor.set("_interaction_suspended", true)
	assert(not actor.update_walk_activity("counter", "sleep"))
	actor.set("_interaction_suspended", false)
	actor.set("_manual_walk", true)
	assert(not actor.update_walk_activity("counter", "sleep"))
	actor.free()
	print("V2.3.7 — agendas integradas e continuidade da atividade OK")
	quit()
