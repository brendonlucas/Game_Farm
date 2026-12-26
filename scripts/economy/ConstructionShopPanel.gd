extends Control
## Contratos da carpintaria, independente do futuro NPC.
signal closed
const STYLE = preload("res://scripts/ui/FarmPanelStyle.gd")
const DB = preload("res://scripts/buildings/BuildingDatabase.gd")
const SERVICE = preload("res://scripts/buildings/BuildingManager.gd")
const DIM := Vector2(760, 460)
const INK := Color("#543822")
const MUTED := Color("#805c3e")
const GREEN := Color("#4c7136")
const DANGER := Color("#a64c35")
const PANEL_FILL := "#f9e5be"
const PANEL_EDGE := "#b78049"
const LIST_HOVER := "#f2d7a4"
const LIST_EDGE := "#c29a62"
const LIST_SELECTED := "#c9d4a5"
const LIST_SELECTED_EDGE := "#80905e"
const LIST_SELECTED_HOVER := "#d6dfb6"
const LIST_SELECTED_HOVER_EDGE := "#718750"
const PREVIEWS := {
	"coop": preload("res://assets/ui/construction_previews/coop.png"),
	"barn": preload("res://assets/ui/construction_previews/barn.png")
}
const COIN_ICON := preload("res://assets/ui/tooltip/icons/coin.png")
const TIME_ICON := preload("res://assets/ui/tooltip/icons/sun.png")
const CAPACITY_ICON := preload("res://assets/ui/inventory_reference/skills/farm.png")
var host: Node
var world_id := ""
var _panel: Panel
var _list: ItemList
var _balance: Label
var _title: Label
var _details: Label
var _status: Label
var _feedback: Label
var _confirm: Button
var _supply: CheckButton
var _quote: Dictionary = {}
var _preview: TextureRect
var _time_label: Label
var _capacity_label: Label
var _cost_title: Label
var _cost_box: VBoxContainer
var _selection := 0
var _rows: Array[Dictionary] = []
var _cached: Dictionary = {}
var _closing := false
var _timer := 0.0

func setup(inventory_ui: Node) -> void:
	host = inventory_ui
	world_id = str(Saves.current.get("id", ""))
	name = "ConstructionShopPanel"
	mouse_filter = MOUSE_FILTER_STOP
	texture_filter = TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_panel = Panel.new()
	add_child(_panel)
	_panel.size = DIM
	var frame := StyleBoxTexture.new()
	frame.texture = preload("res://assets/ui/inventory/frame.png")
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		frame.set_texture_margin(side, 18)
	_panel.add_theme_stylebox_override("panel", frame)
	var heading := _label("Carpintaria • Construções", Rect2(115, 17, 530, 34), 24)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_button("Voltar", Rect2(24, 20, 78, 28), close)
	_balance = _label("", Rect2(24, 54, 710, 25), 17, GREEN)
	_balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_list = ItemList.new()
	_list.add_theme_stylebox_override("panel", _flat(PANEL_FILL, PANEL_EDGE))
	_list.add_theme_stylebox_override("hovered", _flat(LIST_HOVER, LIST_EDGE))
	for state in ["selected", "selected_focus"]:
		_list.add_theme_stylebox_override(state, _flat(LIST_SELECTED, LIST_SELECTED_EDGE))
	for state in ["hovered_selected", "hovered_selected_focus"]:
		_list.add_theme_stylebox_override(state, _flat(LIST_SELECTED_HOVER, LIST_SELECTED_HOVER_EDGE))
	_list.add_theme_stylebox_override("cursor", StyleBoxEmpty.new())
	_list.add_theme_stylebox_override("cursor_unfocused", StyleBoxEmpty.new())
	for color_name in ["font_color", "font_selected_color", "font_hovered_color", "font_hovered_selected_color"]:
		_list.add_theme_color_override(color_name, INK)
	_list.add_theme_font_size_override("font_size", 16)
	_list.add_theme_constant_override("v_separation", 10)
	_list.allow_reselect = true
	_place(_list, Rect2(24, 85, 350, 245))
	_supply = CheckButton.new()
	_supply.text = "Fornecer materiais faltantes"
	_supply.add_theme_color_override("font_color", INK)
	_supply.add_theme_font_size_override("font_size", 14)
	_supply.tooltip_text = "Requer 4 corações com Liza. Os materiais faltantes são cobrados pelo preço base e usados diretamente na obra."
	_place(_supply, Rect2(24, 335, 350, 36))
	_supply.toggled.connect(_supply_changed)
	for id in DB.DEFINITIONS:
		for target in [1, 2, 3]:
			_rows.append({"id": id, "target": target})
			_list.add_item(_row_label({"id": id, "target": target}))
	var detail := Panel.new()
	detail.add_theme_stylebox_override("panel", _flat(PANEL_FILL, PANEL_EDGE))
	_place(detail, Rect2(386, 85, 350, 300))
	var preview_panel := Panel.new()
	preview_panel.add_theme_stylebox_override("panel", _flat("#fff0d3", "#c2965e"))
	_place(preview_panel, Rect2(400, 99, 142, 136))
	_preview = TextureRect.new()
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview.mouse_filter = MOUSE_FILTER_IGNORE
	preview_panel.add_child(_preview)
	_preview.position = Vector2(8, 8)
	_preview.size = Vector2(126, 120)
	_title = _label("", Rect2(554, 100, 166, 34), 20)
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.max_lines_visible = 2
	_status = _label("", Rect2(554, 138, 166, 24), 15, GREEN)
	_details = _label("", Rect2(554, 166, 166, 44), 14, MUTED)
	_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details.max_lines_visible = 2
	_time_label = _icon_line(TIME_ICON, Rect2(554, 208, 166, 20), 14)
	_capacity_label = _icon_line(CAPACITY_ICON, Rect2(554, 229, 166, 20), 14)
	_cost_title = _label("Requisitos", Rect2(400, 244, 160, 22), 16)
	_cost_box = VBoxContainer.new()
	_cost_box.add_theme_constant_override("separation", 4)
	_place(_cost_box, Rect2(400, 268, 322, 90))
	_confirm = _button("Contratar", Rect2(400, 363, 322, 34), _trade)
	var help := _label("Veja o preview da obra e confira custos, prazo e capacidade antes de contratar. O posicionamento continua pela Gestão da Fazenda.", Rect2(24, 392, 712, 34), 14, MUTED)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback = _label("", Rect2(24, 426, 712, 24), 15, MUTED)
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_list.item_selected.connect(_select)
	_list.select(0)
	resized.connect(_fit)
	_fit()
	_refresh()

func _place(node: Control, area: Rect2) -> void:
	_panel.add_child(node)
	node.position = area.position
	node.size = area.size

func _label(value: String, area: Rect2, font_size: int, tint: Color = INK) -> Label:
	var l := Label.new()
	l.text = value
	l.mouse_filter = MOUSE_FILTER_IGNORE
	l.add_theme_color_override("font_color", tint)
	l.add_theme_font_size_override("font_size", font_size)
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
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		s.set_content_margin(side, 5)
	return s

func _icon_line(icon: Texture2D, area: Rect2, font_size: int) -> Label:
	var holder := Control.new()
	_place(holder, area)
	var texture := TextureRect.new()
	texture.texture = icon
	texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture.mouse_filter = MOUSE_FILTER_IGNORE
	holder.add_child(texture)
	texture.position = Vector2.ZERO
	texture.size = Vector2(18, 18)
	var line := Label.new()
	line.mouse_filter = MOUSE_FILTER_IGNORE
	line.add_theme_color_override("font_color", INK)
	line.add_theme_font_size_override("font_size", font_size)
	line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.position = Vector2(24, 0)
	line.size = Vector2(area.size.x - 24, area.size.y)
	holder.add_child(line)
	return line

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
	_timer += delta
	if _timer < 0.25: return
	_timer = 0.0
	if not _valid():
		close()
		return
	_refresh()

func close() -> void:
	if _closing: return
	_closing = true
	hide()
	closed.emit()
	queue_free()

func _select(index: int) -> void:
	_selection = index
	_cached = {}
	_feedback.text = ""
	_refresh()

func _supply_changed(_value: bool) -> void:
	_cached = {}
	_refresh()

func _row_label(row: Dictionary) -> String:
	var id := str(row["id"])
	var target := int(row["target"])
	return "%s • %s" % [DB.DEFINITIONS[id]["name"], "Construir" if target == 1 else "Nível %d" % target]

func _target_title(id: String, target: int) -> String:
	if target <= 1:
		return "%s • Construção inicial" % DB.DEFINITIONS[id]["name"]
	return "%s • Melhoria Nível %d" % [DB.DEFINITIONS[id]["name"], target]

func _refresh() -> void:
	if not _valid() or _rows.is_empty(): return
	_balance.text = "Liza: %d/10 corações  •  Ouro: %d G" % [Economy.shop_owner_hearts("carpenter"), Economy.balance()]
	var inv = host.get("manager")
	var found := false
	_list.clear()
	for i in range(_rows.size()):
		var row: Dictionary = _rows[i]
		var text := _row_label(row)
		var index := _list.item_count
		_list.add_item(text)
		_list.set_item_metadata(index, row)
		var quote_preview := Economy.construction_quote(inv, str(row["id"]), int(row["target"]), _supply.button_pressed)
		var structural_error := _structural_error(str(quote_preview.get("error", "")))
		if structural_error:
			_list.set_item_custom_fg_color(index, Color("#7f7568"))
			_list.set_item_tooltip(index, text + "\n" + str(quote_preview.get("error", "")))
		else:
			_list.set_item_tooltip(index, text)
		if i == _selection:
			_list.select(index)
			found = true
	if not found:
		_selection = 0
		if _list.item_count > 0: _list.select(0)
	var row: Dictionary = _rows[_selection]
	var id := str(row["id"])
	var target := int(row["target"])
	var quote := Economy.construction_quote(inv, id, target, _supply.button_pressed)
	_quote = quote.duplicate(true)
	var record: Dictionary = SERVICE.snapshot().get(id, {})
	var state := {"quote": quote, "record": record, "gold": Economy.balance(), "row": row}
	if state == _cached: return
	_cached = state.duplicate(true)
	_title.text = _target_title(id, target)
	_title.tooltip_text = _title.text
	_preview.texture = PREVIEWS.get(id, null)
	var status := str(record.get("status_name", "Indisponível"))
	if bool(record.get("upgrading", false)):
		status = "Melhoria em andamento (%d dias)" % int(record.get("upgrade_remaining", 0))
	_status.text = status
	_status.add_theme_color_override("font_color", GREEN if str(record.get("status", "")) == "ready" else MUTED)
	_details.text = "Contrato de %d dia(s)\nCapacidade final: %d animais" % [int(quote.get("days", 0)), target * 4]
	_time_label.text = "Prazo: %d dia(s)" % int(quote.get("days", 0))
	_capacity_label.text = "Capacidade: %d animais" % (target * 4)
	_rebuild_costs(quote)
	var error := str(quote.get("error", ""))
	_confirm.disabled = not error.is_empty()
	_confirm.text = "Contratar obra" if target == 1 else "Contratar melhoria"
	_confirm.tooltip_text = error
	_feedback.text = error if not error.is_empty() else "Compra disponível. Confira o preview e os materiais antes de confirmar."
	_feedback.add_theme_color_override("font_color", DANGER if not error.is_empty() else MUTED)

func _rebuild_costs(quote: Dictionary) -> void:
	for child in _cost_box.get_children():
		_cost_box.remove_child(child)
		child.queue_free()
	var lines: Array = []
	var gold := int(quote.get("gold", 0))
	var supply_cost := int(quote.get("supply_cost", 0))
	var gold_text := "Ouro: %d G" % gold
	if supply_cost > 0: gold_text += " (+%d G materiais)" % supply_cost
	lines.append({"icon": COIN_ICON, "text": gold_text, "ok": Economy.balance() >= gold})
	var materials: Dictionary = quote.get("materials", {})
	var owned: Dictionary = quote.get("owned", {})
	for material in materials:
		var need := int(materials[material])
		var have := int(owned.get(material, 0))
		var supplied := int(quote.get("supplied", {}).get(material, 0))
		var material_text := "%s: %d/%d" % [Economy.item_name(str(material)), mini(have, need), need]
		if supplied > 0: material_text += " (+%d fornecidos)" % supplied
		lines.append({"icon": Economy.report_icon(str(material)), "text": material_text, "ok": have + supplied >= need})
	for data in lines:
		_cost_box.add_child(_cost_row(data))

func _cost_row(data: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 18)
	row.add_theme_constant_override("separation", 6)
	var icon := TextureRect.new()
	icon.texture = data.get("icon")
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(18, 18)
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var label := Label.new()
	label.text = str(data.get("text", ""))
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", INK if bool(data.get("ok", false)) else DANGER)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(label)
	return row

func _structural_error(message: String) -> bool:
	return message == "Instalação já contratada." or message == "Conclua e posicione a instalação antes de melhorar." or message == "Já existe uma melhoria em andamento." or message == "A melhoria deve ser para o próximo nível."

func _trade() -> void:
	if not _valid() or _confirm.disabled: return
	var row: Dictionary = _rows[_selection]
	var error := Economy.buy_construction(host.get("manager"), str(row["id"]), int(row["target"]), _supply.button_pressed, int(_quote.get("gold", -1)))
	if error.is_empty() and host.has_method("_refresh_all"):
		host.call("_refresh_all")
	_cached = {}
	_refresh()
	_feedback.text = ("Obra contratada! Posicione pela bancada da fazenda." if int(row["target"]) == 1 else "Melhoria contratada com sucesso!") if error.is_empty() else error
	_feedback.add_theme_color_override("font_color", GREEN if error.is_empty() else DANGER)
