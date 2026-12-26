extends Control
## In-scene modal, independent of the OS/Godot Window decoration.
var _message: String
var _action: Callable
var _previous_focus: Control
var _panel: PanelContainer
var _cancel: Button
var _confirm: Button
var _closed := false
var _font: SystemFont
var _title_font: SystemFont

func configure(message: String, action: Callable, previous_focus: Control) -> void:
	_message = message
	_action = action
	_previous_focus = previous_focus

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 100
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_font = SystemFont.new()
	_font.font_names = PackedStringArray(["Trebuchet MS", "Segoe UI", "DejaVu Sans", "Arial"])
	_font.font_weight = 600
	_font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	_title_font = SystemFont.new()
	_title_font.font_names = PackedStringArray(["Georgia", "Cambria", "DejaVu Serif", "Times New Roman"])
	_title_font.font_weight = 700
	_title_font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	var shade := ColorRect.new()
	shade.color = Color(0.08, 0.045, 0.022, 0.48)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_panel.add_theme_stylebox_override("panel", _wood(Color("51311f"), Color("e6b36e"), 15.0, 5))
	add_child(_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	_panel.add_child(content)
	var title := _label("Confirmação", 26, true)
	content.add_child(title)
	var rule := ColorRect.new()
	rule.color = Color("d1a16b")
	rule.custom_minimum_size.y = 1
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(rule)
	var message := _label(_message, 20)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.custom_minimum_size = Vector2(320, 53)
	content.add_child(message)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	content.add_child(row)
	_confirm = _make_button("Confirmar", true)
	_cancel = _make_button("Cancelar", false)
	row.add_child(_confirm)
	row.add_child(_cancel)
	_confirm.pressed.connect(_finish.bind(true))
	_cancel.pressed.connect(_finish.bind(false))
	# Prevent keyboard/controller focus from escaping the dialog.
	for pair in [[_confirm, _cancel], [_cancel, _confirm]]:
		var current: Button = pair[0]
		var other: Button = pair[1]
		var path := current.get_path_to(other)
		current.focus_next = path
		current.focus_previous = path
		current.focus_neighbor_left = path
		current.focus_neighbor_right = path
		current.focus_neighbor_top = current.get_path_to(current)
		current.focus_neighbor_bottom = current.get_path_to(current)
	resized.connect(_layout)
	_panel.minimum_size_changed.connect(_layout)
	_layout()
	_cancel.call_deferred("grab_focus")

func _label(value: String, font_size: int, heading: bool = false) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", _title_font if heading else _font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("fff1bd") if heading else Color("fff2d7"))
	label.add_theme_color_override("font_outline_color", Color("432619"))
	label.add_theme_constant_override("outline_size", 3)
	return label

func _wood(fill: Color, edge: Color, margin: float, shadow_size: int = 3) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(2)
	style.border_width_bottom = 3
	style.set_corner_radius_all(8)
	style.set_content_margin_all(margin)
	style.shadow_color = Color(0.13, 0.065, 0.025, 0.75)
	style.shadow_size = shadow_size
	style.shadow_offset = Vector2(0, 3)
	return style

func _make_button(value: String, primary: bool) -> Button:
	var b := Button.new()
	b.text = value
	b.custom_minimum_size = Vector2(145, 42)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", _font)
	b.add_theme_font_size_override("font_size", 19)
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(key, Color("fff2d7"))
	b.add_theme_color_override("font_outline_color", Color("432619"))
	b.add_theme_constant_override("outline_size", 3)
	b.add_theme_stylebox_override("normal", _wood(Color("94582e") if primary else Color("704429"), Color("e6b36e"), 6.0))
	b.add_theme_stylebox_override("hover", _wood(Color("ae7138"), Color("ffe09a"), 6.0))
	b.add_theme_stylebox_override("pressed", _wood(Color("70401f"), Color("ffe2a1"), 6.0))
	b.add_theme_stylebox_override("hover_pressed", _wood(Color("92582c"), Color("ffe2a1"), 6.0))
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color.TRANSPARENT
	focus.border_color = Color("ffe2a1")
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(8)
	focus.set_expand_margin_all(2)
	focus.set_content_margin_all(0)
	b.add_theme_stylebox_override("focus", focus)
	return b

func _layout() -> void:
	if not is_instance_valid(_panel) or size.x <= 0.0 or size.y <= 0.0:
		return
	var logical := _panel.get_combined_minimum_size()
	logical.x = maxf(logical.x, 370.0)
	var factor := minf(1.0, minf(maxf(1.0, size.x - 32.0) / logical.x, maxf(1.0, size.y - 32.0) / maxf(1.0, logical.y)))
	_panel.size = logical
	_panel.scale = Vector2.ONE * factor
	_panel.position = ((size - logical * factor) * 0.5).round()

func _input(event: InputEvent) -> void:
	if _closed or not is_visible_in_tree():
		return
	# Consume Escape before PauseManager's unhandled input can resume gameplay.
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		_finish(false)

func _finish(accepted: bool) -> void:
	if _closed:
		return
	_closed = true
	MenuAudio.play_click()
	hide()
	queue_free()
	if accepted and _action.is_valid():
		_action.call()
	elif is_instance_valid(_previous_focus) and _previous_focus.is_visible_in_tree():
		_previous_focus.call_deferred("grab_focus")
