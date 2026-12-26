extends SceneTree
## Godot --headless --path . --script res://tests/test_npc_population_v223b.gd
## Requer as cenas individuais e os assets que ficaram no projeto do usuário.
const POP = preload("res://scripts/npcs/NPCVillagePopulation.gd")
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const LOCATION = preload("res://scripts/npcs/NPCLocation.gd")
const NAV = preload("res://scripts/npcs/NPCNavigationArea.gd")
const TRAVEL = preload("res://scripts/npcs/NPCTravelProgress.gd")

class FakeMaps extends Node:
	var active_id := ""
	var active_root: Node2D
	var resident_village: Node2D
	func npc_population_root(id: String) -> Node2D:
		if id == "village" and is_instance_valid(resident_village): return resident_village
		return active_root if id == active_id else null

func _initialize() -> void:
	_run.call_deferred()

func _point(parent: Node2D, map_id: String, point_id: String, pos: Vector2, target_map: String = "", target_point: String = "") -> void:
	var marker := LOCATION.new()
	marker.map_id = map_id
	marker.point_id = point_id
	marker.position = pos
	if not target_map.is_empty():
		marker.marker_kind = "transition"
		marker.target_map_id = target_map
		marker.target_point_id = target_point
	parent.add_child(marker)

func _run() -> void:
	var morning := {"minute": 420, "absolute_day": 1, "season": "Primavera", "weather": "Ensolarado"}
	var midday := morning.duplicate(true)
	midday["minute"] = 600
	assert(POP.provisional_goal("cece", morning)["map"] == "cece_house")
	assert(POP.provisional_goal("cece", midday)["point"] == "cece_work")
	assert(POP.provisional_goal("luiz", midday)["point"] == "general_store_counter")
	assert(POP.route(DB.MAP_LINKS, "cece_house", "general_store") == ["cece_house", "village", "general_store"])
	assert(POP.route(DB.MAP_LINKS, "cece_house", "unknown").is_empty())
	assert(POP.route({"a": {"b": {"exit": "ab", "arrival": "ba"}}}, "b", "a").is_empty())
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_population_v223b_test"}
	Saves.world_changed.emit()
	var maps := FakeMaps.new()
	maps.add_to_group("map_manager")
	root.add_child(maps)
	var house := Node2D.new()
	root.add_child(house)
	maps.active_root = house
	maps.active_id = "cece_house"
	_point(house, "cece_house", "house_entry", Vector2(48, 48), "village", "cece_house_door")
	assert(NPCManager.set_location("cece", "cece_house", "house_entry", "idle"))
	NPCManager.set_schedules_enabled(false)
	NPCManager.sync_world_population()
	await process_frame
	var actor := NPCManager.active_actor("cece") as Node2D
	assert(is_instance_valid(actor))
	assert(actor.get_parent() == house)
	var feet: Vector2 = actor.call("navigation_foot_position")
	assert(feet.distance_to(Vector2(48, 48)) < 0.2)
	NPCManager.sync_world_population()
	assert(NPCManager.active_actor("cece") == actor)
	assert(NPCManager.request_travel("cece", "general_store", "cece_work"))
	NPCManager.tick_schedules(midday)
	assert(NPCManager.state("cece")["map"] == "village")
	assert(NPCManager.active_actor("cece") == null)
	var village := Node2D.new()
	village.position = Vector2(1000, 1000)
	root.add_child(village)
	_point(village, "village", "cece_house_door", Vector2(48, 48), "cece_house", "house_entry")
	_point(village, "village", "general_store_door", Vector2(448, 48), "general_store", "store_entrance")
	var village_nav := NAV.new()
	village_nav.map_id = "village"
	village_nav.bounds = Rect2(0, 0, 512, 128)
	village_nav.agent_radius = 12.0
	village.add_child(village_nav)
	maps.active_root = village
	maps.active_id = "village"
	maps.resident_village = village
	NPCManager.sync_world_population()
	NPCManager.tick_schedules(midday)
	await process_frame
	var walker := NPCManager.active_actor("cece") as Node2D
	assert(is_instance_valid(walker))
	for i in range(30): await physics_frame
	assert(bool(walker.call("is_walking")))
	var store := Node2D.new()
	store.position = Vector2(2000, 2000)
	root.add_child(store)
	_point(store, "general_store", "store_entrance", Vector2(48, 48), "village", "general_store_door")
	_point(store, "general_store", "cece_work", Vector2(96, 48))
	var nav := NAV.new()
	nav.map_id = "general_store"
	nav.bounds = Rect2(0, 0, 160, 128)
	nav.agent_radius = 12.0
	store.add_child(nav)
	# Entrar na loja não descarrega a vila: deve ser a mesma instância.
	maps.active_root = store
	maps.active_id = "general_store"
	NPCManager.sync_world_population()
	NPCManager.tick_schedules(midday, 0.25)
	assert(NPCManager.active_actor("cece") == walker)
	assert(NPCManager.state("cece")["map"] == "village")
	# Agora simula um unload real, mantendo a rota física já calculada.
	NPCManager.capture_population_travel()
	var saved: Dictionary = Saves.current["npc_system"]["journeys"]["cece"].duplicate(true)
	assert(not saved["path"].is_empty())
	maps.resident_village = null
	NPCManager.sync_world_population()
	assert(NPCManager.active_actor("cece") == null)
	NPCManager.tick_schedules(midday, 0.5)
	assert(NPCManager.state("cece")["map"] == "village")
	var progressed: Dictionary = Saves.current["npc_system"]["journeys"]["cece"].duplicate(true)
	var expected := TRAVEL.advance(TRAVEL.decode(saved["position"]), saved["path"], float(saved["speed"]) * 0.5)
	assert(TRAVEL.decode(progressed["position"]).distance_to(TRAVEL.decode(expected["position"])) <= 0.2)
	NPCManager.tick_schedules(midday, 0.0)
	assert(Saves.current["npc_system"]["journeys"]["cece"]["position"] == progressed["position"])
	# Formato gravado em JSON deve preservar a posição e a rota.
	var serialized: Variant = JSON.parse_string(JSON.stringify(progressed))
	assert(TRAVEL.decode(serialized["position"]).is_equal_approx(TRAVEL.decode(progressed["position"])))
	await process_frame
	maps.active_root = village
	maps.active_id = "village"
	NPCManager.sync_world_population()
	var restored := NPCManager.active_actor("cece") as Node2D
	assert(is_instance_valid(restored))
	var restored_feet: Vector2 = restored.call("navigation_foot_position")
	assert(village.to_local(restored_feet).distance_to(TRAVEL.decode(progressed["position"])) <= 0.2)
	# Descarrega outra vez depois que o caminho foi recalculado.
	for i in range(3): await physics_frame
	NPCManager.capture_population_travel()
	maps.active_root = store
	maps.active_id = "general_store"
	NPCManager.sync_world_population()
	NPCManager.tick_schedules(midday, 30.0)
	assert(NPCManager.state("cece")["map"] == "general_store")
	assert(NPCManager.state("cece")["point"] == "store_entrance")
	await process_frame
	var arrived := NPCManager.active_actor("cece") as Node2D
	assert(is_instance_valid(arrived) and arrived.get_parent() == store)
	for i in range(480):
		if i % 10 == 0: NPCManager.tick_schedules(midday)
		await physics_frame
		if NPCManager.state("cece")["point"] == "cece_work": break
	assert(NPCManager.state("cece")["point"] == "cece_work")
	assert(NPCManager.active_actor("cece") == arrived)
	NPCManager.clear_travel_override("cece")
	maps.free()
	house.free()
	village.free()
	store.free()
	Saves.current = before
	Saves.world_changed.emit()
	print("NPC V2.2.3B: OK")
	quit()
