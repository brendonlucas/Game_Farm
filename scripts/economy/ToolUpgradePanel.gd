extends Control
signal closed
const STYLE = preload("res://scripts/ui/FarmPanelStyle.gd")
const DB = preload("res://scripts/economy/ToolUpgradeDatabase.gd")
const INV = preload("res://scripts/inventory/InventoryManager.gd")
const DIM := Vector2(760, 460)
const INK := Color("#543822")
const GREEN := Color("#4c7136")
const DANGER := Color("#a64c35")
var host: Node
var world_id := ""
var _panel: Panel
var _list: ItemList
var _detail: Label
var _balance: Label
var _feedback: Label
var _confirm: Button
var _preview: TextureRect
var _indices: Array[int] = []
var _quote: Dictionary = {}
var _job: Dictionary = {}
var _last_inventory: Array = []
var _last_gold := -1
var _last_hearts := -1
var _poll := 0.0
var _closing := false

func setup(inventory_ui: Node) -> void:
	host = inventory_ui
	world_id = str(Saves.current.get("id", ""))
	name = "ToolUpgradePanel"
	mouse_filter = MOUSE_FILTER_STOP
	texture_filter = TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_panel = Panel.new()
	add_child(_panel)
	_panel.size = DIM
	var frame := StyleBoxTexture.new()
	frame.texture = preload("res://assets/ui/inventory/frame.png")
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: frame.set_texture_margin(side, 18)
	_panel.add_theme_stylebox_override("panel", frame)
	var title := _label("Ferraria • Melhorias", Rect2(120, 18, 520, 34), 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_button("Voltar", Rect2(24, 20, 88, 28), close)
	_balance = _label("", Rect2(24, 60, 710, 24), 16)
	_list = ItemList.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#fae8c5")
	style.border_color = Color("#b78049")
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: style.set_content_margin(side, 6)
	_list.add_theme_stylebox_override("panel", style)
	_list.add_theme_color_override("font_color", INK)
	_list.add_theme_color_override("font_selected_color", Color("#ffffff"))
	_list.add_theme_font_size_override("font_size", 15)
	_list.add_theme_constant_override("v_separation", 8)
	_list.fixed_icon_size = Vector2i(32, 32)
	_place(_list, Rect2(24, 95, 318, 285))
	_list.item_selected.connect(_select)
	_preview = TextureRect.new()
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview.mouse_filter = MOUSE_FILTER_IGNORE
	_place(_preview, Rect2(362, 93, 70, 70))
	_detail = _label("", Rect2(362, 167, 370, 210), 16)
	_detail.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm = _button("Contratar melhoria", Rect2(362, 380, 370, 34), _action)
	_feedback = _label("", Rect2(24, 419, 708, 24), 14)
	_feedback.clip_text = true
	resized.connect(_fit)
	_fit()
	_refresh()

func _place(node: Control, area: Rect2) -> void:
	_panel.add_child(node)
	node.position = area.position
	node.size = area.size

func _label(value: String, area: Rect2, fs: int) -> Label:
	var label := Label.new()
	label.text = value
	label.mouse_filter = MOUSE_FILTER_IGNORE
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
	var parent := get_parent()
	if is_instance_valid(parent) and parent.has_method("trade_access_valid") and not bool(parent.call("trade_access_valid")): return false
	return is_instance_valid(host) and not world_id.is_empty() and world_id == str(Saves.current.get("id", "")) and is_instance_valid(host.get("manager")) and not bool(host.get("dragging"))

func _process(delta: float) -> void:
	if _closing: return
	_poll += delta
	if _poll < 0.25: return
	_poll = 0.0
	if not _valid():
		close()
		return
	var inv: INV = host.get("manager")
	if inv.inventory != _last_inventory or Economy.tool_upgrade_job() != _job or Economy.balance() != _last_gold or Economy.shop_owner_hearts("blacksmith") != _last_hearts:
		_refresh()

func _refresh() -> void:
	if not _valid(): return
	var inv: INV = host.get("manager")
	var old_index := int(_quote.get("index", -1))
	_last_inventory = inv.inventory.duplicate(true)
	_last_gold = Economy.balance()
	_last_hearts = Economy.shop_owner_hearts("blacksmith")
	_job = Economy.tool_upgrade_job()
	_balance.text = "%d G   •   Eduardo: %d corações   •   Desconto na mão de obra: %d%%" % [_last_gold, _last_hearts, Economy.shop_discount("blacksmith")]
	_list.clear()
	_indices.clear()
	_quote = {}
	_preview.texture = null
	_confirm.disabled = true
	_confirm.text = "Contratar melhoria"
	if not _job.is_empty():
		if _job.has("error"):
			_detail.text = str(_job["error"])
			return
		var target := str(_job["target"])
		_list.add_item(Economy.item_name(target), Economy.report_icon(target), false)
		_preview.texture = Economy.report_icon(target)
		var remaining := int(_job["remaining"])
		_detail.text = Economy.item_name(target) + ("\n\nEm preparação: %d virada(s) de dia restante(s)." % remaining if remaining > 0 else "\n\nPronta para retirada!")
		_confirm.text = "Retirar ferramenta"
		var error := Economy.tool_upgrade_collect_error(inv)
		_confirm.disabled = not error.is_empty()
		if remaining == 0 and not error.is_empty(): _detail.text += "\n" + error
		return
	for i in range(inv.inventory.size()):
		var id := str(inv.inventory[i].get("id", ""))
		if DB.recipe(id).is_empty(): continue
		_indices.append(i)
		var location := "Atalho %d" % (i - INV.BACKPACK_COUNT + 1) if i >= INV.BACKPACK_COUNT else "Mochila %d" % (i + 1)
		_list.add_item(Economy.item_name(id) + " • " + location, Economy.report_icon(id))
	if _indices.is_empty():
		_detail.text = "Nenhuma ferramenta melhorável na mochila ou barra de atalhos.\n\nTraga uma ferramenta de cobre, ferro, ouro ou mithril."
		return
	var row := maxi(0, _indices.find(old_index))
	_list.select(row)
	_select(row)

func _select(row: int) -> void:
	if not _valid() or row < 0 or row >= _indices.size(): return
	var inv: INV = host.get("manager")
	_quote = Economy.tool_upgrade_quote(inv, _indices[row])
	var error := str(_quote.get("error", "Oferta inválida."))
	_confirm.disabled = not error.is_empty()
	if not _quote.has("target"):
		_detail.text = error
		return
	_preview.texture = Economy.report_icon(str(_quote["target"]))
	_detail.text = "%s → %s\n\n%d / %d %s\nMão de obra: %d G\nPrazo: %d virada(s) de dia\nAmizade necessária: %d corações\n\n%s" % [Economy.item_name(str(_quote["source"])), Economy.item_name(str(_quote["target"])), int(_quote["owned"]), int(_quote["quantity"]), Economy.item_name(str(_quote["material"])), int(_quote["gold"]), int(_quote["days"]), int(_quote["hearts"]), "A ferramenta fica na ferraria até a retirada." if error.is_empty() else error]

func _action() -> void:
	if _closing or not _valid() or _confirm.disabled: return
	var inv: INV = host.get("manager")
	var collecting := not _job.is_empty()
	var error := Economy.tool_upgrade_collect(inv) if collecting else Economy.tool_upgrade_order(inv, int(_quote.get("index", -1)), _quote)
	if error.is_empty() and host.has_method("_refresh_all"): host.call("_refresh_all")
	_refresh()
	_feedback.text = ("Ferramenta entregue!" if collecting else "Encomenda registrada.") if error.is_empty() else error
	_feedback.add_theme_color_override("font_color", GREEN if error.is_empty() else DANGER)

func close() -> void:
	if _closing: return
	_closing = true
	hide()
	closed.emit()
	queue_free()
