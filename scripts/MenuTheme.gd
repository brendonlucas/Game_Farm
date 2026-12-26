extends RefCounted

static func make() -> Theme:
	var t := Theme.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Pixel Operator", "Fixedsys", "Verdana", "Arial"])
	font.font_weight = 600
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	t.default_font = font
	t.default_font_size = 21

	for type in ["Button", "OptionButton", "CheckButton", "Label", "LineEdit", "TabBar"]:
		t.set_color("font_color", type, Color("4e2d18"))
	for type in ["Button", "OptionButton", "CheckButton", "TabBar"]:
		t.set_color("font_hover_color", type, Color("fff0cf"))
		t.set_color("font_pressed_color", type, Color("fff0cf"))
		t.set_color("font_disabled_color", type, Color("937c62"))

	for type in ["Button", "OptionButton"]:
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			var color := Color("d5a16a")
			if state == "hover": color = Color("a45e32")
			if state == "pressed": color = Color("955e34")
			if state == "disabled": color = Color("c7b08b")
			if state == "focus": color = Color(0, 0, 0, 0)
			t.set_stylebox(state, type, frame(color, Color("6a3a1f"), 3))

	t.set_stylebox("panel", "PanelContainer", frame(Color("efc789"), Color("75442a"), 8))
	t.set_stylebox("normal", "LineEdit", frame(Color("f4deb1"), Color("8f5a31"), 3))

	# TabContainer and tabs
	t.set_stylebox("panel", "TabContainer", frame(Color("efc789"), Color("efc789"), 0))
	t.set_stylebox("tab_unselected", "TabBar", frame(Color("6c5a43"), Color("4f321d"), 3))
	t.set_stylebox("tab_hovered", "TabBar", frame(Color("8c734e"), Color("4f321d"), 3))
	t.set_stylebox("tab_selected", "TabBar", frame(Color("9b582b"), Color("5e3015"), 3))
	t.set_stylebox("tab_disabled", "TabBar", frame(Color("766853"), Color("4f321d"), 3))
	t.set_stylebox("tab_focus", "TabBar", empty())
	t.set_stylebox("tabbar_background", "TabBar", empty())
	t.set_color("font_selected_color", "TabBar", Color("fff0cf"))
	t.set_color("font_hovered_color", "TabBar", Color("fff0cf"))
	t.set_color("font_unselected_color", "TabBar", Color("f0e2c7"))
	t.set_constant("h_separation", "TabBar", 4)

	for state in ["normal", "hover", "pressed"]:
		t.set_stylebox(state, "OptionButton", frame(Color("edc68b"), Color("bd945f"), 2))
	t.set_color("font_hover_color", "OptionButton", Color("4e2d18"))
	t.set_color("font_pressed_color", "OptionButton", Color("4e2d18"))
	t.set_stylebox("panel", "PopupMenu", frame(Color("efc789"), Color("80502c"), 3))
	t.set_stylebox("hover", "PopupMenu", frame(Color("955e34"), Color("955e34"), 0))
	t.set_color("font_color", "PopupMenu", Color("4e2d18"))
	t.set_color("font_hover_color", "PopupMenu", Color("fff0cf"))
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		t.set_stylebox(state, "CheckButton", empty())
	for type in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", type, frame(Color("e2b77c"), Color("c28c53"), 1))
		for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
			t.set_stylebox(state, type, frame(Color("a46a3b"), Color("80502c"), 1))
	# Checkbox icons
	var off := checkbox_icon(false)
	var on := checkbox_icon(true)
	t.set_icon("unchecked", "CheckButton", off)
	t.set_icon("checked", "CheckButton", on)
	t.set_icon("unchecked_disabled", "CheckButton", off)
	t.set_icon("checked_disabled", "CheckButton", on)
	t.set_constant("check_v_offset", "CheckButton", 0)
	t.set_constant("h_separation", "CheckButton", 8)

	# Sliders
	var grabber := slider_knob(Color("e9d7b2"), Color("5a321a"))
	t.set_icon("grabber", "HSlider", grabber)
	t.set_icon("grabber_highlight", "HSlider", grabber)
	t.set_icon("grabber_disabled", "HSlider", grabber)
	t.set_stylebox("slider", "HSlider", frame(Color("60442a"), Color("4b2e1b"), 2))
	t.set_stylebox("grabber_area", "HSlider", frame(Color("c18d59"), Color("5d3b21"), 2))
	t.set_stylebox("grabber_area_highlight", "HSlider", frame(Color("d4a46e"), Color("5d3b21"), 2))

	t.set_constant("separation", "VBoxContainer", 10)
	t.set_constant("separation", "HBoxContainer", 12)
	return t

static func frame(fill: Color, edge: Color, width: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(width)
	s.set_content_margin_all(10)
	s.anti_aliasing = false
	return s

static func empty() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0, 0, 0, 0)
	s.border_color = Color(0, 0, 0, 0)
	s.set_border_width_all(0)
	s.set_content_margin_all(0)
	s.anti_aliasing = false
	return s

static func checkbox_icon(checked: bool) -> ImageTexture:
	var img := Image.create(18, 18, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var fill := Color("f2e7c9")
	var border := Color("5a321a")
	img.fill_rect(Rect2i(1, 1, 16, 16), fill)
	for x in range(18):
		img.set_pixel(x, 0, border)
		img.set_pixel(x, 17, border)
	for y in range(18):
		img.set_pixel(0, y, border)
		img.set_pixel(17, y, border)
	if checked:
		var on := Color("8f4f27")
		for p in [Vector2i(4, 9), Vector2i(5, 10), Vector2i(6, 11), Vector2i(7, 10), Vector2i(8, 9), Vector2i(9, 8), Vector2i(10, 7), Vector2i(11, 6), Vector2i(12, 5), Vector2i(13, 4)]:
			img.set_pixelv(p, on)
			if p.y + 1 < 18:
				img.set_pixel(p.x, p.y + 1, on)
	return ImageTexture.create_from_image(img)

static func slider_knob(fill: Color, border: Color) -> ImageTexture:
	var img := Image.create(14, 20, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(1, 1, 12, 18), fill)
	for x in range(14):
		img.set_pixel(x, 0, border)
		img.set_pixel(x, 19, border)
	for y in range(20):
		img.set_pixel(0, y, border)
		img.set_pixel(13, y, border)
	return ImageTexture.create_from_image(img)
