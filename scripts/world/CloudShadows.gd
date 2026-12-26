extends Node2D
## Camada visual de sombras de nuvens. Nenhuma colisão, entrada ou dado de save.
const MASK = preload("res://assets/world/weather/cloud_shadow_mask.png")
const SHADER = preload("res://assets/world/weather/cloud_shadows.gdshader")
const SEASON_RULES = preload("res://scripts/world/SeasonRules.gd")
const PERIOD_A := Vector2(920.0, 720.0)
const PERIOD_B := Vector2(1360.0, 1000.0)
const WIND_A := Vector2(25.0, 5.0)
const WIND_B := Vector2(16.0, 3.0)
const FADE_RATE := 0.15

@export var enabled: bool = true
@export_range(0.0, 1.5, 0.05) var strength: float = 1.0
@export_range(0.0, 3.0, 0.1) var speed: float = 1.0
var _target: float = 0.0
var _opacity: float = 0.0
var _drift_a := Vector2.ZERO
var _drift_b := Vector2.ZERO
var _screen_size := Vector2.ZERO
var _shader_material: ShaderMaterial

func _ready() -> void:
	# Acima do mundo e abaixo da precipitação (z=100) e das CanvasLayers de UI.
	top_level = true
	process_mode = Node.PROCESS_MODE_PAUSABLE
	z_as_relative = false
	z_index = 90
	_shader_material = ShaderMaterial.new()
	_shader_material.shader = SHADER
	_shader_material.set_shader_parameter("cloud_mask", MASK)
	material = _shader_material
	_sync_viewport()
	hide()

static func target_opacity(game_minute: float, weather: String, season: int) -> float:
	var peak: float = 0.0
	match weather:
		"Ensolarado": peak = 0.34
		"Nublado": peak = 0.42 # Preparado para um clima futuro.
		"Neve": peak = 0.18
		_: return 0.0 # Chuva, tempestade ou clima desconhecido.
	var periods: Array = SEASON_RULES.light_periods(season)
	var dawn: float = float(periods[0])
	var sunset: float = float(periods[2])
	var night: float = float(periods[3])
	var morning: float = smoothstep(dawn, dawn + 90.0, game_minute)
	var evening: float = 1.0 - smoothstep(sunset, night, game_minute)
	return peak * morning * evening

func set_conditions(game_minute: float, weather: String, season: int) -> void:
	_target = target_opacity(game_minute, weather, season)

static func advance_drift(offset: Vector2, velocity: Vector2, period: Vector2, delta: float) -> Vector2:
	var next: Vector2 = offset + velocity * maxf(0.0, delta) / period
	return Vector2(fposmod(next.x, 1.0), fposmod(next.y, 1.0))

func _sync_viewport() -> void:
	# A transformação inversa cobre a janela em qualquer zoom. O shader recupera
	# a posição de mundo de cada pixel via MODEL_MATRIX: câmera não arrasta nuvens.
	var next_transform: Transform2D = get_viewport().get_canvas_transform().affine_inverse()
	if global_transform != next_transform: global_transform = next_transform
	var current_size: Vector2 = get_viewport_rect().size
	if current_size != _screen_size:
		_screen_size = current_size
		queue_redraw()

func _process(delta: float) -> void:
	var desired: float = clampf(_target * strength, 0.0, 0.48) if enabled else 0.0
	_opacity = move_toward(_opacity, desired, FADE_RATE * delta)
	# O vento continua avançando mesmo quando o céu não projeta sombras.
	_drift_a = advance_drift(_drift_a, WIND_A, PERIOD_A, delta * speed)
	_drift_b = advance_drift(_drift_b, WIND_B, PERIOD_B, delta * speed)
	if _opacity <= 0.0001:
		if visible: hide()
		return
	_sync_viewport()
	_shader_material.set_shader_parameter("drift_a", _drift_a)
	_shader_material.set_shader_parameter("drift_b", _drift_b)
	_shader_material.set_shader_parameter("opacity", _opacity)
	if not visible: show()

func _draw() -> void:
	if _screen_size.x > 0.0 and _screen_size.y > 0.0:
		draw_rect(Rect2(Vector2.ZERO, _screen_size).grow(64.0), Color.WHITE)
