extends CanvasLayer
## Feedback independente do inventário; não captura cliques nem modifica pausa.
var _panel: PanelContainer
var _label: Label
var _remaining := 0.0

func _ready() -> void:
	layer = 86
	process_mode = Node.PROCESS_MODE_ALWAYS
	var base := Control.new()
	add_child(base)
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel = PanelContainer.new()
	base.add_child(_panel)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_panel.offset_left = -300
	_panel.offset_right = -18
	_panel.offset_top = -128
	_panel.offset_bottom = -76
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#f4dfb6")
	style.border_color = Color("#805633")
	style.set_border_width_all(2)
	style.set_corner_radius_all(7)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: style.set_content_margin(side, 8)
	_panel.add_theme_stylebox_override("panel", style)
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 15)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_label)
	clear()

func announce(npc_name: String, delta: int, before: int, after: int, capacity: int = 10) -> void:
	if not is_instance_valid(_panel) or delta == 0: return
	_label.text = "%s\n%+d amizade" % [npc_name, delta]
	if before != after: _label.text += "  •  %d/%d corações" % [after, capacity]
	_label.add_theme_color_override("font_color", Color("#3e713e") if delta > 0 else Color("#a0443b"))
	_remaining = 3.0
	_panel.modulate.a = 1.0
	_panel.show()
	set_process(true)

func clear() -> void:
	_remaining = 0.0
	if is_instance_valid(_panel): _panel.hide()
	set_process(false)

func _process(delta: float) -> void:
	if get_tree().paused:
		_panel.hide()
		return
	_remaining -= delta
	if _remaining <= 0.0:
		clear()
		return
	_panel.show()
	_panel.modulate.a = minf(1.0, _remaining / 0.45)
