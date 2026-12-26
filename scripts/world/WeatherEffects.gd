extends Node2D
## Precipitação e raios exclusivamente visuais. Nenhum dano ou alteração no mapa.
signal lightning_flash(amount: float)

const RAIN_AUDIO = preload("res://assets/audio/weather/rain_loop.wav")
const INDOOR_RAIN_AUDIO = preload("res://assets/audio/weather/rain_indoor_loop.wav")
var _interior := false
var _outside_rain: AudioStreamWAV
var _inside_rain: AudioStreamWAV
const THUNDER_AUDIO: Array[AudioStream] = [
	preload("res://assets/audio/weather/thunder_01.wav"),
	preload("res://assets/audio/weather/thunder_02.wav"),
	preload("res://assets/audio/weather/thunder_03.wav")
]
@export_range(4.0, 60.0, 1.0) var lightning_interval_min: float = 10.0
@export_range(4.0, 90.0, 1.0) var lightning_interval_max: float = 24.0
@export_range(0.0, 1.0, 0.05) var flash_strength: float = 0.65
@export_range(-40.0, 0.0, 1.0) var rain_volume_db: float = -21.0
@export_range(-40.0, 0.0, 1.0) var thunder_volume_db: float = -13.0

var weather: String = "Ensolarado"
var _drops: Array[Vector2] = []
var _speeds: Array[float] = []
var _bounds: Vector2 = Vector2.ZERO
var _rng := RandomNumberGenerator.new()
var _phase: float = 0.0
var _rain: AudioStreamPlayer
var _thunder: AudioStreamPlayer
var _next_strike: float = 0.0
var _strike_age: float = 10.0
var _strike_power: float = 0.0
var _thunder_delay: float = -1.0
var _bolt: PackedVector2Array = PackedVector2Array()
var _branches: Array[PackedVector2Array] = []
var _gust: float = 1.0

func _ready() -> void:
	top_level = true
	z_as_relative = false
	z_index = 100
	_rng.randomize()
	_sync_canvas()
	_rain = AudioStreamPlayer.new()
	_rain.name = "RainAudio"
	_rain.bus = &"SFX"
	_outside_rain = _loop_copy(RAIN_AUDIO)
	_inside_rain = _loop_copy(INDOOR_RAIN_AUDIO)
	_rain.stream = _outside_rain
	add_child(_rain)
	_thunder = AudioStreamPlayer.new()
	_thunder.name = "ThunderAudio"
	_thunder.bus = &"SFX"
	add_child(_thunder)
	set_process(false)

func _loop_copy(source: AudioStreamWAV) -> AudioStreamWAV:
	var stream := source.duplicate() as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
	return stream

func set_weather(value: String, interior: bool = false) -> void:
	if weather == value and _interior == interior:
		return
	weather = value
	_interior = interior
	_sync_canvas()
	_reset_drops()
	_cancel_lightning()
	if weather == "Tempestade" and not _interior:
		_schedule_strike()
	_update_rain_audio()
	set_process(not _interior and weather != "Ensolarado")
	queue_redraw()

func _update_rain_audio() -> void:
	if not is_instance_valid(_rain):
		return
	if weather == "Chuva" or weather == "Tempestade":
		var stream := _inside_rain if _interior else _outside_rain
		var playback := _rain.get_playback_position() if _rain.playing else 0.0
		if _rain.stream != stream:
			_rain.stop()
			_rain.stream = stream
		_rain.volume_db = rain_volume_db + (4.0 if weather == "Tempestade" else 0.0) - (10.0 if _interior else 0.0)
		if not _rain.playing:
			_rain.play(playback)
	else:
		_rain.stop()

func _cancel_lightning() -> void:
	_strike_age = 10.0
	_thunder_delay = -1.0
	_bolt.clear()
	_branches.clear()
	if is_instance_valid(_thunder):
		_thunder.stop()
	lightning_flash.emit(0.0)

func _schedule_strike() -> void:
	var low: float = maxf(4.0, lightning_interval_min)
	_next_strike = _rng.randf_range(low, maxf(low, lightning_interval_max))

func trigger_lightning() -> bool:
	if _interior or weather != "Tempestade" or not is_inside_tree():
		return false
	# Evita sobrepor clarões e trovões em cliques repetidos no menu.
	if _strike_age < 0.55 or _thunder_delay >= 0.0 or _thunder.playing:
		return false
	_sync_canvas()
	var size: Vector2 = get_viewport_rect().size
	if size.x < 16.0 or size.y < 16.0:
		return false
	var impact := Vector2(_rng.randf_range(size.x * 0.15, size.x * 0.85), _rng.randf_range(size.y * 0.38, size.y * 0.88))
	var start := Vector2(clampf(impact.x + _rng.randf_range(-size.x * 0.24, size.x * 0.24), 0.0, size.x), -24.0)
	var screen_to_world: Transform2D = get_viewport().get_canvas_transform().affine_inverse()
	_bolt.clear()
	_branches.clear()
	for i in range(10):
		var t: float = float(i) / 9.0
		var p: Vector2 = start.lerp(impact, t)
		if i > 0 and i < 9:
			p.x += _rng.randf_range(-19.0, 19.0) * clampf(size.x / 700.0, 0.6, 1.5)
		_bolt.append(screen_to_world * p)
	for index in [2, 5]:
		var branch := PackedVector2Array()
		var origin: Vector2 = get_viewport().get_canvas_transform() * _bolt[index]
		var side: float = -1.0 if _rng.randf() < 0.5 else 1.0
		branch.append(_bolt[index])
		for j in range(1, 4):
			var p: Vector2 = origin + Vector2(side * float(j) * 16.0 + _rng.randf_range(-9.0, 9.0), float(j) * 20.0)
			branch.append(screen_to_world * p)
		_branches.append(branch)
	_strike_age = 0.0
	_strike_power = _rng.randf_range(0.65, 1.0)
	_thunder_delay = _rng.randf_range(0.45, 1.8)
	_schedule_strike()
	lightning_flash.emit(_strike_power * flash_strength)
	queue_redraw()
	return true

func _update_lightning(delta: float) -> void:
	_next_strike -= delta
	_strike_age += delta
	if _next_strike <= 0.0:
		trigger_lightning()
	# Um único clarão com queda suave, sem estroboscópio.
	var intensity: float = 0.0
	if _strike_age < 0.55:
		intensity = _strike_power * flash_strength * pow(1.0 - _strike_age / 0.55, 2.5)
	lightning_flash.emit(intensity)
	if _thunder_delay >= 0.0:
		_thunder_delay -= delta
		if _thunder_delay <= 0.0:
			_thunder_delay = -1.0
			_thunder.stream = THUNDER_AUDIO[_rng.randi_range(0, THUNDER_AUDIO.size() - 1)]
			_thunder.pitch_scale = _rng.randf_range(0.90, 1.09)
			_thunder.volume_db = thunder_volume_db - (1.0 - _strike_power) * 8.0
			_thunder.play()

func _sync_canvas() -> void:
	# Cancela zoom e deslocamento da Camera2D, sem criar camada acima da UI.
	global_transform = get_viewport().get_canvas_transform().affine_inverse()

func _reset_drops() -> void:
	_bounds = get_viewport_rect().size
	_drops.clear()
	_speeds.clear()
	if _interior or weather == "Ensolarado":
		return
	var density: float = 0.00025 if weather == "Tempestade" else 0.00013
	var count: int = clampi(roundi(_bounds.x * _bounds.y * density), 45, 350)
	for i in range(count):
		_drops.append(Vector2(_rng.randf_range(0.0, _bounds.x), _rng.randf_range(0.0, _bounds.y)))
		_speeds.append(_rng.randf_range(0.7, 1.3))

func _process(delta: float) -> void:
	_sync_canvas()
	if _bounds != get_viewport_rect().size:
		_reset_drops()
	_phase = fposmod(_phase + delta, TAU * 100.0)
	_gust = 1.0 + 0.20 * sin(_phase * 0.62) + 0.10 * sin(_phase * 1.31) if weather == "Tempestade" else 1.0
	if weather == "Tempestade":
		_update_lightning(delta)
		_rain.volume_db = rain_volume_db + 4.0 + (_gust - 1.0) * 5.0
	elif weather == "Chuva":
		_rain.volume_db = rain_volume_db
	var snow: bool = weather == "Neve"
	var velocity := Vector2(-180.0, 850.0) * _gust if weather == "Tempestade" else Vector2(-95.0, 600.0)
	for i in range(_drops.size()):
		var movement: Vector2 = Vector2(sin(_phase * 1.5 + float(i)) * 23.0, 45.0) if snow else velocity
		var p: Vector2 = _drops[i] + movement * _speeds[i] * delta
		p.x = fposmod(p.x + 24.0, maxf(1.0, _bounds.x + 48.0)) - 24.0
		if p.y > _bounds.y + 24.0:
			p.y = -24.0
			p.x = _rng.randf_range(0.0, _bounds.x)
		_drops[i] = p
	queue_redraw()

func _screen_points(world_points: PackedVector2Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	var canvas: Transform2D = get_viewport().get_canvas_transform()
	for p in world_points:
		result.append((canvas * p).round())
	return result

func _draw() -> void:
	if _interior or weather == "Ensolarado":
		return
	for i in range(_drops.size()):
		var p: Vector2 = _drops[i].floor()
		if weather == "Neve":
			var side: float = 2.0 if i % 3 == 0 else 3.0
			draw_rect(Rect2(p, Vector2(side, side)), Color(0.94, 0.97, 1.0, 0.8))
		else:
			var streak := Vector2(-4.0, 20.0) * _gust if weather == "Tempestade" else Vector2(-2.0, 13.0)
			draw_line(p, p + streak * _speeds[i], Color(0.68, 0.84, 1.0, 0.58), 2.0 if weather == "Tempestade" else 1.5)
	if weather == "Tempestade" and _strike_age < 0.30 and _bolt.size() >= 2:
		var opacity: float = clampf(1.0 - _strike_age / 0.30, 0.0, 1.0) * _strike_power
		var points: PackedVector2Array = _screen_points(_bolt)
		draw_polyline(points, Color(0.47, 0.65, 1.0, opacity * 0.36), 9.0)
		draw_polyline(points, Color(0.65, 0.79, 1.0, opacity * 0.75), 4.0)
		draw_polyline(points, Color(0.97, 0.98, 1.0, opacity), 2.0)
		for branch in _branches:
			draw_polyline(_screen_points(branch), Color(0.82, 0.89, 1.0, opacity * 0.8), 1.0)
		var impact: Vector2 = points[points.size() - 1]
		draw_circle(impact, 5.0, Color(0.76, 0.87, 1.0, opacity * 0.55))
