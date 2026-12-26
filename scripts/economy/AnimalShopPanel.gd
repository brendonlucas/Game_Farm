extends Control
## Janela de animais vivos, reutilizável pelo futuro comerciante da vila.
signal closed
const STYLE = preload("res://scripts/ui/FarmPanelStyle.gd")
const FARM = preload("res://scripts/animals/AnimalManager.gd")
const DB = preload("res://scripts/animals/AnimalDatabase.gd")
const DIM := Vector2(760, 460)
const INK := Color("#543822")
const MUTED := Color("#805c3e")
const GREEN := Color("#4c7136")
const SHEETS := {
	"chicken": preload("res://assets/sprites/animals/chicken.png"),
	"chick": preload("res://assets/sprites/animals/chick.png"),
	"cow": preload("res://assets/sprites/animals/cow.png"),
	"calf": preload("res://assets/sprites/animals/calf.png"),
	"dog": preload("res://assets/sprites/animals/companion_dog.png"),
	"horse": preload("res://assets/sprites/animals/companion_horse.png")
}
var world_id := ""
var selling := false
var caring := false
var _care: Button
var _care_quote: Dictionary = {}
var _panel: Panel
var _buy: Button
var _sell: Button
var _list: ItemList
var _title: Label
var _details: Label
var _balance: Label
var _capacity: Label
var _price: Label
var _feedback: Label
var _portrait: TextureRect
var _name: LineEdit
var _confirm: CheckButton
var _trade_button: Button
var _selected := ""
var _expected: Dictionary = {}
var _cached: Dictionary = {}
var _timer := 0.0
var _closing := false

func setup() -> void:
	world_id = str(Saves.current.get("id", ""))
	name = "AnimalShopPanel"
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
	var heading := _label("Loja de animais • Animais vivos", Rect2(115, 17, 530, 34), 24)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_button("Voltar", Rect2(24, 20, 78, 28), close)
	_balance = _label("", Rect2(24, 54, 710, 25), 17, GREEN)
	_balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_buy = _button("Adquirir", Rect2(24, 85, 120, 34), _switch.bind(false))
	_sell = _button("Vender", Rect2(153, 85, 120, 34), _switch.bind(true))
	_care = _button("Cuidados", Rect2(282, 85, 121, 34), _switch.bind(false, true))
	_care.toggle_mode = true
	_buy.toggle_mode = true
	_sell.toggle_mode = true
	_list = ItemList.new()
	_list.add_theme_stylebox_override("panel", _flat("#f9e5be", "#b78049"))
	_list.add_theme_stylebox_override("hovered", _flat("#f3deb5", "#c7a06b"))
	for state in ["selected", "selected_focus"]: _list.add_theme_stylebox_override(state, _flat("#c9d4a5", "#80905e"))
	for state in ["hovered_selected", "hovered_selected_focus"]: _list.add_theme_stylebox_override(state, _flat("#d6dfb6", "#718750"))
	_list.add_theme_stylebox_override("cursor", StyleBoxEmpty.new())
	_list.add_theme_stylebox_override("cursor_unfocused", StyleBoxEmpty.new())
	_list.add_theme_color_override("font_color", INK)
	_list.add_theme_color_override("font_selected_color", INK)
	_list.add_theme_font_size_override("font_size", 15)
	_list.add_theme_constant_override("v_separation", 8)
	_list.fixed_icon_size = Vector2i(42, 42)
	_place(_list, Rect2(24, 128, 379, 235))
	_capacity = _label("", Rect2(24, 370, 379, 44), 14, MUTED)
	_capacity.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_capacity.max_lines_visible = 3
	var detail := Panel.new()
	detail.add_theme_stylebox_override("panel", _flat("#f9e5be", "#b78049"))
	_place(detail, Rect2(416, 85, 320, 330))
	_portrait = TextureRect.new()
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.mouse_filter = MOUSE_FILTER_IGNORE
	_place(_portrait, Rect2(430, 98, 76, 76))
	_title = _label("", Rect2(513, 100, 208, 60), 18)
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details = _label("", Rect2(430, 180, 290, 104), 15, MUTED)
	_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details.max_lines_visible = 6
	_name = LineEdit.new()
	_name.placeholder_text = "Nome opcional do animal"
	_name.max_length = 24
	_name.add_theme_color_override("font_color", INK)
	_name.add_theme_color_override("font_placeholder_color", MUTED)
	_name.add_theme_stylebox_override("normal", _flat("#fff0d3", "#b78049"))
	_place(_name, Rect2(430, 290, 290, 32))
	_confirm = CheckButton.new()
	_confirm.text = "Confirmo a venda definitiva"
	_confirm.add_theme_color_override("font_color", INK)
	_confirm.add_theme_font_size_override("font_size", 14)
	_place(_confirm, Rect2(430, 290, 290, 32))
	_price = _label("", Rect2(430, 326, 290, 30), 20, GREEN)
	_trade_button = _button("Adquirir", Rect2(430, 360, 290, 34), _trade)
	_feedback = _label("", Rect2(24, 404, 712, 46), 14, MUTED)
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_list.item_selected.connect(_select)
	_confirm.toggled.connect(func(_value: bool): _update_details())
	resized.connect(_fit)
	_fit()
	_switch(false)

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
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: s.set_content_margin(side, 5)
	return s

func _fit() -> void:
	var factor := maxf(0.05, minf(1.5, minf((size.x - 24.0) / DIM.x, (size.y - 24.0) / DIM.y)))
	_panel.scale = Vector2.ONE * factor
	_panel.position = (size - DIM * factor) * 0.5

func _valid() -> bool:
	var parent := get_parent()
	if is_instance_valid(parent) and parent.has_method("trade_access_valid") and not bool(parent.call("trade_access_valid")): return false
	return not world_id.is_empty() and world_id == str(Saves.current.get("id", ""))

func _state() -> Dictionary:
	var stocks := {}
	for kind in Economy.LIVE_CATALOG: stocks[kind] = Economy.live_animal_stock(str(kind))
	return {"farm": FARM.snapshot(), "stock": stocks, "gold": Economy.balance(), "hearts": Economy.shop_owner_hearts("animals")}

func _process(delta: float) -> void:
	if _closing: return
	_timer += delta
	if _timer < 0.25: return
	_timer = 0.0
	if not _valid():
		close()
		return
	var state := _state()
	if state != _cached: _refresh()

func close() -> void:
	if _closing: return
	_closing = true
	hide()
	closed.emit()
	queue_free()

func _switch(value: bool, care_mode: bool = false) -> void:
	selling = value
	caring = care_mode
	_care_quote = {}
	_selected = ""
	_expected = {}
	_confirm.set_pressed_no_signal(false)
	_name.clear()
	_buy.set_pressed_no_signal(not selling and not caring)
	_sell.set_pressed_no_signal(selling)
	_care.set_pressed_no_signal(caring)
	_feedback.text = "Venda definitiva • companheiros não podem ser vendidos." if selling else "Filhotes crescem com cuidado diário. Entrega direta à fazenda."
	if caring: _feedback.text = "Elizabeth orienta sobre comida, água e carinho. Tratamento recupera até 30 de saúde. Não substitui os cuidados diários."
	_feedback.add_theme_color_override("font_color", MUTED)
	_refresh()

func _art(kind: String, adult: bool) -> AtlasTexture:
	var key := kind
	if not adult and kind == "chicken": key = "chick"
	if not adult and kind == "cow": key = "calf"
	var sheet: Texture2D = SHEETS.get(key)
	if sheet == null: return null
	var tex := AtlasTexture.new()
	tex.atlas = sheet
	tex.region = Rect2(0, 0, sheet.get_width() / 6.0, sheet.get_height() / 4.0)
	return tex

func _refresh() -> void:
	_cached = _state()
	var farm: Dictionary = _cached["farm"]
	_balance.text = "Seu ouro: %d G" % Economy.balance()
	var caps: Array[String] = []
	for home in ["coop", "barn"]:
		var record: Dictionary = farm.get("buildings", {}).get(home, {})
		caps.append("%s: %d/%d vagas" % [DB.BUILDINGS[home], FARM.occupancy(home) + FARM.reserved_births(farm, home), DB.capacity(int(record.get("level", 0)))])
	_capacity.text = "Capacidade atual da fazenda\n" + "  |  ".join(PackedStringArray(caps))
	_list.clear()
	if selling or caring:
		for id in farm.get("animals", {}):
			var animal: Dictionary = farm["animals"][id]
			var kind := str(animal["species"])
			var summary := "%s • Saúde %d/100" % [animal["name"], int(animal["health"])] if caring else "%s • %s • %d G" % [animal["name"], DB.life_stage(kind, animal), Economy.live_animal_sale_price(animal)]
			_list.add_item(summary, _art(kind, DB.is_adult(kind, animal)))
			_list.set_item_metadata(_list.item_count - 1, str(id))
			_list.set_item_tooltip(_list.item_count - 1, "%s\n%s • Saúde %d • Amizade %d" % [animal["name"], DB.species_info(kind).get("name", ""), int(animal.get("health", 0)), int(animal.get("friendship", 0))])
	else:
		for raw_kind in Economy.LIVE_CATALOG:
			var kind := str(raw_kind)
			var info: Dictionary = Economy.LIVE_CATALOG[kind]
			var stock := Economy.live_animal_stock(kind)
			var cost := "Grátis" if int(info["price"]) == 0 else "%d G" % int(info["price"])
			_list.add_item("%s • %s • ×%d" % [info["name"], cost, stock], _art(kind, false))
			_list.set_item_metadata(_list.item_count - 1, kind)
			_list.set_item_tooltip(_list.item_count - 1, "%s\nLar: %s\nEstoque: %d" % [info["name"], DB.BUILDINGS.get(str(info.get("home", "")), "Companhia"), stock])
	var found := false
	for i in range(_list.item_count):
		if str(_list.get_item_metadata(i)) == _selected:
			_list.select(i)
			found = true
			break
	if not found: _selected = ""
	var current: Dictionary = farm.get("animals", {}).get(_selected, {}) if selling or caring else {}
	if current != _expected or not found: _confirm.set_pressed_no_signal(false)
	_expected = current.duplicate(true)
	_update_details()

func _select(index: int) -> void:
	_selected = str(_list.get_item_metadata(index))
	_expected = FARM.snapshot().get("animals", {}).get(_selected, {}).duplicate(true) if selling or caring else {}
	_confirm.set_pressed_no_signal(false)
	_name.clear()
	_feedback.text = "Tratamento não substitui comida, água e carinho diários." if caring else "Confira espécie, lar, estágio e valor antes de confirmar."
	_feedback.add_theme_color_override("font_color", MUTED)
	_update_details()

func _update_details() -> void:
	var active := not _selected.is_empty()
	_title.text = "Selecione um animal"
	_details.text = "Escolha um animal da lista para ver espécie, estágio, lar e valor." if not selling else ("Nenhum animal disponível para venda." if _list.item_count == 0 else "Escolha um animal da fazenda para ver os detalhes da venda.")
	_price.text = "—"
	_portrait.texture = null
	_name.visible = active and not selling and not caring and _selected in ["chicken", "cow"]
	_confirm.visible = active and selling
	_trade_button.disabled = true
	_trade_button.text = "Tratar animal" if caring else ("Vender animal" if selling else "Adquirir")
	if caring: _details.text = "Selecione um animal para conferir a saúde, alimentação e hidratação."
	if not active: return
	var error := ""
	var lines: Array[String] = []
	if caring:
		_care_quote = Economy.animal_care_quote(_selected)
		var kind := str(_expected.get("species", ""))
		_title.text = str(_expected.get("name", ""))
		_portrait.texture = _art(kind, DB.is_adult(kind, _expected))
		lines.append("Saúde: %d/100 → %d/100" % [int(_care_quote["health"]), int(_care_quote["target"])])
		lines.append("Alimentação: %d/100 • Água: %d/100" % [int(_expected.get("satiety", 0)), int(_expected.get("hydration", 0))])
		lines.append("Amizade com o animal: %d/100" % int(_expected.get("friendship", 0)))
		lines.append("Amizade com Elizabeth: %d/10" % Economy.shop_owner_hearts("animals"))
		_price.text = "Tratamento: %d G" % int(_care_quote["fee"]) if int(_care_quote["fee"]) > 0 else "Sem tratamento necessário"
		error = str(_care_quote["error"])
	elif selling:
		var kind := str(_expected.get("species", ""))
		_title.text = str(_expected.get("name", ""))
		_portrait.texture = _art(kind, DB.is_adult(kind, _expected))
		lines.append("Espécie: %s" % DB.species_info(kind).get("name", ""))
		lines.append("Estágio: %s" % DB.life_stage(kind, _expected))
		lines.append("Saúde: %d/100" % int(_expected.get("health", 0)))
		lines.append("Amizade: %d/100" % int(_expected.get("friendship", 0)))
		_price.text = "Receber: %d G" % Economy.live_animal_sale_price(_expected)
		error = Economy.live_animal_sale_error(_selected, _expected)
	else:
		var info: Dictionary = Economy.LIVE_CATALOG[_selected]
		_title.text = str(info["name"])
		_portrait.texture = _art(_selected, false)
		var home := str(info.get("home", ""))
		lines.append("Tipo: %s" % ("Filhote" if not home.is_empty() else "Companheiro"))
		if not home.is_empty():
			lines.append("Lar: %s" % str(DB.BUILDINGS[home]))
			lines.append("Estoque na loja: %d" % Economy.live_animal_stock(_selected))
			lines.append("Entrega: direto para a fazenda")
		else:
			lines.append("Função: %s" % ("Segue o jogador" if _selected == "dog" else "Montaria para deslocamento"))
			lines.append("Disponibilidade: única")
		_price.text = "Adoção gratuita" if int(info["price"]) == 0 else "Preço: %d G" % int(info["price"])
		error = Economy.live_animal_purchase_error(_selected)
		if _selected == "dog": _trade_button.text = "Adotar"
	if not error.is_empty(): lines.append("Status: " + error)
	_details.text = "\n".join(lines)
	_trade_button.tooltip_text = error
	_trade_button.disabled = not _valid() or not error.is_empty() or (selling and not _confirm.button_pressed)

func _trade() -> void:
	if not _valid() or _trade_button.disabled: return
	var error: String
	if caring: error = Economy.treat_animal(_selected, _expected, int(_care_quote.get("fee", 0)))
	elif selling: error = Economy.sell_live_animal(_selected, _expected)
	else: error = Economy.buy_live_animal(_selected, _name.text if _name.visible else "")
	_confirm.set_pressed_no_signal(false)
	if error.is_empty(): _name.clear()
	_refresh()
	_feedback.text = ("Tratamento concluído. Mantenha a alimentação e a água em dia." if caring else ("Animal vendido." if selling else "Animal adquirido! Entregue à fazenda.")) if error.is_empty() else error
	_feedback.add_theme_color_override("font_color", GREEN if error.is_empty() else Color("#a64c35"))
