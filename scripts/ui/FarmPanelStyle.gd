extends RefCounted
## Controles das janelas de gestão, com texturas de nove fatias e estados distintos.
const ROOT := "res://assets/ui/farm_management/"

static func style(name: String) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = load(ROOT + name + ".png") as Texture2D
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		box.set_texture_margin(side, 7)
		box.set_content_margin(side, 8 if side in [SIDE_LEFT, SIDE_RIGHT] else 3)
	return box

static func apply(control: BaseButton) -> void:
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		control.add_theme_stylebox_override(state, style("button_" + ("pressed" if state == "hover_pressed" else state)))
	control.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		control.add_theme_color_override(state, Color("#fff1ce"))
	control.add_theme_color_override("font_disabled_color", Color("#bba78d"))
	control.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	control.focus_mode = Control.FOCUS_NONE
	if control is Button:
		(control as Button).clip_text = true

static func button(host: Control, text: String, point: Vector2, dims: Vector2, parent: Control) -> Button:
	var control: Button = host.call("_craft_control", text, point, dims, parent)
	apply(control)
	control.size = dims
	return control
