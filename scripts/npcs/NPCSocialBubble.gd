extends Node2D
## Balão de mundo, sem Control interativo nem dependência de uma sprite específica.
var _message := ""
var _font: Font
var _style: StyleBoxFlat
const FONT_SIZE := 12

func _ready() -> void:
	z_index = 20
	_font = ThemeDB.fallback_font
	_style = StyleBoxFlat.new()
	_style.bg_color = Color("#fff2d9")
	_style.border_color = Color("#947451")
	_style.set_border_width_all(1)
	_style.set_corner_radius_all(6)
	_style.shadow_color = Color(0.18, 0.12, 0.08, 0.24)
	_style.shadow_size = 2
	_style.shadow_offset = Vector2(0, 2)

func show_line(message: String, anchor: Vector2) -> void:
	_message = message
	global_position = anchor
	show()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.14)
	queue_redraw()

func _draw() -> void:
	if _message.is_empty() or _font == null or _style == null: return
	var measured := _font.get_string_size(_message, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE)
	var width := maxf(54.0, measured.x + 16.0)
	var height := measured.y + 10.0
	var rect := Rect2(-width * 0.5, -height - 6.0, width, height)
	draw_style_box(_style, rect)
	var tail := PackedVector2Array([Vector2(-5, -7), Vector2(0, 0), Vector2(5, -7)])
	draw_colored_polygon(tail, _style.bg_color)
	draw_polyline(tail, _style.border_color, 1.0, true)
	draw_string(_font, Vector2(-measured.x * 0.5, rect.position.y + 5.0 + _font.get_ascent(FONT_SIZE)), _message, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color("#59432f"))
