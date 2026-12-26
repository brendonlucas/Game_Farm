extends Node2D
## Efeito ambiental exclusivamente visual. Sem luzes dinâmicas, colisão ou save.
const SEASON_RULES = preload("res://scripts/world/SeasonRules.gd")
const MAX_FIREFLIES: int = 24
const BASE_COUNT: Array[int] = [12, 16, 8, 0]
const FADE_RATE: float = 0.65

class Firefly:
	var anchor: Vector2 = Vector2.ZERO
	var point: Vector2 = Vector2.ZERO
	var phase: float = 0.0
	var pace: float = 1.0
	var radius: Vector2 = Vector2(12.0, 8.0)
	var age: float = 0.0
	var life: float = 20.0
	var size: float = 1.0
	var warm: bool = false

@export var enabled: bool = true
@export_range(0.0, 2.0, 0.1) var density: float = 1.0
@export_range(0.0, 2.0, 0.05) var brightness: float = 1.0
@export_range(0.0, 2.0, 0.1) var speed: float = 1.0
var _target: float = 0.0
var _visibility: float = 0.0
var _season: int = 0
var _flies: Array[Firefly] = []
var _habitats: Array[Vector2] = []
var _rng := RandomNumberGenerator.new()
var _halo: Texture2D
var _water: Node2D
var _refresh_in: float = 0.0
var _spawn_in: float = 0.0
var _last_view: Rect2 = Rect2()

func _ready() -> void:
	top_level = true
	global_transform = Transform2D.IDENTITY
	z_as_relative = false
	z_index = 91 # Sobre sombras de nuvem, sob a precipitação (100).
	process_mode = Node.PROCESS_MODE_PAUSABLE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unshaded
	_rng.randomize()
	_halo = _make_halo()

static func night_factor(minute: float, weather: String, season: int) -> float:
	if season == 3 or weather not in ["Ensolarado", "Nublado"]: return 0.0
	var periods: Array = SEASON_RULES.light_periods(season)
	var dawn: float = float(periods[0])
	var sunset: float = float(periods[2])
	var night: float = float(periods[3])
	var hour: float = fposmod(minute, 1440.0)
	if hour < dawn:
		return 1.0 - smoothstep(dawn - 60.0, dawn, hour)
	return smoothstep(lerpf(sunset, night, 0.5), night, hour)

static func target_count(season: int, multiplier: float) -> int:
	return clampi(roundi(float(BASE_COUNT[clampi(season, 0, 3)]) * maxf(0.0, multiplier)), 0, MAX_FIREFLIES)

static func pulse(time: float, phase: float) -> float:
	var wave: float = 0.5 + 0.5 * sin(time * 2.2 + phase)
	return 0.10 + 0.90 * pow(wave, 2.2)

static func _make_halo() -> Texture2D:
	var image: Image = Image.create(24, 24, false, Image.FORMAT_RGBA8)
	for y in range(24):
		for x in range(24):
			var r: float = Vector2(float(x) - 11.5, float(y) - 11.5).length() / 12.0
			var a: float = pow(maxf(0.0, 1.0 - r), 2.2)
			image.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(image)

func set_conditions(minute: float, weather: String, season: int) -> void:
	_season = clampi(season, 0, 3)
	_target = night_factor(minute, weather, _season)

func _world_view() -> Rect2:
	var inverse: Transform2D = get_viewport().get_canvas_transform().affine_inverse()
	var dims: Vector2 = get_viewport_rect().size
	var bounds: Rect2 = Rect2(inverse * Vector2.ZERO, Vector2.ZERO)
	bounds = bounds.expand(inverse * Vector2(dims.x, 0.0))
	bounds = bounds.expand(inverse * Vector2(0.0, dims.y))
	return bounds.expand(inverse * dims)

func _water_cell(cell: Vector2i) -> bool:
	if _water is TileMap: return (_water as TileMap).get_cell_source_id(0, cell) >= 0
	if _water is TileMapLayer: return (_water as TileMapLayer).get_cell_source_id(cell) >= 0
	return false

func _refresh_habitats(bounds: Rect2) -> void:
	_habitats.clear()
	var expanded: Rect2 = bounds.grow(48.0)
	for entry in get_tree().get_nodes_in_group("tool_resources"):
		var node := entry as Node2D
		if not is_instance_valid(node) or node.is_queued_for_deletion() or not node.is_visible_in_tree(): continue
		if not expanded.has_point(node.global_position) or bool(node.get("_broken")): continue
		# Árvores vivas e vegetação; exclui rochas e tocos.
		if int(node.get("visual_kind")) == 1 or str(node.get("required_tool")) == "foice":
			_habitats.append(node.global_position + Vector2(0.0, -12.0))
	if not is_instance_valid(_water):
		var scene: Node = get_tree().current_scene
		if is_instance_valid(scene): _water = scene.find_child("Water", true, false) as Node2D
	if not is_instance_valid(_water) or not (_water is TileMap or _water is TileMapLayer): return
	# Amostra limitada de células na área visível, sem varrer todos os tiles do mapa.
	for i in range(64):
		var p := Vector2(_rng.randf_range(bounds.position.x, bounds.end.x), _rng.randf_range(bounds.position.y, bounds.end.y))
		var cell: Vector2i = _water.call("local_to_map", _water.to_local(p))
		if not _water_cell(cell): continue
		for direction in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
			var adjacent: Vector2i = cell + direction
			if _water_cell(adjacent): continue
			var local_point: Vector2 = _water.call("map_to_local", adjacent)
			var point: Vector2 = _water.to_global(local_point)
			if expanded.has_point(point): _habitats.append(point)
			break

func _spawn(bounds: Rect2) -> void:
	if _flies.size() >= MAX_FIREFLIES: return
	var fly := Firefly.new()
	fly.anchor = Vector2(_rng.randf_range(bounds.position.x, bounds.end.x), _rng.randf_range(bounds.position.y, bounds.end.y))
	if not _habitats.is_empty() and _rng.randf() < 0.85:
		# A câmera pode se mover entre duas atualizações do cache.
		var near: Rect2 = bounds.grow(48.0)
		for attempt in range(6):
			var habitat: Vector2 = _habitats[_rng.randi_range(0, _habitats.size() - 1)]
			if near.has_point(habitat):
				fly.anchor = habitat + Vector2(_rng.randf_range(-20.0, 20.0), _rng.randf_range(-12.0, 12.0))
				break
	fly.point = fly.anchor
	fly.phase = _rng.randf_range(0.0, TAU)
	fly.pace = _rng.randf_range(0.65, 1.35)
	fly.radius = Vector2(_rng.randf_range(8.0, 20.0), _rng.randf_range(6.0, 14.0))
	fly.life = _rng.randf_range(15.0, 27.0)
	fly.size = _rng.randf_range(0.8, 1.25)
	fly.warm = _rng.randf() < 0.4
	_flies.append(fly)

func _process(delta: float) -> void:
	var dt: float = clampf(delta, 0.0, 0.1)
	var had_particles: bool = not _flies.is_empty()
	var count: int = target_count(_season, density)
	var desired: float = _target if enabled and count > 0 and brightness > 0.0 else 0.0
	_visibility = move_toward(_visibility, desired, dt * FADE_RATE)
	if _visibility <= 0.001 and desired <= 0.0:
		if not _flies.is_empty():
			_flies.clear()
			queue_redraw()
		_refresh_in = 0.0
		_spawn_in = 0.0
		_last_view = Rect2()
		_habitats.clear()
		return
	var bounds: Rect2 = _world_view()
	if bounds.size.x <= 1.0 or bounds.size.y <= 1.0: return
	# Após teleporte ou mudança brusca de câmera, não espera o temporizador antigo.
	if _last_view.has_area() and not _last_view.grow(48.0).intersects(bounds):
		_flies.clear()
		_refresh_in = 0.0
		_spawn_in = 0.0
		_habitats.clear()
	_last_view = bounds
	var expanded: Rect2 = bounds.grow(96.0)
	for i in range(_flies.size() - 1, -1, -1):
		var fly: Firefly = _flies[i]
		fly.age += dt
		if fly.age >= fly.life or not expanded.has_point(fly.anchor):
			_flies.remove_at(i)
			continue
		var t: float = fly.age * fly.pace * speed
		fly.point = fly.anchor + Vector2(sin(t * 0.63 + fly.phase) * fly.radius.x + sin(t * 1.19 + fly.phase) * 4.0, cos(t * 0.81 + fly.phase) * fly.radius.y)
	if desired > 0.0:
		_refresh_in -= dt
		if _refresh_in <= 0.0:
			_refresh_habitats(bounds)
			_refresh_in = 2.0
		# Reduz densidade gradualmente deixando os mais antigos se dissiparem.
		var desired_count: int = mini(count, maxi(1, roundi(float(count) * desired)))
		if _flies.size() > desired_count:
			for i in range(desired_count, _flies.size()):
				var fly: Firefly = _flies[i]
				fly.life = minf(fly.life, fly.age + 1.6)
		_spawn_in -= dt
		if _flies.size() < desired_count and _spawn_in <= 0.0:
			_spawn(bounds)
			_spawn_in = 0.22
	if had_particles or not _flies.is_empty(): queue_redraw()

func _draw() -> void:
	if _halo == null: return
	for fly in _flies:
		var fade: float = smoothstep(0.0, 1.2, fly.age) * (1.0 - smoothstep(fly.life - 1.6, fly.life, fly.age))
		var glow: float = clampf(pulse(fly.age * fly.pace, fly.phase) * fade * _visibility * brightness, 0.0, 1.0)
		if glow <= 0.005: continue
		var point: Vector2 = fly.point.round()
		var tint: Color = Color("#ffe69a") if fly.warm else Color("#d9f58a")
		var side: float = 24.0 * fly.size
		var halo_color: Color = Color(tint.r, tint.g, tint.b, glow * 0.55)
		draw_texture_rect(_halo, Rect2(point - Vector2.ONE * side * 0.5, Vector2.ONE * side), false, halo_color)
		draw_rect(Rect2(point - Vector2.ONE * 1.5, Vector2(3.0, 3.0)), Color(tint.r, tint.g, tint.b, glow * 0.85))
		draw_rect(Rect2(point - Vector2.ONE * 0.5, Vector2.ONE), Color(1.0, 1.0, 0.90, glow))
