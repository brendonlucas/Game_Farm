extends Panel
## Depósito reversível: nenhuma moeda é entregue por esta interface.
const STYLE = preload("res://scripts/ui/FarmPanelStyle.gd")
const DIM := Vector2(700, 452)
const INK := Color("#543822")
const MUTED := Color("#805c3e")
var host: Control
var source: Node
var station_id := ""
var world_id := ""
var player_list: ItemList
var shipping_list: ItemList
var quantity: SpinBox
var deposit_button: Button
var withdraw_button: Button
var total_label: Label
var feedback: Label
var selection_label: Label
var selected_side := -1
var selected_index := -1
var selected_stack: Dictionary = {}
var last_inventory: Array = []
var last_shipping: Dictionary = {}
var poll := 0.0

func setup(owner: Control, manager_node: Node, id: String) -> void:
	host = owner
	source = manager_node
	station_id = id
	world_id = str(Saves.current.get("id", ""))
	name = "ShippingPanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 8
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = DIM
	size = DIM
	add_theme_stylebox_override("panel", host.call("_art_style", "frame", 18))
	var title := _label("Caixa de vendas", Rect2(24, 16, 652, 32), 23, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var close := STYLE.button(host, "×", Vector2(634, 18), Vector2(42, 29), self)
	close.tooltip_text = "Fechar (Esc)"
	close.pressed.connect(func(): host.call("_set_inventory_visible", false))
	_label("Deposite agora, receba às 06:00 do próximo dia.", Rect2(24, 51, 652, 24), 15, false, MUTED)
	_label("Seu inventário", Rect2(24, 81, 312, 24), 16, true)
	_label("Produtos para venda", Rect2(364, 81, 312, 24), 16, true)
	player_list = _list(Rect2(24, 110, 312, 218))
	shipping_list = _list(Rect2(364, 110, 312, 218))
	player_list.item_selected.connect(_select.bind(0))
	shipping_list.item_selected.connect(_select.bind(1))
	selection_label = _label("Selecione uma pilha", Rect2(24, 331, 652, 40), 14, false, MUTED)
	selection_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label("Quantidade", Rect2(24, 366, 104, 32), 14, true)
	quantity = SpinBox.new()
	quantity.min_value = 1
	quantity.max_value = 1
	quantity.step = 1
	quantity.allow_greater = false
	quantity.allow_lesser = false
	quantity.position = Vector2(130, 366)
	quantity.custom_minimum_size = Vector2(92, 32)
	quantity.size = Vector2(92, 32)
	add_child(quantity)
	quantity.value_changed.connect(func(_value: float): _update_actions())
	var all := STYLE.button(host, "Tudo", Vector2(231, 366), Vector2(75, 32), self)
	all.pressed.connect(func(): quantity.value = quantity.max_value)
	deposit_button = STYLE.button(host, "Depositar →", Vector2(321, 366), Vector2(170, 32), self)
	withdraw_button = STYLE.button(host, "← Retirar", Vector2(501, 366), Vector2(175, 32), self)
	deposit_button.pressed.connect(_transfer.bind(true))
	withdraw_button.pressed.connect(_transfer.bind(false))
	feedback = _label("Itens depositados podem ser retirados antes da venda.", Rect2(24, 402, 652, 18), 13, false, MUTED)
	total_label = _label("", Rect2(24, 423, 652, 22), 18, true, Color("#4c7136"))
	total_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_refresh(true)

func _label(value: String, area: Rect2, fs: int, bold: bool = false, tint: Color = INK) -> Label:
	var l := Label.new()
	l.text = value
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", tint)
	if bold and is_instance_valid(host.get("game_bold_font")):
		l.add_theme_font_override("font", host.get("game_bold_font") as Font)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_child(l)
	l.position = area.position
	l.size = area.size
	return l

func _style(fill: Color, edge: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(2)
	s.set_corner_radius_all(3)
	s.anti_aliasing = false
	s.content_margin_left = 7
	s.content_margin_right = 7
	s.content_margin_top = 5
	s.content_margin_bottom = 5
	return s

func _list(area: Rect2) -> ItemList:
	var list := ItemList.new()
	list.add_theme_stylebox_override("panel", _style(Color("#f9e5be"), Color("#b78049")))
	list.add_theme_stylebox_override("hovered", _style(Color("#f3deb5"), Color("#c7a06b")))
	list.add_theme_stylebox_override("selected", _style(Color("#c9d4a5"), Color("#80905e")))
	list.add_theme_stylebox_override("selected_focus", _style(Color("#c9d4a5"), Color("#80905e")))
	list.add_theme_stylebox_override("hovered_selected", _style(Color("#d6dfb6"), Color("#718750")))
	list.add_theme_stylebox_override("hovered_selected_focus", _style(Color("#d6dfb6"), Color("#718750")))
	list.add_theme_color_override("font_color", INK)
	list.add_theme_color_override("font_selected_color", INK)
	list.add_theme_color_override("font_hovered_color", INK)
	list.add_theme_font_size_override("font_size", 14)
	list.add_theme_constant_override("v_separation", 5)
	list.fixed_icon_size = Vector2i(25, 25)
	list.allow_reselect = true
	add_child(list)
	list.position = area.position
	list.size = area.size
	return list

func fit(view: Vector2, margin_bottom: float) -> void:
	var room := maxf(1.0, view.y - margin_bottom - 20.0)
	var factor := maxf(0.05, minf(1.0, minf(maxf(1.0, view.x - 24.0) / DIM.x, room / DIM.y)))
	scale = Vector2.ONE * factor
	position = Vector2((view.x - DIM.x * factor) * 0.5, maxf(8.0, (room - DIM.y * factor) * 0.5 + 8.0))

func _context_valid() -> bool:
	if not is_instance_valid(host) or not is_instance_valid(source) or world_id != str(Saves.current.get("id", "")): return false
	var context: Dictionary = source.call("station_context", station_id, host)
	return bool(context.get("ok", false)) and str(context.get("station", "")) == "shipping"

func _process(delta: float) -> void:
	poll += delta
	if poll < 0.25: return
	poll = 0.0
	if not _context_valid():
		if is_instance_valid(host): host.call("_set_inventory_visible", false)
		return
	_refresh()

func _row(list: ItemList, stack: Dictionary, index: int, side: int) -> void:
	var id := str(stack["id"])
	var db: Dictionary = host.get("item_db")
	var data: Dictionary = db.get(id, {})
	var q := Economy.quality(stack)
	var label := "%s ×%d" % [Economy.item_name(id), int(stack["quantity"])]
	if q != "Normal": label += " · " + q
	label += " · %d G/un." % Economy.sell_price(stack)
	var row := list.item_count
	list.add_item(label, host.call("_item_texture", id, data))
	list.set_item_metadata(row, index)
	list.set_item_tooltip(row, "%s\n%s · %d G/un. · %d G total" % [Economy.item_name(id), q, Economy.sell_price(stack), Economy.quote_sale(stack, int(stack["quantity"]))])
	if selected_side == side and selected_index == index and selected_stack == stack:
		list.select(row)

func _refresh(force: bool = false) -> void:
	var slots: Array = host.get("inventory")
	var state := Economy.shipping_snapshot()
	if not force and slots == last_inventory and state == last_shipping: return
	last_inventory = slots.duplicate(true)
	last_shipping = state.duplicate(true)
	var pending: Array = state["items"]
	var selected_rows: Array = slots if selected_side == 0 else pending
	if selected_side < 0 or selected_index < 0 or selected_index >= selected_rows.size() or selected_rows[selected_index] != selected_stack:
		selected_side = -1
		selected_index = -1
		selected_stack = {}
	player_list.clear()
	shipping_list.clear()
	for i in range(slots.size()):
		var stack: Dictionary = slots[i]
		if Economy.can_ship(stack): _row(player_list, stack, i, 0)
	for i in range(pending.size()): _row(shipping_list, pending[i], i, 1)
	total_label.text = "Previsão de venda: %d G  ·  %d/%d pilhas" % [int(state["total"]), pending.size(), Economy.SHIPPING_LIMIT] if state["ok"] else "Dados de vendas inválidos — preservados"
	if not state["ok"]: feedback.text = "Não é possível alterar a caixa neste momento."
	elif pending.is_empty() and not force: feedback.text = "Caixa vazia."
	quantity.max_value = maxi(1, int(selected_stack.get("quantity", 1)))
	quantity.value = mini(int(quantity.value), int(quantity.max_value))
	_update_actions()

func _select(row: int, side: int) -> void:
	var list := player_list if side == 0 else shipping_list
	var other := shipping_list if side == 0 else player_list
	other.deselect_all()
	selected_side = side
	selected_index = int(list.get_item_metadata(row))
	var rows: Array = last_inventory if side == 0 else last_shipping["items"]
	if selected_index < 0 or selected_index >= rows.size():
		_refresh(true)
		return
	selected_stack = rows[selected_index].duplicate(true)
	quantity.max_value = int(selected_stack["quantity"])
	quantity.value = 1
	_update_actions()

func _update_actions() -> void:
	if not is_instance_valid(deposit_button) or not is_instance_valid(withdraw_button): return
	var valid := not selected_stack.is_empty() and bool(last_shipping.get("ok", false))
	deposit_button.disabled = not valid or selected_side != 0
	withdraw_button.disabled = not valid or selected_side != 1
	quantity.editable = valid
	selection_label.text = "Item: %s\nQualidade: %s • Valor unitário: %d G • Seleção: %d G" % [Economy.item_name(str(selected_stack.get("id", ""))), Economy.quality(selected_stack), Economy.sell_price(selected_stack), Economy.quote_sale(selected_stack, int(quantity.value))] if valid else "Selecione um produto para depositar ou retirar."

func _transfer(deposit: bool) -> void:
	if not _context_valid() or selected_stack.is_empty() or (deposit and selected_side != 0) or (not deposit and selected_side != 1): return
	var inv = host.get("manager")
	var amount := int(quantity.value)
	var error := Economy.shipping_deposit(inv, selected_index, selected_stack, amount) if deposit else Economy.shipping_withdraw(inv, selected_index, selected_stack, amount)
	if error.is_empty():
		host.call("_refresh_all")
		host.call("_ui_sound", "ui_move")
	_refresh(true)
	feedback.text = ("Produtos depositados." if deposit else "Produtos devolvidos ao inventário.") if error.is_empty() else error
