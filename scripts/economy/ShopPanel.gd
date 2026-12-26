extends Control
## Interface independente de NPC. O chamador deve bloquear os comandos do jogador
## enquanto esta janela estiver aberta. Nenhuma alteração de saldo é feita aqui.
signal closed
const ANIMAL_SHOP = preload("res://scripts/economy/AnimalShopPanel.gd")
var _animal_shop: Control
const CONSTRUCTION_SHOP = preload("res://scripts/economy/ConstructionShopPanel.gd")
var _construction_shop: Control
const UPGRADE_SHOP = preload("res://scripts/economy/ToolUpgradePanel.gd")
var _upgrade_shop: Control
const EXTRA_SERVICES = preload("res://scripts/economy/FishingTavernPanel.gd")
var _extra_service: Control
const STYLE = preload("res://scripts/ui/FarmPanelStyle.gd")
const DIM := Vector2(800, 540)
const INK := Color("#543822")
const MUTED := Color("#805c3e")
const GREEN := Color("#4c7136")
const DANGER := Color("#a64c35")
const COIN_ICON = preload("res://assets/ui/tooltip/icons/coin.png")
const STAR_ICON = preload("res://assets/ui/tooltip/icons/star.png")
const QUANTITY_ICON = preload("res://assets/ui/tooltip/icons/quantity.png")
const SEASON_ICON = preload("res://assets/ui/tooltip/icons/sun.png")
const CATEGORY_ICON = preload("res://assets/ui/inventory_reference/tab_icon_0.png")
const PLANT_ICON = preload("res://assets/ui/tooltip/icons/plant.png")
const UNAVAILABLE_INK := Color("#716b63")
const UNAVAILABLE_BG := Color("#d3c9b7")
const UNAVAILABLE_ICON := Color(0.65, 0.65, 0.65, 0.75)
var host: Node
var shop_id := ""
var world_id := ""
var selling := false
var _panel: Panel
var _buy: Button
var _sell: Button
var _search: LineEdit
var _category: OptionButton
var _list: ItemList
var _quantity: SpinBox
var _all: Button
var _trade_button: Button
var _balance: Label
var _merchant_label: Label
var _service: Dictionary = {}
var _access: Callable
var _requires_access := false
var _quoted_total := 0
var _title_item: Label
var _description: RichTextLabel
var _detail_fields: Dictionary = {}
var _detail_icons: Dictionary = {}
var _detail_captions: Dictionary = {}
var _status_panel: Panel
var _status_label: Label
var _season_label: Label
var _total_panel: Panel
var _total_caption: Label
var _total: Label
var _feedback: Label
var _empty: Label
var _icon: TextureRect
var _selection: Dictionary = {}
var _last_slots: Array = []
var _last_gold := -1
var _last_stock: Dictionary = {}
var _poll := 0.0
var _closing := false

func setup(inventory_ui: Node, id: String, service: Dictionary = {}, access: Callable = Callable()) -> void:
	host = inventory_ui
	shop_id = id
	_service = service.duplicate(true)
	_access = access
	_requires_access = not access.is_null()
	world_id = str(Saves.current.get("id", ""))
	name = "ShopPanel"
	theme = Theme.new()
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
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		frame.set_texture_margin(side, 18)
	_panel.add_theme_stylebox_override("panel", frame)
	var title := _label(str(Economy.shop_catalog(id).get("name", "Loja")), Rect2(70, 18, 660, 34), 24, INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_button("×", Rect2(736, 19, 40, 30), close)
	_balance = _label("", Rect2(595, 54, 180, 25), 17, GREEN, true)
	_balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_merchant_label = _label("", Rect2(260, 54, 330, 25), 12, MUTED, true)
	_merchant_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_merchant_label.mouse_filter = MOUSE_FILTER_PASS
	if id == "animals":
		_button("Animais vivos", Rect2(24, 54, 180, 26), _open_animal_shop)
	if id == "carpenter":
		_button("Construções e melhorias", Rect2(24, 54, 230, 26), _open_construction_shop)
	if id == "blacksmith":
		_button("Melhorar ferramentas", Rect2(24, 54, 230, 26), _open_upgrade_shop)
	if id == "tavern":
		_button("Aulas de receitas", Rect2(24, 54, 230, 26), _open_extra_service)
	if id == "fishing":
		_button("Guia de equipamentos", Rect2(24, 54, 230, 26), _open_extra_service)
	_buy = _button("Comprar", Rect2(24, 85, 185, 32), _switch.bind(false))
	_sell = _button("Vender", Rect2(218, 85, 185, 32), _switch.bind(true))
	_buy.toggle_mode = true
	_sell.toggle_mode = true
	_search = LineEdit.new()
	_search.placeholder_text = "Buscar produto..."
	_search.add_theme_color_override("font_color", INK)
	_search.add_theme_color_override("font_placeholder_color", MUTED)
	_search.add_theme_color_override("caret_color", INK)
	_search.add_theme_stylebox_override("normal", _flat("#fae8c5", "#b78049"))
	_search.add_theme_stylebox_override("focus", _flat("#fff0d3", "#96602f"))
	_place(_search, Rect2(24, 124, 220, 32))
	_category = OptionButton.new()
	STYLE.apply(_category)
	_category.clip_text = true
	_style_category_popup()
	_place(_category, Rect2(251, 124, 152, 32))
	_list = ItemList.new()
	_list.add_theme_stylebox_override("panel", _flat("#f9e5be", "#b78049"))
	# Tons claros em todos os estados: a cor personalizada dos itens
	# indisponíveis permanece legível mesmo quando selecionados.
	_list.add_theme_stylebox_override("hovered", _flat("#f3deb5", "#c7a06b"))
	for state in ["selected", "selected_focus"]:
		_list.add_theme_stylebox_override(state, _flat("#c9d4a5", "#80905e"))
	for state in ["hovered_selected", "hovered_selected_focus"]:
		_list.add_theme_stylebox_override(state, _flat("#d6dfb6", "#718750"))
	_list.add_theme_stylebox_override("cursor", StyleBoxEmpty.new())
	_list.add_theme_stylebox_override("cursor_unfocused", StyleBoxEmpty.new())
	for color_name in ["font_color", "font_selected_color", "font_hovered_color", "font_hovered_selected_color"]:
		_list.add_theme_color_override(color_name, INK)
	_list.add_theme_font_size_override("font_size", 14)
	_list.add_theme_constant_override("v_separation", 7)
	_list.fixed_icon_size = Vector2i(28, 28)
	_list.allow_reselect = true
	_place(_list, Rect2(24, 163, 379, 327))
	_empty = _label("Nenhum produto disponível.", Rect2(32, 174, 360, 30), 15, MUTED)
	# Ficha comercial: cabeçalho, atributos independentes, descrição e pagamento.
	_card(Rect2(416, 85, 360, 405), "#f9e5be", "#b78049")
	_card(Rect2(426, 95, 340, 80), "#f3d6a5", "#c49a60")
	_card(Rect2(433, 101, 68, 68), "#fff0d3", "#ac7948")
	_card(Rect2(437, 105, 60, 60), "#f4e1bc", "#d8b788")
	_icon = _texture(null, Rect2(442, 110, 50, 50))
	_title_item = _label("Selecione um produto", Rect2(510, 99, 248, 42), 18, INK, true)
	_title_item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_item.max_lines_visible = 2
	_title_item.mouse_filter = MOUSE_FILTER_PASS
	_status_panel = _card(Rect2(510, 144, 248, 22), "#e9dbbe", "#c5ae89")
	_status_label = _label("Ficha do produto", Rect2(518, 144, 232, 22), 12, MUTED, true)
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stat_card("category", "Categoria", CATEGORY_ICON, Vector2(426, 181))
	_stat_card("grade", "Raridade", STAR_ICON, Vector2(600, 181))
	_stat_card("price", "Preço unitário", COIN_ICON, Vector2(426, 229))
	_stat_card("stock", "Estoque", QUANTITY_ICON, Vector2(600, 229))
	_card(Rect2(426, 277, 340, 24), "#f3deb7", "#d2b080")
	_texture(SEASON_ICON, Rect2(434, 281, 16, 16))
	_season_label = _label("Selecione um produto", Rect2(456, 278, 302, 22), 12, MUTED)
	_season_label.mouse_filter = MOUSE_FILTER_PASS
	_card(Rect2(426, 307, 340, 77), "#fff0d3", "#d2b080")
	_label("Sobre o item", Rect2(434, 309, 324, 16), 11, MUTED, true)
	_description = RichTextLabel.new()
	_description.bbcode_enabled = false
	_description.scroll_active = true
	_description.add_theme_color_override("default_color", INK)
	_description.add_theme_font_size_override("normal_font_size", 13)
	_description.add_theme_constant_override("line_separation", 1)
	_description.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	_place(_description, Rect2(434, 327, 324, 52))
	_style_description_scroll()
	_label("Quantidade", Rect2(430, 390, 92, 30), 14, INK, true)
	_quantity = SpinBox.new()
	_quantity.min_value = 1
	_quantity.max_value = 1
	_quantity.step = 1
	_quantity.allow_greater = false
	_quantity.allow_lesser = false
	_quantity.get_line_edit().add_theme_color_override("font_color", INK)
	_quantity.get_line_edit().add_theme_color_override("font_uneditable_color", UNAVAILABLE_INK)
	_quantity.get_line_edit().add_theme_color_override("caret_color", INK)
	_quantity.get_line_edit().add_theme_stylebox_override("normal", _flat("#fff0d3", "#b78049"))
	_quantity.get_line_edit().add_theme_stylebox_override("focus", _flat("#fff6e3", "#80905e"))
	_quantity.add_theme_icon_override("updown", _spin_arrows())
	_place(_quantity, Rect2(525, 390, 142, 30))
	_all = _button("Máx.", Rect2(674, 390, 92, 30), func(): _quantity.value = _quantity.max_value)
	_total_panel = _card(Rect2(426, 425, 340, 27), "#e4ebcd", "#8c9e65")
	_texture(COIN_ICON, Rect2(434, 429, 19, 19))
	_total_caption = _label("Total a pagar", Rect2(459, 425, 126, 27), 13, GREEN, true)
	_total = _label("—", Rect2(588, 425, 170, 27), 17, GREEN, true)
	_total.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_trade_button = _button("Confirmar compra", Rect2(426, 457, 340, 27), _trade)
	_feedback = _label("Pagamento imediato · Reposição diária", Rect2(25, 498, 750, 24), 14, MUTED)
	_search.text_changed.connect(func(_value: String): _refresh())
	_category.item_selected.connect(func(_index: int): _refresh())
	_list.item_selected.connect(_select)
	_quantity.value_changed.connect(func(_value: float): _update_quote())
	resized.connect(_fit)
	_fit()
	_switch(false)

func _place(control: Control, area: Rect2) -> void:
	_panel.add_child(control)
	control.position = area.position
	control.size = area.size

func _label(value: String, area: Rect2, fs: int, tint: Color, bold: bool = false) -> Label:
	var l := Label.new()
	l.text = value
	l.mouse_filter = MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", tint)
	if bold and is_instance_valid(host):
		var font = host.get("game_bold_font")
		if font is Font: l.add_theme_font_override("font", font)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_place(l, area)
	return l

func _button(value: String, area: Rect2, action: Callable) -> Button:
	var b := Button.new()
	b.text = value
	STYLE.apply(b)
	b.add_theme_font_size_override("font_size", 15)
	_place(b, area)
	b.pressed.connect(action)
	return b

func _flat(fill: String, edge: String) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(fill)
	s.border_color = Color(edge)
	s.set_border_width_all(2)
	s.set_corner_radius_all(4)
	s.anti_aliasing = false
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: s.set_content_margin(side, 5)
	return s

# Componentes pequenos reutilizados somente pela ficha de produtos.
func _card(area: Rect2, fill: String, edge: String) -> Panel:
	var card := Panel.new()
	card.mouse_filter = MOUSE_FILTER_IGNORE
	card.add_theme_stylebox_override("panel", _flat(fill, edge))
	_place(card, area)
	return card

func _texture(tex: Texture2D, area: Rect2) -> TextureRect:
	var view := TextureRect.new()
	view.texture = tex
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.mouse_filter = MOUSE_FILTER_IGNORE
	_place(view, area)
	return view

func _stat_card(key: String, caption: String, tex: Texture2D, origin: Vector2) -> void:
	_card(Rect2(origin, Vector2(166, 42)), "#fff0d3", "#d0ac7c")
	_detail_icons[key] = _texture(tex, Rect2(origin + Vector2(7, 11), Vector2(20, 20)))
	_detail_captions[key] = _label(caption, Rect2(origin + Vector2(34, 3), Vector2(126, 14)), 10, MUTED)
	_detail_fields[key] = _label("—", Rect2(origin + Vector2(34, 18), Vector2(126, 21)), 13, INK, true)

func _set_stat(key: String, caption: String, value: String, tint: Color = INK) -> void:
	var label: Label = _detail_fields[key]
	var heading: Label = _detail_captions[key]
	heading.text = caption
	label.text = value
	label.tooltip_text = caption + ": " + value
	label.mouse_filter = MOUSE_FILTER_PASS
	label.add_theme_color_override("font_color", tint)
	# Valores longos, como categorias de produtos, não devem ser cortados.
	var font: Font = label.get_theme_font("font")
	var fs := 13
	while fs > 10 and font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 124.0:
		fs -= 1
	label.add_theme_font_size_override("font_size", fs)

func _grade_color(value: String) -> Color:
	match value:
		"Incomum": return Color("#4c7136")
		"Raro", "Superior": return Color("#3c6982")
		"Épico": return Color("#805a94")
		"Lendário", "Excelente": return Color("#946517")
		_: return INK

func _set_status(value: String, available: bool, active: bool = true) -> void:
	var fill := "#e1eccb" if available else ("#ead5bb" if active else "#e9dbbe")
	var edge := "#91a26a" if available else ("#c69b71" if active else "#c5ae89")
	_status_panel.add_theme_stylebox_override("panel", _flat(fill, edge))
	_status_label.text = value
	_status_label.add_theme_color_override("font_color", GREEN if available else (DANGER if active else MUTED))

func _style_description_scroll() -> void:
	var scroll := _description.get_v_scroll_bar()
	for state in ["scroll", "grabber", "grabber_highlight", "grabber_pressed"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color("#e6cda5") if state == "scroll" else (Color("#98764f") if state == "grabber" else Color("#795b3c"))
		box.set_corner_radius_all(2)
		box.anti_aliasing = false
		box.set_content_margin(SIDE_LEFT, 4)
		box.set_content_margin(SIDE_RIGHT, 4)
		scroll.add_theme_stylebox_override(state, box)

func _spin_arrows() -> Texture2D:
	var img := Image.create(14, 22, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	for row in range(4):
		img.fill_rect(Rect2i(6 - row, 2 + row, 2 + row * 2, 1), INK)
		img.fill_rect(Rect2i(3 + row, 15 + row, 8 - row * 2, 1), INK)
	return ImageTexture.create_from_image(img)

# O PopupMenu é uma Window com tema próprio; estilizar só o OptionButton
# não altera o menu que abre por baixo dele.
func _style_category_popup() -> void:
	var popup_theme := Theme.new()
	popup_theme.set_stylebox("panel", "PopupMenu", _flat("#f9e5be", "#b78049"))
	popup_theme.set_stylebox("hover", "PopupMenu", _flat("#d6dfb6", "#80905e"))
	for color_name in ["font_color", "font_hover_color", "font_separator_color", "font_accelerator_color"]:
		popup_theme.set_color(color_name, "PopupMenu", INK)
	popup_theme.set_color("font_disabled_color", "PopupMenu", UNAVAILABLE_INK)
	popup_theme.set_font_size("font_size", "PopupMenu", 15)
	popup_theme.set_constant("v_separation", "PopupMenu", 6)
	popup_theme.set_constant("h_separation", "PopupMenu", 6)
	popup_theme.set_icon("radio_checked", "PopupMenu", _category_marker(true))
	popup_theme.set_icon("radio_unchecked", "PopupMenu", _category_marker(false))
	_category.get_popup().theme = popup_theme

func _category_marker(checked: bool) -> Texture2D:
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	img.fill_rect(Rect2i(1, 1, 10, 10), Color("#9b7446"))
	img.fill_rect(Rect2i(2, 2, 8, 8), Color("#fff0ce"))
	if checked:
		img.fill_rect(Rect2i(3, 3, 6, 6), GREEN)
	return ImageTexture.create_from_image(img)

func _fit() -> void:
	if not is_instance_valid(_panel): return
	var factor := maxf(0.05, minf(1.5, minf((size.x - 24.0) / DIM.x, (size.y - 24.0) / DIM.y)))
	_panel.scale = Vector2.ONE * factor
	_panel.position = (size - DIM * factor) * 0.5

# O F9 e os testes podem abrir uma prévia sem callback; o comércio físico
# fornece uma validação que continua válida mesmo com o mundo pausado.
func trade_access_valid() -> bool:
	return not _closing and (not _requires_access or (_access.is_valid() and bool(_access.call())))

func _valid() -> bool:
	return trade_access_valid() and is_instance_valid(host) and not world_id.is_empty() and world_id == str(Saves.current.get("id", "")) and is_instance_valid(host.get("manager")) and not bool(host.get("dragging")) and not Economy.shop_catalog(shop_id).is_empty()

func _process(delta: float) -> void:
	if _closing: return
	_poll += delta
	if _poll < 0.25: return
	_poll = 0.0
	if not _valid():
		close()
		return
	if is_instance_valid(_animal_shop) or is_instance_valid(_construction_shop) or is_instance_valid(_upgrade_shop) or is_instance_valid(_extra_service): return
	var inv = host.get("manager")
	if inv.inventory != _last_slots or (not selling and Economy.shop_stock_state(shop_id) != _last_stock):
		_rebuild_categories()
		_refresh()
	elif Economy.balance() != _last_gold:
		_update_quote()

func close() -> void:
	if _closing: return
	_closing = true
	hide()
	closed.emit()
	queue_free()

func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		# Escape retorna do comércio especializado ao catálogo, sem liberar o mundo.
		if is_instance_valid(_animal_shop):
			_animal_shop.call("close")
		elif is_instance_valid(_construction_shop):
			_construction_shop.call("close")
		elif is_instance_valid(_upgrade_shop):
			_upgrade_shop.call("close")
		elif is_instance_valid(_extra_service):
			_extra_service.call("close")
		else:
			close()

func _switch(value: bool) -> void:
	selling = value
	_buy.set_pressed_no_signal(not selling)
	_sell.set_pressed_no_signal(selling)
	_selection = {}
	_quantity.value = 1
	_rebuild_categories()
	_refresh()
	_feedback.text = "Venda imediata de itens do inventário." if selling else "Compra imediata · Reposição diária"
	_feedback.add_theme_color_override("font_color", MUTED)

func _normalize(value: String) -> String:
	var result := value.to_lower()
	for pair in [["á", "a"], ["à", "a"], ["ã", "a"], ["â", "a"], ["é", "e"], ["ê", "e"], ["í", "i"], ["ó", "o"], ["ô", "o"], ["õ", "o"], ["ú", "u"], ["ç", "c"]]:
		result = result.replace(str(pair[0]), str(pair[1]))
	return result

func _rows() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not _valid(): return result
	var inv = host.get("manager")
	if selling:
		for i in range(inv.inventory.size()):
			var stack: Dictionary = inv.inventory[i]
			var price := Economy.shop_quote_sell(shop_id, stack)
			if price > 0: result.append({"id": str(stack["id"]), "index": i, "stack": stack.duplicate(true), "price": price})
	else:
		var unavailable: Array[Dictionary] = []
		for raw in Economy.shop_catalog(shop_id).get("buy", []):
			var id := str(raw)
			var price := Economy.shop_unit_price(shop_id, id)
			if price <= 0: continue
			var entry := {"id": id, "price": price, "stock": Economy.shop_stock(shop_id, id), "in_season": Economy.shop_in_season(id), "required": Economy.shop_required_hearts(shop_id, id), "unlocked": Economy.shop_unlocked(shop_id, id)}
			if _buy_unavailable(entry):
				unavailable.append(entry)
			else:
				result.append(entry)
		# Partição estável: conserva a ordem original dentro dos dois grupos.
		result.append_array(unavailable)
	return result

func _buy_unavailable(entry: Dictionary) -> bool:
	return not bool(entry.get("unlocked", true)) or not bool(entry.get("in_season", true)) or int(entry.get("stock", 0)) <= 0

func _data(id: String) -> Dictionary:
	if not is_instance_valid(host): return {}
	var db: Dictionary = host.get("item_db")
	return db.get(id, {})

func _rebuild_categories() -> void:
	var previous := _category.get_item_text(_category.selected) if _category.selected >= 0 else "Todas"
	var names: Array[String] = []
	for row in _rows():
		var cat := str(_data(row["id"]).get("category", "Outros"))
		if cat not in names: names.append(cat)
	names.sort()
	_category.clear()
	_category.add_item("Todas")
	for cat in names: _category.add_item(cat)
	_category.select(0)
	for i in range(_category.item_count):
		if _category.get_item_text(i) == previous: _category.select(i)

func _refresh() -> void:
	if _valid():
		_last_slots = host.get("manager").inventory.duplicate(true)
		_last_stock = Economy.shop_stock_state(shop_id)
	_list.clear()
	var found := false
	var query := _normalize(_search.text.strip_edges())
	var cat := _category.get_item_text(_category.selected) if _category.selected >= 0 else "Todas"
	for entry in _rows():
		var id: String = entry["id"]
		var data := _data(id)
		var product := Economy.item_name(id)
		if cat != "Todas" and cat != str(data.get("category", "Outros")): continue
		if not query.is_empty() and not _normalize(product + " " + str(data.get("description", ""))).contains(query): continue
		var text := product
		if not selling and Economy.shop_is_daily_dish(shop_id, id): text = "★ " + product
		if selling:
			var stack: Dictionary = entry["stack"]
			text += " ×%d" % int(stack["quantity"])
			var grade := Economy.quality(stack)
			if grade != "Normal": text += " · " + grade
		var unavailable := not selling and _buy_unavailable(entry)
		if unavailable:
			# Motivo vem antes do preço para reduzir o corte em nomes longos.
			if not bool(entry.get("unlocked", true)):
				text += " · %d corações" % int(entry["required"])
			else:
				text += " · Fora de estação" if not bool(entry["in_season"]) else " · Esgotado"
		text += "  ·  %d G" % int(entry["price"])
		if not selling and not unavailable:
			text += " · ×%d" % int(entry["stock"])
		var i := _list.item_count
		_list.add_item(text, Economy.report_icon(id))
		_list.set_item_metadata(i, entry)
		var tip := text
		if not selling and Economy.shop_is_daily_dish(shop_id, id): tip += "\nPrato do dia · Menu rotativo"
		if not str(data.get("description", "")).is_empty(): tip += "\n" + str(data.get("description", ""))
		if not selling and not bool(entry["in_season"]): tip += "\nDisponível em: " + Economy.shop_seasons(id)
		if not selling:
			var base_price := Economy.buy_price(id)
			if int(entry["price"]) < base_price: tip += "\nOriginal: %d G · Economia: %d G/un." % [base_price, base_price - int(entry["price"])]
			if not bool(entry.get("unlocked", true)): tip += "\nRequer %d corações com o proprietário." % int(entry["required"])
		_list.set_item_tooltip(i, tip)
		if unavailable:
			_list.set_item_custom_fg_color(i, UNAVAILABLE_INK)
			_list.set_item_custom_bg_color(i, Color(UNAVAILABLE_BG, 0.55))
			_list.set_item_icon_modulate(i, UNAVAILABLE_ICON)
		if entry == _selection or (not selling and id == str(_selection.get("id", ""))):
			_selection = entry
			_list.select(i)
			found = true
	if not found: _selection = {}
	_empty.visible = _list.item_count == 0
	_update_details()

func _select(index: int) -> void:
	_selection = _list.get_item_metadata(index)
	_quantity.value = 1
	_update_details()
	_feedback.text = "Confira os detalhes e a quantidade antes de confirmar a operação."
	_feedback.add_theme_color_override("font_color", MUTED)

func _update_details() -> void:
	var id := str(_selection.get("id", ""))
	var data := _data(id)
	var active := not _selection.is_empty()
	_title_item.text = Economy.item_name(id) if active else "Selecione um produto"
	_title_item.tooltip_text = _title_item.text
	_icon.texture = Economy.report_icon(id) if active else null
	_icon.modulate = UNAVAILABLE_ICON if active and not selling and _buy_unavailable(_selection) else Color.WHITE
	var category := str(data.get("category", "Outros"))
	var category_view: TextureRect = _detail_icons["category"]
	category_view.texture = PLANT_ICON if category in ["Semente", "Cultivo", "Fruta"] else CATEGORY_ICON
	if not active:
		_set_stat("category", "Categoria", "—")
		_set_stat("grade", "Qualidade" if selling else "Raridade", "—")
		_set_stat("price", "Preço unitário", "—")
		_set_stat("stock", "Disponíveis" if selling else "Estoque", "—")
		_set_status("Nenhum item selecionado", false, false)
		_season_label.text = "Escolha um produto na lista"
		_description.text = "As informações do produto aparecerão aqui."
	else:
		_set_stat("category", "Categoria", category)
		_set_stat("price", "Preço unitário", "%d G" % int(_selection.get("price", 0)), GREEN)
		if selling:
			var stack: Dictionary = _selection["stack"]
			var grade := Economy.quality(stack)
			_set_stat("grade", "Qualidade", grade, _grade_color(grade))
			_set_stat("stock", "No inventário", "×%d" % int(stack["quantity"]))
			_set_status("Disponível para venda", true)
			_season_label.text = "Venda imediata • pagamento em ouro"
		else:
			var rarity := str(data.get("rarity", "Comum"))
			var in_season := Economy.shop_in_season(id)
			var stock := Economy.shop_stock(shop_id, id)
			_set_stat("grade", "Raridade", rarity, _grade_color(rarity))
			_set_stat("stock", "Estoque da loja", "%d / %d" % [stock, Economy.shop_stock_limit(shop_id, id)], GREEN if stock > 0 else DANGER)
			var unlocked := Economy.shop_unlocked(shop_id, id)
			_set_status("Requer %d corações" % Economy.shop_required_hearts(shop_id, id) if not unlocked else ("Fora de estação" if not in_season else ("Esgotado" if stock <= 0 else "Disponível para compra")), unlocked and in_season and stock > 0)
			var base_price := Economy.buy_price(id)
			var unit := Economy.shop_unit_price(shop_id, id)
			if unit < base_price:
				_set_stat("price", "Preço (−%d G)" % (base_price - unit), "%d G" % unit, GREEN)
				_detail_fields["price"].tooltip_text = "Original: %d G · Desconto: %d G/un." % [base_price, base_price - unit]
			_season_label.text = "Plantio: " + Economy.shop_seasons(id) if category == "Semente" else "Estoque renovado a cada novo dia"
			if Economy.shop_is_daily_dish(shop_id, id): _season_label.text = "Prato do dia · Menu rotativo"
		var description := str(data.get("description", ""))
		_description.text = description if not description.is_empty() else "Sem observações adicionais."
	_season_label.tooltip_text = _season_label.text
	_description.tooltip_text = _description.text
	_description.scroll_to_line(0)
	_update_quote()

func _update_quote() -> void:
	if not is_instance_valid(_trade_button): return
	_last_gold = Economy.balance()
	var owner := Economy.shop_owner(shop_id)
	var attendant := str(_service.get("owner", owner))
	if attendant.is_empty(): attendant = owner
	var owner_name := str(NPCManager.definition(owner).get("name", owner))
	var attendant_name := str(NPCManager.definition(attendant).get("name", attendant))
	var hearts := Economy.shop_owner_hearts(shop_id)
	var discount := Economy.shop_discount(shop_id)
	_merchant_label.text = "%s · %d/10 ♥ · até %d%%" % [attendant_name.split(" ")[0], hearts, discount]
	_merchant_label.tooltip_text = "Atendimento: %s\nProprietário: %s\nAmizade: %d/10 · Desconto de até %d%%\n%s" % [attendant_name, owner_name, hearts, discount, str(_service.get("message", "Prévia do catálogo (F9)."))]
	_balance.text = "Seu ouro: %d G" % _last_gold
	var active := not _selection.is_empty() and _valid()
	var price := int(_selection.get("price", 0))
	var limit := 0
	if active and price > 0:
		if selling: limit = Economy.shop_max_sell(shop_id, _selection["stack"])
		else: limit = Economy.shop_max_buy(host.get("manager"), shop_id, str(_selection["id"]))
	_quantity.max_value = maxi(1, limit)
	_quantity.editable = active and limit > 0
	_all.disabled = not active or limit <= 0
	var count := int(_quantity.value)
	var total := Economy.shop_quote_sell(shop_id, _selection.get("stack", {}), count) if selling else Economy.shop_quote_buy(shop_id, str(_selection.get("id", "")), count)
	_quoted_total = total if active else 0
	_trade_button.text = "Confirmar venda" if selling else "Confirmar compra"
	_trade_button.disabled = not active or limit < count or total <= 0
	_total_caption.text = "Total a receber" if selling else "Total a pagar"
	_total.text = "%d G" % total if active and total > 0 else "—"
	var blocked := active and limit == 0
	if blocked:
		if not selling and not Economy.shop_unlocked(shop_id, str(_selection["id"])):
			_total.text = "Requer amizade"
		elif not selling and not Economy.shop_in_season(str(_selection["id"])):
			_total.text = "Fora de estação"
		elif not selling and Economy.shop_stock(shop_id, str(_selection["id"])) <= 0:
			_total.text = "Esgotado"
		elif selling:
			_total.text = "Limite de ouro"
		elif _last_gold < price:
			_total.text = "Ouro insuficiente"
		else:
			_total.text = "Inventário cheio"
		_total_caption.text = "Indisponível"
	_total.tooltip_text = _total.text
	_total.add_theme_font_size_override("font_size", 13 if blocked else 17)
	_total.add_theme_color_override("font_color", DANGER if blocked else GREEN)
	_total_caption.add_theme_color_override("font_color", DANGER if blocked else GREEN)
	_total_panel.add_theme_stylebox_override("panel", _flat("#ecd7c2", "#c89b7b") if blocked else _flat("#e4ebcd", "#8c9e65"))

func _trade() -> void:
	if not _valid() or _selection.is_empty() or _trade_button.disabled: return
	var inv = host.get("manager")
	var amount := int(_quantity.value)
	var error: String
	if selling:
		error = Economy.shop_sell(inv, shop_id, int(_selection["index"]), _selection["stack"], amount, _quoted_total)
	else:
		# Se o preço mudou desde a exibição, atualizar antes de cobrar.
		if int(_selection.get("price", 0)) != Economy.shop_unit_price(shop_id, str(_selection["id"])):
			_refresh()
			_feedback.text = "Preço atualizado. Confira e confirme novamente."
			return
		error = Economy.shop_buy(inv, shop_id, str(_selection["id"]), amount, _quoted_total)
	if error.is_empty():
		if host.has_method("_refresh_all"): host.call("_refresh_all")
		if host.has_method("_ui_sound"): host.call("_ui_sound", "ui_move")
	_rebuild_categories()
	_refresh()
	_feedback.text = ("Venda concluída." if selling else "Compra concluída.") if error.is_empty() else error
	_feedback.add_theme_color_override("font_color", GREEN if error.is_empty() else Color("#a64c35"))


func _open_animal_shop() -> void:
	if shop_id != "animals" or not _valid() or is_instance_valid(_animal_shop): return
	var panel := ANIMAL_SHOP.new()
	_animal_shop = panel
	add_child(panel)
	panel.closed.connect(_on_animal_shop_closed)
	_panel.hide()
	panel.setup()

func _on_animal_shop_closed() -> void:
	_animal_shop = null
	if _closing: return
	_panel.show()
	_rebuild_categories()
	_refresh()


func _open_construction_shop() -> void:
	if shop_id != "carpenter" or not _valid() or is_instance_valid(_construction_shop): return
	var panel := CONSTRUCTION_SHOP.new()
	_construction_shop = panel
	add_child(panel)
	panel.closed.connect(_on_construction_shop_closed)
	_panel.hide()
	panel.setup(host)

func _on_construction_shop_closed() -> void:
	_construction_shop = null
	if _closing: return
	_panel.show()
	_rebuild_categories()
	_refresh()

func _open_upgrade_shop() -> void:
	if shop_id != "blacksmith" or not _valid() or is_instance_valid(_upgrade_shop): return
	var panel := UPGRADE_SHOP.new()
	_upgrade_shop = panel
	add_child(panel)
	panel.closed.connect(_on_upgrade_shop_closed)
	_panel.hide()
	panel.setup(host)

func _on_upgrade_shop_closed() -> void:
	_upgrade_shop = null
	if _closing: return
	_panel.show()
	_rebuild_categories()
	_refresh()

func _open_extra_service() -> void:
	if shop_id not in ["fishing", "tavern"] or not _valid() or is_instance_valid(_extra_service): return
	var panel := EXTRA_SERVICES.new()
	_extra_service = panel
	add_child(panel)
	panel.closed.connect(_on_extra_service_closed)
	_panel.hide()
	panel.setup(host, shop_id)

func _on_extra_service_closed() -> void:
	_extra_service = null
	if _closing: return
	_panel.show()
	_rebuild_categories()
	_refresh()
