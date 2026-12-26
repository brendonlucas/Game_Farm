extends Control
## Consulta somente leitura. O chamador controla a pausa e os comandos do jogador.
signal closed
const STYLE = preload("res://scripts/ui/FarmPanelStyle.gd")
const HISTORY = preload("res://scripts/economy/FinanceHistory.gd")
const DIM := Vector2(780, 490)
const INK := Color("#543822")
const MUTED := Color("#805c3e")
const GREEN := Color("#4c7136")
const RED := Color("#a64c35")
var _frame: Panel
var _period: OptionButton
var _totals: Label
var _balance: Label
var _daily: Tree
var _groups: Tree
var _empty: Label
var _closing := false

func setup() -> void:
	name = "FinancePanel"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_frame = Panel.new()
	_frame.size = DIM
	_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var style := StyleBoxTexture.new()
	style.texture = preload("res://assets/ui/inventory/frame.png")
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: style.set_texture_margin(side, 18)
	_frame.add_theme_stylebox_override("panel", style)
	add_child(_frame)
	var title := _label("Histórico financeiro", Rect2(25, 15, 730, 35), 25, INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_balance = _label("", Rect2(26, 55, 510, 24), 17, INK)
	_period = OptionButton.new()
	STYLE.apply(_period)
	_period.add_item("Últimos 7 dias", 7)
	_period.add_item("Últimos 28 dias", 28)
	_period.add_item("Todo o histórico", 0)
	_period.select(1)
	_frame.add_child(_period)
	_period.position = Vector2(535, 52)
	_period.size = Vector2(219, 32)
	_totals = _label("", Rect2(26, 91, 728, 32), 18, INK)
	_label("Movimentações por dia", Rect2(26, 133, 430, 25), 16, INK)
	_label("Receitas e despesas por categoria", Rect2(470, 133, 284, 25), 15, INK)
	_daily = _tree(Rect2(26, 163, 430, 225), ["Data", "Receita", "Despesa", "Líquido", "Saldo"])
	for i in range(1, 5):
		_daily.set_column_expand(i, false)
		_daily.set_column_custom_minimum_width(i, 62)
	_groups = _tree(Rect2(470, 163, 284, 225), ["Categoria", "Valor (G)"])
	_groups.set_column_expand(1, false)
	_groups.set_column_custom_minimum_width(1, 82)
	_empty = _label("", Rect2(27, 390, 726, 24), 13, MUTED)
	_label("Saldo por dia: após a última transação registrada. Dias sem movimento não aparecem.", Rect2(27, 415, 726, 22), 12, MUTED)
	var back := Button.new()
	back.text = "Fechar"
	STYLE.apply(back)
	_frame.add_child(back)
	back.position = Vector2(295, 443)
	back.size = Vector2(190, 32)
	back.pressed.connect(close)
	_period.item_selected.connect(func(_index: int): refresh())
	resized.connect(_fit)
	refresh()
	_fit()

func _fit() -> void:
	if not is_instance_valid(_frame): return
	var factor := maxf(0.05, minf(1.35, minf((size.x - 24.0) / DIM.x, (size.y - 24.0) / DIM.y)))
	_frame.scale = Vector2.ONE * factor
	_frame.position = (size - DIM * factor) * 0.5

func _label(value: String, area: Rect2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	_frame.add_child(label)
	label.position = area.position
	label.size = area.size
	return label

func _tree(area: Rect2, titles: Array) -> Tree:
	var tree := Tree.new()
	tree.columns = titles.size()
	tree.hide_root = true
	tree.column_titles_visible = true
	for i in range(titles.size()): tree.set_column_title(i, str(titles[i]))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#f9e5be")
	style.border_color = Color("#b78049")
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	tree.add_theme_stylebox_override("panel", style)
	tree.add_theme_stylebox_override("title_button_normal", style)
	tree.add_theme_stylebox_override("title_button_hover", _tree_title(Color("#edce9c"), Color("#b78049")))
	tree.add_theme_stylebox_override("title_button_pressed", _tree_title(Color("#d5aa73"), Color("#b78049")))
	tree.add_theme_color_override("font_color", INK)
	tree.add_theme_color_override("title_button_color", INK)
	tree.add_theme_font_size_override("font_size", 13)
	tree.add_theme_font_size_override("title_button_font_size", 12)
	_frame.add_child(tree)
	tree.position = area.position
	tree.size = area.size
	return tree

func _tree_title(fill: Color, edge: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.anti_aliasing = false
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style

func refresh() -> void:
	var data := Economy.finance_summary(_period.get_selected_id())
	var totals := Economy.snapshot()
	_balance.text = "Saldo atual: %d G" % Economy.balance()
	_totals.text = "Receitas: %d G   |   Despesas: %d G   |   Líquido: %d G" % [data["earned"], data["spent"], data["net"]]
	_totals.add_theme_color_override("font_color", GREEN if int(data["net"]) >= 0 else RED)
	_totals.tooltip_text = _totals.text
	_daily.clear()
	var root := _daily.create_item()
	for entry in data["days"]:
		var row := _daily.create_item(root)
		row.set_text(0, HISTORY.date_text(int(entry["day"])))
		for i in range(1, 5):
			var key: String = ["earned", "spent", "net", "closing"][i - 1]
			row.set_text(i, str(entry[key]))
			row.set_text_alignment(i, HORIZONTAL_ALIGNMENT_RIGHT)
			row.set_tooltip_text(i, str(entry[key]) + " G")
		row.set_tooltip_text(0, HISTORY.date_text(int(entry["day"])))
		row.set_custom_color(1, GREEN)
		row.set_custom_color(2, RED)
		row.set_custom_color(3, GREEN if int(entry["net"]) >= 0 else RED)
	_groups.clear()
	var group_root := _groups.create_item()
	for kind in ["income", "expenses"]:
		var groups: Dictionary = data[kind]
		var heading := _groups.create_item(group_root)
		heading.set_text(0, "Receitas" if kind == "income" else "Despesas")
		heading.set_custom_color(0, GREEN if kind == "income" else RED)
		var names := groups.keys()
		names.sort()
		for category in names:
			var item := _groups.create_item(heading)
			item.set_text(0, str(category))
			item.set_tooltip_text(0, str(category))
			item.set_text(1, str(groups[category]))
			item.set_text_alignment(1, HORIZONTAL_ALIGNMENT_RIGHT)
			item.set_custom_color(1, GREEN if kind == "income" else RED)
	var all := Economy.finance_summary()
	var legacy_income := maxi(0, int(totals["earned"]) - int(all["earned"]))
	var legacy_expense := maxi(0, int(totals["spent"]) - int(all["spent"]))
	_empty.text = "Sem movimentações no período." if data["days"].is_empty() else "%d dias com movimentações." % data["days"].size()
	if legacy_income > 0 or legacy_expense > 0:
		_empty.text += " Anteriores à V1.9: +%d / −%d G (sem datas)." % [legacy_income, legacy_expense]
	_empty.tooltip_text = _empty.text

func close() -> void:
	if _closing: return
	_closing = true
	hide()
	closed.emit()
	queue_free()
