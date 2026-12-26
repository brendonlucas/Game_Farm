extends Node2D
## Instanciar somente em mapas externos onde se deseja borboletas.
@export var maximum: int = 5
@export_range(6.0, 32.0, 1.0) var butterfly_size: float = 14.0
@export var flight_radius: float = 38.0
@export var ground_path: NodePath = NodePath("../Ground")
var _clock: Node
var _ground: Node2D
var _rng := RandomNumberGenerator.new()
var _insects: Array[Butterfly] = []
var _spawn_delay: float = 0.0
var _target: int = -1

class Butterfly extends Node2D:
	var anchor: Vector2
	var destination: Vector2
	const SHEET = preload("res://assets/sprites/ambient/butterflies/butterflies.png")
	var color_row: int = 0
	var display_size: float = 14.0
	var flap_rate: float = 10.0
	var frame_clock: float = 0.0
	var phase: float = 0.0
	var life: float = 0.0
	var alpha: float = 0.0
	var retiring: bool = false
	var speed: float = 12.0
	var pause_left: float = 0.0
	var next_turn: float = 0.0
	var radius: float = 38.0
	var rng := RandomNumberGenerator.new()
	func _process(delta: float) -> void:
		life -= delta
		if life <= 0.0:
			retiring = true
		alpha = move_toward(alpha, 0.0 if retiring else 1.0, delta / 1.2)
		if retiring and alpha <= 0.0:
			queue_free()
			return
		phase += delta * (3.0 if pause_left > 0.0 else 15.0)
		frame_clock += delta * (2.0 if pause_left > 0.0 else flap_rate)
		next_turn -= delta
		if pause_left > 0.0:
			pause_left -= delta
		elif next_turn <= 0.0 or global_position.distance_to(destination) < 3.0:
			destination = anchor + Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(8.0, radius)
			next_turn = rng.randf_range(1.8, 4.5)
			if rng.randf() < 0.18:
				pause_left = rng.randf_range(0.5, 1.8)
		else:
			global_position = global_position.move_toward(destination, speed * delta)
		queue_redraw()
	func _draw() -> void:
		var p := Vector2(0, roundf(sin(phase * 0.35) * 2.0))
		var frame: int = posmod(int(frame_clock), 4)
		var region := Rect2(Vector2(frame * 32, color_row * 32), Vector2(32, 32))
		var size := Vector2.ONE * display_size
		draw_texture_rect_region(SHEET, Rect2(p - size * 0.5, size), region, Color(1, 1, 1, alpha))

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_rng.randomize()
	_ground = get_node_or_null(ground_path) as Node2D
	z_index = 3
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta: float) -> void:
	if not is_instance_valid(_clock):
		_clock = get_tree().get_first_node_in_group("world_time_system")
	if not is_instance_valid(_clock):
		return
	var season: int = int(_clock.get("season_index"))
	var minute: int = posmod(int(_clock.get("minute_of_day")), 1440)
	var weather: String = str(_clock.get("weather"))
	var night: int = 1200 if season == 1 else (1110 if season == 2 else 1140)
	var allowed: bool = season < 3 and minute >= 360 and minute < night and weather not in ["Chuva", "Tempestade", "Neve"]
	var desired: int = mini(maximum, [4, 3, 2, 0][clampi(season, 0, 3)]) if allowed else 0
	_target = maxi(0, desired)
	for i in range(_insects.size()-1, -1, -1):
		if not is_instance_valid(_insects[i]):
			_insects.remove_at(i)
	var view := _world_view()
	var live: int = 0
	for b in _insects:
		if not view.grow(100.0).has_point(b.global_position) or not _has_ground(b.global_position):
			b.retiring = true
		if not b.retiring:
			if live >= _target:
				b.retiring = true
			else:
				live += 1
	_spawn_delay -= delta
	if live < _target and _insects.size() < maximum and _spawn_delay <= 0.0:
		_spawn_delay = _rng.randf_range(2.5, 5.0)
		_spawn(view)

func _world_view() -> Rect2:
	var screen: Rect2 = get_viewport_rect()
	var inv: Transform2D = get_canvas_transform().affine_inverse()
	var a: Vector2 = inv * screen.position
	var b: Vector2 = inv * screen.end
	return Rect2(a, b-a).abs()

func _has_ground(p: Vector2) -> bool:
	if not is_instance_valid(_ground):
		return false
	if _ground is TileMapLayer:
		var layer := _ground as TileMapLayer
		return layer.tile_set != null and layer.get_cell_source_id(layer.local_to_map(layer.to_local(p))) >= 0
	if _ground is TileMap:
		var map := _ground as TileMap
		if map.tile_set == null:
			return false
		var cell := map.local_to_map(map.to_local(p))
		for i in range(map.get_layers_count()):
			if map.get_cell_source_id(i, cell) >= 0:
				return true
	return false

func _spawn(view: Rect2) -> void:
	var area := view.grow(20.0)
	for i in range(24):
		var p := Vector2(_rng.randf_range(area.position.x, area.end.x), _rng.randf_range(area.position.y, area.end.y))
		if i < 16 and view.has_point(p):
			continue
		if not _has_ground(p):
			continue
		var close: bool = false
		for old in _insects:
			if old.global_position.distance_to(p) < 24.0:
				close = true
		if close:
			continue
		var b := Butterfly.new()
		b.rng.randomize()
		b.anchor = p
		b.destination = p
		b.radius = flight_radius
		b.life = _rng.randf_range(35.0, 75.0)
		b.speed = _rng.randf_range(9.0, 16.0)
		b.color_row = _rng.randi_range(0, 3)
		b.display_size = butterfly_size
		b.flap_rate = _rng.randf_range(8.0, 12.0)
		b.frame_clock = _rng.randf_range(0.0, 4.0)
		add_child(b)
		b.global_position = p
		_insects.append(b)
		return
