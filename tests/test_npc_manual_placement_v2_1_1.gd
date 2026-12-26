extends SceneTree
## Teste em memória, sem gravar save nem depender das sprites definitivas.
const ACTOR = preload("res://scenes/npcs/npc_actor.tscn")
const MAPS = preload("res://scripts/maps/MapManager.gd")
const INTERACTION = preload("res://scripts/npcs/NPCDialogueInteraction.gd")
const PANEL = preload("res://scripts/npcs/NPCDialoguePanel.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var previous: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_manual_placement_test"}
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(false)
	var world := Node2D.new()
	root.add_child(world)
	var maps := MAPS.new()
	world.add_child(maps)
	maps.set("_world", world)
	maps.add_to_group("map_manager")
	var player := CharacterBody2D.new()
	world.add_child(player)
	var actor := ACTOR.instantiate() as Node2D
	actor.set("npc_id", "cece")
	actor.set("use_scene_spawn", true)
	actor.set("show_debug_marker", true)
	actor.position = Vector2(200, 120)
	world.add_child(actor)
	player.position = Vector2(225, 120)
	await process_frame
	await physics_frame
	assert(actor.is_visible_in_tree())
	assert(actor.global_position == Vector2(200, 120))
	assert(NPCManager.state("cece")["map"] == "cece_house")
	assert(NPCManager.active_actor("cece") == null)
	assert(INTERACTION.nearest(player, player.global_position, "farm") == actor)
	assert(INTERACTION.nearest(player, player.global_position, "village") == null)
	player.position = Vector2(400, 120)
	await physics_frame
	assert(INTERACTION.nearest(player, player.global_position, "farm") == null)
	player.position = Vector2(225, 120)
	# Uma parede deve continuar bloqueando a interação.
	var wall := StaticBody2D.new()
	wall.position = Vector2(212, 120)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(4, 32)
	collision.shape = shape
	wall.add_child(collision)
	world.add_child(wall)
	await physics_frame
	await process_frame
	assert(INTERACTION.nearest(player, player.global_position, "farm") == null)
	wall.free()
	await physics_frame
	await process_frame
	assert(INTERACTION.nearest(player, player.global_position, "farm") == actor)
	var panel := PANEL.new()
	world.add_child(panel)
	var ctx := {"minute": 600, "absolute_day": 1, "season": "Primavera", "weather": "Ensolarado"}
	assert(panel.open_dialogue("cece", ctx, null, Callable(), actor))
	assert(not paused)
	assert(get_first_node_in_group("npc_interaction_active") == panel)
	panel.close(false)
	await create_timer(0.3, true).timeout
	assert(not paused)
	assert(get_first_node_in_group("npc_interaction_active") == null)
	NPCManager.mark_met("cece")
	assert(actor.global_position == Vector2(200, 120))
	assert(NPCManager.state("cece")["map"] == "cece_house")
	# Ativar agendas restaura o comportamento anterior.
	actor.set("follow_schedule", true)
	actor.call("force_refresh")
	assert(not bool(actor.call("is_manual_placement")))
	# O mapa físico passa a ser vila se a instância for filha da região ativa.
	var region := Node2D.new()
	world.add_child(region)
	maps.set("_village", region)
	maps.set("_region_id", "village")
	actor.reparent(region)
	assert(maps.npc_scene_map_id(actor) == "village")
	world.free()
	Saves.current = previous
	Saves.world_changed.emit()
	print("NPC manual placement V2.1.1: OK")
	quit()
