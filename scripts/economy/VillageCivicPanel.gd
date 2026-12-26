extends Control
signal closed
const STYLE = preload("res://scripts/ui/FarmPanelStyle.gd")
const WARDROBE = preload("res://scripts/player/AtelierWardrobe.gd")
const CIVIC = preload("res://scripts/economy/VillageCivicService.gd")
const DIM := Vector2(760, 490)
const INK := Color("#543822")
const GREEN := Color("#4c7136")
const DANGER := Color("#a64c35")
var _panel: Panel
var _list: ItemList
var _detail: Label
var _preview: TextureRect
var _scroll: ScrollContainer
var _body: Label
var _confirm: Button
var _balance: Label
var _feedback: Label
var _player: CharacterBody2D
var _sprite: AnimatedSprite2D
var _id := ""
var _world_id := ""
var _ctx: Dictionary = {}
var _access: Callable
var _colors: Array[String] = []
var _selected := "original"
var _quote: Dictionary = {}
var _compatible := false
var _closing := false

func setup(id: String, player: CharacterBody2D, ctx: Dictionary, service: Dictionary, access: Callable) -> void:
	_id = id
	_player = player
	_sprite = player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	_world_id = str(Saves.current.get("id", ""))
	_ctx = ctx.duplicate(true)
	_access = access
	name = "VillageCivicPanel"
	mouse_filter = MOUSE_FILTER_STOP
	texture_filter = TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.12, 0.07, 0.04, 0.72)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_panel = Panel.new()
	add_child(_panel)
	_panel.size = DIM
	var frame := StyleBoxTexture.new()
	frame.texture = preload("res://assets/ui/inventory/frame.png")
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: frame.set_texture_margin(side, 18)
	_panel.add_theme_stylebox_override("panel", frame)
	var title := _label("Ateliê • Tingimento" if id == "atelier" else "Prefeitura • Atendimento", Rect2(118, 18, 530, 32), 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_button("Voltar", Rect2(24, 20, 90, 30), close)
	var owner := NPCManager.definition(str(service.get("owner", "")))
	_label("Atendimento: " + str(owner.get("name", "—")), Rect2(24, 58, 712, 24), 15)
	_balance = _label("", Rect2(24, 83, 712, 24), 15)
	_feedback = _label("", Rect2(24, 442, 712, 24), 14)
	_feedback.clip_text = true
	if id == "atelier": _build_atelier()
	else: _build_town_hall()
	resized.connect(_fit)
	_fit()

func _place(node: Control, area: Rect2) -> void:
	_panel.add_child(node)
	node.position = area.position
	node.size = area.size

func _label(value: String, area: Rect2, fs: int) -> Label:
	var label := Label.new()
	label.text = value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", INK)
	label.add_theme_font_size_override("font_size", fs)
	_place(label, area)
	return label

func _button(value: String, area: Rect2, action: Callable) -> Button:
	var button := Button.new()
	button.text = value
	STYLE.apply(button)
	button.add_theme_font_size_override("font_size", 15)
	_place(button, area)
	button.pressed.connect(action)
	return button

func _fit() -> void:
	var factor := maxf(0.05, minf(1.5, minf((size.x - 24.0) / DIM.x, (size.y - 24.0) / DIM.y)))
	_panel.scale = Vector2.ONE * factor
	_panel.position = (size - DIM * factor) * 0.5

func _valid() -> bool:
	return not _closing and is_instance_valid(_player) and not _world_id.is_empty() and _world_id == str(Saves.current.get("id", "")) and _access.is_valid() and bool(_access.call())

func _build_atelier() -> void:
	_compatible = WARDROBE.supports(_sprite)
	_list = ItemList.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#fae8c5")
	style.border_color = Color("#b78049")
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: style.set_content_margin(side, 6)
	_list.add_theme_stylebox_override("panel", style)
	_list.add_theme_color_override("font_color", INK)
	_list.add_theme_color_override("font_selected_color", Color.WHITE)
	_list.add_theme_font_size_override("font_size", 16)
	_list.add_theme_constant_override("v_separation", 10)
	_list.fixed_icon_size = Vector2i(24, 24)
	_place(_list, Rect2(24, 118, 310, 298))
	_list.item_selected.connect(_select)
	_preview = TextureRect.new()
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(_preview, Rect2(453, 112, 176, 184))
	if is_instance_valid(_sprite) and _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation("idle_down") and _sprite.sprite_frames.get_frame_count("idle_down") > 0:
		var tex := _sprite.sprite_frames.get_frame_texture("idle_down", 0)
		if tex != null:
			var image := tex.get_image()
			if image != null and not image.is_empty() and image.get_used_rect().has_area():
				_preview.texture = ImageTexture.create_from_image(image.get_region(image.get_used_rect()))
	_detail = _label("", Rect2(354, 301, 382, 79), 15)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_confirm = _button("Aplicar", Rect2(354, 386, 382, 32), _apply_color)
	_selected = str(WARDROBE.state()["equipped"])
	_refresh_colors()

func _refresh_colors() -> void:
	_balance.text = "Amizade com Patrícia: %d/10  •  Ouro: %d G" % [WARDROBE.hearts(), Economy.balance()]
	_list.clear()
	_colors.clear()
	var state := WARDROBE.state()
	for key in WARDROBE.COLORS:
		var id := str(key)
		var rule: Array = WARDROBE.COLORS[id]
		var q := WARDROBE.quote(id, _compatible)
		var text := str(rule[0])
		if state["equipped"] == id: text += " • Em uso"
		elif bool(q["owned"]): text += " • Liberada"
		else: text += " • %d G" % int(q["fee"])
		var swatch := Image.create(24, 24, false, Image.FORMAT_RGBA8)
		swatch.fill(rule[1])
		_list.add_item(text, ImageTexture.create_from_image(swatch))
		_colors.append(id)
	var index := _colors.find(_selected)
	if index < 0: index = 0
	_list.select(index)
	_select(index)

func _select(index: int) -> void:
	if index < 0 or index >= _colors.size(): return
	_selected = _colors[index]
	_quote = WARDROBE.quote(_selected, _compatible)
	_preview.material = WARDROBE.material_for(_selected, _compatible)
	var error := str(_quote["error"])
	_detail.text = "Tingimento da calça original. Trocas de cores liberadas são gratuitas."
	if not _compatible: _detail.text = "Sprites atuais sem suporte ao tingimento. A cor original permanece intacta."
	elif not error.is_empty(): _detail.text = error
	_confirm.disabled = not error.is_empty()
	_confirm.text = "Aplicar cor" if int(_quote["fee"]) == 0 else "Liberar e aplicar • %d G" % int(_quote["fee"])

func _apply_color() -> void:
	if not _valid():
		_feedback.text = "Atendimento indisponível."
		return
	var error := WARDROBE.equip(_selected, int(_quote.get("fee", -1)), _world_id, _sprite, _access)
	if error.is_empty():
		WARDROBE.apply(_sprite)
		_feedback.text = "Cor aplicada! Será mantida ao salvar a partida."
	else: _feedback.text = error
	_feedback.add_theme_color_override("font_color", GREEN if error.is_empty() else DANGER)
	_refresh_colors()

func _build_town_hall() -> void:
	_balance.text = "Consultas gratuitas • Informações do dia atual"
	_button("Cadastro da fazenda", Rect2(24, 118, 240, 36), _show_farm)
	_button("Horários da vila", Rect2(24, 164, 240, 36), _show_directory)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_place(_scroll, Rect2(284, 118, 452, 258))
	_body = Label.new()
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size.x = 427
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_color_override("font_color", INK)
	_body.add_theme_font_size_override("font_size", 16)
	_scroll.add_child(_body)
	_confirm = _button("Atualizar cadastro", Rect2(284, 386, 452, 32), _register)
	_show_farm()

func _show_farm() -> void:
	_body.text = CIVIC.farm_text()
	_scroll.scroll_vertical = 0
	_confirm.show()
	_confirm.disabled = int(CIVIC.registry().get("absolute_day", 0)) == int(_ctx.get("absolute_day", -1))

func _show_directory() -> void:
	_body.text = CIVIC.directory_text(_ctx)
	_scroll.scroll_vertical = 0
	_confirm.hide()

func _register() -> void:
	if not _valid(): return
	var error := CIVIC.register(_world_id, _ctx, _access)
	_feedback.text = "Cadastro atualizado." if error.is_empty() else error
	_feedback.add_theme_color_override("font_color", GREEN if error.is_empty() else DANGER)
	_show_farm()

func _input(event: InputEvent) -> void:
	if not _closing and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close()

func close() -> void:
	if _closing: return
	_closing = true
	hide()
	closed.emit()
	queue_free()
