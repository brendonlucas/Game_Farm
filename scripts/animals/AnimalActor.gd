extends CharacterBody2D
## Representação física do animal; não modifica atributos ou produção.
const DB = preload("res://scripts/animals/AnimalDatabase.gd")
const CHICKEN = preload("res://assets/sprites/animals/chicken.png")
const CHICK = preload("res://assets/sprites/animals/chick.png")
const COW = preload("res://assets/sprites/animals/cow.png")
const CALF = preload("res://assets/sprites/animals/calf.png")
const SEASONS = preload("res://scripts/world/SeasonRules.gd")
var animal_id: String
var species: String
var adult: bool = false
var home_position: Vector2
var site_anchor: Vector2
var home_room: Node2D
var in_home := false
var zone_key := ""
var habitat: Node2D
var clock: Node
var player: Node2D
var sprite: Sprite2D
var status: Label
var _heart: Label
var _heart_tween: Tween
var state: String = "idle"
var direction: int = 0 # frente, esquerda, direita, costas
var remaining: float = 0.0
var walk_time: float = 0.0
var idle_time: float = 0.0
var target: Vector2
var rng := RandomNumberGenerator.new()
var radius: float = 8.0
var speed: float = 28.0

func setup(data: Dictionary, field: Node2D, time: Node, owner_player: Node2D, point: Vector2) -> void:
	animal_id = str(data["id"])
	species = str(data["species"])
	habitat = field
	clock = time
	player = owner_player
	home_position = point
	target = point
	rng.seed = hash(animal_id)
	collision_layer = 0 # não bloqueia o jogador; ainda respeita obstáculos sólidos
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	sprite = Sprite2D.new()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.hframes = 6
	sprite.vframes = 4
	sprite.scale = Vector2.ONE # frames de 64 px; mesma área visual do ator
	sprite.position = Vector2(0, -24)
	add_child(sprite)
	var shape_node := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape_node.shape = shape
	add_child(shape_node)
	status = Label.new()
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status.add_theme_font_size_override("font_size", 9)
	status.add_theme_color_override("font_color", Color("fff1ce"))
	status.add_theme_color_override("font_outline_color", Color("493627"))
	status.add_theme_constant_override("outline_size", 3)
	status.position = Vector2(-8, -52)
	status.hide()
	add_child(status)
	_heart = Label.new()
	_heart.text = "♥"
	_heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_heart.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_heart.add_theme_font_size_override("font_size", 16)
	_heart.add_theme_color_override("font_color", Color("#ff819a"))
	_heart.add_theme_color_override("font_outline_color", Color("#743645"))
	_heart.add_theme_constant_override("outline_size", 3)
	_heart.size = Vector2(28, 24)
	_heart.position = Vector2(-14, -62)
	_heart.z_index = 1
	_heart.hide()
	add_child(_heart)
	refresh(data)
	remaining = rng.randf_range(0.6, 2.5)
	add_to_group("farm_animals")

# O mesmo ator pode trocar de ambiente; não cria outro registro nem modifica o save.
func relocate(point: Vector2, anchor: Vector2, room: Node2D, zone: String) -> void:
	global_position = point
	home_position = point
	site_anchor = anchor
	home_room = room
	in_home = is_instance_valid(room)
	zone_key = zone
	show()
	target = point
	_idle()
	status.hide()
	_clear_pet_feedback()

func refresh(data: Dictionary) -> void:
	var mature := DB.is_adult(species, data)
	if sprite.texture != null and mature == adult: return
	adult = mature
	sprite.texture = (COW if adult else CALF) if species == "cow" else (CHICKEN if adult else CHICK)
	radius = (13.0 if adult else 9.0) if species == "cow" else (8.0 if adult else 5.0)
	speed = 23.0 if species == "cow" else 32.0
	var collision := get_child(1) as CollisionShape2D
	(collision.shape as CircleShape2D).radius = radius
	sprite.frame = direction * 6

func _physics_process(delta: float) -> void:
	if not is_instance_valid(clock) or not is_instance_valid(habitat): return
	if in_home and (not is_instance_valid(home_room) or home_room.is_queued_for_deletion()):
		hide()
		return
	if bool(clock.call("is_clock_stopped")):
		velocity = Vector2.ZERO
		return
	var minute := int(clock.get("minute_of_day"))
	var periods := SEASONS.light_periods(int(clock.get("season_index")))
	var sleeping := minute < int(periods[0]) or minute >= int(periods[3])
	var sheltered := not in_home and str(clock.get("weather")) in ["Chuva", "Tempestade", "Neve"]
	if sleeping or sheltered:
		state = "sleep" if sleeping else "rest"
		velocity = Vector2.ZERO
		sprite.frame = direction * 6
		status.text = "Zz"
		status.visible = sleeping
		remaining = 0.0
		return
	status.hide()
	if state == "sleep" or state == "rest":
		state = "idle"
		remaining = rng.randf_range(0.5, 1.4)
	remaining -= delta
	idle_time += delta
	if state != "walk": sprite.frame = direction * 6 + int(idle_time * 1.6) % 2
	if state == "walk":
		var displacement := target - global_position
		if remaining <= 0.0 or displacement.length() < 3.0:
			_idle()
			return
		var movement := displacement.normalized() * minf(speed * delta, displacement.length())
		if not bool(habitat.call("can_step", self, global_position + movement, radius)):
			_idle()
			return
		_face(movement)
		var hit := move_and_collide(movement)
		if hit != null:
			_idle()
			return
		walk_time += delta
		sprite.frame = direction * 6 + 2 + int(walk_time * 8.0) % 4
		return
	# Um animal parado olha para o jogador próximo, sem bloquear sua passagem.
	if is_instance_valid(player) and global_position.distance_to(player.global_position + Vector2(0, 28)) < 42.0:
		_face(player.global_position + Vector2(0, 28) - global_position)
		sprite.frame = direction * 6 + int(idle_time * 1.6) % 2
		return
	if state == "graze":
		sprite.frame = direction * 6 + int(idle_time * 3.0) % 2
	if remaining > 0.0: return
	if rng.randf() < 0.30:
		state = "graze"
		remaining = rng.randf_range(1.0, 2.2)
		return
	for attempt in range(8):
		var candidate := home_position + Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(10.0, 75.0)
		if not bool(habitat.call("can_step", self, candidate, radius)): continue
		if candidate.distance_to(global_position) < 12.0: continue
		target = candidate
		state = "walk"
		remaining = 6.0
		walk_time = 0.0
		return
	_idle()

func _idle() -> void:
	state = "idle"
	velocity = Vector2.ZERO
	remaining = rng.randf_range(0.8, 3.0)
	sprite.frame = direction * 6

func _face(vector: Vector2) -> void:
	if vector.length_squared() < 0.01: return
	if absf(vector.x) > absf(vector.y): direction = 2 if vector.x > 0.0 else 1
	else: direction = 0 if vector.y > 0.0 else 3

func _clear_pet_feedback() -> void:
	if _heart_tween != null and _heart_tween.is_valid(): _heart_tween.kill()
	if is_instance_valid(_heart): _heart.hide()

func show_pet_feedback() -> void:
	if not is_instance_valid(_heart): return
	_clear_pet_feedback()
	_heart.position = Vector2(-14, -62)
	_heart.modulate.a = 1.0
	_heart.show()
	_heart_tween = create_tween().set_parallel(true)
	_heart_tween.tween_property(_heart, "position:y", -76.0, 0.9)
	_heart_tween.tween_property(_heart, "modulate:a", 0.0, 0.35).set_delay(0.55)
	_heart_tween.chain().tween_callback(_heart.hide)
