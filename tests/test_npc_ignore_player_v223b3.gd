extends SceneTree
## Regressão: o jogador não altera a grade nem impede o movimento físico.
const NAV = preload("res://scripts/npcs/NPCNavigationArea.gd")
const ACTOR = preload("res://scripts/npcs/NPCController.gd")

func _initialize() -> void:
	_run.call_deferred()

func _shape(body: Node2D, dimensions: Vector2) -> void:
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = dimensions
	collision.shape = rect
	body.add_child(collision)

func _run() -> void:
	var world := Node2D.new()
	root.add_child(world)
	var nav := NAV.new()
	nav.bounds = Rect2(0, 0, 320, 80)
	nav.cell_size = 8
	nav.agent_radius = 8.0
	world.add_child(nav)
	var actor := ACTOR.new()
	actor.preview_only = true
	actor.position = Vector2(44, 36)
	_shape(actor, Vector2(8, 8))
	world.add_child(actor)
	await physics_frame
	var start := Vector2(44, 36)
	var goal := Vector2(276, 36)
	var baseline := nav.route(start, goal, actor)
	assert(not baseline.is_empty())
	var player := CharacterBody2D.new()
	player.position = Vector2(156, 36)
	player.add_to_group(NAV.PLAYER_GROUP)
	# Corpo propositalmente grande: bloquearia todo o corredor sem a exceção.
	_shape(player, Vector2(16, 80))
	world.add_child(player)
	await physics_frame
	nav.invalidate()
	var with_player := nav.route(start, goal, actor)
	assert(with_player == baseline)
	assert(nav.segment_clear(actor, start, goal))
	assert(actor.get_collision_exceptions().has(player))
	assert(actor.move_and_collide(goal - start) == null)
	assert(actor.global_position.distance_to(goal) < 0.1)
	actor.restore_travel_position(player.position, "down")
	assert(actor.global_position.distance_to(player.position) < 0.1)
	# Um corpo comum na mesma camada continua bloqueando fisicamente e na grade.
	actor.global_position = start
	var wall := StaticBody2D.new()
	wall.position = Vector2(220, 36)
	_shape(wall, Vector2(16, 80))
	world.add_child(wall)
	await physics_frame
	nav.invalidate()
	assert(not nav.segment_clear(actor, start, goal))
	assert(nav.route(start, goal, actor).is_empty())
	assert(actor.move_and_collide(goal - start) != null)
	world.free()
	print("NPC V2.2.3B.3: jogador ignorado, cenário preservado")
	quit()
