extends CanvasModulate
## Iluminação ambiente do canvas do mundo; CanvasLayers da interface ficam intactos.
## Não controla o relógio, não altera saves e não dispara eventos de agricultura.
const FIREFLIES = preload("res://scripts/world/Fireflies.gd")
const WIND_LEAVES = preload("res://scripts/world/WindLeaves.gd")
const CLOUD_SHADOWS = preload("res://scripts/world/CloudShadows.gd")
const SEASON_RULES = preload("res://scripts/world/SeasonRules.gd")
const KEY_COLORS: Array[Color] = [
	Color(0.43, 0.50, 0.72), # Antes do amanhecer
	Color(0.84, 0.76, 0.70), # Amanhecer
	Color(1.0, 0.92, 0.79), # 07:00 - manhã quente
	Color(1.0, 1.0, 1.0), # 08:00 - cores originais
	Color(1.0, 1.0, 1.0), # 17:00 - início do entardecer
	Color(0.94, 0.74, 0.57), # 18:00 - pôr do sol
	Color(0.65, 0.62, 0.78), # 19:00 - crepúsculo
	Color(0.48, 0.55, 0.78), # 20:00 - noite azulada
	Color(0.43, 0.50, 0.72), # 00:00 - noite profunda
	Color(0.43, 0.50, 0.72) # 02:00 - fim do dia
]

@export_range(0.0, 1.0, 0.01) var strength: float = 1.0
# Teste visual opcional no Inspector Remoto. -1 segue o relógio real.
# Horas 24 a 26 representam meia-noite até 02:00 do dia corrente.
@export_range(-1.0, 26.0, 0.1) var preview_hour: float = -1.0

var _interior := false
var _base_color: Color = Color.WHITE
var _lightning: float = 0.0
@export var cloud_shadows_enabled: bool = true
@export_range(0.0, 1.5, 0.05) var cloud_shadow_strength: float = 1.0
@export_range(0.0, 3.0, 0.1) var cloud_shadow_speed: float = 1.0
var _cloud_shadows: Node2D
@export var wind_leaves_enabled: bool = true
@export_range(0.0, 3.0, 0.1) var wind_leaves_frequency: float = 1.0
@export_range(0.0, 2.0, 0.1) var wind_leaves_speed: float = 1.0
@export_range(0.0, 1.0, 0.05) var wind_leaves_opacity: float = 0.90
var _wind_leaves: Node2D
var _leaf_weather: String = "Ensolarado"
var _leaf_season: int = 0
@export var fireflies_enabled: bool = true
@export_range(0.0, 2.0, 0.1) var fireflies_density: float = 1.0
@export_range(0.0, 2.0, 0.05) var fireflies_brightness: float = 1.0
@export_range(0.0, 2.0, 0.1) var fireflies_speed: float = 1.0
var _fireflies: Node2D
var _game_minute: float = 360.0
var _last_preview: float = -2.0
var _last_strength: float = -1.0
var _controls_in: float = 0.0
const CONTROL_INTERVAL: float = 0.15

func _ready() -> void:
	_cloud_shadows = CLOUD_SHADOWS.new()
	_cloud_shadows.name = "CloudShadows"
	add_child(_cloud_shadows)
	_wind_leaves = WIND_LEAVES.new()
	_wind_leaves.name = "WindLeaves"
	add_child(_wind_leaves)
	_fireflies = FIREFLIES.new()
	_fireflies.name = "Fireflies"
	add_child(_fireflies)
	_sync_controls()
	update_light(_game_minute, _leaf_weather, _leaf_season)

func _process(delta: float) -> void:
	# Controles remotos funcionam mesmo com o relógio do mundo congelado.
	_controls_in -= delta
	if _controls_in <= 0.0:
		_controls_in = CONTROL_INTERVAL
		_sync_controls()
	if preview_hour != _last_preview or strength != _last_strength:
		update_light(_game_minute, _leaf_weather, _leaf_season)

func _sync_controls() -> void:
	if is_instance_valid(_cloud_shadows):
		_cloud_shadows.set("enabled", cloud_shadows_enabled)
		_cloud_shadows.set("strength", cloud_shadow_strength)
		_cloud_shadows.set("speed", cloud_shadow_speed)
	if is_instance_valid(_wind_leaves):
		_wind_leaves.set("enabled", wind_leaves_enabled)
		_wind_leaves.set("frequency", wind_leaves_frequency)
		_wind_leaves.set("speed", wind_leaves_speed)
		_wind_leaves.set("opacity", wind_leaves_opacity)
	if is_instance_valid(_fireflies):
		_fireflies.set("enabled", fireflies_enabled)
		_fireflies.set("density", fireflies_density)
		_fireflies.set("brightness", fireflies_brightness)
		_fireflies.set("speed", fireflies_speed)

func set_lightning_flash(amount: float) -> void:
	_lightning = clampf(amount, 0.0, 1.0)
	_apply_light()

func set_interior(value: bool) -> void:
	_interior = value
	for effect in [_cloud_shadows, _wind_leaves, _fireflies]:
		if not is_instance_valid(effect): continue
		effect.set_process(not value)
		if value: effect.hide()
		elif effect != _cloud_shadows: effect.show()
	_apply_light()

func _apply_light() -> void:
	if _interior:
		color = interior_color_at(_game_minute, _leaf_season, _leaf_weather)
		return
	color = _base_color.lerp(Color(0.95, 0.97, 1.0), _lightning)

func update_light(game_minute: float, weather: String = "Ensolarado", season: int = 0) -> void:
	_game_minute = game_minute
	_last_preview = preview_hour
	_last_strength = strength
	_leaf_weather = weather
	_leaf_season = season
	if is_instance_valid(_wind_leaves):
		_wind_leaves.call("set_conditions", weather, season)
	var sample_minute: float = game_minute
	if preview_hour >= 0.0:
		sample_minute = preview_hour * 60.0
		if sample_minute < 360.0:
			sample_minute += 1440.0
	if is_instance_valid(_fireflies):
		_fireflies.call("set_conditions", sample_minute, weather, season)
	var tint: Color = Color.WHITE
	match weather:
		"Chuva": tint = Color(0.80, 0.86, 0.94)
		"Tempestade": tint = Color(0.63, 0.70, 0.83)
		"Neve": tint = Color(0.90, 0.94, 1.0)
	_base_color = Color.WHITE.lerp(color_at_minute(sample_minute, season) * tint, clampf(strength, 0.0, 1.0))
	_apply_light()
	if is_instance_valid(_cloud_shadows):
		_cloud_shadows.call("set_conditions", sample_minute, weather, season)

func color_at_minute(game_minute: float, season: int = 0) -> Color:
	var periods: Array = SEASON_RULES.light_periods(season)
	var dawn: float = float(periods[0])
	var clear_day: float = float(periods[1])
	var sunset: float = float(periods[2])
	var night: float = float(periods[3])
	# Antes do amanhecer, inverno ainda tem luz noturna às 06:00.
	var keys: Array[float] = [dawn - 60.0, dawn, dawn + 60.0, clear_day, sunset, lerpf(sunset, night, 0.5), lerpf(sunset, night, 0.8), night, 1440.0, 1560.0]
	var sample_minute: float = clampf(game_minute, keys[0], keys[keys.size() - 1])
	for i in range(keys.size() - 1):
		if sample_minute <= keys[i + 1]:
			var weight: float = inverse_lerp(keys[i], keys[i + 1], sample_minute)
			return KEY_COLORS[i].lerp(KEY_COLORS[i + 1], weight)
	return KEY_COLORS[KEY_COLORS.size() - 1]

## Luz de janela durante o dia; à noite, luz quente constante das lanternas.
static func interior_color_at(minute: float, season: int, weather: String) -> Color:
	var periods: Array = SEASON_RULES.light_periods(season)
	var m := fposmod(minute, 1440.0)
	var daylight := smoothstep(float(periods[0]), float(periods[1]), m) * (1.0 - smoothstep(float(periods[2]), float(periods[3]), m))
	if weather == "Chuva": daylight *= 0.8
	elif weather == "Tempestade": daylight *= 0.62
	elif weather == "Neve": daylight *= 0.85
	return Color("#c9bba8").lerp(Color("#fff5e5"), daylight)
