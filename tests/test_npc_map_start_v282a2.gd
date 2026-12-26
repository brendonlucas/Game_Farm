extends Node
## Executar em ambiente de testes, com user:// isolado:
## godot --headless --path . res://tests/test_npc_map_start_v282a2.tscn
const PANEL = preload("res://scripts/npcs/NPCDialoguePanel.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")

func _ready() -> void:
	_run.call_deferred()

func _run() -> void:
	# Usa uma partida sintética e um diretório próprio de teste.
	Saves.storage_dir = "user://tests/v282a2_" + str(Time.get_ticks_usec())
	assert(Saves.create_world({"name": "Hotfix", "farm": "Teste", "character_id": "male"}) == OK)
	var farm := (load(Saves.DEFAULT_MAP) as PackedScene).instantiate()
	add_child(farm)
	await get_tree().create_timer(1.0).timeout
	var maps := get_tree().get_first_node_in_group("map_manager")
	assert(is_instance_valid(maps))
	assert(maps.current_map_id() == "farm")
	assert(is_instance_valid(get_tree().get_first_node_in_group("npc_event_director")))
	var ctx_from_clock := PANEL.context(maps.get("_clock"))
	assert(SCHEDULE.valid_context(ctx_from_clock))
	assert(maps._can_transition())
	maps._check_location_events()
	assert(maps._enter_region("village"))
	await get_tree().create_timer(1.0).timeout
	assert(maps.current_map_id() == "village")
	maps._check_location_events()
	print("OK: mapa inicial, contexto, diretor, gatilhos e vila")

	NPCManager.set_schedules_enabled(false)
	assert(NPCManager.debug_adjust_friendship("cece", 500))
	assert(int(NPCManager.state("cece")["friendship"]) == 500)
	assert(not NPCManager.debug_adjust_friendship("cece", 5001))
	assert(not NPCManager.debug_adjust_friendship("unknown_npc", 500))
	var ctx := {"absolute_day": 2, "minute": 660, "season": "Primavera", "weather": "Ensolarado", "player_map": "general_store"}
	assert(NPCManager.relationship_event_offers("cece", ctx).size() == 1)
	var first := NPCManager.relationship_event_by_id("cece", ctx, "cece_flowers_store_2")
	assert(not first.is_empty())
	var panel := PANEL.new()
	add_child(panel)
	assert(panel.open_dialogue("cece", ctx))
	assert(panel.get("_event")["id"] == "cece_flowers_store_2")
	panel.close(false)
	await get_tree().create_timer(0.3).timeout
	assert(not NPCManager.begin_relationship_event("cece", ctx, "cece_flowers_store_2").is_empty())
	assert(NPCManager.cancel_relationship_event("cece", "cece_flowers_store_2"))
	assert(NPCManager.relationship_event_session().is_empty())
	assert(not NPCManager.begin_relationship_event("cece", ctx, "cece_flowers_store_2").is_empty())
	assert(NPCManager.finish_relationship_event("cece", ctx, "cece_flowers_store_2", "encourage_beauty"))
	assert(NPCManager.relationship_event_by_id("cece", ctx, "cece_flowers_store_2").is_empty())
	assert(NPCManager.debug_adjust_friendship("cece", 475))
	assert(not NPCManager.relationship_event_by_id("cece", ctx, "cece_small_dream_4").is_empty())
	assert(NPCManager.relationship_event_session().is_empty())
	assert(Saves.save_current() == OK)
	print("OK: diálogo, F9 (API), eventos de 2/4 corações, reserva/cancelamento/conclusão e save sintético")
	farm.queue_free()
	await get_tree().process_frame
	get_tree().quit(0)
