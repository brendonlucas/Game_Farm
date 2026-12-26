extends Node2D
## Folhas exclusivamente visuais, em coordenadas de mundo. Sem colisões ou save.
const MAX_LEAVES: int = 32
const BASE_RATE: Array[float] = [0.85, 0.48, 1.7, 0.16]
const SHAPES: Array = [
	["00010000", "00121000", "01223100", "12233100", "12331000", "13310000", "01000000", "10000000"],
	["00001100", "00012210", "00122310", "01233100", "12331000", "13110000", "01000000", "10000000"],
	["00010000", "00121000", "01222100", "12232100", "01331000", "01310000", "00100000", "01000000"]
]
const PALETTES: Array = [
	[["#44652c", "#8cbd4c", "#d1df73"], ["#406b32", "#75ab46", "#b1d66b"], ["#546b2f", "#a8c85b", "#e1e6a0"]],
	[["#304e28", "#59883a", "#8eb34c"], ["#38552b", "#6c943c", "#a9c75d"], ["#394b26", "#799a40", "#afbd59"]],
	[["#854621", "#dc8b36", "#f8c768"], ["#8b3324", "#c75630", "#ef9161"], ["#806023", "#d3ac3c", "#ffe080"]],
	[["#60442b", "#9e7848", "#c8a36f"], ["#70492d", "#b18251", "#d5ae7c"], ["#66482c", "#a36f3c", "#cb975c"]]
]

class Leaf:
	var point: Vector2 = Vector2.ZERO
	var age: float = 0.0
	var life: float = 14.0
	var speed: float = 35.0
	var fall: float = 8.0
	var phase: float = 0.0
	var angle: float = 0.0
	var spin: float = 1.0
	var size_factor: float = 1.0
	var texture: Texture2D

@export var enabled: bool = true
@export_range(0.0, 3.0, 0.1) var frequency: float = 1.0
@export_range(0.0, 2.0, 0.1) var speed: float = 1.0
@export_range(0.0, 1.0, 0.05) var opacity: float = 0.90
var _season: int = 0
var _weather: String = "Ensolarado"
var _leaves: Array[Leaf] = []
var _textures: Array[Texture2D] = []
var _rng := RandomNumberGenerator.new()
var _spawn_in: float = 0.0
var _last_view: Rect2 = Rect2()
var _clock: float = 0.0
var _visibility: float = 0.0
var _seeded: bool = false

func _ready() -> void:
	top_level = true
	global_transform = Transform2D.IDENTITY
	z_as_relative = false
	z_index = 89 # Acima do cenário, abaixo das sombras de nuvem e precipitação.
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_rng.randomize()
	for season in range(4):
		for variant in range(3):
			_textures.append(_make_texture(season, variant))

static func spawn_rate(season: int, weather: String) -> float:
	var factor: float = 1.0
	match weather:
		"Chuva": factor = 0.60
		"Tempestade": factor = 1.65
		"Neve": factor = 0.40
	return BASE_RATE[clampi(season, 0, 3)] * factor

static func wind_factor(weather: String) -> float:
	match weather:
		"Tempestade": return 2.35
		"Chuva": return 1.35
		"Neve": return 0.85
		_: return 1.0

static func leaf_alpha(age: float, life: float) -> float:
	var t: float = clampf(age / maxf(life, 0.01), 0.0, 1.0)
	return smoothstep(0.0, 0.08, t) * (1.0 - smoothstep(0.77, 1.0, t))

static func _make_texture(season: int, variant: int) -> Texture2D:
	var image: Image = Image.create(8, 8, false, Image.FORMAT_RGBA8)
	var rows: Array = SHAPES[variant]
	var palette: Array = PALETTES[season][variant]
	for y in range(8):
		var row: String = rows[y]
		for x in range(8):
			var index: int = int(row.substr(x, 1)) - 1
			if index >= 0: image.set_pixel(x, y, Color(str(palette[index])))
	return ImageTexture.create_from_image(image)

func set_conditions(weather: String, season: int) -> void:
	_season = clampi(season, 0, 3)
	_weather = weather

func _world_view() -> Rect2:
	var inverse: Transform2D = get_viewport().get_canvas_transform().affine_inverse()
	var size: Vector2 = get_viewport_rect().size
	var bounds: Rect2 = Rect2(inverse * Vector2.ZERO, Vector2.ZERO)
	bounds = bounds.expand(inverse * Vector2(size.x, 0.0))
	bounds = bounds.expand(inverse * Vector2(0.0, size.y))
	return bounds.expand(inverse * size)

func _spawn(bounds: Rect2, scattered: bool = false) -> void:
	if _leaves.size() >= MAX_LEAVES or _textures.size() != 12: return
	var leaf := Leaf.new()
	var variant: int = _rng.randi_range(0, 2)
	leaf.texture = _textures[_season * 3 + variant]
	leaf.life = _rng.randf_range(12.0, 20.0)
	leaf.speed = _rng.randf_range(27.0, 48.0)
	leaf.fall = _rng.randf_range(3.0, 10.0)
	leaf.phase = _rng.randf_range(0.0, TAU)
	leaf.angle = _rng.randf_range(0.0, TAU)
	leaf.spin = _rng.randf_range(0.8, 2.2) * (-1.0 if _rng.randf() < 0.5 else 1.0)
	leaf.size_factor = _rng.randf_range(0.8, 1.35)
	var wind_left: bool = _weather in ["Chuva", "Tempestade"]
	var edge: float = bounds.end.x + 18.0 if wind_left else bounds.position.x - 18.0
	leaf.point = Vector2(edge, _rng.randf_range(bounds.position.y - 32.0, bounds.end.y - 8.0))
	if scattered:
		leaf.point = Vector2(_rng.randf_range(bounds.position.x, bounds.end.x), _rng.randf_range(bounds.position.y, bounds.end.y))
		leaf.age = _rng.randf_range(1.0, 4.0)
	_leaves.append(leaf)

func _process(delta: float) -> void:
	var dt: float = clampf(delta, 0.0, 0.1)
	var had_particles: bool = not _leaves.is_empty()
	_clock = fposmod(_clock + dt, TAU * 100.0)
	var active: bool = enabled and frequency > 0.0 and opacity > 0.0
	_visibility = move_toward(_visibility, 1.0 if active else 0.0, dt * 1.5)
	if not active and _visibility <= 0.0:
		if not _leaves.is_empty():
			_leaves.clear()
			queue_redraw()
		_seeded = false
		_last_view = Rect2()
		_spawn_in = 0.0
		return
	var bounds: Rect2 = _world_view()
	if bounds.size.x <= 1.0 or bounds.size.y <= 1.0: return
	# Após teleporte ou mudança brusca de câmera, não espera o temporizador antigo.
	if _last_view.has_area() and not _last_view.grow(48.0).intersects(bounds):
		_leaves.clear()
		_seeded = false
		_spawn_in = 0.0
	_last_view = bounds
	var rate: float = spawn_rate(_season, _weather) * frequency
	var wind: float = wind_factor(_weather)
	var heading: float = -1.0 if _weather in ["Chuva", "Tempestade"] else 1.0
	var gust: float = 1.0 + sin(_clock * 0.83) * 0.25 + sin(_clock * 2.17) * 0.10
	var expanded: Rect2 = bounds.grow(100.0)
	for i in range(_leaves.size() - 1, -1, -1):
		var leaf: Leaf = _leaves[i]
		leaf.age += dt
		if leaf.age >= leaf.life or not expanded.has_point(leaf.point):
			_leaves.remove_at(i)
			continue
		var flutter: float = sin(_clock * 2.1 + leaf.phase)
		leaf.point += Vector2(heading * leaf.speed * wind * gust * (1.0 + flutter * 0.18), leaf.fall + flutter * 13.0 * sqrt(wind)) * dt * speed
		leaf.angle += leaf.spin * dt * speed * sqrt(wind)
	if active and not _seeded:
		_seeded = true
		for i in range(clampi(roundi(rate * 5.0), 1, 12)):
			_spawn(bounds, true)
	if active and rate > 0.0:
		_spawn_in -= dt
		if _spawn_in <= 0.0:
			_spawn(bounds)
			_spawn_in = _rng.randf_range(0.65, 1.35) / rate
	if had_particles or not _leaves.is_empty(): queue_redraw()

func _draw() -> void:
	for leaf in _leaves:
		var alpha: float = leaf_alpha(leaf.age, leaf.life) * opacity * _visibility
		if alpha <= 0.001 or leaf.texture == null: continue
		var angle: float = snappedf(leaf.angle, PI / 4.0)
		var flutter: float = 0.55 + absf(sin(leaf.age * 3.4 + leaf.phase)) * 0.45
		draw_set_transform(leaf.point.round(), angle, Vector2(leaf.size_factor, leaf.size_factor * flutter))
		draw_texture(leaf.texture, Vector2(-4, -4), Color(1.0, 1.0, 1.0, alpha))
	draw_set_transform(Vector2.ZERO)
