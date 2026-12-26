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

func _read_and_choose(choice: int) -> void:
	var panel := _panel()
	for _i in range(15):
		if bool(panel.get("_event_waiting")): break
		panel.advance()
		assert(is_instance_valid(panel))
	assert(bool(panel.get("_event_waiting")))
	for _i in range(8): await get_tree().process_frame
	var frame: Control = panel.get("_frame")
	var player_screen := player.get_canvas_transform() * Vector2(player.call("navigation_foot_position"))
	var npc_screen := actor.get_canvas_transform() * Vector2(actor.call("navigation_foot_position"))
	print("Frame top: ", frame.position.y, "; player feet: ", player_screen, "; NPC feet: ", npc_screen)
	var view := get_viewport().get_visible_rect().size
	print("UI choices size: ", frame.size * frame.scale, " viewport ", view)
	assert(frame.size.y * frame.scale.y <= view.y * 0.461)
	assert(frame.size.x * frame.scale.x > view.x * 0.60)
	assert(player_screen.x > 0 and player_screen.x < view.x and player_screen.y > 50 and player_screen.y < frame.position.y)
	assert(npc_screen.x > 0 and npc_screen.x < view.x and npc_screen.y > 50 and npc_screen.y < frame.position.y)
	panel.call("_choose_event", choice)
	assert(await _wait_until(func(): return is_instance_valid(panel) and not bool(panel.get("_event_directing")), 4.0))
	for _i in range(15):
		if not is_instance_valid(panel) or bool(panel.get("_event_finishing")) or bool(panel.get("_closed")): break
		panel.advance()
	assert(await _wait_until(func(): return not is_instance_valid(_panel()), 25.0))

func _run() -> void:
	assert(EVENTS.validate({"events": CATALOG.events_for("cece", [])}).is_empty())
	Saves.storage_dir = "user://tests/v282a3_" + str(Time.get_ticks_usec())
	assert(Saves.create_world({"name": "Teste cinema", "farm": "Teste", "character_id": "female"}) == OK)
	NPCManager.set_schedules_enabled(false)
	NPCManager.set_process(false)
	farm = (load(Saves.DEFAULT_MAP) as PackedScene).instantiate()
	add_child(farm)
	await get_tree().create_timer(0.3).timeout
	maps = get_tree().get_first_node_in_group("map_manager")
	assert(is_instance_valid(maps))
	player = maps.get("_player")
	clock = maps.get("_clock")
	clock.debug_set_time(10, 0)
	assert(NPCManager.set_location("cece", "general_store", "cece_work", "work"))
	assert(NPCManager.debug_adjust_friendship("cece", 500))
	assert(maps._enter_region("village"))
	assert(maps._enter_shop("general_store"))
	_place_cece()
	var origin: Vector2 = actor.call("navigation_foot_position")
	var player_origin := player.global_position
	var camera: Camera2D = maps.get("_camera")
	var zoom := camera.zoom
	var clock_before: int = clock.get("minute_of_day")
	assert(await _wait_until(_in_scene, 28.0))
	assert(_panel().get("_event")["id"] == "cece_flowers_store_2")
	assert(player.global_position.distance_to(player_origin) > 60)
	assert(Vector2(actor.call("navigation_foot_position")).distance_to(origin) > 25)
	assert(not player.is_physics_processing())
	assert(clock.get("minute_of_day") == clock_before)
	assert(camera.zoom != zoom)
	print("OK: autoentrada, caminhada real dos dois atores, relógio e câmera")
	await _read_and_choose(0)
	assert(NPCManager.state("cece").get("relationship_events", {}).has("cece_flowers_store_2"))
	assert(int(NPCManager.state("cece")["friendship"]) == 525)
	assert(Vector2(actor.call("navigation_foot_position")).distance_to(origin) < 2.0)
	assert(camera.zoom.is_equal_approx(zoom))
	assert(player.is_physics_processing())
	assert(NPCManager.relationship_event_session().is_empty())
	assert(get_tree().get_first_node_in_group("npc_event_active") == null)
	print("OK: conclusão e retorno ao trabalho, zoom e input restaurados")
	assert(NPCManager.debug_adjust_friendship("cece", 475))
	await get_tree().create_timer(0.6).timeout
	assert(not is_instance_valid(_panel())) # sem encadear na visita
	maps._leave_shop()
	await get_tree().process_frame
	assert(maps._enter_shop("general_store"))
	_place_cece()
	# Cancelar enquanto o jogador ainda está caminhando.
	assert(await _wait_until(func(): return is_instance_valid(_panel()) and bool(_panel().get("_event_directing")), 4.0))
	assert(_panel().get("_event")["id"] == "cece_small_dream_4")
	_panel().close(false)
	assert(await _wait_until(func(): return not is_instance_valid(_panel()), 2.0))
	assert(player.is_physics_processing())
	assert(NPCManager.relationship_event_session().is_empty())
	assert(not NPCManager.state("cece").get("relationship_events", {}).has("cece_small_dream_4"))
	await get_tree().create_timer(0.6).timeout
	assert(not is_instance_valid(_panel())) # sem reabrir automaticamente após Esc
	print("OK: cancelamento durante intro, sem prêmio/registro/reabertura")
	maps._leave_shop()
	await get_tree().process_frame
	if "--village" in OS.get_cmdline_user_args():
		assert(NPCManager.set_location("cece", "village", "cece_start", "leisure"))
		_place_cece("village")
		var nav: Node2D = maps.get("_village")
		var origin_foot := Vector2(actor.call("navigation_foot_position"))
		var placed := false
		for offset in [Vector2(92, 0), Vector2(-92, 0), Vector2(0, 92), Vector2(0, -92)]:
			if bool(nav.call("valid_foot", nav.to_local(origin_foot + offset))):
				player.global_position = origin_foot + offset - Vector2(0, 28)
				placed = true
				break
		assert(placed)
	else:
		assert(maps._enter_shop("general_store"))
		_place_cece()
	assert(await _wait_until(_in_scene, 28.0))
	assert(_panel().get("_event")["id"] == "cece_small_dream_4")
	await _read_and_choose(0)
	assert(NPCManager.state("cece").get("relationship_events", {}).has("cece_small_dream_4"))
	assert(int(NPCManager.state("cece")["friendship"]) == 1035)
	assert(Saves.save_current() == OK)
	print("OK: evento 4, escolha e save sintético; ambos completos")
	farm.queue_free()
	await get_tree().process_frame
	Saves.current = {}
	Saves.world_changed.emit()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit()
