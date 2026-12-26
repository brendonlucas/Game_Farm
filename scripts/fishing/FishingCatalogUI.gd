extends Control
## V1.10.1 — alinhamento do cabeçalho, progresso de tamanho fixo e detalhes organizados.
## Construído somente ao abrir ou selecionar uma espécie, sem processamento por frame.
const Collection = preload("res://scripts/fishing/FishingCollection.gd")
const Species = preload("res://scripts/fishing/FishingSpecies.gd")
const BOOK_SIZE := Vector2(790, 520)
const INK := Color("#61412b")
const MUTED := Color("#926c43")
const PAPER := Color("#f4e2b9")
const RARITIES := [Color("#78634b"), Color("#50833f"), Color("#397bb4"), Color("#8652a4"), Color("#ac751f")]
const TRANSLATIONS := {"lake":"Lagos", "pond":"Lagoas", "river":"Rios", "mountain":"Montanhas", "waterfall":"Cachoeiras", "swamp":"Pântanos", "deep_lake":"Lagos profundos", "cave":"Cavernas", "morning":"06h–10h", "day":"10h–16h", "afternoon":"16h–19h", "night":"19h–06h", "spring":"Primavera", "summer":"Verão", "autumn":"Outono", "winter":"Inverno", "sunny":"Ensolarado", "clear":"Céu limpo", "cloudy":"Nublado", "rain":"Chuva", "storm":"Tempestade", "snow":"Neve"}
signal close_requested
var _book: Panel
var _detail: VBoxContainer
var _scroll: ScrollContainer
var _entries: Dictionary = {}
var _buttons: Array[Button] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 100
	resized.connect(_layout)
	_entries = Collection.snapshot()
	_build()
	_layout()

func _style(fill: Color, edge: Color, width: int = 2, radius: int = 5) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	return s

func _panel(parent: Control, rect: Rect2, fill: Color, edge: Color, border: int = 2) -> Panel:
	var p := Panel.new()
	p.position = rect.position
	p.size = rect.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", _style(fill, edge, border))
	parent.add_child(p)
	return p

func _label(parent: Control, text: String, font_size: int, color: Color = INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.13, 0.09, 0.05, 0.65)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_book = _panel(self, Rect2(Vector2.ZERO, BOOK_SIZE), Color("#805132"), Color("#432b21"), 4)
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	var pages := _panel(_book, Rect2(12, 12, 766, 496), PAPER, Color("#be8e50"), 3)
	_panel(pages, Rect2(365, 48, 6, 438), Color("#ddc291"), Color("#ddc291"), 0)
	var heading := _panel(pages, Rect2(10, 8, 703, 39), Color("#8b5735"), Color("#613d29"), 2)
	var title := _label(heading, "CATÁLOGO DE PESCA", 23, Color("#ffe8b9"))
	title.position = Vector2(46, 0)
	title.size = Vector2(611, 39)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var book_icon := TextureRect.new()
	book_icon.position = Vector2(661, 3.5)
	book_icon.size = Vector2(32, 32)
	book_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	book_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	book_icon.texture = preload("res://assets/items/fishing/catalogo_pesca.png")
	book_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heading.add_child(book_icon)
	var close := Button.new()
	close.text = "×"
	close.position = Vector2(723, 10.5)
	close.size = Vector2(34, 34)
	close.focus_mode = Control.FOCUS_NONE
	close.add_theme_font_size_override("font_size", 24)
	close.add_theme_stylebox_override("normal", _style(Color("#95613c"), Color("#5e3925")))
	close.add_theme_stylebox_override("hover", _style(Color("#b57a43"), Color("#5e3925")))
	close.pressed.connect(func(): close_requested.emit())
	pages.add_child(close)
	var known := 0
	var total_caught := 0
	for fish in Species.SPECIES:
		var entry := _entry(str(fish["item_id"]))
		if int(entry.get("count", 0)) > 0:
			known += 1
			total_caught += int(entry["count"])
	var summary_panel := _panel(pages, Rect2(12, 53, 344, 57), Color("#e7cfa2"), Color("#c9a16a"), 1)
	var summary := _label(summary_panel, "Espécies descobertas", 15)
	summary.position = Vector2(9, 5)
	summary.size = Vector2(250, 23)
	summary.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var count_label := _label(summary_panel, "%d / %d" % [known, Species.SPECIES.size()], 15, Color("#57773b"))
	count_label.position = Vector2(260, 5)
	count_label.size = Vector2(75, 23)
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# A altura não depende do tema global do ProgressBar.
	var bar := _panel(summary_panel, Rect2(9, 35, 326, 12), Color("#d0ad78"), Color("#b48a58"), 1)
	var fraction := clampf(float(known) / float(maxi(1, Species.SPECIES.size())), 0.0, 1.0)
	if fraction > 0.0:
		var fill := _panel(bar, Rect2(2, 2, 322.0 * fraction, 8), Color("#80974d"), Color("#80974d"), 0)
		fill.add_theme_stylebox_override("panel", _style(Color("#80974d"), Color("#80974d"), 0, 2))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.position = Vector2(15, 119)
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 5)
	pages.add_child(grid)
	for i in range(Species.SPECIES.size()):
		var fish: Dictionary = Species.SPECIES[i]
		var discovered := int(_entry(str(fish["item_id"])).get("count", 0)) > 0
		var b := Button.new()
		b.custom_minimum_size = Vector2(109, 61)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_stylebox_override("normal", _style(Color("#e9cea0"), Color("#bc935c")))
		b.add_theme_stylebox_override("hover", _style(Color("#fcecc9"), Color("#9b7039")))
		b.add_theme_stylebox_override("pressed", _style(Color("#e0b76e"), Color("#80532b")))
		var tex := TextureRect.new()
		tex.position = Vector2(32, 2)
		tex.size = Vector2(44, 44)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tex.texture = load(str(fish["icon"])) as Texture2D
		if not discovered: tex.modulate = Color(0.30, 0.24, 0.17, 0.65)
		b.add_child(tex)
		var caption := _label(b, str(fish["name"]) if discovered else "???", 12, INK if discovered else MUTED)
		caption.position = Vector2(3, 43)
		caption.size = Vector2(103, 16)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.tooltip_text = str(fish["name"]) if discovered else "Espécie desconhecida"
		b.pressed.connect(_select.bind(i))
		grid.add_child(b)
		_buttons.append(b)
	var total := _label(pages, "Total de peixes capturados: %d" % total_caught, 14, MUTED)
	total.position = Vector2(19, 453)
	var hint := _label(pages, "Selecione uma espécie para consultar.", 13, MUTED)
	hint.position = Vector2(19, 473)
	_scroll = ScrollContainer.new()
	_panel(pages, Rect2(378, 53, 376, 432), Color("#f9e9c7"), Color("#d2ad76"), 1)
	_scroll.position = Vector2(388, 62)
	_scroll.size = Vector2(356, 414)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pages.add_child(_scroll)
	_detail = VBoxContainer.new()
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail.add_theme_constant_override("separation", 5)
	_scroll.add_child(_detail)
	var first_index := 0
	for i in range(Species.SPECIES.size()):
		if int(_entry(str(Species.SPECIES[i]["item_id"])).get("count", 0)) > 0:
			first_index = i
			break
	_select(first_index)

func _entry(id: String) -> Dictionary:
	var raw: Variant = _entries.get(id, {})
	return raw if raw is Dictionary else {}

func _layout() -> void:
	if not is_instance_valid(_book): return
	var factor := maxf(0.1, minf(1.0, minf((size.x - 20.0) / BOOK_SIZE.x, (size.y - 20.0) / BOOK_SIZE.y)))
	_book.scale = Vector2.ONE * factor
	_book.position = ((size - BOOK_SIZE * factor) * 0.5).round()

func _select(index: int) -> void:
	if index < 0 or index >= Species.SPECIES.size(): return
	for i in range(_buttons.size()):
		_buttons[i].add_theme_stylebox_override("normal", _style(Color("#e3b96f") if i == index else Color("#e9cea0"), Color("#885a31") if i == index else Color("#bc935c"), 3 if i == index else 2))
	for child in _detail.get_children():
		_detail.remove_child(child)
		child.queue_free()
	_scroll.scroll_vertical = 0
	var fish: Dictionary = Species.SPECIES[index]
	var entry := _entry(str(fish["item_id"]))
	var discovered := int(entry.get("count", 0)) > 0
	# Cabeçalho da espécie: nome, ilustração, raridade e descrição no mesmo bloco.
	var hero := _card(_detail, Color("#f5dfb3"), Color("#d5ad73"), 8, 4)
	var title := _label(hero, str(fish["name"]) if discovered else "Espécie desconhecida", 21)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if not discovered:
		var unknown_icon := _fish_image(fish, false, Vector2(0, 112))
		hero.add_child(unknown_icon)
		var unknown_text := _wrapped_label(hero, "Capture esta espécie pela primeira vez para revelar suas informações.", 15, MUTED)
		unknown_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return
	var identity := HBoxContainer.new()
	identity.add_theme_constant_override("separation", 9)
	hero.add_child(identity)
	var icon_frame := PanelContainer.new()
	icon_frame.custom_minimum_size = Vector2(86, 86)
	icon_frame.add_theme_stylebox_override("panel", _style(Color("#f9ebcb"), Color("#d0aa72"), 1, 5))
	identity.add_child(icon_frame)
	var icon := _fish_image(fish, true, Vector2(76, 76))
	icon_frame.add_child(icon)
	var identity_text := VBoxContainer.new()
	identity_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity_text.alignment = BoxContainer.ALIGNMENT_CENTER
	identity_text.add_theme_constant_override("separation", 4)
	identity.add_child(identity_text)
	var rarity_color: Color = RARITIES[clampi(int(fish["rarity_index"]), 0, 4)]
	var rarity := _label(identity_text, str(fish["rarity"]), 15, rarity_color)
	rarity.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_wrapped_label(identity_text, str(fish["description"]), 14)

	# Recordes em cartões com valores separados, para leitura rápida.
	_section_title("REGISTRO DE CAPTURAS")
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 5)
	_detail.add_child(stats)
	_stat_card(stats, "Recorde pessoal", _cm(float(entry.get("max_cm", 0.0))), true)
	_stat_card(stats, "Menor tamanho", _cm(float(entry.get("min_cm", 0.0))), false)
	_stat_card(stats, "Capturados", str(int(entry.get("count", 0))), false)
	var dates := _card(_detail, Color("#f5e4be"), Color("#dfc291"), 6, 3)
	_info_row(dates, "Primeira captura", str(entry.get("first_date", "—")), 108)
	_info_row(dates, "Último recorde", str(entry.get("record_date", "—")), 108)

	_section_title("ONDE E QUANDO PESCAR")
	var conditions := _card(_detail, Color("#f5e4be"), Color("#dfc291"), 7, 0)
	_info_row(conditions, "Habitat", _translated(fish.get("habitats", [])), 73)
	_row_divider(conditions)
	_info_row(conditions, "Estações", _translated(fish.get("seasons", [])), 73)
	_row_divider(conditions)
	_info_row(conditions, "Horários", _translated(fish.get("times", [])), 73)
	_row_divider(conditions)
	_info_row(conditions, "Climas", _translated(fish.get("weathers", [])), 73)

func _fish_image(fish: Dictionary, discovered: bool, minimum: Vector2) -> TextureRect:
	var icon := TextureRect.new()
	icon.custom_minimum_size = minimum
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture = load(str(fish["icon"])) as Texture2D
	if not discovered:
		icon.modulate = Color(0.30, 0.24, 0.17, 0.55)
	return icon

func _card(parent: Control, fill: Color, edge: Color, padding: int, spacing: int) -> VBoxContainer:
	var panel := PanelContainer.new()
	var skin := _style(fill, edge, 1, 5)
	skin.content_margin_left = float(padding)
	skin.content_margin_right = float(padding)
	skin.content_margin_top = float(padding)
	skin.content_margin_bottom = float(padding)
	panel.add_theme_stylebox_override("panel", skin)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(panel)
	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", spacing)
	panel.add_child(content)
	return content

func _section_title(text: String) -> void:
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 8)
	_detail.add_child(heading)
	_label(heading, text, 13, MUTED)
	var rule := HSeparator.new()
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var line := StyleBoxFlat.new()
	line.bg_color = Color("#caa773")
	line.content_margin_top = 1.0
	line.content_margin_bottom = 0.0
	rule.add_theme_stylebox_override("separator", line)
	heading.add_child(rule)

func _stat_card(parent: HBoxContainer, title: String, value: String, record: bool) -> void:
	var content := _card(parent, Color("#e7edc8") if record else Color("#f2d9a8"), Color("#a1af76") if record else Color("#d2ab70"), 6, 3)
	var panel := content.get_parent() as PanelContainer
	panel.custom_minimum_size.x = 100.0
	var title_label := _wrapped_label(content, title, 11, Color("#627547") if record else MUTED)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var value_label := _label(content, value, 17, Color("#496c35") if record else INK)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _info_row(parent: VBoxContainer, title: String, value: String, label_width: int) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(row)
	var key := _label(row, title, 13, MUTED)
	key.custom_minimum_size.x = float(label_width)
	var text := _wrapped_label(row, value, 13)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _row_divider(parent: VBoxContainer) -> void:
	var line := HSeparator.new()
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color("#dfc291")
	skin.content_margin_top = 1.0
	skin.content_margin_bottom = 2.0
	line.add_theme_stylebox_override("separator", skin)
	parent.add_child(line)

func _wrapped_label(parent: Control, text: String, font_size: int, color: Color = INK) -> Label:
	var l := _label(parent, text, font_size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

func _cm(value: float) -> String:
	return ("%.1f" % value).replace(".", ",") + " cm"

func _translated(values: Array) -> String:
	var parts := PackedStringArray()
	for value in values:
		parts.append(str(TRANSLATIONS.get(str(value), value)))
	return ", ".join(parts)
