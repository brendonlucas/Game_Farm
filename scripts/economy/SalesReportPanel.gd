extends Panel
## Relatório somente leitura; a liquidação já ocorreu antes desta janela.
signal continued
const STYLE = preload("res://scripts/ui/FarmPanelStyle.gd")
const DIM := Vector2(780, 480)
const INK := Color("#543822")
const MUTED := Color("#805c3e")
const GREEN := Color("#4c7136")
var _data: Dictionary = {}
var _categories: ItemList
var _details: Tree
var _section: Label

func setup(report: Dictionary, date_text: String, wake_message: String) -> void:
	_data = report.duplicate(true)
	name = "SalesReportPanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = DIM
	size = DIM
	var frame := StyleBoxTexture.new()
	frame.texture = preload("res://assets/ui/inventory/frame.png")
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		frame.set_texture_margin(side, 18)
	add_theme_stylebox_override("panel", frame)
	var title := _label("Relatório de vendas", Rect2(24, 19, 732, 31), 25, INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var date := _label(date_text, Rect2(24, 53, 732, 21), 15, MUTED)
	date.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label("Receita por atividade", Rect2(26, 86, 232, 24), 16, INK, true)
	_section = _label("Produtos vendidos", Rect2(278, 86, 476, 24), 16, INK, true)
	_categories = ItemList.new()
	_categories.add_theme_stylebox_override("panel", _flat(Color("#f9e5be"), Color("#b78049")))
	_categories.add_theme_stylebox_override("hovered", _flat(Color("#f3deb5"), Color("#c7a06b")))
	_categories.add_theme_stylebox_override("selected", _flat(Color("#c9d4a5"), Color("#80905e")))
	_categories.add_theme_stylebox_override("selected_focus", _flat(Color("#c9d4a5"), Color("#80905e")))
	_categories.add_theme_stylebox_override("hovered_selected", _flat(Color("#d6dfb6"), Color("#718750")))
	_categories.add_theme_stylebox_override("hovered_selected_focus", _flat(Color("#d6dfb6"), Color("#718750")))
	_categories.add_theme_color_override("font_color", INK)
	_categories.add_theme_color_override("font_selected_color", INK)
	_categories.add_theme_font_size_override("font_size", 14)
	_categories.add_theme_constant_override("v_separation", 9)
	add_child(_categories)
	_categories.position = Vector2(26, 115)
	_categories.size = Vector2(238, 237)
	_categories.add_item("Todas as atividades")
	_categories.set_item_metadata(0, "")
	var groups: Dictionary = _data.get("categories", {})
	for category in Economy.REPORT_CATEGORIES:
		if not groups.has(category): continue
		var group: Dictionary = groups[category]
		var index := _categories.item_count
		_categories.add_item("%s  ·  %d G" % [category, int(group["total"])])
		_categories.set_item_metadata(index, category)
		_categories.set_item_tooltip(index, "%s: %d itens · %d G" % [category, int(group["quantity"]), int(group["total"])])
	_details = Tree.new()
	_details.columns = 4
	_details.hide_root = true
	_details.column_titles_visible = true
	_details.set_column_title(0, "Produto")
	_details.set_column_title(1, "Qtd.")
	_details.set_column_title(2, "Qualidade")
	_details.set_column_title(3, "Total (G)")
	for column in [1, 2, 3]:
		_details.set_column_expand(column, false)
	_details.set_column_custom_minimum_width(1, 52)
	_details.set_column_custom_minimum_width(2, 100)
	_details.set_column_custom_minimum_width(3, 92)
	_details.add_theme_stylebox_override("panel", _flat(Color("#f9e5be"), Color("#b78049")))
	_details.add_theme_stylebox_override("title_button_normal", _flat(Color("#e4bf87"), Color("#b78049")))
	_details.add_theme_stylebox_override("title_button_hover", _flat(Color("#edce9c"), Color("#b78049")))
	_details.add_theme_stylebox_override("title_button_pressed", _flat(Color("#d5aa73"), Color("#b78049")))
	_details.add_theme_color_override("font_color", INK)
	_details.add_theme_color_override("title_button_color", INK)
	_details.add_theme_color_override("font_selected_color", Color("#fff0ce"))
	_details.add_theme_font_size_override("font_size", 14)
	_details.add_theme_font_size_override("title_button_font_size", 13)
	_details.add_theme_constant_override("v_separation", 6)
	_details.add_theme_constant_override("h_separation", 4)
	add_child(_details)
	_details.position = Vector2(278, 115)
	_details.size = Vector2(476, 237)
	_categories.item_selected.connect(_select_category)
	_categories.select(0)
	_select_category(0)
	_label("%d unidades vendidas" % int(_data.get("quantity", 0)), Rect2(26, 359, 300, 28), 15, MUTED)
	var total := _label("Total recebido: %d G" % int(_data.get("total", 0)), Rect2(328, 355, 426, 34), 23, GREEN, true)
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var status := _label(wake_message.replace("\n", "  ·  "), Rect2(26, 392, 728, 24), 12, MUTED)
	status.tooltip_text = wake_message
	var next := Button.new()
	next.text = "Continuar para o novo dia"
	next.add_theme_font_size_override("font_size", 17)
	STYLE.apply(next)
	add_child(next)
	next.position = Vector2(245, 423)
	next.size = Vector2(290, 35)
	next.pressed.connect(func(): continued.emit())
	var parent := get_parent() as Control
	if is_instance_valid(parent): parent.resized.connect(_fit)
	_fit()

func _fit() -> void:
	var parent := get_parent() as Control
	if not is_instance_valid(parent): return
	var view := parent.size
	var factor := maxf(0.05, minf(1.35, minf((view.x - 24.0) / DIM.x, (view.y - 24.0) / DIM.y)))
	scale = Vector2.ONE * factor
	position = (view - DIM * factor) * 0.5

func _select_category(index: int) -> void:
	var category := str(_categories.get_item_metadata(index))
	_section.text = "Produtos vendidos" if category.is_empty() else category
	_details.clear()
	var root := _details.create_item()
	for entry in _data.get("rows", []):
		if not category.is_empty() and str(entry["category"]) != category: continue
		var row := _details.create_item(root)
		row.set_text(0, str(entry["name"]))
		var tex := Economy.report_icon(str(entry["id"]))
		if tex != null:
			row.set_icon(0, tex)
			row.set_icon_max_width(0, 23)
		row.set_text(1, str(entry["quantity"]))
		row.set_text(2, str(entry["quality"]))
		row.set_text(3, str(entry["total"]))
		var tip := "%s · %s\n%d × %d G = %d G" % [str(entry["name"]), str(entry["quality"]), int(entry["quantity"]), int(entry["unit_price"]), int(entry["total"])]
		for column in range(4): row.set_tooltip_text(column, tip)

func _label(value: String, area: Rect2, font_size: int, color: Color, bold: bool = false) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if bold:
		var font := SystemFont.new()
		font.font_names = PackedStringArray(["Arial", "Liberation Sans", "Noto Sans"])
		font.font_weight = 700
		label.add_theme_font_override("font", font)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_child(label)
	label.position = area.position
	label.size = area.size
	return label

func _flat(fill: Color, edge: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(2)
	box.set_corner_radius_all(3)
	box.anti_aliasing = false
	box.content_margin_left = 6
	box.content_margin_right = 6
	box.content_margin_top = 4
	box.content_margin_bottom = 4
	return box
