extends CanvasLayer
## Interface visual do TimeSystem. Nenhuma alteração nas regras de tempo.
const SEASON_RULES = preload("res://scripts/world/SeasonRules.gd")
const FRAME: Texture2D = preload("res://assets/ui/clock/wood_clock_frame.png")
const SUN: Texture2D = preload("res://assets/ui/clock/sun.png")
const MOON: Texture2D = preload("res://assets/ui/clock/moon.png")
const DIALS: Array[Texture2D] = [
	preload("res://assets/ui/clock/wood_arc_0.png"),
	preload("res://assets/ui/clock/wood_arc_1.png"),
	preload("res://assets/ui/clock/wood_arc_2.png"),
	preload("res://assets/ui/clock/wood_arc_3.png")
]
const SEASON_ICONS: Array[Texture2D] = [
	preload("res://assets/ui/clock/spring.png"),
	preload("res://assets/ui/clock/summer.png"),
	preload("res://assets/ui/clock/autumn.png"),
	preload("res://assets/ui/clock/winter.png")
]
const RAIN: Texture2D = preload("res://assets/ui/clock/rain.png")
const STORM: Texture2D = preload("res://assets/ui/clock/storm.png")
const SNOW: Texture2D = preload("res://assets/ui/clock/snow.png")
const DESIGN_SIZE := Vector2(218, 116)
const BAR_FRAME: Texture2D = preload("res://assets/ui/clock/bar_clock_frame.png")
const BAR_SKIES: Array[Texture2D] = [
	preload("res://assets/ui/clock/bar_sky_0.png"),
	preload("res://assets/ui/clock/bar_sky_1.png"),
	preload("res://assets/ui/clock/bar_sky_2.png"),
	preload("res://assets/ui/clock/bar_sky_3.png")
]
const BAR_SIZE := Vector2(160, 116)
const BAR_SEASON_AREA := Rect2(9, 7, 142, 16)
const BAR_WEATHER_AREA := Rect2(8, 63, 100, 13)
const BAR_TRACK := Rect2(8, 89, 144, 11)
const MARGIN := 12.0
const INK := Color("#50351f")
const ARC_CENTER := Vector2(55, 61)
const ARC_RADIUS := 37.0
const SEASON_AREA := Rect2(105, 13, 99, 15)
const WEATHER_AREA := Rect2(16, 86, 120, 16)
var _root: Control
var _panel: Control
var _season_icon: TextureRect
var _dial: TextureRect
var _marker: TextureRect
var _period: Label
var _last_minute: int = 360
var _season_index: int = 0
var _season: Label
var _date: Label
var _hour: Label
var _year: Label
var _weather: Label
var _weather_icon: TextureRect
var _regular: SystemFont
var _bold: SystemFont
var _blink_started_ms: int = -1
var _classic_panel: Control
var _bar_panel: Control
var _bar_season_icon: TextureRect
var _bar_season: Label
var _bar_date: Label
var _bar_hour: Label
var _bar_weather_icon: TextureRect
var _bar_weather: Label
var _bar_year: Label
var _bar_sky: TextureRect
var _bar_marker: TextureRect
var _style: int = -1

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 5
	_regular = SystemFont.new()
	_regular.font_names = PackedStringArray(["Segoe UI", "Arial", "Noto Sans", "DejaVu Sans"])
	_bold = SystemFont.new()
	_bold.font_names = _regular.font_names
	_bold.font_weight = 700
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = Control.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.size = DESIGN_SIZE
	_root.add_child(_panel)
	_texture(FRAME, Rect2(Vector2.ZERO, DESIGN_SIZE))
	_dial = _texture(DIALS[0], Rect2(11, 18, 89, 52))
	_marker = _texture(SUN, Rect2(0, 0, 16, 16))
	_period = _label(Rect2(11, 69, 89, 13), 10, true, INK)
	_season_icon = _texture(SEASON_ICONS[0], Rect2(105, 14, 13, 13))
	_season = _label(SEASON_AREA, 12, true, INK)
	_date = _label(Rect2(103, 33, 103, 16), 10, false, INK)
	_hour = _label(Rect2(105, 51, 99, 30), 23, true, Color("#fff0cf"))
	_weather_icon = _texture(SUN, Rect2(16, 87, 13, 13))
	_weather = _label(WEATHER_AREA, 11, false, INK)
	_weather.text = "Ensolarado"
	_year = _label(Rect2(144, 86, 59, 16), 11, true, INK)
	_align_icon_text(_weather_icon, _weather, WEATHER_AREA, _regular, 11)
	_classic_panel = _panel
	_build_bar_panel()
	_refresh_style()
	_set_marker(float(_last_minute))
	get_viewport().size_changed.connect(_layout)
	_layout()

# Segundo layout: painel principal e faixa independente logo abaixo.
func _build_bar_panel() -> void:
	_bar_panel = Control.new()
	_bar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_panel.size = BAR_SIZE
	_root.add_child(_bar_panel)
	_panel = _bar_panel
	_texture(BAR_FRAME, Rect2(Vector2.ZERO, BAR_SIZE))
	_bar_season_icon = _texture(SEASON_ICONS[0], Rect2(9, 9, 12, 12))
	_bar_season = _label(BAR_SEASON_AREA, 11, true, INK)
	_bar_date = _label(Rect2(9, 23, 142, 13), 9, false, INK)
	_bar_hour = _label(Rect2(9, 37, 142, 23), 16, true, Color("#fff0cf"))
	_bar_weather_icon = _texture(SUN, Rect2(8, 64, 11, 11))
	_bar_weather = _label(BAR_WEATHER_AREA, 9, false, INK)
	_bar_year = _label(Rect2(111, 63, 40, 13), 9, true, INK)
	_bar_sky = _texture(BAR_SKIES[0], BAR_TRACK)
	var names: Array[String] = ["Aurora", "Manhã", "Tarde", "Entard.", "Noite"]
	var cell_width: float = BAR_TRACK.size.x / float(names.size())
	for i in range(names.size()):
		var period := _label(Rect2(BAR_TRACK.position.x + i * cell_width, 101, cell_width, 10), 7, false, Color("#ffe6b9"))
		period.text = names[i]
	# O marcador fica acima da paisagem, sem encobrir os nomes dos períodos.
	_bar_marker = _texture(SUN, Rect2(0, 0, 12, 12))
	_bar_weather.text = "Ensolarado"
	_align_icon_text(_bar_weather_icon, _bar_weather, BAR_WEATHER_AREA, _regular, 9)
	_panel = _classic_panel

func _refresh_style() -> void:
	var selected := clampi(int(Settings.values.get("clock_style", 0)), 0, 1)
	if selected == _style: return
	_style = selected
	_classic_panel.visible = _style == 0
	_bar_panel.visible = _style == 1

func _process(_delta: float) -> void:
	if not is_instance_valid(_hour): return
	_refresh_style()
	var clock := get_parent()
	var visual_minute: float = float(_last_minute)
	if is_instance_valid(clock) and clock.has_method("get_visual_minute"):
		visual_minute = float(clock.call("get_visual_minute"))
	_set_marker(visual_minute)
	var stopped := is_instance_valid(clock) and clock.has_method("is_clock_stopped") and bool(clock.call("is_clock_stopped"))
	if not stopped:
		_blink_started_ms = -1
		_hour.modulate.a = 1.0
		_bar_hour.modulate.a = 1.0
		return
	var now := Time.get_ticks_msec()
	if _blink_started_ms < 0: _blink_started_ms = now
	var phase := float(now - _blink_started_ms) / 1000.0 * TAU / 1.1
	_hour.modulate.a = 0.58 + 0.42 * cos(phase)
	_bar_hour.modulate.a = _hour.modulate.a

# Arco do dia jogável: 06h à esquerda, 12h no topo, 18h no quadrante direito,
# e 02h no extremo direito. A mesma escala está pintada nos quatro sprites.
func _arc_fraction(minute: float) -> float:
	var m := clampf(minute, 360.0, 1560.0)
	if m <= 720.0:
		return (m - 360.0) / 360.0 * 0.5
	if m <= 1080.0:
		return 0.5 + (m - 720.0) / 360.0 * 0.28
	return 0.78 + (m - 1080.0) / 480.0 * 0.22

func _set_marker(minute: float) -> void:
	var angle := _arc_fraction(minute) * PI
	var point := ARC_CENTER + Vector2(-cos(angle), -sin(angle)) * ARC_RADIUS
	_marker.position = point - _marker.size * 0.5
	var periods: Array = SEASON_RULES.light_periods(_season_index)
	var is_night := minute < float(periods[0]) or minute >= float(periods[3])
	_marker.texture = MOON if is_night else SUN
	_bar_marker.texture = _marker.texture
	# Cada faixa tem a mesma largura para acomodar os nomes; a posição
	# interpola dentro da faixa segundo os horários reais da estação.
	var progress := _bar_fraction(minute, periods)
	_bar_marker.position = Vector2(clampf(BAR_TRACK.position.x + progress * BAR_TRACK.size.x, BAR_TRACK.position.x + 6.0, BAR_TRACK.end.x - 6.0) - _bar_marker.size.x * 0.5, BAR_TRACK.position.y - 3.0)

func _bar_fraction(minute: float, periods: Array) -> float:
	var bounds: Array[float] = [360.0, float(periods[1]), 720.0, float(periods[2]), float(periods[3]), 1560.0]
	var m := clampf(minute, bounds[0], bounds[5])
	for i in range(5):
		if m <= bounds[i + 1]:
			return (float(i) + inverse_lerp(bounds[i], bounds[i + 1], m)) / 5.0
	return 1.0

func _layout() -> void:
	var available: Vector2 = get_viewport().get_visible_rect().size
	for panel in [_classic_panel, _bar_panel]:
		var panel_size: Vector2 = DESIGN_SIZE if panel == _classic_panel else BAR_SIZE
		var factor: float = minf(1.0, minf(maxf(1.0, available.x - MARGIN * 2.0) / panel_size.x, maxf(1.0, available.y - MARGIN * 2.0) / panel_size.y))
		panel.scale = Vector2.ONE * factor
		panel.position = Vector2(maxf(0.0, available.x - MARGIN - panel_size.x * factor), MARGIN)

func _texture(texture: Texture2D, bounds: Rect2) -> TextureRect:
	var item := TextureRect.new()
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item.stretch_mode = TextureRect.STRETCH_SCALE
	item.texture = texture
	_panel.add_child(item)
	item.position = bounds.position
	item.size = bounds.size
	return item

func _label(bounds: Rect2, font_size: int, bold: bool, color: Color) -> Label:
	var item := Label.new()
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.add_theme_font_override("font", _bold if bold else _regular)
	item.add_theme_font_size_override("font_size", font_size)
	item.add_theme_color_override("font_color", color)
	item.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_panel.add_child(item)
	item.position = bounds.position
	item.size = bounds.size
	return item

# Centraliza o conjunto de ícone + texto, não apenas o texto.
func _align_icon_text(icon: TextureRect, label: Label, area: Rect2, font: Font, font_size: int) -> void:
	var gap := 3.0
	var width := minf(ceilf(font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x) + 2.0, area.size.x - icon.size.x - gap)
	var total := icon.size.x + gap + width
	var x := area.position.x + (area.size.x - total) * 0.5
	icon.position = Vector2(x, area.position.y + (area.size.y - icon.size.y) * 0.5)
	label.position = Vector2(x + icon.size.x + gap, area.position.y)
	label.size = Vector2(width, area.size.y)

func update_clock(season_index: int, season_name: String, day: int, weekday: String, year: int, display_time: String, minute_of_day: int) -> void:
	_season_index = clampi(season_index, 0, SEASON_ICONS.size() - 1)
	_season_icon.texture = SEASON_ICONS[_season_index]
	_season.text = season_name
	_align_icon_text(_season_icon, _season, SEASON_AREA, _bold, 12)
	_date.text = "%s, %d" % [weekday, day]
	_year.text = "Ano %d" % year
	_hour.text = display_time
	_last_minute = minute_of_day
	_dial.texture = DIALS[_season_index]
	_bar_season_icon.texture = SEASON_ICONS[_season_index]
	_bar_season.text = season_name
	_align_icon_text(_bar_season_icon, _bar_season, BAR_SEASON_AREA, _bold, 11)
	_bar_date.text = _date.text
	_bar_year.text = _year.text
	_bar_hour.text = display_time
	_bar_sky.texture = BAR_SKIES[_season_index]
	_set_marker(float(minute_of_day))
	var periods: Array = SEASON_RULES.light_periods(_season_index)
	if minute_of_day >= 1440 or minute_of_day < int(periods[0]):
		_period.text = "Madrugada"
	elif minute_of_day < int(periods[1]):
		_period.text = "Amanhecer"
	elif minute_of_day < 720:
		_period.text = "Manhã"
	elif minute_of_day < int(periods[2]):
		_period.text = "Tarde"
	elif minute_of_day < int(periods[3]):
		_period.text = "Entardecer"
	else:
		_period.text = "Noite"

func update_weather(value: String) -> void:
	_weather.text = value
	match value:
		"Chuva": _weather_icon.texture = RAIN
		"Tempestade": _weather_icon.texture = STORM
		"Neve": _weather_icon.texture = SNOW
		_: _weather_icon.texture = SUN
	_align_icon_text(_weather_icon, _weather, WEATHER_AREA, _regular, 11)
	_bar_weather.text = value
	_bar_weather_icon.texture = _weather_icon.texture
	_align_icon_text(_bar_weather_icon, _bar_weather, BAR_WEATHER_AREA, _regular, 9)
