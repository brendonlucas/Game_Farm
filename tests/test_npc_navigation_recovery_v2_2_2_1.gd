extends SceneTree
## Regressão: obstáculo inserido depois do planejamento e origem em célula conservadora.
const ACTOR = preload("res://scenes/npcs/npc_actor.tscn")
const POINT = preload("res://scenes/npcs/markers/npc_activity.tscn")
const AREA = preload("res://scenes/npcs/markers/npc_navigation_area.tscn")
const MAPS = preload("res://scripts/maps/MapManager.gd")
const INTERACTION = preload("res://scripts/npcs/NPCDialogueInteraction.gd")
const CONTROLLER = preload("res://scripts/npcs/NPCController.gd")
const NAV = preload("res://scripts/npcs/NPCNavigationArea.gd")

func _initialize() -> void:
	_run.call_deferred()

func _point(world: Node2D, id: String, pos: Vector2) -> Marker2D:
	var marker := POINT.instantiate() as Marker2D
	marker.set("map_id", "farm")
	marker.set("point_id", id)
	marker.position = pos
	world.add_child(marker)
	return marker

func _run() -> void:
	var previous: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_custom_nav_test"}
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(false)
	var before := NPCManager.state("cece")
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
	area.agent_radius = 8.0
	world.add_child(area)
	var destination := _point(world, "flowers", Vector2(272, 120))
	destination.set("facing", "up")
	var wall := StaticBody2D.new()
	wall.position = Vector2(160, 120)
	var wall_collision := CollisionShape2D.new()
	var wall_shape := RectangleShape2D.new()
	wall_shape.size = Vector2(24, 100)
	wall_collision.shape = wall_shape
	wall.add_child(wall_collision)
	var actor := ACTOR.instantiate() as CONTROLLER
	actor.npc_id = "cece"
	actor.use_scene_spawn = true
	actor.show_debug_marker = true
	actor.walk_speed = 180.0
	actor.position = Vector2(48, 108)
	var feet := CollisionShape2D.new()
	feet.name = "CollisionShape2D"
	feet.position = Vector2(0, 12)
	var shape := CircleShape2D.new()
	shape.radius = 6.0
	feet.shape = shape
	actor.add_child(feet)
	world.add_child(actor)
	await process_frame
	await physics_frame
	assert(actor.is_manual_placement() and actor.is_visible_in_tree())
	assert(actor.navigation_foot_position() == Vector2(48, 120))
	assert(NPCManager.active_actor("cece") == null)
	assert(not actor.walk_manual_to_point("missing"))
	assert(actor.navigation_status == "missing_or_duplicate_point")
	var duplicate := _point(world, "flowers", Vector2(288, 120))
	assert(not actor.walk_manual_to_point("flowers"))
	duplicate.free()
	area.agent_radius = 4.0
	assert(not actor.walk_manual_to_point("flowers"))
	assert(actor.navigation_status == "agent_radius_too_small")
	area.agent_radius = 8.0
	assert(actor.walk_manual_to_point("flowers"))
	# Deixa o NPC planejar antes de inserir a parede, sem invalidar a grade.
	for i in range(8): await physics_frame
	assert(actor.is_walking())
	world.add_child(wall)
	var detour := false
	for i in range(900):
		await physics_frame
		var pos := actor.navigation_foot_position()
		if absf(pos.y - 120.0) > 55.0: detour = true
		if not actor.is_walking(): break
	assert(not actor.is_walking() and actor.navigation_status == "arrived")
	assert(detour)
	assert(actor.navigation_foot_position().distance_to(destination.global_position) < 0.2)
	assert(actor.global_position.distance_to(Vector2(272, 108)) < 0.2)
	assert(actor.visual.facing == "up")
	assert(NPCManager.state("cece") == before)
	# O pé está livre (9 px até a parede, raio físico 6), mas a célula
	# que o contém é conservadoramente sólida. A rota deve sair sem teleporte.
	actor.global_position = Vector2(139, 108)
	await physics_frame
	assert(actor.walk_manual_to_point("flowers"))
	for i in range(900):
		await physics_frame
		if not actor.is_walking(): break
	assert(actor.navigation_status == "arrived")
	assert(actor.navigation_foot_position().distance_to(destination.global_position) < 0.2)
	assert(NPCManager.state("cece") == before)
	# A interação continua disponível após caminhar no mapa físico.
	var player := CharacterBody2D.new()
	world.add_child(player)
	player.position = Vector2(295, 120)
	await physics_frame
	assert(INTERACTION.nearest(player, player.global_position, "farm") == actor)
	world.free()
	Saves.current = previous
	Saves.world_changed.emit()
	print("NPC V2.2.2.1: recuperação de navegação OK")
	quit()
