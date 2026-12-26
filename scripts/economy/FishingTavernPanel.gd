extends Control
signal closed
const STYLE = preload("res://scripts/ui/FarmPanelStyle.gd")
const DB = preload("res://scripts/economy/ShopDatabase.gd")
const COOK = preload("res://scripts/crafting/ProfessionProgress.gd")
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
var _ids: Array[String] = []
var shop_id := ""
var _quote: Dictionary = {}
var _last_known: Array = []
var _last_level := -1
var _last_inventory: Array = []
var _last_gold := -1
var _last_hearts := -1
var _poll := 0.0
var _closing := false

func setup(inventory_ui: Node, catalog: String) -> void:
	shop_id = catalog
	host = inventory_ui
	world_id = str(Saves.current.get("id", ""))
	name = "FishingTavernPanel"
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
	var title := _label("Taverna • Aulas de receitas" if shop_id == "tavern" else "Pesca • Guia de equipamentos", Rect2(120, 18, 520, 34), 24)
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
	_confirm = _button("Aprender receita", Rect2(362, 380, 370, 34), _action)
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
	if Economy.balance() != _last_gold or Economy.shop_owner_hearts(shop_id) != _last_hearts or COOK.learned() != _last_known or COOK.level_for("culinaria") != _last_level:
		_refresh()

func _refresh() -> void:
	if not _valid(): return
	var previous := str(_quote.get("id", ""))
	_last_gold = Economy.balance()
	_last_hearts = Economy.shop_owner_hearts(shop_id)
	_last_known = COOK.learned().duplicate(true)
	_last_level = COOK.level_for("culinaria")
	_balance.text = "%d G  •  %s: %d corações  •  Desconto: %d%%" % [_last_gold, "Matilda" if shop_id == "tavern" else "Rodrigo", _last_hearts, Economy.shop_discount(shop_id)]
	_ids.clear()
	_list.clear()
	_quote = {}
	_confirm.visible = shop_id == "tavern"
	_confirm.disabled = true
	if shop_id == "tavern":
		for raw in DB.RECIPE_LESSONS:
			var id := str(raw)
			var q := Economy.tavern_recipe_quote(id)
			_ids.append(id)
			var suffix := " • aprendida" if bool(q.get("known", false)) else " • %d G" % int(q.get("fee", 0))
			_list.add_item(Economy.item_name(id) + suffix, Economy.report_icon(id))
			if not str(q.get("error", "")).is_empty(): _list.set_item_custom_fg_color(_list.item_count - 1, Color("#827363"))
	else:
		for raw in Economy.shop_catalog("fishing").get("buy", []):
			var id := str(raw)
			_ids.append(id)
			_list.add_item(Economy.item_name(id), Economy.report_icon(id))
	if _ids.is_empty():
		_detail.text = "Nenhuma oferta disponível."
		return
	var row := maxi(0, _ids.find(previous))
	_list.select(row)
	_select(row)

func _select(row: int) -> void:
	if not _valid() or row < 0 or row >= _ids.size(): return
	var id := _ids[row]
	_preview.texture = Economy.report_icon(id)
	if shop_id == "tavern":
		_quote = Economy.tavern_recipe_quote(id)
		var error := str(_quote.get("error", "Oferta inválida."))
		_confirm.disabled = not error.is_empty()
		_detail.text = "%s\n\nTaxa da aula: %d G\nAmizade: %d corações\nAlternativa gratuita: Culinária Nv. %d\n\n%s" % [Economy.item_name(id), int(_quote.get("fee", 0)), int(_quote.get("hearts", 0)), int(_quote.get("level", 0)), "Aprenda agora e prepare na estação de culinária." if error.is_empty() else error]
	else:
		_quote = {"id": id}
		var inv: INV = host.get("manager")
		var data: Dictionary = inv.item_db.get(id, {})
		var required := Economy.shop_required_hearts(shop_id, id)
		_detail.text = "%s\n\n%s\n\nPreço: %d G\n%s" % [Economy.item_name(id), str(data.get("description", "")), Economy.shop_unit_price(shop_id, id), "Requer %d corações com Rodrigo." % required if not Economy.shop_unlocked(shop_id, id) else "Compre no catálogo da loja."]

func _action() -> void:
	if _closing or not _valid() or _confirm.disabled or shop_id != "tavern": return
	var error := Economy.tavern_learn_recipe(str(_quote.get("id", "")), int(_quote.get("fee", 0)))
	_refresh()
	_feedback.text = "Receita aprendida!" if error.is_empty() else error
	_feedback.add_theme_color_override("font_color", GREEN if error.is_empty() else DANGER)

func close() -> void:
	if _closing: return
	_closing = true
	hide()
	closed.emit()
	queue_free()
