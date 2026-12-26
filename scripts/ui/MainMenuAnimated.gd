extends "res://scripts/Menu.gd"
## Only the main menu layout is changed. Navigation, saves and dialogs use Menu.gd.
const AnimatedBackground = preload("res://scripts/ui/AnimatedMenuBackground.gd")
@export_enum("Automático", "Dia", "Chuva", "Neve", "Tempestade") var background_weather: int = 0
var menu_column: VBoxContainer
var menu_font: SystemFont
var menu_bold: SystemFont
const COLUMN_WIDTH := 310.0

func _ready() -> void:
	theme = MenuStyle.make()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var animated := AnimatedBackground.new()
	animated.name = "AnimatedBackground"
	animated.weather_mode = background_weather
	add_child(animated)
	# Very soft left-side shading for legibility, no panel or visible rectangle.
	var shade := TextureRect.new()
	shade.name = "MenuReadabilityGradient"
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.50, 1.0])
	ramp.colors = PackedColorArray([Color(0.07, 0.045, 0.025, 0.56), Color(0.07, 0.045, 0.025, 0.30), Color(0.07, 0.045, 0.025, 0.0)])
	var shade_texture := GradientTexture2D.new()
	shade_texture.gradient = ramp
	shade_texture.width = 512
	shade_texture.height = 8
	shade_texture.fill_from = Vector2(0, 0.5)
	shade_texture.fill_to = Vector2(1, 0.5)
	shade.texture = shade_texture
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.anchor_right = 0.55
	menu_font = SystemFont.new()
	menu_font.font_names = PackedStringArray(["Trebuchet MS", "Segoe UI", "DejaVu Sans", "Arial"])
	menu_font.font_weight = 600
	menu_font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	menu_bold = SystemFont.new()
	menu_bold.font_names = PackedStringArray(["Georgia", "Cambria", "DejaVu Serif", "Times New Roman"])
	menu_bold.font_weight = 700
	menu_bold.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	menu_column = VBoxContainer.new()
	menu_column.name = "MainMenuColumn"
	menu_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_column.add_theme_constant_override("separation", 7)
	menu_column.custom_minimum_size.x = COLUMN_WIDTH
	add_child(menu_column)
	body = menu_column
	_build_landscape_menu()
	resized.connect(_layout_landscape_menu)
	menu_column.minimum_size_changed.connect(func(): _layout_landscape_menu.call_deferred())
	_layout_landscape_menu.call_deferred()
	menu_column.modulate.a = 0.0
	create_tween().tween_property(menu_column, "modulate:a", 1.0, 0.30)

func _build_landscape_menu() -> void:
	var title := Label.new()
	title.text = "Fazenda &\nAventura"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", menu_bold)
	title.add_theme_font_size_override("font_size", 43)
	title.add_theme_color_override("font_color", Color("fff1bd"))
	title.add_theme_color_override("font_outline_color", Color("4b2919"))
	title.add_theme_constant_override("outline_size", 9)
	title.add_theme_color_override("font_shadow_color", Color(0.12, 0.06, 0.03, 0.65))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 3)
	title.add_theme_constant_override("line_spacing", -4)
	menu_column.add_child(title)
	var subtitle := _menu_caption("RPG • Exploração • Agricultura", 15)
	menu_column.add_child(subtitle)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 7
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_column.add_child(spacer)
	var first := _landscape_button("Novo Jogo", func(): go("NewGameMenu"))
	var worlds := Saves.list_worlds()
	var resume := _landscape_button("Continuar", func():
		var latest := Saves.list_worlds()
		if not latest.is_empty(): _load_saved_world(str(latest[0].id)))
	resume.disabled = worlds.is_empty()
	_landscape_button("Carregar Jogo", func(): go("LoadGameMenu"))
	_landscape_button("Multijogador", func(): go("MultiplayerMenu"))
	_landscape_button("Configurações", func(): go("SettingsMenu"))
	_landscape_button("Créditos", func(): go("CreditsMenu"))
	_landscape_button("Sair", func(): confirm("Sair do jogo?", func(): get_tree().quit()))
	var version := _menu_caption("Alpha 0.1.0 • Título provisório", 13)
	version.modulate.a = 0.85
	menu_column.add_child(version)
	first.call_deferred("grab_focus")

func _menu_caption(value: String, font_size: int) -> Label:
	var caption := Label.new()
	caption.text = value
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_override("font", menu_font)
	caption.add_theme_font_size_override("font_size", font_size)
	caption.add_theme_color_override("font_color", Color("fff2d7"))
	caption.add_theme_color_override("font_outline_color", Color("432619"))
	caption.add_theme_constant_override("outline_size", 5)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return caption

func _landscape_button(value: String, action: Callable) -> Button:
	# Parent helper preserves the existing click audio and callback.
	var b := button(body, value, action)
	b.custom_minimum_size = Vector2(COLUMN_WIDTH, 43)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", menu_font)
	b.add_theme_font_size_override("font_size", 21)
	b.add_theme_color_override("font_color", Color("fff0d1"))
	b.add_theme_color_override("font_hover_color", Color("fff5d9"))
	b.add_theme_color_override("font_pressed_color", Color("ffe9ae"))
	b.add_theme_color_override("font_focus_color", Color("fff5d9"))
	b.add_theme_color_override("font_disabled_color", Color("c4b29b"))
	b.add_theme_color_override("font_outline_color", Color("432619"))
	b.add_theme_constant_override("outline_size", 3)
	b.add_theme_stylebox_override("normal", _wood_button(Color("8a512de8"), Color("e6b36e"), Color("472919")))
	b.add_theme_stylebox_override("hover", _wood_button(Color("ae7138"), Color("ffe09a"), Color("5e341a")))
	b.add_theme_stylebox_override("pressed", _wood_button(Color("70401f"), Color("d49a54"), Color("3c2013")))
	b.add_theme_stylebox_override("disabled", _wood_button(Color("49392ed9"), Color("9e8261"), Color("3d2b20")))
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color.TRANSPARENT
	focus.border_color = Color("ffe2a1")
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(8)
	focus.set_expand_margin_all(2)
	b.add_theme_stylebox_override("focus", focus)
	return b

func _wood_button(fill: Color, edge: Color, shadow: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(2)
	style.border_width_bottom = 3
	style.set_corner_radius_all(8)
	style.shadow_color = shadow
	style.shadow_size = 3
	style.shadow_offset = Vector2(0, 3)
	style.set_content_margin_all(5)
	return style

func _layout_landscape_menu() -> void:
	if not is_instance_valid(menu_column) or size.x <= 0 or size.y <= 0:
		return
	var logical_size := menu_column.get_combined_minimum_size()
	logical_size.x = maxf(logical_size.x, COLUMN_WIDTH)
	if logical_size.y <= 0: return
	var margin := maxf(12.0, size.x * 0.065)
	var factor := minf(1.0, minf((size.y - 32.0) / logical_size.y, (size.x - margin * 2.0) / logical_size.x))
	factor = maxf(0.1, factor)
	menu_column.size = logical_size
	menu_column.scale = Vector2.ONE * factor
	menu_column.position = Vector2(margin, maxf(8.0, (size.y - logical_size.y * factor) * 0.5)).round()


# Confirmation overlay shared by the animated main and secondary menus.
func confirm(text: String, action: Callable) -> void:
	if is_instance_valid(get_node_or_null("StyledConfirmation")):
		return
	var dialog := preload("res://scripts/ui/StyledConfirmation.gd").new()
	dialog.name = "StyledConfirmation"
	dialog.configure(text, action, get_viewport().gui_get_focus_owner())
	add_child(dialog)
