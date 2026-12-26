extends Control
## V1.10.3 — dificuldade progressiva, mantendo a interface compacta.
const RUNNING: int = 0
const WON: int = 1
const LOST: int = -1

const PANEL_SIZE := Vector2(154, 378)
const UI_SCALE := 0.60
# Multiplicadores por raridade: comum, incomum, raro, épico, lendário.
const TIER_GAIN: Array[float] = [0.86, 0.80, 0.73, 0.66, 0.60]
const TIER_LOSS: Array[float] = [1.38, 1.55, 1.75, 1.95, 2.15]
const TIER_SPEED: Array[float] = [1.20, 1.28, 1.37, 1.47, 1.58]
const TIER_START: Array[float] = [0.15, 0.14, 0.12, 0.10, 0.09]
var _rarity_tier: int = 0
const SCREEN_MARGIN := 12.0
const PLAYER_GAP := 8.0
const TRACK := Rect2(56, 22, 49, 316)
const METER := Rect2(122, 21, 10, 318)
const FRAMES: Array[Texture2D] = [
	preload("res://assets/ui/fishing/minigame_tier_1.png"),
	preload("res://assets/ui/fishing/minigame_tier_2.png"),
	preload("res://assets/ui/fishing/minigame_tier_3.png"),
	preload("res://assets/ui/fishing/minigame_tier_4.png"),
	preload("res://assets/ui/fishing/minigame_tier_5.png"),
	preload("res://assets/ui/fishing/minigame_tier_6.png"),
]
var _frame: Texture2D

var _player: CharacterBody2D
var _profile: Dictionary = {}
var _species: Dictionary = {}
var _rod_tier: int = 1
var _fish_icon: Texture2D
var _zone_size: float = 0.22
var _zone: float = 0.0
var _zone_velocity: float = 0.0
var _fish: float = 0.43
var _fish_target: float = 0.43
var _fish_velocity: float = 0.0
var _progress: float = 0.25
var _change_left: float = 0.0
var _inside: bool = true
var _held: bool = false
var _active: bool = false
var _elapsed: float = 0.0
var _gain: float = 0.14
var _loss: float = 0.085

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# FishingMinigame -> CanvasLayer -> FishingController -> Player.
	var ancestor: Node = get_parent()
	while ancestor != null and not (ancestor is CharacterBody2D):
		ancestor = ancestor.get_parent()
	_player = ancestor as CharacterBody2D
	hide()

func begin(profile: Dictionary, rod: Dictionary, gain: float, loss: float) -> void:
	_profile = profile.duplicate(true)
	_species = _profile.get("species", {}).duplicate(true)
	_rod_tier = clampi(int(rod.get("tier", 1)), 1, 6)
	_rarity_tier = clampi(int(_species.get("rarity_index", 0)), 0, 4)
	_frame = FRAMES[_rod_tier - 1]
	var icon_path := str(_species.get("icon", ""))
	_fish_icon = load(icon_path) as Texture2D if not icon_path.is_empty() else null
	_zone_size = clampf(0.22 * float(rod.get("capture_multiplier", 1.0)), 0.12, 0.55)
	_fish = 0.43
	_fish_target = _fish
	_zone = clampf(_fish - _zone_size * 0.5, 0.0, 1.0 - _zone_size)
	_zone_velocity = 0.0
	_fish_velocity = 0.0
	_progress = clampf(TIER_START[_rarity_tier] + float(rod.get("initial_capture_bonus", 0.0)), 0.0, 0.95)
	_choose_target()
	if absf(_fish_target - _fish) < 0.08:
		_fish_target = 0.65 if randf() < 0.5 else 0.22
	_fish_velocity = signf(_fish_target - _fish) * 0.12
	_elapsed = 0.0
	_inside = true
	_held = false
	_gain = maxf(0.01, gain * TIER_GAIN[_rarity_tier])
	_loss = maxf(0.01, loss * TIER_LOSS[_rarity_tier])
	_active = true
	show()
	queue_redraw()

func close_game() -> void:
	_active = false
	_held = false
	_species.clear()
	_fish_icon = null
	hide()

func set_pull(held: bool) -> void:
	_held = held and _active

func tick(delta: float) -> int:
	if not _active:
		return RUNNING
	var remaining := minf(maxf(delta, 0.0), 0.15)
	while remaining > 0.00001:
		var dt := minf(remaining, 1.0 / 120.0)
		remaining -= dt
		_step(dt)
		if _progress >= 1.0:
			_active = false
			return WON
		if _progress <= 0.0:
			_active = false
			return LOST
	queue_redraw()
	return RUNNING

func _step(dt: float) -> void:
	_elapsed += dt
	_zone_velocity += (3.2 if _held else -2.8) * dt
	_zone_velocity *= exp(-2.9 * dt)
	_zone_velocity = clampf(_zone_velocity, -0.92, 1.05)
	_zone += _zone_velocity * dt
	var top := 1.0 - _zone_size
	if _zone <= 0.0:
		_zone = 0.0
		_zone_velocity = maxf(0.0, _zone_velocity)
	elif _zone >= top:
		_zone = top
		_zone_velocity = minf(0.0, _zone_velocity)
	_change_left -= dt
	if _change_left <= 0.0:
		_choose_target()
	var speed := _effective_speed()
	var desired := clampf((_fish_target - _fish) * 4.2, -0.82 * speed, 0.82 * speed)
	_fish_velocity = move_toward(_fish_velocity, desired, (2.0 + 1.2 * speed) * dt)
	_fish = clampf(_fish + _fish_velocity * dt, 0.045, 0.955)
	_inside = _fish >= _zone and _fish <= _zone + _zone_size
	_progress = clampf(_progress + (_gain if _inside else -_loss) * dt, 0.0, 1.0)

func _effective_speed() -> float:
	return clampf(float(_profile.get("speed", 1.0)) * TIER_SPEED[_rarity_tier], 0.3, 2.65)

func _choose_target() -> void:
	var speed := _effective_speed()
	var bias := float(_profile.get("vertical_bias", 0.0))
	var min_travel := 0.18 + 0.035 * float(_rarity_tier)
	var jump := randf() < clampf(float(_profile.get("jump_chance", 0.12)) + 0.045 * float(_rarity_tier), 0.0, 0.85)
	if jump:
		if bias > 0.1 and _fish < 0.68:
			_fish_target = randf_range(0.75, 0.955)
		elif bias < -0.1 and _fish > 0.32:
			_fish_target = randf_range(0.045, 0.25)
		else:
			_fish_target = randf_range(0.70, 0.955) if _fish < 0.5 else randf_range(0.045, 0.30)
	else:
		var spread := 0.22 + 0.17 * speed
		_fish_target = clampf(_fish + randf_range(-spread, spread) + bias * 0.12, 0.045, 0.955)
	# Evita vários alvos quase iguais: o peixe precisa sair da região atual.
	if absf(_fish_target - _fish) < min_travel:
		var direction := 1.0 if _fish < 0.5 else -1.0
		_fish_target = _fish + direction * randf_range(min_travel, minf(0.49, min_travel + 0.20))
	_fish_target = clampf(_fish_target, 0.045, 0.955)
	# Dá tempo para arrancadas reais, em vez de trocar o alvo antes de o peixe sair do lugar.
	var interval := maxf(0.48, float(_profile.get("change_interval", 0.8)) * randf_range(0.78, 1.20))
	var travel_time := absf(_fish_target - _fish) / maxf(0.25, 0.82 * speed)
	_change_left = maxf(interval, travel_time + 0.14)

func _draw() -> void:
	if not _active:
		return
	var available := size
	if available.x <= 0.0 or available.y <= 0.0:
		return
	# Dimensões limitadas mesmo em telas grandes; escala menor em janelas pequenas.
	var scale_ui := minf(UI_SCALE, minf((available.x - SCREEN_MARGIN * 2.0) / PANEL_SIZE.x, (available.y - SCREEN_MARGIN * 2.0) / PANEL_SIZE.y))
	if scale_ui <= 0.0:
		return
	var origin := _panel_origin(available, scale_ui)
	draw_set_transform(origin, 0.0, Vector2.ONE * scale_ui)
	draw_texture(_frame, Vector2.ZERO)
	_draw_track_area()
	draw_set_transform(Vector2.ZERO)

func _panel_origin(available: Vector2, scale_ui: float) -> Vector2:
	var panel_extent := PANEL_SIZE * scale_ui
	var anchor := available * 0.5
	var half_player_width := 32.0
	if is_instance_valid(_player):
		# Transforma a posição do personagem do canvas do mundo para o canvas da UI.
		# Inclui o zoom e o deslocamento da Camera2D, sem depender da resolução.
		var player_to_ui: Transform2D = get_global_transform_with_canvas().affine_inverse() * _player.get_global_transform_with_canvas()
		anchor = player_to_ui * Vector2.ZERO
		var edge: Vector2 = player_to_ui * Vector2(30.0, 0.0)
		half_player_width = absf(edge.x - anchor.x)
	var right_x := anchor.x + half_player_width + PLAYER_GAP
	var left_x := anchor.x - half_player_width - PLAYER_GAP - panel_extent.x
	var panel_x := right_x if right_x + panel_extent.x <= available.x - SCREEN_MARGIN else left_x
	# Evita cortes nas bordas, inclusive durante movimentação suave da câmera.
	panel_x = clampf(panel_x, SCREEN_MARGIN, maxf(SCREEN_MARGIN, available.x - SCREEN_MARGIN - panel_extent.x))
	var panel_y := clampf(anchor.y - panel_extent.y * 0.5, SCREEN_MARGIN, maxf(SCREEN_MARGIN, available.y - SCREEN_MARGIN - panel_extent.y))
	return Vector2(panel_x, panel_y).round()

func _draw_track_area() -> void:
	var zone_top := roundf(TRACK.end.y - (_zone + _zone_size) * TRACK.size.y)
	var zone_bottom := roundf(TRACK.end.y - _zone * TRACK.size.y)
	var zone_rect := Rect2(TRACK.position.x + 2.0, zone_top, TRACK.size.x - 4.0, zone_bottom - zone_top)
	var color := Color("#9ce66b") if _inside else Color("#7fbb55")
	draw_rect(zone_rect, Color("#38613b"))
	draw_rect(Rect2(zone_rect.position + Vector2(2, 2), zone_rect.size - Vector2(4, 4)), color)
	draw_rect(Rect2(zone_rect.position + Vector2(3, 2), Vector2(zone_rect.size.x - 6, 2)), Color("#e0f6ae"))
	var center := Vector2(TRACK.get_center().x, TRACK.end.y - _fish * TRACK.size.y).round()
	if _fish_icon != null:
		draw_texture_rect(_fish_icon, Rect2(center - Vector2(14, 14), Vector2(28, 28)), false)
	else:
		draw_rect(Rect2(center - Vector2(7, 3), Vector2(14, 6)), Color("#efc673"))
	var fill_height := roundf(METER.size.y * _progress)
	if fill_height > 0.0:
		var fill_rect := Rect2(METER.position.x, METER.end.y - fill_height, METER.size.x, fill_height)
		draw_rect(fill_rect, Color("#a7e25a") if _inside else Color("#d6c652"))
		draw_rect(Rect2(fill_rect.position, Vector2(2.0, fill_height)), Color("#e7f7a2"))
