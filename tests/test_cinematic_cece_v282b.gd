extends Node
## Real map/player/controller; test-only visible marker substitutes for absent official Cece art.
const NPC = preload("res://scripts/npcs/NPCController.gd")
const CATALOG = preload("res://scripts/npcs/events/NPCEventCatalog.gd")
const EVENTS = preload("res://scripts/npcs/NPCRelationshipEvents.gd")
class FixtureCece extends NPC:
	func _refresh_visual() -> void:
		visible = true
		if is_instance_valid(_label):
			_label.text = "Cece (teste sem sprite)"
			_label.show()

var farm: Node
var maps: Node
var actor: Node2D
var player: CharacterBody2D
var clock: Node

func _ready() -> void:
	_run.call_deferred()

func _wait_until(predicate: Callable, seconds: float) -> bool:
	var deadline := 0.0
	while not bool(predicate.call()) and deadline < seconds:
		await get_tree().process_frame
		deadline += get_process_delta_time()
	return bool(predicate.call())

func _panel() -> Node:
	return get_tree().get_first_node_in_group("npc_interaction_active")

func _in_scene() -> bool:
	return is_instance_valid(_panel()) and bool(_panel().get("_event_active")) and not bool(_panel().get("_event_directing"))

func _place_cece(logical_map: String = "general_store") -> void:
	actor = FixtureCece.new()
	actor.set("npc_id", "cece")
	actor.set("map_id", logical_map)
	actor.set("follow_schedule", true)
	maps.npc_population_root(logical_map).add_child(actor)
	actor.call("force_refresh")


func _play_until_choice(cancel_during_beat: bool = false) -> void:
	var panel := _panel()
	for _i in range(200):
		if bool(panel.get("_event_waiting")): break
		if bool(panel.get("_event_directing")):
			if cancel_during_beat:
				panel.close(false)
				assert(await _wait_until(func(): return not is_instance_valid(_panel()), 2.0))
				return
			assert(await _wait_until(func(): return is_instance_valid(panel) and not bool(panel.get("_event_directing")), 5.0))
		else: panel.advance()
		assert(is_instance_valid(panel))
		await get_tree().process_frame
	assert(bool(panel.get("_event_waiting")))
	for _i in range(5): await get_tree().process_frame
	var frame: Control = panel.get("_frame")
	var view := get_viewport().get_visible_rect().size
	assert(frame.size.y * frame.scale.y <= view.y * 0.461)
	assert(frame.size.x * frame.scale.x > view.x * 0.60)
	var player_screen := player.get_canvas_transform() * Vector2(player.call("navigation_foot_position"))
	var npc_screen := actor.get_canvas_transform() * Vector2(actor.call("navigation_foot_position"))
	print("UI: ", frame.position, " jogador ", player_screen, " Cece ", npc_screen)
	assert(player_screen.y < frame.position.y and npc_screen.y < frame.position.y)
	print("OK: todas as falas pré-escolha e ações intermediárias")

func _finish(choice: int) -> void:
	var panel := _panel()
	panel.call("_choose_event", choice)
	for _i in range(200):
		if not is_instance_valid(panel) or bool(panel.get("_closed")) or bool(panel.get("_event_finishing")): break
		if bool(panel.get("_event_directing")):
			assert(await _wait_until(func(): return is_instance_valid(panel) and not bool(panel.get("_event_directing")), 5.0))
		else: panel.advance()
		await get_tree().process_frame
	assert(await _wait_until(func(): return not is_instance_valid(_panel()), 25.0))
	assert(player.is_physics_processing())
	assert(NPCManager.relationship_event_session().is_empty())

func _run() -> void:
	Saves.storage_dir = "user://tests/v282b_" + str(Time.get_ticks_usec())
	assert(Saves.create_world({"name":"Teste cinema", "farm":"Teste", "character_id":"female"}) == OK)
	NPCManager.set_schedules_enabled(false)
	NPCManager.set_process(false)
	Settings.values["dialogue_speed"] = 3
	Settings.values["dialogue_auto"] = false
	farm = (load(Saves.DEFAULT_MAP) as PackedScene).instantiate()
	add_child(farm)
	await get_tree().create_timer(0.3).timeout
	maps = get_tree().get_first_node_in_group("map_manager")
	player = maps.get("_player")
	clock = maps.get("_clock")
	assert(NPCManager.debug_adjust_friendship("cece", 1500))
	var record := NPCManager.state("cece")
	record["relationship_events"] = {"cece_flowers_store_2":{"choice":"encourage_beauty","day":1},"cece_small_dream_4":{"choice":"start_her_way","day":2}}
	assert(NPCManager._commit("cece",record))
	clock.set("day",6)
	clock.debug_set_weather("Ensolarado")
	clock.debug_set_time(12,30)
	assert(NPCManager.set_location("cece","cece_house","cece_home","meal"))
	assert(maps._enter_region("village"))
	assert(maps._enter_shop("cece_house"))
	_place_cece("cece_house")
	var before: int = clock.get("minute_of_day")
	var camera: Camera2D = maps.get("_camera")
	var zoom := camera.zoom
	assert(await _wait_until(_in_scene, 25.0))
	assert(_panel().get("_event")["id"] == "cece_letters_home_6")
	await _play_until_choice(true)
	assert(not NPCManager.state("cece").relationship_events.has("cece_letters_home_6"))
	assert(NPCManager.relationship_event_session().is_empty())
	assert(player.is_physics_processing())
	assert(camera.zoom.is_equal_approx(zoom))
	assert(clock.get("minute_of_day") == before)
	print("OK: cancelamento durante ação intermediária")
	maps._leave_shop()
	await get_tree().process_frame
	assert(maps._enter_shop("cece_house"))
	_place_cece("cece_house")
	assert(await _wait_until(_in_scene, 25.0))
	await _play_until_choice()
	await _finish(0)
	assert(NPCManager.state("cece").relationship_events.has("cece_letters_home_6"))
	assert(NPCManager.state("cece").friendship == 1540)
	assert(camera.zoom.is_equal_approx(zoom))
	print("OK: 6 corações completo, casa e amizade")
	maps._leave_shop()
	await get_tree().process_frame
	assert(NPCManager.debug_adjust_friendship("cece",460))
	clock.debug_set_time(15,0)
	assert(NPCManager.set_location("cece","lake","cece_flowers","water_flowers"))
	assert(maps._enter_region("lake"))
	_place_cece("lake")
	await get_tree().create_timer(7.0).timeout
	assert(not is_instance_valid(_panel()))
	assert(maps.get("_event_entry_remaining") <= 0)
	var region: Node2D = maps.get("_village")
	var foot := Vector2(actor.call("navigation_foot_position"))
	var placed := false
	for offset in [Vector2(92,0),Vector2(-92,0),Vector2(0,92),Vector2(0,-92)]:
		if bool(region.call("valid_foot",region.to_local(foot+offset))):
			player.global_position = foot + offset - Vector2(0,28)
			placed = true
			break
	assert(placed)
	assert(await _wait_until(_in_scene,25.0))
	assert(_panel().get("_event")["id"] == "cece_two_lilies_8")
	await _play_until_choice()
	await _finish(1)
	assert(NPCManager.state("cece").relationship_events.has("cece_two_lilies_8"))
	assert(NPCManager.state("cece").friendship == 2030)
	assert(NPCManager.state("cece").get("romance_status", "single") == "single")
	assert(Saves.save_current() == OK)
	print("OK: lago após janela de entrada, evento 8 completo, save sintético")
	farm.queue_free()
	await get_tree().process_frame
	Saves.current = {}
	Saves.world_changed.emit()
	await get_tree().create_timer(.3).timeout
	get_tree().quit()
