extends CanvasLayer
## Aviso discreto e temporário; não captura mouse ou teclado.
var _panel: PanelContainer
var _label: Label
var _tween: Tween

func _ready() -> void:
	layer = 7
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_panel)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_panel.offset_left = -216.0
	_panel.offset_right = 216.0
	_panel.offset_top = 18.0
	_panel.offset_bottom = 62.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#e8d2a6")
	style.border_color = Color("#805a37")
	style.set_border_width_all(2)
	style.set_corner_radius_all(7)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 7.0
	style.content_margin_bottom = 7.0
	_panel.add_theme_stylebox_override("panel", style)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 18)
	_label.add_theme_color_override("font_color", Color("#533923"))
	_panel.add_child(_label)
	_panel.hide()

func announce(title_text: String) -> void:
	if title_text.is_empty() or not is_instance_valid(_panel): return
	if _tween != null and _tween.is_valid(): _tween.kill()
	_label.text = title_text
	_panel.modulate.a = 0.0
	_panel.show()
	_tween = create_tween()
	_tween.tween_property(_panel, "modulate:a", 1.0, 0.25)
	_tween.tween_interval(2.5)
	_tween.tween_property(_panel, "modulate:a", 0.0, 0.35)
	_tween.tween_callback(_panel.hide)
