extends Panel
const FARM_STYLE = preload("res://scripts/ui/FarmPanelStyle.gd")
## V1.11.1 — resumo e detalhes opcionais, independente ou dentro da gestão da fazenda.
const A = preload("res://scripts/animals/AnimalManager.gd")
const DB = preload("res://scripts/animals/AnimalDatabase.gd")
const DIM := Vector2(640, 400)
const INK := Color("#543822")
const MUTED := Color("#805c3e")
const CHICKEN = preload("res://assets/sprites/animals/chicken.png")
const CHICK = preload("res://assets/sprites/animals/chick.png")
const COW = preload("res://assets/sprites/animals/cow.png")
const CALF = preload("res://assets/sprites/animals/calf.png")
var host: Control
var world_id := ""
var selected_id := ""
var filter_id := ""
var list: ItemList
var filter: OptionButton
var summary: Label
var detail: Panel
var empty: Label
var portrait: TextureRect
var animal_name: Label
var identity: Label
var health_label: Label
var growth_label: Label
var growth_bar: ProgressBar
var care_label: Label
var product_label: Label
var supply_label: Label
var breeding_label: Label
var partner_select: OptionButton
var breed_button: Button
var breeding_feedback: Label
var breeding_animal_id := ""
var breeding_active := false
var stats: Dictionary = {}
var cached: Dictionary = {}
var rendered := false
var elapsed := 0.0
var overview: Control
var advanced: Control
var overview_button: Button
var advanced_button: Button
var show_advanced := false
var individual := false
var panel_dims := DIM

static func view_data(state: Dictionary, home: String = "") -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for value in state.get("animals", {}).values():
		var animal: Dictionary = value
		if not home.is_empty() and str(animal["building"]) != home: continue
		var row := animal.duplicate(true)
		var species := str(row["species"])
		row["species_name"] = str(DB.SPECIES[species]["name"])
		row["home_name"] = str(DB.BUILDINGS[row["building"]])
		row["growth"] = DB.growth_info(species, row)
		row["product"] = A.product_status(row)
		result.append(row)
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(str(a["id"]).trim_prefix("animal_")) < int(str(b["id"]).trim_prefix("animal_")))
	return result

func setup(owner_ui: Control, id: String, embedded: bool = false) -> void:
	host = owner_ui
	world_id = str(Saves.current.get("id", ""))
	selected_id = id
	individual = not embedded and not id.is_empty()
	panel_dims = Vector2(438, 374) if individual else DIM
	name = "AnimalManagementPanel"
	custom_minimum_size = panel_dims
	size = panel_dims
	z_index = 8
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_theme_stylebox_override("panel", _style(Color("#ead0a2"), Color("#986334"), 2) if embedded else host.call("_art_style", "frame", 18))
	var heading := _label(self, "Ficha do animal" if individual else "Animais da fazenda", Rect2(20, 17, 600, 32), 21, true)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var close: Button = FARM_STYLE.button(host, "×", Vector2(578, 18), Vector2(42, 28), self)
	close.tooltip_text = "Fechar"
	close.pressed.connect(func(): host.call("_set_inventory_visible", false))
	summary = _label(self, "", Rect2(20, 47, 600, 24), 14, false, MUTED)
	filter = OptionButton.new()
	filter.add_item("Todos os animais", 0)
	filter.add_item("Galinheiro", 1)
	filter.add_item("Estábulo", 2)
	filter.add_theme_font_size_override("font_size", 14)
	filter.focus_mode = Control.FOCUS_NONE
	FARM_STYLE.apply(filter)
	add_child(filter)
	filter.position = Vector2(20, 79)
	filter.size = Vector2(190, 30)
	filter.item_selected.connect(_filter_changed)
	list = ItemList.new()
	list.add_theme_font_size_override("font_size", 14)
	list.add_theme_color_override("font_color", INK)
	list.add_theme_color_override("font_selected_color", Color("#fff0d2"))
	list.add_theme_stylebox_override("panel", _style(Color("#f9dfb2"), Color("#b78049"), 2))
	list.add_theme_stylebox_override("selected", _style(Color("#88613b"), Color("#88613b")))
	list.add_theme_stylebox_override("selected_focus", _style(Color("#88613b"), Color("#88613b")))
	list.add_theme_constant_override("v_separation", 7)
	list.fixed_icon_size = Vector2i(26, 26)
	list.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(list)
	list.position = Vector2(20, 117)
	list.size = Vector2(190, 245)
	list.item_selected.connect(_select_animal)
	detail = Panel.new()
	detail.add_theme_stylebox_override("panel", _style(Color("#f9dfb2"), Color("#b78049"), 2))
	add_child(detail)
	detail.position = Vector2(222, 79)
	var portrait_well := Panel.new()
	portrait_well.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_well.add_theme_stylebox_override("panel", _style(Color("#e9c28a"), Color("#be8b52"), 2))
	detail.add_child(portrait_well)
	portrait_well.position = Vector2(12, 8)
	portrait_well.size = Vector2(64, 64)
	detail.size = Vector2(398, 283)
	portrait = TextureRect.new()
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	detail.add_child(portrait)
	portrait.position = Vector2(12, 8)
	portrait.size = Vector2(64, 64)
	animal_name = _label(detail, "", Rect2(84, 8, 304, 26), 21, true)
	identity = _label(detail, "", Rect2(84, 35, 304, 19), 13)
	health_label = _label(detail, "", Rect2(84, 54, 304, 18), 13, false, MUTED)
	overview_button = FARM_STYLE.button(host, "Resumo", Vector2(12, 78), Vector2(170, 28), detail)
	advanced_button = FARM_STYLE.button(host, "Cuidados / Reprodução", Vector2(190, 78), Vector2(196, 28), detail)
	overview_button.pressed.connect(_set_advanced.bind(false))
	advanced_button.pressed.connect(_set_advanced.bind(true))
	overview = Control.new()
	overview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail.add_child(overview)
	overview.size = detail.size
	advanced = Control.new()
	advanced.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail.add_child(advanced)
	advanced.size = detail.size
	var keys := ["satiety", "hydration", "happiness", "health"]
	var names := ["Saciedade", "Hidratação", "Felicidade", "Saúde"]
	var colors := ["#c29a4b", "#5395b8", "#759651", "#b65b57"]
	for i in range(keys.size()):
		_add_stat(overview, keys[i], names[i], 116 + i * 27, Color(colors[i]))
	var product_card := Panel.new()
	product_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	product_card.add_theme_stylebox_override("panel", _style(Color("#f0d39d"), Color("#ba9156")))
	overview.add_child(product_card)
	product_card.position = Vector2(12, 233)
	product_card.size = Vector2(374, 36)
	product_label = _label(product_card, "", Rect2(10, 0, 354, 36), 14, true)
	_add_stat(advanced, "friendship", "Amizade", 110, Color("#be708c"))
	growth_label = _label(advanced, "", Rect2(12, 135, 374, 18), 12, true)
	growth_bar = _bar(advanced, Rect2(12, 155, 374, 8), Color("#82985c"))
	care_label = _label(advanced, "", Rect2(12, 166, 374, 18), 12)
	supply_label = _label(advanced, "", Rect2(12, 186, 374, 18), 12, false, MUTED)
	breeding_label = _label(advanced, "", Rect2(12, 208, 374, 19), 12, true)
	partner_select = OptionButton.new()
	partner_select.focus_mode = Control.FOCUS_NONE
	partner_select.add_theme_font_size_override("font_size", 13)
	partner_select.clip_text = true
	FARM_STYLE.apply(partner_select)
	advanced.add_child(partner_select)
	partner_select.position = Vector2(12, 237)
	partner_select.size = Vector2(220, 32)
	breed_button = FARM_STYLE.button(host, "Reproduzir", Vector2(242, 237), Vector2(144, 32), advanced)
	breed_button.pressed.connect(_start_breeding)
	breeding_feedback = _label(self, "", Rect2(20, 368, 600, 22), 13, false, MUTED)
	empty = _label(self, "Nenhum animal neste filtro.", Rect2(230, 185, 380, 60), 17, true)
	empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_set_advanced(false)
	if individual:
		heading.size.x = 398
		close.position = Vector2(376, 18)
		summary.hide()
		filter.hide()
		list.hide()
		detail.position = Vector2(20, 54)
		empty.position = Vector2(20, 155)
		empty.text = "Animal indisponível."
		breeding_feedback.position = Vector2(20, 339)
		breeding_feedback.size.x = 398
		supply_label.hide()
		breeding_label.position.y = 190
		partner_select.position.y = 219
		breed_button.position.y = 219
	elif embedded:
		heading.hide()
		close.hide()
		for child in get_children():
			if child is Control and child != heading and child != close:
				child.position.y -= 38.0
		custom_minimum_size = DIM - Vector2(0, 38)
		size = custom_minimum_size
	_refresh()

func _add_stat(parent: Control, key: String, caption: String, y: int, color: Color) -> void:
	_label(parent, caption, Rect2(12, y, 112, 21), 13, true)
	var bar := _bar(parent, Rect2(126, y + 5, 190, 12), color)
	var value_label := _label(parent, "", Rect2(320, y, 66, 21), 13)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	stats[key] = {"bar": bar, "label": value_label}

func _set_advanced(value: bool) -> void:
	show_advanced = value
	overview.visible = not value
	advanced.visible = value
	_tab_state(overview_button, not value)
	_tab_state(advanced_button, value)
	breeding_feedback.visible = value

func _tab_state(button: Button, active: bool) -> void:
	button.toggle_mode = true
	button.set_pressed_no_signal(active)

func fit(view: Vector2, margin_bottom: float) -> void:
	var room := maxf(1.0, view.y - margin_bottom - 20.0)
	var factor := maxf(0.05, minf(1.0, minf(maxf(1.0, view.x - 24.0) / panel_dims.x, room / panel_dims.y)))
	scale = Vector2.ONE * factor
	position = Vector2((view.x - panel_dims.x * factor) * 0.5, maxf(8.0, (room - panel_dims.y * factor) * 0.5 + 8.0))

func _style(fill: Color, edge: Color, border: int = 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(border)
	style.set_corner_radius_all(4)
	style.anti_aliasing = false
	return style

func _label(parent: Control, text_value: String, area: Rect2, fs: int, bold: bool = false, color: Color = INK) -> Label:
	var label := Label.new()
	label.text = text_value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	label.add_theme_font_size_override("font_size", fs)
	label.add_theme_color_override("font_color", color)
	if bold and is_instance_valid(host.get("game_bold_font")):
		label.add_theme_font_override("font", host.get("game_bold_font") as Font)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	parent.add_child(label)
	label.position = area.position
	label.size = area.size
	return label

func _bar(parent: Control, area: Rect2, color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.max_value = 100.0
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", _style(Color("#ddc49d"), Color("#b69a76")))
	bar.add_theme_stylebox_override("fill", _style(color, color.darkened(0.18)))
	parent.add_child(bar)
	bar.position = area.position
	bar.size = area.size
	return bar

func _icon(animal: Dictionary) -> AtlasTexture:
	var adult := bool(animal["growth"]["adult"])
	var sheet: Texture2D = (CHICKEN if adult else CHICK) if animal["species"] == "chicken" else (COW if adult else CALF)
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.filter_clip = true
	atlas.region = Rect2(0, 0, sheet.get_width() / 6.0, sheet.get_height() / 4.0)
	return atlas

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed < 0.5: return
	elapsed = 0.0
	if not is_visible_in_tree() or not is_instance_valid(host): return
	if world_id != str(Saves.current.get("id", "")):
		host.call("_set_inventory_visible", false)
		return
	_refresh()

func _filter_changed(index: int) -> void:
	filter_id = ["", "coop", "barn"][clampi(index, 0, 2)]
	rendered = false
	_refresh()

func _select_animal(index: int) -> void:
	selected_id = str(list.get_item_metadata(index))
	_show_selected()

func _refresh() -> void:
	var state := A.snapshot()
	if rendered and cached == state: return
	rendered = true
	cached = state
	if individual:
		_show_selected()
		return
	var rows := view_data(state, filter_id)
	var all_animals: Dictionary = state.get("animals", {})
	var coop_count := 0
	var barn_count := 0
	for animal in all_animals.values():
		if animal["building"] == "coop": coop_count += 1
		elif animal["building"] == "barn": barn_count += 1
	var buildings: Dictionary = state.get("buildings", {})
	var coop_cap := DB.capacity(int(buildings.get("coop", {}).get("level", 0)))
	var barn_cap := DB.capacity(int(buildings.get("barn", {}).get("level", 0)))
	summary.text = "Cadastro indisponível." if state.is_empty() else "Galinheiro: %d/%d   •   Estábulo: %d/%d" % [coop_count, coop_cap, barn_count, barn_cap]
	var reserved := A.reserved_births(state, "coop") + A.reserved_births(state, "barn")
	if reserved > 0: summary.text += "   •   %d vaga(s) reservada(s)" % reserved
	summary.tooltip_text = "Vagas reservadas: galinheiro %d • estábulo %d" % [A.reserved_births(state, "coop"), A.reserved_births(state, "barn")]
	summary.mouse_filter = Control.MOUSE_FILTER_PASS
	var previous_scroll := list.get_v_scroll_bar().value
	list.clear()
	var selected_index := -1
	for row in rows:
		var index := list.item_count
		list.add_item(str(row["name"]), _icon(row))
		list.set_item_metadata(index, row["id"])
		list.set_item_tooltip(index, "%s • %s" % [row["name"], row["species_name"]])
		if str(row["id"]) == selected_id: selected_index = index
	if selected_index < 0 and list.item_count > 0: selected_index = 0
	selected_id = "" if selected_index < 0 else str(list.get_item_metadata(selected_index))
	if selected_index >= 0:
		list.select(selected_index)
		list.get_v_scroll_bar().value = previous_scroll
		list.ensure_current_is_visible()
	_show_selected()

func _show_selected() -> void:
	var animal: Dictionary = cached.get("animals", {}).get(selected_id, {})
	detail.visible = not animal.is_empty()
	empty.visible = animal.is_empty()
	if animal.is_empty(): return
	var species := str(animal["species"])
	var growth := DB.growth_info(species, animal)
	var row := animal.duplicate(true)
	row["growth"] = growth
	portrait.texture = _icon(row)
	animal_name.text = str(animal["name"])
	animal_name.tooltip_text = animal_name.text
	identity.text = "%s • %s • %d %s" % [DB.SPECIES[species]["name"], growth["stage"], animal["age_days"], "dia" if int(animal["age_days"]) == 1 else "dias"]
	health_label.text = "%s | %s" % [DB.BUILDINGS[animal["building"]], A.health_status(int(animal["health"]))]
	for key in stats:
		var entry: Dictionary = stats[key]
		var bar: ProgressBar = entry["bar"]
		var label: Label = entry["label"]
		bar.value = float(animal[key])
		label.text = "%d/100" % int(animal[key])
	growth_label.text = "Desenvolvimento concluído" if bool(growth["adult"]) else "Crescimento: %d/%d dias adequados" % [growth["days"], growth["goal"]]
	growth_bar.value = 100.0 * float(growth["days"]) / maxf(1.0, float(growth["goal"]))
	care_label.text = "Alimentado hoje: %s  •  Carinho: %s" % [_yes(animal, "fed_today"), _yes(animal, "petted_today")]
	product_label.text = "%s: %s" % ["Ovo" if species == "chicken" else "Leite", A.product_status(animal)]
	product_label.tooltip_text = product_label.text
	product_label.add_theme_color_override("font_color", Color("#466c38"))
	var home := str(animal["building"])
	var stock: Dictionary = cached.get("supplies", {}).get(home, {})
	var capacity := DB.capacity(int(cached["buildings"][home]["level"])) * 2
	supply_label.text = "Estoque: trigo %d/%d  •  água %d/%d" % [stock.get("food", 0), capacity, stock.get("water", 0), capacity]

	_update_breeding()

func _update_breeding() -> void:
	var previous := ""
	if breeding_animal_id == selected_id and partner_select.selected >= 0:
		previous = str(partner_select.get_item_metadata(partner_select.selected))
	if breeding_animal_id != selected_id:
		breeding_feedback.text = ""
		breeding_feedback.add_theme_color_override("font_color", MUTED)
	breeding_animal_id = selected_id
	breeding_label.text = A.breeding_status(cached, selected_id)
	breeding_label.tooltip_text = breeding_label.text
	breeding_active = not A._breeding_key(cached, selected_id).is_empty()
	var candidates := A.breeding_candidates(cached, selected_id)
	partner_select.clear()
	partner_select.add_item("Escolha um parceiro")
	partner_select.set_item_metadata(0, "")
	var index := 0
	for id in candidates:
		partner_select.add_item(str(cached["animals"][id]["name"]))
		var current := partner_select.item_count - 1
		partner_select.set_item_metadata(current, id)
		if id == previous: index = current
	partner_select.select(index)
	partner_select.disabled = candidates.is_empty()
	breed_button.text = "Cancelar" if breeding_active else "Reproduzir"
	breed_button.disabled = not breeding_active and (candidates.is_empty() or index == 0)
	if not partner_select.item_selected.is_connected(_partner_changed):
		partner_select.item_selected.connect(_partner_changed)

func _partner_changed(index: int) -> void:
	breed_button.disabled = not breeding_active and index <= 0

func _start_breeding() -> void:
	if not breeding_active and partner_select.selected <= 0: return
	if world_id != str(Saves.current.get("id", "")): return
	var partner := str(partner_select.get_item_metadata(partner_select.selected))
	var result := A.cancel_breeding(selected_id) if breeding_active else A.start_breeding(selected_id, partner)
	rendered = false
	_refresh()
	breeding_feedback.text = str(result.get("message", ""))
	breeding_feedback.add_theme_color_override("font_color", Color("#53783c") if bool(result.get("ok", false)) else Color("#a24e39"))

func _yes(animal: Dictionary, key: String) -> String:
	return "sim" if bool(animal.get(key, false)) else "não"
