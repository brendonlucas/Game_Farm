extends Node
## Uma instância por mundo; companheiros não ocupam vagas nas instalações.
const AUDIO = preload("res://scripts/audio/AnimalAudio.gd")
const DATA = preload("res://scripts/animals/CompanionProgress.gd")
const DOG = preload("res://assets/sprites/animals/companion_dog.png")
const HORSE = preload("res://assets/sprites/animals/companion_horse.png")
const FOOT := Vector2(0, 28)
const REACH := 30.0
var player: CharacterBody2D
var world: Node2D
var rider: AnimatedSprite2D
var rider_offset: Vector2
var horse_art: Sprite2D
var actors: Dictionary = {}
var directions: Dictionary = {"dog": 0, "horse": 0}
var mounted := false
var prompt: Label
var timer := 0.0
var gait := 0.0
var world_id := ""

func setup(owner_player: CharacterBody2D) -> void:
	player = owner_player
	world = player.get_parent() as Node2D
	rider = player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	world_id = str(Saves.current.get("id", ""))
	var layer := CanvasLayer.new()
	layer.layer = 6
	add_child(layer)
	prompt = Label.new()
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 15)
	prompt.add_theme_color_override("font_color", Color("#ffe7bc"))
	prompt.add_theme_color_override("font_outline_color", Color("#302015"))
	prompt.add_theme_constant_override("outline_size", 5)
	layer.add_child(prompt)
	prompt.hide()

func _exit_tree() -> void:
	for actor in actors.values():
		if is_instance_valid(actor): actor.queue_free()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED and is_instance_valid(prompt): prompt.hide()

func _outside() -> bool:
	return get_tree().get_first_node_in_group("interior_active") == null and get_tree().get_first_node_in_group("village_active") == null and get_tree().get_first_node_in_group("map_transition_active") == null

func _clear_controls() -> bool:
	if not _outside() or get_tree().paused or get_tree().get_first_node_in_group("building_placement_active") != null: return false
	var ui := get_tree().get_first_node_in_group("player_inventory_ui")
	if not is_instance_valid(ui) or bool(ui.get("inventory_visible")) or bool(ui.get("dragging")): return false
	return not bool(player.get_node("ToolController").call("is_busy"))

func _free_at(point: Vector2, radius: float) -> bool:
	var field := get_tree().get_first_node_in_group("animal_field")
	if not is_instance_valid(field) or not bool(field.call("can_walk", point, radius)): return false
	var shape := CircleShape2D.new()
	shape.radius = radius
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, point)
	query.collision_mask = 1
	query.exclude = [player.get_rid()]
	return world.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()

func _near_spawn(kind: String) -> Vector2:
	var foot := player.to_global(FOOT)
	var radius := 10.0 if kind == "horse" else 6.0
	for ring in [32.0, 48.0, 64.0, 96.0]:
		for i in range(8):
			var point := foot + Vector2.from_angle(float(i) * TAU / 8.0) * float(ring)
			if _free_at(point, radius):
				var other := actors.get("horse" if kind == "dog" else "dog") as Node2D
				if not is_instance_valid(other) or other.global_position.distance_to(point) > 24.0: return point
	return Vector2(INF, INF)

func _spawn(kind: String) -> void:
	if DATA.record(kind).is_empty() or actors.has(kind) or not _outside(): return
	var point := DATA.position_for(kind)
	var radius := 10.0 if kind == "horse" else 6.0
	if not point.is_finite() or not _free_at(point, radius): point = _near_spawn(kind)
	if not point.is_finite(): return
	var actor := CharacterBody2D.new()
	actor.name = "Companion_" + kind
	actor.collision_layer = 0
	actor.collision_mask = 1
	actor.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = radius
	collision.shape = shape
	actor.add_child(collision)
	var art := Sprite2D.new()
	art.name = "Art"
	art.texture = HORSE if kind == "horse" else DOG
	art.hframes = 6
	art.vframes = 4
	art.frame = 0
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Quadros de 64 (cachorro) e 96 px (cavalo), sem ampliação artificial.
	# A base visível fica quatro pixels acima do limite de cada quadro.
	art.scale = Vector2.ONE
	art.offset = Vector2(0, -44 if kind == "horse" else -28)
	actor.add_child(art)
	world.add_child(actor)
	actor.add_to_group("farm_companion_audio")
	actor.set_meta("companion_kind", kind)
	actor.global_position = point
	actors[kind] = actor
	if kind == "horse": horse_art = art
	DATA.store_position(kind, point)

func _animate(kind: String, movement: Vector2, moving: bool) -> void:
	var actor := actors.get(kind) as Node2D
	if not is_instance_valid(actor): return
	if movement.length_squared() > 0.01:
		if absf(movement.x) > absf(movement.y): directions[kind] = 2 if movement.x > 0 else 1
		else: directions[kind] = 0 if movement.y > 0 else 3
	var art: Sprite2D = horse_art if kind == "horse" else actor.get_node("Art") as Sprite2D
	if not is_instance_valid(art): return
	art.frame = int(directions[kind]) * 6 + (2 + int(gait * 8.0) % 4 if moving else int(gait * 1.6) % 2)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player) or world_id.is_empty() or world_id != str(Saves.current.get("id", "")): return
	timer += delta
	gait = fmod(gait + delta, 1000.0)
	if timer >= 0.4:
		timer = 0.0
		for kind in DATA.KINDS: _spawn(kind)
	if not _outside():
		prompt.hide()
		return
	var foot := player.to_global(FOOT)
	var horse := actors.get("horse") as CharacterBody2D
	if mounted and is_instance_valid(horse):
		horse.global_position = foot
		DATA.store_position("horse", foot)
		var facing: Vector2 = player.call("get_facing_direction")
		_animate("horse", facing, player.get_real_velocity().length_squared() > 1.0)
	elif is_instance_valid(horse):
		_animate("horse", Vector2.ZERO, false)
	var dog := actors.get("dog") as CharacterBody2D
	if is_instance_valid(dog):
		var record := DATA.record("dog")
		var movement := Vector2.ZERO
		var distance := dog.global_position.distance_to(foot)
		if bool(record.get("follow", true)) and distance > 30.0:
			if distance > 260.0:
				var candidate := _near_spawn("dog")
				if candidate.is_finite(): dog.global_position = candidate
			else:
				movement = (foot - dog.global_position).normalized() * minf(175.0 if mounted else 115.0, (distance - 27.0) * 5.0) * delta
				var field := get_tree().get_first_node_in_group("animal_field")
				var attempts: Array[Vector2] = [movement, Vector2(movement.x, 0), Vector2(0, movement.y)]
				movement = Vector2.ZERO
				if is_instance_valid(field):
					for attempt in attempts:
						if attempt.length_squared() > 0.0 and bool(field.call("can_walk", dog.global_position + attempt, 6.0)) and not dog.test_move(dog.global_transform, attempt):
							dog.move_and_collide(attempt)
							movement = attempt
							break
						movement = Vector2.ZERO
		_animate("dog", movement, not movement.is_zero_approx())
		DATA.store_position("dog", dog.global_position)
	_update_prompt()

func _door_or_bed() -> bool:
	var maps := get_tree().get_first_node_in_group("map_manager")
	if is_instance_valid(maps) and bool(maps.call("has_nearby_entrance")): return true
	for candidate in get_tree().get_nodes_in_group("sleep_beds"):
		var bed := candidate as Node2D
		if is_instance_valid(bed) and player.to_global(FOOT).distance_to(bed.global_position) <= float(bed.get("interaction_radius")): return true
	return false

func _nearest() -> String:
	var best := REACH
	var result := ""
	for kind in DATA.KINDS:
		var actor := actors.get(kind) as Node2D
		if not is_instance_valid(actor): continue
		var distance := player.to_global(FOOT).distance_to(actor.global_position)
		if distance <= best:
			best = distance
			result = kind
	return result

func _update_prompt() -> void:
	if not _clear_controls() or (not mounted and _door_or_bed()):
		prompt.hide()
		return
	var kind := "horse" if mounted else _nearest()
	if kind.is_empty():
		prompt.hide()
		return
	var key := OS.get_keycode_string(int(Settings.values.get("interact", KEY_F)))
	var text := "Desmontar" if mounted else ("Montar" if kind == "horse" else "Carinho • Shift: seguir/esperar")
	prompt.text = "[%s] %s" % [key, text]
	prompt.size = Vector2(300, 24)
	prompt.position = (player.get_global_transform_with_canvas().origin - Vector2(150, 62)).clamp(Vector2.ZERO, (get_viewport().get_visible_rect().size - prompt.size).max(Vector2.ZERO))
	prompt.show()

func _input(event: InputEvent) -> void:
	if not is_instance_valid(player) or not event is InputEventKey or not event.pressed or event.echo or not event.is_action_pressed("interact") or not _clear_controls(): return
	if mounted:
		dismount()
	elif _door_or_bed(): return
	else:
		var kind := _nearest()
		if kind.is_empty(): return
		if kind == "horse":
			if not mount(): return
		else:
			var record := DATA.record("dog")
			var message := "Já recebeu carinho hoje."
			if event.shift_pressed:
				record["follow"] = not bool(record.get("follow", true))
				message = "Vai seguir você." if bool(record["follow"]) else "Vai esperar aqui."
			else:
				var clock := get_tree().get_first_node_in_group("world_time_system")
				if is_instance_valid(clock) and DATA.pet("dog", int(clock.call("absolute_day"))):
					message = "♥ +5 amizade"
					var dog := actors.get("dog") as Node2D
					if is_instance_valid(dog): AUDIO.play(self, "animal_pet", dog.global_position)
			player.get_node("ToolController").call("_say", message, true)
	get_viewport().set_input_as_handled()

func mount() -> bool:
	var horse := actors.get("horse") as Node2D
	if mounted or not _clear_controls() or not is_instance_valid(horse) or player.to_global(FOOT).distance_to(horse.global_position) > REACH: return false
	mounted = true
	player.add_to_group("mounted_player")
	horse.global_position = player.to_global(FOOT)
	DATA.store_position("horse", horse.global_position)
	# O desenho do cavalo acompanha os pés; o jogador fica acima da sela.
	rider_offset = rider.offset
	rider.offset -= Vector2(0, 16)
	if is_instance_valid(horse_art):
		horse_art.reparent(player, false)
		horse_art.position = FOOT
		player.move_child(horse_art, 0)
	AUDIO.play(self, "animal_mount", horse.global_position)
	return true

func dismount() -> void:
	if not mounted: return
	mounted = false
	player.remove_from_group("mounted_player")
	rider.offset = rider_offset
	var horse := actors.get("horse") as Node2D
	if is_instance_valid(horse):
		if is_instance_valid(horse_art):
			horse_art.reparent(horse, false)
			horse_art.position = Vector2.ZERO
		var point := _near_spawn("horse")
		if point.is_finite(): horse.global_position = point
		DATA.store_position("horse", horse.global_position)
		AUDIO.play(self, "animal_mount", horse.global_position)

func speed_multiplier() -> float:
	return DATA.RIDE_MULTIPLIER if mounted else 1.0
