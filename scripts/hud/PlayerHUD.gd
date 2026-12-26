extends CanvasLayer

@export_range(0.2, 1.0, 0.01) var hud_scale: float = 0.48
@export var top_left_margin: Vector2 = Vector2(12, 12)
@export_range(4, 14, 1) var xp_height: int = 8
@export var show_xp_text: bool = false
@export var hud_font: Font

const FRAME = preload("res://assets/ui/hud/hud_frame.png")
const HEALTH = preload("res://assets/ui/hud/health_fill.png")
const ENERGY = preload("res://assets/ui/hud/energy_fill.png")
const DESIGN_SIZE = Vector2(864, 432)
var root: Control
var cluster: Control
var portrait: TextureRect
var hp_bar: TextureProgressBar
var energy_bar: TextureProgressBar
var xp_bar: ProgressBar
var hp_label: Label
var energy_label: Label
var level_label: Label
var gold_label: Label
var xp_label: Label
var font: Font
var character: String = ""
var manager: Node

func _ready() -> void:
	layer = 19
	process_mode = Node.PROCESS_MODE_ALWAYS
	manager = get_node_or_null("/root/PlayerManager")
	_build()
	get_viewport().size_changed.connect(_layout)
	if manager != null:
		manager.connect("stats_changed", _refresh)
	else:
		push_warning("PlayerHUD: registre PlayerManager como Autoload.")
	_layout()
	_refresh()

func _process(_delta: float) -> void:
	root.visible = not get_tree().paused

func _build() -> void:
	font = hud_font
	if font == null:
		var system_font := SystemFont.new()
		system_font.font_names = PackedStringArray(["Segoe UI", "Verdana", "Arial"])
		system_font.font_weight = 700
		font = system_font
	root = Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cluster = Control.new()
	cluster.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cluster.size = DESIGN_SIZE
	root.add_child(cluster)
	var backing := ColorRect.new()
	backing.color = Color("795859")
	backing.position = Vector2(66, 108)
	backing.size = Vector2(190, 207)
	backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cluster.add_child(backing)
	portrait = TextureRect.new()
	portrait.position = backing.position
	portrait.size = backing.size
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cluster.add_child(portrait)
	var frame := TextureRect.new()
	frame.texture = FRAME
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.size = DESIGN_SIZE
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	cluster.add_child(frame)
	hp_bar = _bar(HEALTH, Vector2(374, 158))
	energy_bar = _bar(ENERGY, Vector2(374, 242))
	hp_label = _label("100/100", Rect2(374, 153, 435, 53), 40)
	energy_label = _label("100/100", Rect2(374, 237, 435, 53), 40)
	level_label = _label("Nv. 1", Rect2(332, 39, 215, 67), 48)
	gold_label = _label("0", Rect2(351, 335, 183, 54), 40)
	xp_bar = ProgressBar.new()
	xp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_bar.show_percentage = false
	xp_bar.add_theme_stylebox_override("background", _style(Color("352014"), Color("895b27"), 1))
	xp_bar.add_theme_stylebox_override("fill", _style(Color("e9b63c"), Color("ffe49a"), 1))
	root.add_child(xp_bar)
	xp_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	xp_bar.offset_top = -xp_height
	xp_bar.offset_bottom = 0
	xp_label = Label.new()
	xp_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	xp_label.add_theme_font_override("font", font)
	xp_label.add_theme_font_size_override("font_size", 12)
	xp_label.add_theme_color_override("font_outline_color", Color("30170f"))
	xp_label.add_theme_constant_override("outline_size", 3)
	root.add_child(xp_label)
	xp_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	xp_label.offset_top = -xp_height - 20
	xp_label.offset_bottom = -xp_height
	xp_label.visible = show_xp_text

func _bar(texture: Texture2D, pos: Vector2) -> TextureProgressBar:
	var bar := TextureProgressBar.new()
	bar.texture_progress = texture
	bar.fill_mode = TextureProgressBar.FILL_LEFT_TO_RIGHT
	bar.position = pos
	bar.size = texture.get_size()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	cluster.add_child(bar)
	return bar

func _label(value: String, bounds: Rect2, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.position = bounds.position
	label.size = bounds.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("fff2d6"))
	label.add_theme_color_override("font_outline_color", Color("36160e"))
	label.add_theme_constant_override("outline_size", 8)
	cluster.add_child(label)
	return label

func _layout() -> void:
	var width := get_viewport().get_visible_rect().size.x
	var factor := minf(hud_scale, maxf(0.1, (width - top_left_margin.x * 2.0) / DESIGN_SIZE.x))
	cluster.position = top_left_margin
	cluster.scale = Vector2.ONE * factor

func _refresh() -> void:
	if manager == null:
		return
	var s: Dictionary = manager.call("snapshot")
	var id := str(s.get("character_id", "female"))
	if id != character:
		character = id
		portrait.texture = null
		for path: String in ["res://assets/characters/portraits/%s.png" % id, "res://assets/characters/portraits/%s_portrait.png" % id]:
			if ResourceLoader.exists(path, "Texture2D"):
				portrait.texture = load(path) as Texture2D
				break
	level_label.text = "Nv. %d" % int(s.get("level", 1))
	gold_label.text = _format_number(int(s.get("gold", 0)))
	hp_bar.max_value = maxf(1.0, float(s.get("max_hp", 100)))
	hp_bar.value = float(s.get("hp", 100))
	hp_label.text = "%d/%d" % [int(hp_bar.value), int(hp_bar.max_value)]
	energy_bar.max_value = maxf(1.0, float(s.get("max_energy", 100)))
	energy_bar.value = float(s.get("energy", 100))
	energy_label.text = "%d/%d" % [int(energy_bar.value), int(energy_bar.max_value)]
	xp_bar.max_value = maxf(1.0, float(s.get("xp_required", 100)))
	xp_bar.value = float(s.get("xp", 0))
	xp_label.text = "EXP %d/%d" % [int(xp_bar.value), int(xp_bar.max_value)]

func _style(bg: Color, border: Color, thickness: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(thickness)
	style.set_content_margin_all(0)
	style.anti_aliasing = false
	return style

func _format_number(value: int) -> String:
	var remaining := str(value)
	var result := ""
	while remaining.length() > 3:
		result = "." + remaining.right(3) + result
		remaining = remaining.left(remaining.length() - 3)
	return remaining + result
