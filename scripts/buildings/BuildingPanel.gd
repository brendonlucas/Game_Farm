extends Panel
const FARM_STYLE = preload("res://scripts/ui/FarmPanelStyle.gd")
## V1.11.1 — central de gestão, sem alterar a autoridade de cada gerenciador.
const Buildings = preload("res://scripts/buildings/BuildingManager.gd")
const BuildingDB = preload("res://scripts/buildings/BuildingDatabase.gd")
const Animals = preload("res://scripts/animals/AnimalManager.gd")
const AnimalDB = preload("res://scripts/animals/AnimalDatabase.gd")
const AnimalPanel = preload("res://scripts/animals/AnimalManagementPanel.gd")
const DIM := Vector2(670, 470)
const INK := Color("#543822")
const MUTED := Color("#805c3e")
var host: Control
var source: Node
var station_id := ""
var rows: Dictionary = {}
var summary: Label
var poll := 0.0
var last_snapshot: Dictionary = {}
var initialized := false
var construction_page: Control
var animal_page: Control
var construction_tab: Button
var animal_tab: Button

func setup(owner: Control, manager_node: Node, id: String) -> void:
	host = owner
	source = manager_node
	station_id = id
	name = "BuildingPanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = DIM
	size = DIM
	z_index = 8
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_theme_stylebox_override("panel", host.call("_art_style", "frame", 18))
	var heading := _label(self, "Gestão da Fazenda", Rect2(26, 18, 618, 31), 22, true)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var close: Button = FARM_STYLE.button(host, "×", Vector2(604, 19), Vector2(42, 28), self)
	close.tooltip_text = "Fechar"
	close.pressed.connect(func(): host.call("_set_inventory_visible", false))
	construction_tab = FARM_STYLE.button(host, "Construções", Vector2(24, 60), Vector2(301, 28), self)
	animal_tab = FARM_STYLE.button(host, "Animais", Vector2(345, 60), Vector2(301, 28), self)
	construction_tab.pressed.connect(_show_animals.bind(false))
	animal_tab.pressed.connect(_show_animals.bind(true))
	construction_page = Control.new()
	construction_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(construction_page)
	construction_page.size = DIM
	summary = _label(construction_page, "", Rect2(24, 91, 622, 24), 15, false, MUTED)
	var idx := 0
	for key in BuildingDB.DEFINITIONS:
		_add_row(str(key), 121 + idx * 150)
		idx += 1
	_label(construction_page, "Selecione uma instalação para escolher seu terreno.", Rect2(24, 430, 622, 25), 14, false, MUTED)
	animal_page = AnimalPanel.new()
	add_child(animal_page)
	animal_page.call("setup", host, "", true)
	animal_page.position = Vector2(15, 94)
	_show_animals(false)
	_refresh()

func _show_animals(value: bool) -> void:
	construction_page.visible = not value
	animal_page.visible = value
	construction_tab.toggle_mode = true
	animal_tab.toggle_mode = true
	construction_tab.set_pressed_no_signal(not value)
	animal_tab.set_pressed_no_signal(value)
	if value:
		animal_page.call("_refresh")

func fit(view: Vector2, margin_bottom: float) -> void:
	var room := maxf(1.0, view.y - margin_bottom - 20.0)
	var factor := maxf(0.05, minf(1.0, minf(maxf(1.0, view.x - 24.0) / DIM.x, room / DIM.y)))
	scale = Vector2.ONE * factor
	position = Vector2((view.x - DIM.x * factor) * 0.5, maxf(8.0, (room - DIM.y * factor) * 0.5 + 8.0))

func _style(fill: Color, edge: Color, border: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(border)
	s.set_corner_radius_all(3)
	s.anti_aliasing = false
	return s

func _label(parent: Control, value: String, area: Rect2, fs: int, bold: bool = false, color: Color = INK) -> Label:
	var l := Label.new()
	l.text = value
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", color)
	if bold and is_instance_valid(host.get("game_bold_font")):
		l.add_theme_font_override("font", host.get("game_bold_font") as Font)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	parent.add_child(l)
	l.position = area.position
	l.size = area.size
	return l

func _add_row(id: String, y: int) -> void:
	var card := Panel.new()
	card.add_theme_stylebox_override("panel", _style(Color("#f9dfb2"), Color("#b78049"), 2))
	construction_page.add_child(card)
	card.position = Vector2(22, y)
	card.size = Vector2(626, 140)
	var preview_well := Panel.new()
	preview_well.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_well.add_theme_stylebox_override("panel", _style(Color("#e9c28a"), Color("#be8b52"), 2))
	card.add_child(preview_well)
	preview_well.position = Vector2(12, 12)
	preview_well.size = Vector2(105, 99)
	var preview := TextureRect.new()
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.texture = load("res://assets/world/buildings/stages/%s_3.png" % id) as Texture2D
	preview_well.add_child(preview)
	preview.position = Vector2(6, 5)
	preview.size = Vector2(93, 89)
	var title := _label(card, str(BuildingDB.DEFINITIONS[id]["name"]), Rect2(130, 7, 290, 27), 21, true)
	var status := _label(card, "", Rect2(130, 36, 288, 23), 16, true)
	var location := _label(card, "", Rect2(130, 62, 288, 21), 14, false, MUTED)
	var details := _label(card, "", Rect2(130, 88, 288, 20), 14)
	var bar := ProgressBar.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.show_percentage = false
	bar.max_value = 100.0
	bar.add_theme_stylebox_override("background", _style(Color("#dfc69f"), Color("#bb925f")))
	bar.add_theme_stylebox_override("fill", _style(Color("#82985c"), Color("#667a48")))
	card.add_child(bar)
	bar.position = Vector2(14, 115)
	bar.size = Vector2(598, 12)
	var action: Button = FARM_STYLE.button(host, "Posicionar", Vector2(432, 42), Vector2(180, 42), card)
	action.pressed.connect(_start_site.bind(id))
	rows[id] = {"title": title, "status": status, "location": location, "details": details, "bar": bar, "action": action}

func _process(delta: float) -> void:
	poll += delta
	if poll < 0.25: return
	poll = 0.0
	if not is_instance_valid(host): return
	if not is_instance_valid(source):
		host.call("_set_inventory_visible", false)
		return
	var context: Dictionary = source.call("station_context", station_id, host)
	if not bool(context.get("ok", false)) or context.get("station") != "building_management":
		host.call("_set_inventory_visible", false)
		return
	_refresh()

# Projeção sem efeitos colaterais, usada pela interface e pelos testes.
static func view_data() -> Dictionary:
	var result := Buildings.snapshot()
	if result.is_empty(): return {}
	for id in result:
		var record: Dictionary = result[id]
		var site: Dictionary = record["site"]
		record["location_text"] = "Sem terreno definido" if site.is_empty() else ("Célula (%d, %d)%s" % [int(site["x"]), int(site["y"]), " — provisória" if bool(site.get("provisional", false)) else ""])
		record["capacity"] = AnimalDB.capacity(int(record["level"]))
		record["occupancy"] = Animals.occupancy(str(id))
	return result

func _refresh() -> void:
	var data := view_data()
	if initialized and data == last_snapshot: return
	initialized = true
	last_snapshot = data.duplicate(true)
	var acquired := 0
	for id in rows:
		var row: Dictionary = rows[id]
		var status: Label = row["status"]
		var location: Label = row["location"]
		var details: Label = row["details"]
		var bar: ProgressBar = row["bar"]
		var action: Button = row["action"]
		var mode := Buildings.site_action(str(id))
		action.disabled = mode.is_empty()
		action.text = "Mover construção" if mode == "move" else "Posicionar"
		action.tooltip_text = "Escolher novo terreno com câmera livre" if mode == "move" else "Definir a localização da construção"
		if not data.has(id):
			status.text = "Registro indisponível"
			location.text = ""
			details.text = "Nenhum dado foi alterado."
			bar.value = 0
			continue
		var item: Dictionary = data[id]
		var phase := str(item["status"])
		if phase != "unowned": acquired += 1
		status.text = str(item["status_name"])
		status.add_theme_color_override("font_color", Color("#466c38") if phase in ["ready", "legacy_ready"] else (Color("#9b6229") if phase == "building" else INK))
		location.text = "Localização: " + str(item["location_text"])
		bar.value = float(item["progress"])
		bar.visible = phase == "building" or bool(item.get("upgrading", false))
		match phase:
			"building": details.text = "%s  •  %d%%  •  %d dia(s) restante(s)" % [item["stage_name"], item["progress"], item["days_remaining"]]
			"purchased": details.text = "Prazo: %d dia(s) após definir o terreno." % item["days_total"]
			"ready", "legacy_ready": details.text = "Nível %d  •  Animais: %d/%d" % [item["level"], item["occupancy"], item["capacity"]]
			_: details.text = "Ainda não contratada."
		if bool(item.get("upgrading", false)):
			status.text = "Melhoria Nv. %d → %d • %d dia(s)" % [item["level"], item["upgrade_target"], item["upgrade_remaining"]]
			status.add_theme_color_override("font_color", Color("#9b6229"))
			bar.value = float(item["upgrade_progress"])
			action.text = "Em melhoria"
			action.disabled = true
	summary.text = "Cadastro indisponível." if data.is_empty() else "Instalações adquiridas: %d/%d" % [acquired, rows.size()]

func _start_site(id: String) -> void:
	if not is_instance_valid(source) or not is_instance_valid(host): return
	var error := str(source.call("start_building_mode", id, station_id, host))
	if not error.is_empty():
		summary.text = error
		return
	host.call("_set_inventory_visible", false)
