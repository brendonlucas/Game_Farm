extends SceneTree
## Godot --headless --path . --script res://tests/test_npc_resume_walk_v2_2_2_3.gd
const ACTOR = preload("res://scenes/npcs/npc_actor.tscn")
const POINT = preload("res://scenes/npcs/markers/npc_activity.tscn")
const AREA = preload("res://scenes/npcs/markers/npc_navigation_area.tscn")
const MAPS = preload("res://scripts/maps/MapManager.gd")
const PANEL = preload("res://scripts/npcs/NPCDialoguePanel.gd")
const CONTROLLER = preload("res://scripts/npcs/NPCController.gd")
const NAV = preload("res://scripts/npcs/NPCNavigationArea.gd")
const INTERACTION = preload("res://scripts/npcs/NPCDialogueInteraction.gd")
const CTX := {"minute": 600, "absolute_day": 1, "season": "Primavera", "weather": "Ensolarado"}

func _initialize() -> void:
	_run.call_deferred()

func _open(actor: CONTROLLER) -> CanvasLayer:
	var panel := PANEL.new()
	root.add_child(panel)
	assert(panel.open_dialogue("cece", CTX, null, Callable(), actor))
	INTERACTION.face_player(actor, actor.navigation_foot_position() + Vector2.LEFT * 20.0)
	assert(actor.is_interaction_suspended() and not paused)
	assert(not actor.is_physics_processing() and not actor.visual.moving)
	return panel

func _run() -> void:
	var previous: Dictionary = Saves.current.duplicate(true)
	var previous_style: int = int(Settings.values.get("npc_interaction_style", 0))
	var previous_auto: bool = bool(Settings.values.get("dialogue_auto", false))
	var previous_schedules: bool = NPCManager.schedules_enabled
	Saves.current = {"id": "npc_resume_walk_test"}
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(false)
	Settings.values["npc_interaction_style"] = 0
	Settings.values["dialogue_auto"] = false
	var world := Node2D.new()
	root.add_child(world)
	var maps := MAPS.new()
	world.add_child(maps)
	maps.set("_world", world)
	maps.add_to_group("map_manager")
	var area := AREA.instantiate() as NAV
	area.map_id = "farm"
	area.bounds = Rect2(0, 0, 320, 240)
	area.cell_size = 8
	area.agent_radius = 12.0
	world.add_child(area)
	var marker := POINT.instantiate() as Marker2D
	marker.set("map_id", "farm")
	marker.set("point_id", "flowers")
	marker.set("facing", "up")
	marker.position = Vector2(280, 120)
	world.add_child(marker)
	var actor := ACTOR.instantiate() as CONTROLLER
	actor.npc_id = "cece"
	actor.use_scene_spawn = true
	actor.show_debug_marker = true
	actor.walk_speed = 100.0
	actor.position = Vector2(40, 120)
	var feet := CollisionShape2D.new()
	feet.name = "CollisionShape2D"
	var shape := CircleShape2D.new()
	shape.radius = 8.0
	feet.shape = shape
	actor.add_child(feet)
	world.add_child(actor)
	await process_frame
	await physics_frame
	assert(actor.walk_manual_to_point("flowers"))
	for i in range(8): await physics_frame
	assert(actor.is_walking())
	var before := actor.navigation_foot_position()
	var panel := _open(actor)
	assert(actor.pending_point() == "flowers")
	for i in range(15): await physics_frame
	assert(actor.navigation_foot_position().is_equal_approx(before))
	panel.call("_begin_conversation")
	for i in range(15): await physics_frame
	assert(actor.is_interaction_suspended() and actor.pending_point() == "flowers")
	assert(actor.navigation_foot_position().is_equal_approx(before))
	# Fechar sem terminar a conversa (mesmo caminho usado pelo ESC).
	panel.call("close", false)
	await create_timer(0.3).timeout
	assert(not actor.is_interaction_suspended() and actor.pending_point() == "flowers")
	assert(actor.is_physics_processing())
	for i in range(8): await physics_frame
	assert(actor.navigation_foot_position().distance_to(before) > 0.2)
	# Interface clássica, conversa concluída e notificação de amizade.
	Settings.values["npc_interaction_style"] = 1
	panel = _open(actor)
	before = actor.navigation_foot_position()
	for i in range(15): await physics_frame
	assert(actor.navigation_foot_position().is_equal_approx(before))
	for i in range(40): panel.call("advance")
	await create_timer(0.3).timeout
	assert(NPCManager.state("cece")["met"])
	assert(not actor.is_interaction_suspended() and actor.pending_point() == "flowers")
	# Destruição inesperada da interface libera a suspensão.
	panel = _open(actor)
	panel.free()
	assert(not actor.is_interaction_suspended() and actor.pending_point() == "flowers")
	for i in range(600):
		await physics_frame
		if not actor.is_walking(): break
	assert(actor.navigation_status == "arrived")
	assert(actor.navigation_foot_position().distance_to(marker.global_position) < 0.2)
	assert(actor.visual.facing == "up")
	assert(NPCManager.state("cece")["point"] != "flowers")
	# Interagir com NPC parado não cria uma caminhada nova.
	panel = _open(actor)
	panel.free()
	assert(not actor.is_walking() and not actor.is_physics_processing())
	# Cancelamento real (ex.: troca de mundo) não ressuscita um destino antigo.
	actor.position = Vector2(40, 120)
	assert(actor.walk_manual_to_point("flowers"))
	panel = _open(actor)
	actor.cancel_walk()
	panel.free()
	assert(not actor.is_walking() and not actor.is_physics_processing())
	world.free()
	Settings.values["npc_interaction_style"] = previous_style
	Settings.values["dialogue_auto"] = previous_auto
	Saves.current = previous
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(previous_schedules)
	print("NPC V2.2.2.3: suspensão e retomada OK")
	quit()
