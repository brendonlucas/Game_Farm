extends "res://scripts/Menu.gd"
## Restyles secondary pages without replacing the existing menu/save logic.
const LandscapeBackground = preload("res://scripts/ui/AnimatedMenuBackground.gd")
var _heading_font: SystemFont
var _shade: TextureRect
var _wide_page: bool = false
var _world_page: bool = false
var _target_width: float = 420.0
var _layout_pending: bool = false

func _ready() -> void:
	_world_page = return_page == "World"
	_wide_page = page in ["NewGameMenu", "LoadGameMenu", "SettingsMenu"]
	match page:
		"NewGameMenu": _target_width = 880.0
		"LoadGameMenu": _target_width = 820.0
		"SettingsMenu": _target_width = 740.0
		"PauseMenu": _target_width = 310.0
		"MultiplayerMenu": _target_width = 400.0
		"CreditsMenu": _target_width = 460.0
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	theme = _make_landscape_theme()
	if _world_page:
		# Keep the actual paused farm visible. No animated title-screen scene here.
		var dim := ColorRect.new()
		dim.color = Color(0.045, 0.027, 0.018, 0.73 if _wide_page else 0.58)
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dim)
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		var animated := LandscapeBackground.new()
		animated.name = "AnimatedBackground"
		add_child(animated)
		_add_readability_gradient()
	body = VBoxContainer.new()
	body.name = "SecondaryMenuContent"
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_theme_constant_override("separation", 10 if _wide_page else 12)
	add_child(body)
	# All these methods are inherited: creation, loading, configuration and pause.
	match page:
		"NewGameMenu": new_game()
		"LoadGameMenu": load_game()
		"SettingsMenu": settings()
		"MultiplayerMenu": multiplayer()
		"CreditsMenu": credits()
		"PauseMenu": pause_page()
		_: main()
	_style_content(body)
	resized.connect(_schedule_layout)
	body.minimum_size_changed.connect(_schedule_layout)
	_layout_content()
	body.modulate.a = 0.0
	create_tween().tween_property(body, "modulate:a", 1.0, 0.25)

func _add_readability_gradient() -> void:
	_shade = TextureRect.new()
	_shade.name = "ReadabilityGradient"
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shade.stretch_mode = TextureRect.STRETCH_SCALE
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.56, 0.76, 1.0])
	ramp.colors = PackedColorArray([
		Color(0.07, 0.045, 0.025, 0.74 if _wide_page else 0.60),
		Color(0.07, 0.045, 0.025, 0.68 if _wide_page else 0.42),
		Color(0.07, 0.045, 0.025, 0.48 if _wide_page else 0.20),
		Color(0.07, 0.045, 0.025, 0.0)])
	var gradient := GradientTexture2D.new()
	gradient.gradient = ramp
	gradient.width = 512
	gradient.height = 8
	gradient.fill_from = Vector2(0, 0.5)
	gradient.fill_to = Vector2(1, 0.5)
	_shade.texture = gradient
	add_child(_shade)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _schedule_layout() -> void:
	if _layout_pending: return
	_layout_pending = true
	_layout_content.call_deferred()

func _layout_content() -> void:
	_layout_pending = false
	if not is_instance_valid(body) or size.x <= 0.0 or size.y <= 0.0: return
	var minimum := body.get_combined_minimum_size()
	var logical := Vector2(maxf(_target_width, minimum.x), minimum.y)
	if _wide_page:
		logical.y = maxf(logical.y, 570.0 if page == "SettingsMenu" else 540.0)
	var edge := maxf(12.0, size.x * 0.045)
	var factor := minf(1.0, minf((size.x - edge * 2.0) / maxf(1.0, logical.x), (size.y - 32.0) / maxf(1.0, logical.y)))
	factor = maxf(0.05, factor)
	body.size = logical
	body.scale = Vector2.ONE * factor
	var visual := logical * factor
	var left := (size.x - visual.x) * 0.5 if _world_page else edge
	body.position = Vector2(left, maxf(8.0, (size.y - visual.y) * 0.5)).round()
	if is_instance_valid(_shade):
		_shade.anchor_right = clampf((left + visual.x + size.x * (0.20 if _wide_page else 0.18)) / size.x, 0.0, 1.0)
		_shade.offset_right = 0.0

# Replace the inherited heading plaque with a free-standing title.
func heading(text: String) -> void:
	var title := Label.new()
	title.text = text.capitalize()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_theme_font_override("font", _heading_font)
	title.add_theme_font_size_override("font_size", 36 if _wide_page else 40)
	title.add_theme_color_override("font_color", Color("fff1bd"))
	title.add_theme_color_override("font_outline_color", Color("4b2919"))
	title.add_theme_constant_override("outline_size", 8)
	title.add_theme_color_override("font_shadow_color", Color(0.12, 0.06, 0.03, 0.65))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 3)
	body.add_child(title)

func _wood(fill: Color, edge: Color, shadow: Color, margin: float = 7.0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(2)
	style.border_width_bottom = 3
	style.set_corner_radius_all(8)
	style.shadow_color = shadow
	style.shadow_size = 3
	style.shadow_offset = Vector2(0, 3)
	style.set_content_margin_all(margin)
	return style

func _focus_ring() -> StyleBoxFlat:
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color.TRANSPARENT
	focus.border_color = Color("ffe2a1")
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(8)
	focus.set_expand_margin_all(2)
	focus.set_content_margin_all(0)
	return focus

func _make_landscape_theme() -> Theme:
	# Retain existing check/slider textures and controls, change only presentation.
	var t := MenuStyle.make()
	var regular := SystemFont.new()
	regular.font_names = PackedStringArray(["Trebuchet MS", "Segoe UI", "DejaVu Sans", "Arial"])
	regular.font_weight = 600
	regular.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	_heading_font = SystemFont.new()
	_heading_font.font_names = PackedStringArray(["Georgia", "Cambria", "DejaVu Serif", "Times New Roman"])
	_heading_font.font_weight = 700
	_heading_font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	t.default_font = regular
	t.default_font_size = 17 if _wide_page else 20
	var cream := Color("fff2d7")
	var outline := Color("432619")
	for kind in ["Label", "Button", "OptionButton", "CheckButton", "CheckBox", "ColorPickerButton", "LineEdit", "TabBar"]:
		t.set_color("font_color", kind, cream)
		t.set_color("font_outline_color", kind, outline)
		t.set_constant("outline_size", kind, 3)
	for kind in ["Button", "OptionButton", "CheckButton", "CheckBox", "ColorPickerButton"]:
		for key in ["font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			t.set_color(key, kind, Color("fff5d9"))
		t.set_color("font_disabled_color", kind, Color("c4b29b"))
	for kind in ["Button", "OptionButton", "ColorPickerButton"]:
		t.set_stylebox("normal", kind, _wood(Color("8a512de8"), Color("e6b36e"), Color("472919"), 6))
		t.set_stylebox("hover", kind, _wood(Color("ae7138"), Color("ffe09a"), Color("5e341a"), 6))
		t.set_stylebox("pressed", kind, _wood(Color("70401f"), Color("ffe2a1"), Color("3c2013"), 6))
		t.set_stylebox("hover_pressed", kind, _wood(Color("92582c"), Color("ffe2a1"), Color("3c2013"), 6))
		t.set_stylebox("disabled", kind, _wood(Color("49392ed9"), Color("9e8261"), Color("3d2b20"), 6))
		t.set_stylebox("focus", kind, _focus_ring())
	for kind in ["CheckButton", "CheckBox"]:
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			t.set_stylebox(state, kind, StyleBoxEmpty.new())
		t.set_stylebox("focus", kind, _focus_ring())
	var input_style := _wood(Color("38281fe6"), Color("c8955b"), Color("27180f88"), 7)
	t.set_stylebox("normal", "LineEdit", input_style)
	t.set_stylebox("read_only", "LineEdit", input_style)
	t.set_stylebox("focus", "LineEdit", _focus_ring())
	t.set_color("caret_color", "LineEdit", cream)
	t.set_color("font_placeholder_color", "LineEdit", Color("d1b99a"))
	t.set_color("font_selected_color", "LineEdit", Color("fff9e5"))
	t.set_color("selection_color", "LineEdit", Color("a76a32"))
	t.set_stylebox("panel", "PanelContainer", _wood(Color("432a20dc"), Color("d2a06a"), Color("26170fb0"), 12))
	t.set_stylebox("panel", "TabContainer", StyleBoxEmpty.new())
	t.set_stylebox("panel", "PopupMenu", _wood(Color("51311f"), Color("d6a465"), Color("301a10")))
	t.set_stylebox("hover", "PopupMenu", _wood(Color("986033"), Color("e6b36e"), Color("301a10"), 4))
	t.set_color("font_color", "PopupMenu", cream)
	t.set_color("font_hover_color", "PopupMenu", Color.WHITE)
	t.set_color("font_disabled_color", "PopupMenu", Color("c4b29b"))
	t.set_stylebox("panel", "AcceptDialog", _wood(Color("51311f"), Color("e6b36e"), Color("301a10"), 15))
	for kind in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", kind, _wood(Color("493121a6"), Color("95643a"), Color.TRANSPARENT, 3))
		for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
			t.set_stylebox(state, kind, _wood(Color("c18d54"), Color("f1c784"), Color.TRANSPARENT, 3))
	# Small separator instead of the large enclosing menu frame.
	var separator := StyleBoxFlat.new()
	separator.bg_color = Color("d3ad7799")
	separator.set_content_margin_all(1)
	t.set_stylebox("separator", "HSeparator", separator)
	t.set_constant("separation", "VBoxContainer", 9)
	t.set_constant("separation", "HBoxContainer", 10)
	return t

func _style_content(node: Node) -> void:
	# Adapt legacy local color/style overrides without touching signal connections.
	if node is Button:
		var b := node as Button
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		if b.has_theme_stylebox_override("normal"):
			b.add_theme_stylebox_override("normal", theme.get_stylebox("normal", "Button"))
		if b.has_theme_color_override("font_color"):
			b.add_theme_color_override("font_color", Color("fff2d7"))
	elif node is PanelContainer:
		var card := node as PanelContainer
		card.add_theme_stylebox_override("panel", theme.get_stylebox("panel", "PanelContainer"))
	elif node is TextureRect:
		# Character and save thumbnails are pixel art; the UI fonts are not.
		(node as TextureRect).texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if node is ScrollContainer and node.get_parent() == body:
		var scroll := node as ScrollContainer
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		if page == "LoadGameMenu":
			scroll.custom_minimum_size.y = 180.0
			scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	for child in node.get_children():
		_style_content(child)


# Confirmation overlay shared by the animated main and secondary menus.
func confirm(text: String, action: Callable) -> void:
	if is_instance_valid(get_node_or_null("StyledConfirmation")):
		return
	var dialog := preload("res://scripts/ui/StyledConfirmation.gd").new()
	dialog.name = "StyledConfirmation"
	dialog.configure(text, action, get_viewport().gui_get_focus_owner())
	add_child(dialog)
