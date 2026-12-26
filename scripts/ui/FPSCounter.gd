extends CanvasLayer
## Uma única sobreposição persistente, independente da cena e do limite de FPS.
const SAMPLE_INTERVAL := 0.5
var _panel: PanelContainer
var _label: Label
var _timer: Timer

func _ready() -> void:
	layer = 99
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_panel)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_panel.offset_left = 12.0
	_panel.offset_right = 104.0
	_panel.offset_top = -48.0
	_panel.offset_bottom = -20.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.09, 0.07, 0.83)
	style.border_color = Color("#8e795b")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.set_content_margin_all(4.0)
	_panel.add_theme_stylebox_override("panel", style)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 14)
	_panel.add_child(_label)
	_timer = Timer.new()
	_timer.wait_time = SAMPLE_INTERVAL
	_timer.ignore_time_scale = true
	_timer.timeout.connect(_refresh)
	add_child(_timer)
	set_enabled(false)

func set_enabled(enabled: bool) -> void:
	if not is_instance_valid(_panel): return
	_panel.visible = enabled
	if enabled:
		_refresh()
		_timer.start()
	else:
		_timer.stop()

static func fps_color(fps: int) -> Color:
	if fps >= 60: return Color("#a4e69a")
	if fps >= 30: return Color("#f4d27b")
	return Color("#ff9390")

func _refresh() -> void:
	var fps := Engine.get_frames_per_second()
	_label.text = "%d FPS" % fps
	_label.add_theme_color_override("font_color", fps_color(fps))
