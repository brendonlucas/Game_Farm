extends Panel
## Interface V1.6. A autoridade sobre itens, fila e save continua em PlaceableManager.
const ItemShadow = preload("res://scripts/ui/ItemIconShadow.gd")
const Core = preload("res://scripts/processing/ProcessorCore.gd")
const Quality = preload("res://scripts/economy/ProductQuality.gd")
const DIM := Vector2(820, 610)
const INK := Color("#603820")
const MUTED := Color("#8c623d")
const GREEN := Color("#3d7137")
const RED := Color("#a34631")
var host: Control
var source: Node
var machine_id := ""
var machine_type := ""
var recipes: Array[Dictionary] = []
var recipe_buttons: Array[Button] = []
var recipe_counts: Array[Label] = []
var selected := 0
var quantity := 1
var maximum := 0
var latest: Dictionary = {}
var poll := 0.0
var queue_cells: Array[Panel] = []
var queue_icons: Array[TextureRect] = []
var queue_marks: Array[Label] = []
var queue_key := "!"
var ready_key := "!"
var detail_key := "!"
var material_icon: TextureRect
var product_icon: TextureRect
var material_label: Label
var product_label: Label
var stock_label: Label
var quantity_label: Label
var plan_label: Label
var capacity_label: Label
var active_label: Label
var progress: ProgressBar
var time_label: Label
var minus_button: Button
var plus_button: Button
var max_button: Button
var add_button: Button
var collect_button: Button
var cancel_button: Button
var ready_list: HBoxContainer
var message: Label
var ready_empty: Label
var ready_heading: Label
var queue_time_label: Label
var animal_stock_label: Label
var seed_summary_label: Label
var collection_feedback: Tween

func setup(owner_ui: Control, manager_node: Node, id: String, status: Dictionary) -> void:
	host = owner_ui
	source = manager_node
	machine_id = id
	machine_type = str(status["item_id"])
	recipes = Core.recipes(machine_type)
	# Disponíveis primeiro na abertura, sem saltar a seleção durante a produção.
	recipes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var available_a := _count(str(a["input"])) > 0
		var available_b := _count(str(b["input"])) > 0
		if available_a != available_b: return available_a
		return _name(str(a["input"])) < _name(str(b["input"]))
	)
	name = "ProcessorPanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = DIM
	size = DIM
	z_index = 8
	_build()
	_refresh(status)

func fit(view: Vector2, margin_bottom: float) -> void:
	var room := maxf(1.0, view.y - margin_bottom - 20.0)
	var factor := minf(1.0, minf((view.x - 24.0) / DIM.x, room / DIM.y))
	factor = maxf(0.05, factor)
	scale = Vector2.ONE * factor
	position = Vector2((view.x - DIM.x * factor) * 0.5, maxf(8.0, (room - DIM.y * factor) * 0.5 + 8.0))

func _style(fill: Color, edge: Color, width: int = 2, radius: int = 5) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.anti_aliasing = false
	return s

func _panel(parent: Control, p: Vector2, d: Vector2, fill: Color = Color("#f8dba9"), edge: Color = Color("#bd8a52")) -> Panel:
	var n := Panel.new()
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.add_theme_stylebox_override("panel", _style(fill, edge))
	parent.add_child(n)
	n.position = p
	n.size = d
	return n

func _label(parent: Control, value: String, p: Vector2, d: Vector2, fs: int = 15, bold: bool = false, color: Color = INK) -> Label:
	var n := Label.new()
	n.text = value
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	n.add_theme_font_size_override("font_size", fs)
	n.add_theme_color_override("font_color", color)
	if bold: n.add_theme_font_override("font", host.get("game_bold_font") as Font)
	n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	n.clip_text = true
	n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	parent.add_child(n)
	n.position = p
	n.size = d
	return n

func _button(parent: Control, value: String, p: Vector2, d: Vector2) -> Button:
	var n: Button = host.call("_craft_control", value, p, d, parent)
	return n

func _icon(parent: Control, p: Vector2, d: Vector2) -> TextureRect:
	var n := TextureRect.new()
	n.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	n.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	n.mouse_filter = Control.MOUSE_FILTER_PASS
	parent.add_child(n)
	n.position = p
	n.size = d
	return n

func _data(id: String) -> Dictionary:
	var db: Dictionary = host.get("item_db")
	return db.get(id, {})

func _name(id: String) -> String:
	return str(_data(id).get("name", id))

func _count(id: String) -> int:
	return int(host.call("_craft_count", id))

func _set_icon(icon: TextureRect, id: String, amount: String = "1") -> void:
	icon.texture = null if id.is_empty() else host.call("_item_texture", id, _data(id)) as Texture2D
	ItemShadow.sync(icon)
	icon.set_meta("craft_tip_id", id)
	icon.set_meta("craft_tip_quantity", amount)
	icon.set_meta("craft_tip_quality", "Normal")

func _build() -> void:
	var frame := _style(Color("#986037"), Color("#59351f"), 4, 10)
	frame.shadow_size = 6
	frame.shadow_color = Color(0.15, 0.08, 0.04, 0.32)
	add_theme_stylebox_override("panel", frame)
	_panel(self, Vector2(9, 9), Vector2(802, 592), Color("#efc68c"), Color("#d59d5c"))
	_panel(self, Vector2(17, 17), Vector2(786, 52), Color("#714425"), Color("#4c2e1b"))
	var machine_icon := _icon(self, Vector2(27, 23), Vector2(40, 40))
	_set_icon(machine_icon, machine_type)
	_label(self, _name(machine_type).to_upper(), Vector2(78, 19), Vector2(650, 30), 24, true, Color("#ffebc2"))
	_label(self, "PRODUÇÃO  •  TEMPO REAL", Vector2(80, 47), Vector2(650, 18), 12, false, Color("#e3bb82"))
	var close := _button(self, "X", Vector2(754, 24), Vector2(39, 37))
	close.pressed.connect(func(): host.call("_set_inventory_visible", false))
	var left := _panel(self, Vector2(17, 80), Vector2(247, 470))
	_label(left, "MATERIAIS / RECEITAS", Vector2(12, 7), Vector2(225, 25), 16, true)
	_label(left, "Disponíveis no inventário", Vector2(12, 31), Vector2(225, 18), 12, false, MUTED)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	scroll.position = Vector2(9, 55)
	var animal_machine: bool = machine_type in ["maquina_maionese", "maquina_queijo"]
	scroll.size = Vector2(229, 75 if animal_machine else (340 if machine_type in ["composteira", "gerador_sementes"] else 405))
	if machine_type == "composteira":
		var hint := _label(left, "5 materiais iguais por lote. Fibra: 1 adubo; vegetal: 2.", Vector2(12, 402), Vector2(223, 59), 13, false, MUTED)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if machine_type == "gerador_sementes":
		_label(left, "1 colheita → 2–3 sementes • 25 s", Vector2(12, 401), Vector2(223, 23), 12, true, MUTED)
		seed_summary_label = _label(left, "", Vector2(12, 426), Vector2(223, 37), 12, true, GREEN)
		seed_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4 if machine_type == "maquina_geleia" else 5)
	scroll.add_child(list)
	for i in range(recipes.size()):
		var row: Dictionary = recipes[i]
		var id := str(row["input"])
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(206, 52 if machine_type == "maquina_geleia" else 57)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = false
		b.add_theme_stylebox_override("hover", _style(Color("#ffe8ba"), Color("#c08843")))
		b.add_theme_stylebox_override("pressed", _style(Color("#e5b674"), Color("#a06b32")))
		list.add_child(b)
		var ic := _icon(b, Vector2(6, 9), Vector2(38, 38))
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_set_icon(ic, id)
		_label(b, _name(id), Vector2(49, 5), Vector2(152, 24), 15, true)
		var amount := _label(b, "", Vector2(49, 29), Vector2(152, 22), 12)
		b.set_meta("craft_tip_id", id)
		b.pressed.connect(_select.bind(i))
		recipe_buttons.append(b)
		recipe_counts.append(amount)
	if animal_machine:
		var animal_recipe: Dictionary = recipes[0]
		var animal_input: String = str(animal_recipe["input"])
		var animal_output: String = str(animal_recipe["output"])
		var info := _panel(left, Vector2(10, 143), Vector2(227, 311), Color("#f5d29a"), Color("#c09259"))
		_label(info, "PRODUTO DA MÁQUINA", Vector2(10, 7), Vector2(207, 26), 14, true)
		var input_tile := _panel(info, Vector2(15, 43), Vector2(70, 70), Color("#ffe9bf"))
		_set_icon(_icon(input_tile, Vector2(7, 7), Vector2(56, 56)), animal_input)
		_label(info, "→", Vector2(96, 56), Vector2(30, 38), 24, true, MUTED)
		var output_tile := _panel(info, Vector2(142, 43), Vector2(70, 70), Color("#ffe9bf"))
		_set_icon(_icon(output_tile, Vector2(7, 7), Vector2(56, 56)), animal_output)
		var equation := _label(info, "1 %s  →  1 %s" % [_name(animal_input), _name(animal_output)], Vector2(7, 119), Vector2(213, 25), 14, true)
		equation.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var unit_time := _label(info, "%d s por unidade" % int(animal_recipe["seconds"]), Vector2(7, 146), Vector2(213, 25), 13, true, GREEN)
		unit_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var hint := _label(info, "Adicione materiais à fila. A máquina trabalha sozinha, mesmo com este painel fechado. Recolha os produtos quando estiverem prontos.", Vector2(12, 181), Vector2(203, 91), 13, false, MUTED)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		animal_stock_label = _label(info, "", Vector2(10, 278), Vector2(207, 24), 13, true, GREEN)
		animal_stock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var detail := _panel(self, Vector2(275, 80), Vector2(528, 185))
	_label(detail, "RECEITA SELECIONADA", Vector2(12, 5), Vector2(500, 23), 15, true)
	_panel(detail, Vector2(12, 34), Vector2(52, 52), Color("#ffe9bf"))
	material_icon = _icon(detail, Vector2(18, 40), Vector2(40, 40))
	material_label = _label(detail, "", Vector2(73, 33), Vector2(158, 25), 15, true)
	stock_label = _label(detail, "", Vector2(73, 59), Vector2(158, 23), 12)
	_label(detail, "→", Vector2(235, 36), Vector2(35, 48), 27, true, MUTED)
	_panel(detail, Vector2(275, 34), Vector2(52, 52), Color("#ffe9bf"))
	product_icon = _icon(detail, Vector2(281, 40), Vector2(40, 40))
	product_label = _label(detail, "", Vector2(335, 32), Vector2(181, 54), 15, true)
	product_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(detail, "Lotes a produzir" if machine_type == "composteira" else "Materiais a inserir", Vector2(12, 91), Vector2(205, 22), 13, true)
	minus_button = _button(detail, "−", Vector2(12, 117), Vector2(38, 34))
	quantity_label = _label(detail, "1", Vector2(52, 117), Vector2(51, 34), 20, true)
	quantity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	plus_button = _button(detail, "+", Vector2(105, 117), Vector2(38, 34))
	max_button = _button(detail, "MAX", Vector2(148, 117), Vector2(62, 34))
	add_button = _button(detail, "Adicionar lote(s)" if machine_type == "composteira" else "Adicionar à fila", Vector2(226, 117), Vector2(289, 34))
	minus_button.pressed.connect(_adjust.bind(-1))
	plus_button.pressed.connect(_adjust.bind(1))
	max_button.pressed.connect(_max_amount)
	add_button.pressed.connect(_action.bind("enqueue"))
	plan_label = _label(detail, "", Vector2(12, 154), Vector2(503, 24), 12, false, MUTED)
	var queue := _panel(self, Vector2(275, 274), Vector2(528, 146))
	_label(queue, "FILA DE PRODUÇÃO", Vector2(12, 5), Vector2(260, 23), 15, true)
	capacity_label = _label(queue, "", Vector2(342, 5), Vector2(174, 23), 14, true)
	capacity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for i in range(Core.CAPACITY):
		var p := Vector2(12 + (i % 10) * 51, 31 + floori(float(i) / 10.0) * 41)
		var cell := _panel(queue, p, Vector2(45, 37), Color("#f5d9a7"))
		var ic := _icon(cell, Vector2(6, 2), Vector2(31, 31))
		var mark := _label(cell, "", Vector2(31, 20), Vector2(13, 15), 10, true)
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		queue_cells.append(cell)
		queue_icons.append(ic)
		queue_marks.append(mark)
	_label(queue, "Verde: produzindo  •  Âmbar: reserva", Vector2(12, 116), Vector2(283, 22), 12, false, MUTED)
	queue_time_label = _label(queue, "", Vector2(296, 116), Vector2(220, 22), 12, true, MUTED)
	queue_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var run := _panel(self, Vector2(275, 429), Vector2(528, 121))
	active_label = _label(run, "", Vector2(12, 4), Vector2(504, 23), 14, true)
	progress = ProgressBar.new()
	progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress.show_percentage = false
	progress.max_value = 100.0
	progress.add_theme_stylebox_override("background", _style(Color("#c99962"), Color("#986431")))
	progress.add_theme_stylebox_override("fill", _style(Color("#88a653"), Color("#597c36")))
	run.add_child(progress)
	progress.position = Vector2(12, 29)
	progress.size = Vector2(365, 15)
	time_label = _label(run, "", Vector2(384, 26), Vector2(132, 22), 12, true)
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ready_heading = _label(run, "PRODUTOS PRONTOS", Vector2(12, 48), Vector2(365, 18), 12, true, GREEN)
	var ready_scroll := ScrollContainer.new()
	ready_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ready_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	run.add_child(ready_scroll)
	ready_scroll.position = Vector2(12, 69)
	ready_scroll.size = Vector2(272, 47)
	ready_list = HBoxContainer.new()
	ready_list.add_theme_constant_override("separation", 5)
	ready_scroll.add_child(ready_list)
	ready_empty = _label(run, "Nenhum produto pronto", Vector2(15, 70), Vector2(265, 34), 12, false, MUTED)
	collect_button = _button(run, "Recolher", Vector2(292, 72), Vector2(104, 35))
	cancel_button = _button(run, "Cancelar fila", Vector2(402, 72), Vector2(114, 35))
	cancel_button.tooltip_text = "Devolve os materiais pendentes; a produção atual termina."
	collect_button.pressed.connect(_action.bind("collect"))
	cancel_button.pressed.connect(_action.bind("cancel"))
	var footer := _panel(self, Vector2(17, 558), Vector2(786, 33), Color("#e4b97e"), Color("#bc8950"))
	message = _label(footer, "Selecione um material para começar.  •  Esc para fechar", Vector2(10, 2), Vector2(765, 29), 13, true)

func _duration(seconds: float) -> String:
	var s := maxi(0, ceili(seconds))
	return "%d s" % s if s < 60 else "%dm %02ds" % [floori(float(s) / 60.0), s % 60]

func _select(index: int) -> void:
	selected = index
	quantity = 1
	host.call("_ui_sound", "ui_slot")
	_refresh(latest)

func _adjust(step: int) -> void:
	quantity = clampi(quantity + step, 1, maxi(1, maximum))
	_refresh(latest)

func _max_amount() -> void:
	quantity = maxi(1, maximum)
	_refresh(latest)

func _process(delta: float) -> void:
	if not is_instance_valid(host) or not is_instance_valid(source) or source.is_queued_for_deletion():
		if is_instance_valid(host): host.call("_set_inventory_visible", false)
		return
	poll += delta
	if poll < 0.15: return
	poll = 0.0
	var status: Dictionary = source.call("processor_status", machine_id, host)
	if not status.get("ok", false):
		host.call("_set_inventory_visible", false)
		return
	_refresh(status)

func _refresh(status: Dictionary) -> void:
	if not status.get("ok", false) or recipes.is_empty(): return
	latest = status
	var state: Dictionary = status["state"]
	var queue: Array = state.get("queue", [])
	var partial: Dictionary = state.get("partial", {})
	var products: Dictionary = state.get("ready", {})
	var pending := int(status["pending"])
	for i in range(recipes.size()):
		var input_id := str(recipes[i]["input"])
		var available := _count(input_id)
		recipe_counts[i].text = "%d disponível(is)" % available
		if machine_type == "composteira":
			var held: int = 0
			for part in partial.get(input_id, []): held += int(part["quantity"])
			recipe_counts[i].text = "%d no inv. • %d/5" % [available, held]
			recipe_buttons[i].tooltip_text = "5 × %s → %d adubo(s) • %d s" % [_name(input_id), int(recipes[i]["min"]), int(recipes[i]["seconds"])]
		if machine_type == "maquina_geleia":
			var ready_amount := int(products.get(str(recipes[i]["output"]), 0))
			recipe_counts[i].text = "%d no inv. • %d prontas" % [available, ready_amount]
			recipe_buttons[i].tooltip_text = "%s → %s • 60 s" % [_name(input_id), _name(str(recipes[i]["output"]))]
		if machine_type == "gerador_sementes":
			var seed_ready := int(products.get(str(recipes[i]["output"]), 0))
			recipe_counts[i].text = "%d no inv. • %d prontas" % [available, seed_ready]
			recipe_buttons[i].tooltip_text = "1 %s → 2–3 %s • %d s" % [_name(input_id), _name(str(recipes[i]["output"])), int(recipes[i]["seconds"])]
		recipe_counts[i].add_theme_color_override("font_color", GREEN if available > 0 else MUTED)
		var fill := Color("#f9dda9") if available > 0 else Color("#e5c99e")
		if i == selected: fill = Color("#efbd75")
		# Atualize o estilo apenas quando a disponibilidade ou seleção muda.
		var key := str(i == selected) + ":" + str(available > 0)
		if str(recipe_buttons[i].get_meta("style_key", "")) != key:
			recipe_buttons[i].set_meta("style_key", key)
			recipe_buttons[i].add_theme_stylebox_override("normal", _style(fill, Color("#9d5f2c") if i == selected else Color("#c7975f"), 3 if i == selected else 1))
	var row: Dictionary = recipes[selected]
	var id := str(row["input"])
	var output_id := str(row["output"])
	var cost := int(row["cost"])
	var stock := _count(id)
	var reserved := Core.reserved_for(state, id)
	maximum = Core.batch_capacity(state, machine_type, id, stock) if machine_type == "composteira" else maxi(0, mini(stock, int(status["capacity"]) - pending))
	quantity = clampi(quantity, 1, maxi(1, maximum))
	var yield_text := str(row["min"]) if row["min"] == row["max"] else "%s–%s" % [row["min"], row["max"]]
	var detail_signature := id + ":" + str(quantity) + ":" + str(reserved)
	if detail_key != detail_signature:
		detail_key = detail_signature
		_set_icon(material_icon, id, str(cost))
		_set_icon(product_icon, output_id, yield_text)
		material_label.text = "%d × %s" % [cost, _name(id)]
		product_label.text = "%s × %s" % [yield_text, _name(output_id)]
	stock_label.text = "%d no inventário" % stock
	stock_label.add_theme_color_override("font_color", GREEN if stock > 0 else RED)
	quantity_label.text = str(quantity if maximum > 0 else 0)
	minus_button.disabled = quantity <= 1 or maximum == 0
	plus_button.disabled = quantity >= maximum
	max_button.disabled = maximum == 0 or quantity == maximum
	add_button.disabled = maximum == 0
	var jobs := floori(float(reserved + quantity) / float(cost))
	var leftover := (reserved + quantity) % cost
	if machine_type == "composteira":
		var actual := " • %d/%d em reserva" % [reserved, cost] if reserved > 0 else ""
		if maximum == 0:
			plan_label.text = ("Sem espaço para outro lote." if int(status["capacity"]) - pending < cost - reserved else "Faltam materiais para completar um lote.") + actual
		else:
			var needed := Core.batch_materials(state, machine_type, id, quantity)
			plan_label.text = "%d material(is) → %d adubo(s) • %s" % [needed, quantity * int(row["min"]), _duration(quantity * float(row["seconds"]))] + actual
	elif maximum == 0:
		plan_label.text = "Fila cheia — aguarde ou cancele materiais." if pending >= int(status["capacity"]) else "Sem materiais disponíveis no inventário."
	else:
		plan_label.text = "%d receita(s) • %s de produção" % [jobs, _duration(jobs * float(row["seconds"]))]
		if leftover > 0: plan_label.text += " • %d/%d reservados" % [leftover, cost]
		if machine_type == "gerador_sementes":
			plan_label.text = "%d colheita(s) → %d–%d sementes • %s" % [quantity, quantity * int(row["min"]), quantity * int(row["max"]), _duration(quantity * float(row["seconds"]))]
	capacity_label.text = "%d / %d materiais" % [pending, int(status["capacity"])]
	capacity_label.add_theme_color_override("font_color", RED if pending >= int(status["capacity"]) else INK)
	queue_time_label.text = "Fila: " + _duration(Core.remaining_seconds(state, machine_type)) if not queue.is_empty() else "Fila: —"
	if machine_type == "composteira":
		queue_time_label.text = "%d lote(s) • %s" % [queue.size(), _duration(Core.remaining_seconds(state, machine_type))]
	if is_instance_valid(animal_stock_label):
		animal_stock_label.text = "%d produto(s) pronto(s)" % int(status["ready"])
	if is_instance_valid(seed_summary_label):
		seed_summary_label.text = "%d colheita(s) na fila\n%d semente(s) pronta(s)" % [pending, int(status["ready"])]
	_refresh_queue(queue, partial)
	_refresh_ready(Core.ready_stacks(state))
	if machine_type == "composteira":
		ready_heading.text = "ADUBO PRONTO • %d un." % int(status["ready"])
	if machine_type == "maquina_geleia":
		ready_heading.text = "PRODUTOS PRONTOS • %d sabor(es) • %d un." % [products.size(), int(status["ready"])]
	if machine_type == "gerador_sementes":
		ready_heading.text = "SEMENTES PRONTAS • %d tipo(s) • %d un." % [products.size(), int(status["ready"])]
	collect_button.disabled = int(status["ready"]) == 0
	cancel_button.disabled = queue.size() <= 1 and partial.is_empty()
	if queue.is_empty():
		active_label.text = "Aguardando materiais" if not partial.is_empty() else "Máquina ociosa"
		if machine_type == "composteira" and pending >= int(status["capacity"]):
			active_label.text = "Reservas cheias: cancele a fila"
		progress.value = 0
		time_label.text = "—"
	else:
		var active_recipe := Core.recipe(machine_type, str(queue[0]["input"]))
		var duration := float(active_recipe["seconds"])
		var elapsed := float(state.get("elapsed", 0.0))
		active_label.text = "Produzindo: " + _name(str(active_recipe["output"]))
		if machine_type in ["composteira", "gerador_sementes"]:
			var current: Dictionary = queue[0]
			active_label.text = "Produzindo: %d × %s" % [int(current["output_quantity"]), _name(str(active_recipe["output"]))]
		progress.value = clampf(elapsed / duration * 100.0, 0.0, 100.0)
		time_label.text = _duration(duration - elapsed) + " restantes"

func _refresh_queue(queue: Array, partial: Dictionary) -> void:
	var entries: Array[Dictionary] = []
	for i in range(queue.size()):
		var job: Dictionary = queue[i]
		for stack in job["inputs"]:
			for j in range(int(stack["quantity"])):
				entries.append({"id": str(job["input"]), "kind": 1 if i == 0 else 2, "yield": int(job["output_quantity"]), "quality": Quality.grade(stack)})
	for id in partial:
		for stack in partial[id]:
			for j in range(int(stack["quantity"])): entries.append({"id": str(id), "kind": 3})
	var signature := str(entries)
	if queue_key == signature: return
	queue_key = signature
	for i in range(queue_cells.size()):
		var entry: Dictionary = entries[i] if i < entries.size() else {}
		var kind := int(entry.get("kind", 0))
		var fill := Color("#f5d9a7")
		var edge := Color("#c09259")
		if kind == 1:
			fill = Color("#d9e0a2")
			edge = Color("#69833d")
		elif kind == 3:
			fill = Color("#efc077")
			edge = Color("#bd8539")
		queue_cells[i].add_theme_stylebox_override("panel", _style(fill, edge, 2))
		_set_icon(queue_icons[i], str(entry.get("id", "")))
		var grade := str(entry.get("quality", "Normal"))
		queue_marks[i].text = "•" if kind == 3 else ("★" if grade != "Normal" else "")
		queue_marks[i].add_theme_color_override("font_color", Color("#bd8525") if grade == "Excelente" else Color("#557e95"))
		queue_icons[i].set_meta("craft_tip_quality", grade)
		queue_icons[i].tooltip_text = ""
		if machine_type == "composteira" and kind > 0:
			queue_icons[i].tooltip_text = "%s • %s" % [_name(str(entry["id"])), "Reserva incompleta" if kind == 3 else ("Produzindo" if kind == 1 else "Na fila")]
		if machine_type == "maquina_geleia" and kind > 0:
			var fruit := str(entry["id"])
			var jam: Dictionary = Core.recipe(machine_type, fruit)
			queue_icons[i].tooltip_text = "%s • %s" % [_name(str(jam["output"])), "Produzindo" if kind == 1 else "Na fila"]
		if machine_type == "gerador_sementes" and kind > 0:
			var seed_recipe := Core.recipe(machine_type, str(entry["id"]))
			queue_icons[i].tooltip_text = "%d × %s • %s" % [int(entry["yield"]), _name(str(seed_recipe["output"])), "Produzindo" if kind == 1 else "Na fila"]

func _refresh_ready(products: Array[Dictionary]) -> void:
	var signature := str(products)
	if ready_key == signature: return
	ready_key = signature
	for child in ready_list.get_children():
		ready_list.remove_child(child)
		child.queue_free()
	ready_empty.visible = products.is_empty()
	for stack in products:
		var id := str(stack["id"])
		var grade := Quality.grade(stack)
		var edge := Color("#9da560")
		if grade == "Superior": edge = Color("#557e95")
		elif grade == "Excelente": edge = Color("#bd8525")
		var cell := _panel(ready_list, Vector2.ZERO, Vector2(72, 33), Color("#fff0c4"), edge)
		cell.custom_minimum_size = Vector2(72, 33)
		var ic := _icon(cell, Vector2(3, 2), Vector2(29, 29))
		_set_icon(ic, id, str(stack["quantity"]))
		ic.set_meta("craft_tip_quality", grade)
		cell.set_meta("craft_tip_id", id)
		cell.set_meta("craft_tip_quantity", str(stack["quantity"]))
		cell.set_meta("craft_tip_quality", grade)
		ic.tooltip_text = "%s × %d • %s" % [_name(id), int(stack["quantity"]), grade]
		var amount := _label(cell, str(stack["quantity"]), Vector2(31, 1), Vector2(38, 30), 12, true, GREEN)
		amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		if grade != "Normal":
			_label(cell, "★", Vector2(29, 1), Vector2(14, 30), 12, true, edge)

func _action(action: String) -> void:
	if not is_instance_valid(source) or get_tree().paused: return
	var result: Dictionary = {}
	match action:
		"enqueue":
			if maximum <= 0: return
			var input_id := str(recipes[selected]["input"])
			var materials := quantity
			if machine_type == "composteira":
				# Consulta novamente para evitar usar uma reserva antiga em cliques sucessivos.
				var fresh: Dictionary = source.call("processor_status", machine_id, host)
				if not fresh.get("ok", false): return
				var state: Dictionary = fresh["state"]
				var max_lots := Core.batch_capacity(state, machine_type, input_id, _count(input_id))
				if quantity > max_lots:
					_refresh(fresh)
					return
				materials = Core.batch_materials(state, machine_type, input_id, quantity)
			result = source.call("processor_enqueue", machine_id, host, input_id, materials)
		"collect": result = source.call("processor_collect", machine_id, host)
		"cancel": result = source.call("processor_cancel", machine_id, host)
	var ok := bool(result.get("ok", false))
	if ok:
		var moved := int(result.get("moved", 0))
		match action:
			"enqueue":
				message.text = "%d material(is) adicionado(s)." % moved
				if machine_type == "composteira": message.text = "%d lote(s) adicionado(s) • %d novos materiais." % [quantity, moved]
			"collect":
				var remaining: int = Core.ready_count(result.get("state", {}))
				message.text = "%d produto(s) recolhido(s)." % moved
				if remaining > 0: message.text += " %d ainda na máquina." % remaining
			"cancel": message.text = "%d material(is) devolvido(s). A produção atual continua." % moved
		host.call("_ui_sound", "ui_confirm")
	else:
		message.text = str(result.get("reason", "Não foi possível realizar a operação."))
		host.call("_ui_sound", "ui_invalid")
	message.add_theme_color_override("font_color", GREEN if ok else RED)
	var status: Dictionary = source.call("processor_status", machine_id, host)
	if status.get("ok", false): _refresh(status)
	if is_instance_valid(collection_feedback): collection_feedback.kill()
	message.modulate = Color.WHITE
	if ok and action == "collect":
		# Feedback visível mesmo quando a janela cobre a animação no mundo.
		message.modulate = Color(1, 1, 1, 0.45)
		collection_feedback = create_tween()
		collection_feedback.tween_property(message, "modulate", Color.WHITE, 0.24)

