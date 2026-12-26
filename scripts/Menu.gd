extends Control
const MenuStyle = preload("res://scripts/MenuTheme.gd")
const LoadingScreen = preload("res://scripts/ui/WorldLoadingScreen.gd")
var world_loading := false
@export var page := "MainMenu"
var body: VBoxContainer
var notice: Label
var draft: Dictionary = {}
var waiting_key := ""
var key_button: Button
var name_edit: LineEdit
var farm_edit: LineEdit
var appearance: Dictionary = {"hair":0,"skin":0,"shirt":0,"eyes":0,"gender":0,"difficulty":1,"farm_type":0,"skip_intro":false}
var portrait: TextureRect
var character_index: int = 0
var character_caption: Label
var portrait_placeholder: Label
var portrait_tween: Tween
var return_page := "MainMenu"
func _ready() -> void:
	theme = MenuStyle.make()
	if page == "NewGameMenu":
		compact_creation_theme()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var bg := TextureRect.new()
	bg.texture = preload("res://assets/ui/background.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if page == "PauseMenu" and return_page == "World":
		bg.free()
		var shade := ColorRect.new()
		shade.color = Color(0, 0, 0, 0.45)
		shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(shade)
	else:
		add_child(bg)

	var panel := PanelContainer.new()
	if page == "MainMenu" or page == "PauseMenu":
		var center := CenterContainer.new()
		center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(center)
		panel.custom_minimum_size = Vector2(560, 0)
		center.add_child(panel)
	else:
		var frame := MarginContainer.new()
		frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		frame.add_theme_constant_override("margin_left", 40)
		frame.add_theme_constant_override("margin_right", 40)
		frame.add_theme_constant_override("margin_top", 24)
		frame.add_theme_constant_override("margin_bottom", 24)
		add_child(frame)
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		frame.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_" + side, 10 if page == "NewGameMenu" else 16)
	panel.add_child(margin)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if page == "NewGameMenu":
		body.add_theme_constant_override("separation", 6)
	margin.add_child(body)
	if page == "MainMenu": main()
	elif page == "NewGameMenu": new_game()
	elif page == "LoadGameMenu": load_game()
	elif page == "SettingsMenu": settings()
	elif page == "MultiplayerMenu": multiplayer()
	elif page == "CreditsMenu": credits()
	elif page == "PauseMenu": pause_page()
	modulate.a = 0.0
	create_tween().tween_property(self,"modulate:a",1.0,0.18)
func compact_creation_theme() -> void:
	theme.default_font_size = 17
	for control_type in ["Button", "OptionButton", "LineEdit", "ColorPickerButton"]:
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			if theme.has_stylebox(state, control_type):
				var style := theme.get_stylebox(state, control_type).duplicate() as StyleBox
				style.set_content_margin(SIDE_TOP, 4)
				style.set_content_margin(SIDE_BOTTOM, 4)
				theme.set_stylebox(state, control_type, style)
	theme.set_constant("separation", "VBoxContainer", 5)
	theme.set_constant("separation", "HBoxContainer", 8)

func heading(text: String) -> void:
	var wrap := VBoxContainer.new()
	body.add_child(wrap)
	var plaque := PanelContainer.new()
	plaque.add_theme_stylebox_override("panel", MenuStyle.frame(Color("59301d"), Color("b77e49"), 3))
	wrap.add_child(plaque)
	if page == "NewGameMenu":
		var compact_plaque := MenuStyle.frame(Color("59301d"), Color("b77e49"), 3)
		compact_plaque.set_content_margin_all(4)
		plaque.add_theme_stylebox_override("panel", compact_plaque)
	var margin := MarginContainer.new()
	for side in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+side, (3 if page == "NewGameMenu" else 8) if side in ["top","bottom"] else 18)
	plaque.add_child(margin)
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",23 if page == "NewGameMenu" else 28)
	l.add_theme_color_override("font_color", Color("fff3d9"))
	margin.add_child(l)
func label(parent: Node, text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l
func button(parent: Node, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = 32 if page == "NewGameMenu" else 42
	b.pressed.connect(MenuAudio.play_click)
	b.pressed.connect(action)
	parent.add_child(b)
	return b
func go(target: String) -> void:
	if return_page == "World" and get_parent().has_method("show_page"):
		get_parent().call("show_page", target)
		return
	get_tree().change_scene_to_file("res://scenes/menus/"+target+".tscn")
func _start_world_loading(operation: Callable, creating: bool = false) -> void:
	if world_loading: return
	world_loading = true
	var focused := get_viewport().gui_get_focus_owner()
	if is_instance_valid(focused): focused.release_focus()
	var loading := LoadingScreen.new()
	loading.failed.connect(_world_loading_failed)
	get_tree().root.add_child(loading)
	loading.begin(operation, creating)

func _world_loading_failed(message: String) -> void:
	world_loading = false
	if is_instance_valid(notice):
		notice.text = message
	else:
		var dialog := AcceptDialog.new()
		dialog.title = "Não foi possível entrar na partida"
		dialog.dialog_text = message
		add_child(dialog)
		dialog.confirmed.connect(dialog.queue_free)
		dialog.canceled.connect(dialog.queue_free)
		dialog.popup_centered()

func _load_saved_world(id: String) -> void:
	_start_world_loading(func() -> String:
		return "" if Saves.load_world(id) else "Não foi possível carregar o salvamento.")

func _create_saved_world(data: Dictionary) -> void:
	var operation := func() -> String:
		var result := Saves.create_world(data)
		return "" if result == OK else "Erro ao criar partida: " + error_string(result)
	_start_world_loading(operation, true)

func play() -> void:
	_start_world_loading(func() -> String: return "")
func back() -> void:
	if return_page == "World" and get_parent().has_method("resume_game"):
		if page == "SettingsMenu":
			go("PauseMenu")
		else:
			get_parent().call("resume_game")
	else:
		go("MainMenu")
func main() -> void:
	heading("FAZENDA & AVENTURA")
	label(body,"RPG • Exploração • Agricultura").horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button(body,"Novo Jogo",func(): go("NewGameMenu"))
	var worlds := Saves.list_worlds()
	var resume := button(body,"Continuar",func():
		var latest := Saves.list_worlds()
		if not latest.is_empty(): _load_saved_world(str(latest[0].id)))
	resume.disabled = worlds.is_empty()
	button(body,"Carregar Jogo",func(): go("LoadGameMenu"))
	button(body,"Multijogador",func(): go("MultiplayerMenu"))
	button(body,"Configurações",func(): go("SettingsMenu"))
	button(body,"Créditos",func(): go("CreditsMenu"))
	button(body,"Sair",func(): confirm("Sair do jogo?",func(): get_tree().quit()))
	label(body,"Alpha 0.1.0 • Título provisório").horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
func confirm(text: String, action: Callable) -> void:
	var dialog := ConfirmationDialog.new()
	dialog.dialog_text = text
	dialog.ok_button_text = "Confirmar"
	dialog.cancel_button_text = "Cancelar"
	add_child(dialog)
	dialog.confirmed.connect(action)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()
func line(parent: Node, caption: String, initial: String) -> LineEdit:
	label(parent,caption)
	var e := LineEdit.new()
	e.text = initial
	e.max_length = 32
	parent.add_child(e)
	return e
func option(parent: Node, caption: String, choices: Array, selected: int, action: Callable) -> OptionButton:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := label(row,caption)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var o := OptionButton.new()
	for choice in choices:
		o.add_item(str(choice))
	if not choices.is_empty():
		o.select(clampi(selected, 0, choices.size() - 1))
	o.custom_minimum_size.x = 245
	o.item_selected.connect(action)
	row.add_child(o)
	return o
func toggle(parent: Node, caption: String, selected: bool, action: Callable) -> void:
	var c := CheckButton.new()
	c.text = caption
	c.button_pressed = selected
	c.toggled.connect(action)
	parent.add_child(c)

func settings_row(parent: Node, caption: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 52
	row.add_theme_constant_override("separation", 18)
	parent.add_child(row)
	var l := label(row, caption)
	l.custom_minimum_size.x = 245
	l.size_flags_horizontal = Control.SIZE_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return row

func settings_option(parent: Node, caption: String, choices: Array, selected: int, action: Callable) -> OptionButton:
	var row := settings_row(parent, caption)
	var o := OptionButton.new()
	for choice in choices:
		o.add_item(str(choice))
	if not choices.is_empty():
		o.select(clampi(selected, 0, choices.size() - 1))
	o.custom_minimum_size = Vector2(260, 42)
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	o.item_selected.connect(action)
	row.add_child(o)
	return o

func settings_toggle(parent: Node, caption: String, selected: bool, action: Callable) -> CheckButton:
	var row := settings_row(parent, caption)
	var c := CheckButton.new()
	c.text = ""
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	c.button_pressed = selected
	c.toggled.connect(action)
	row.add_child(c)
	return c

func settings_slider(parent: Node, caption: String, current: float, action: Callable) -> void:
	var row := settings_row(parent, caption)
	var slider := HSlider.new()
	slider.max_value = 100
	slider.step = 1
	slider.value = current
	slider.custom_minimum_size.x = 220
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(slider)
	var value := Label.new()
	value.text = str(int(current)) + "%"
	value.custom_minimum_size.x = 54
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value)
	slider.value_changed.connect(func(v: float):
		value.text = str(int(v)) + "%"
		action.call(v)
	)

func settings_keybind(parent: Node, caption: String, action_name: String, keycode: int) -> Button:
	var row := settings_row(parent, caption)
	var b := Button.new()
	b.text = OS.get_keycode_string(keycode)
	b.custom_minimum_size = Vector2(220, 36)
	row.add_child(b)
	b.pressed.connect(func(): waiting_key = action_name; key_button = b; b.text = "Pressione uma tecla")
	return b
func creation_label(parent: Node, caption: String) -> Label:
	var l := Label.new()
	l.text = caption
	l.add_theme_font_size_override("font_size", 16)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l

func appearance_selector(parent: VBoxContainer, caption: String, key: String, count: int = 4) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)
	var title := creation_label(row, caption)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var previous := button(row, "<", func(): pass)
	previous.custom_minimum_size = Vector2(32, 27)
	previous.add_theme_font_size_override("font_size", 16)
	var value := creation_label(row, str(int(appearance.get(key, 0)) + 1))
	value.custom_minimum_size.x = 24
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var next := button(row, ">", func(): pass)
	next.custom_minimum_size = Vector2(32, 27)
	next.add_theme_font_size_override("font_size", 16)
	previous.pressed.connect(func():
		appearance[key] = posmod(int(appearance.get(key, 0)) - 1, count)
		if key == "hair" or key == "pants": appearance.erase(key + "_color")
		value.text = str(int(appearance[key]) + 1)
		update_portrait())
	next.pressed.connect(func():
		appearance[key] = posmod(int(appearance.get(key, 0)) + 1, count)
		if key == "hair" or key == "pants": appearance.erase(key + "_color")
		value.text = str(int(appearance[key]) + 1)
		update_portrait())

func creation_field(parent: VBoxContainer, caption: String) -> LineEdit:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := creation_label(row, caption)
	l.custom_minimum_size.x = 150
	var field := LineEdit.new()
	field.max_length = 32
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.add_theme_font_size_override("font_size", 16)
	row.add_child(field)
	return field

func creation_color(parent: VBoxContainer, caption: String, key: String, initial: Color) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := creation_label(row, caption)
	l.custom_minimum_size.x = 150
	var picker := ColorPickerButton.new()
	picker.edit_alpha = false
	picker.color = initial
	picker.custom_minimum_size = Vector2(100, 28)
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(picker)
	picker.color_changed.connect(func(c: Color):
		appearance[key] = c.to_html(false)
		update_portrait())

func new_game() -> void:
	heading("NOVO JOGO")
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 32)
	scroll.add_child(row)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 300
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(left)
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(240, 300)
	left.add_child(frame)
	var stage := Control.new()
	stage.clip_contents = true
	stage.custom_minimum_size = Vector2(200, 280)
	frame.add_child(stage)
	portrait = TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(portrait)
	portrait_placeholder = Label.new()
	portrait_placeholder.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	portrait_placeholder.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	portrait_placeholder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.add_child(portrait_placeholder)
	var arrows := HBoxContainer.new()
	left.add_child(arrows)
	button(arrows, "<", func(): select_character(-1))
	character_caption = creation_label(arrows, "Masculino")
	character_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	character_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(arrows, ">", func(): select_character(1))
	refresh_character()
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.custom_minimum_size.x = 320
	right.add_theme_constant_override("separation", 12)
	row.add_child(right)
	name_edit = line(right, "Nome do personagem", "")
	farm_edit = line(right, "Nome da fazenda", "")
	option(right, "Dificuldade", ["Fácil", "Normal", "Difícil"], 1, func(i: int): appearance.difficulty = i)
	option(right, "Tipo de fazenda", ["Padrão"], 0, func(i: int): appearance.farm_type = i)
	toggle(right, "Pular introdução (futuro)", false, func(v: bool): appearance.skip_intro = v)
	notice = label(body, "Selecione seu personagem e preencha os nomes.")
	body.add_child(HSeparator.new())
	var actions := HBoxContainer.new()
	body.add_child(actions)
	button(actions, "Voltar", back).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var create := button(actions, "Criar e jogar", func():
		if name_edit.text.strip_edges().is_empty() or farm_edit.text.strip_edges().is_empty():
			notice.text = "Preencha os dois nomes."
			return
		var data := {"name": name_edit.text.strip_edges(), "farm": farm_edit.text.strip_edges(), "character_id": selected_character(), "appearance": {"gender": character_index, "difficulty": appearance.difficulty, "farm_type": appearance.farm_type, "skip_intro": appearance.skip_intro}}
		_create_saved_world(data))
	create.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	create.size_flags_stretch_ratio = 2.0

func selected_character() -> String:
	return "male" if character_index == 0 else "female"

static func character_texture(id: String) -> Texture2D:
	var path := "res://assets/characters/portraits/" + id + ".png"
	if ResourceLoader.exists(path, "Texture2D"):
		return load(path) as Texture2D
	return null

func refresh_character() -> void:
	portrait.texture = character_texture(selected_character())
	portrait_placeholder.visible = portrait.texture == null
	portrait_placeholder.text = "Imagem do personagem\n" + selected_character() + ".png"
	character_caption.text = "Masculino  1/2" if character_index == 0 else "Feminino  2/2"

func select_character(direction: int) -> void:
	if portrait_tween != null and portrait_tween.is_running(): return
	character_index = posmod(character_index + direction, 2)
	portrait_tween = create_tween()
	portrait_tween.tween_property(portrait, "position:x", -float(direction) * 50.0, 0.10)
	portrait_tween.tween_callback(refresh_character)
	portrait_tween.tween_callback(func(): portrait.position.x = float(direction) * 50.0)
	portrait_tween.tween_property(portrait, "position:x", 0.0, 0.14)

static func farm_thumbnail() -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color("729749"))
	img.fill_rect(Rect2i(2, 19, 28, 11), Color("a77943"))
	img.fill_rect(Rect2i(10, 8, 12, 11), Color("efd092"))
	img.fill_rect(Rect2i(8, 6, 16, 5), Color("944d37"))
	img.fill_rect(Rect2i(12, 4, 8, 3), Color("944d37"))
	img.fill_rect(Rect2i(15, 13, 3, 6), Color("70442a"))
	for x in range(4, 29, 4):
		for y in range(21, 30, 3):
			img.fill_rect(Rect2i(x, y, 2, 2), Color("b8c957"))
	return ImageTexture.create_from_image(img)

func update_portrait() -> void:
	portrait.texture = make_portrait(appearance)

static func make_portrait(a: Dictionary) -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color("91c5cf"))
	img.fill_rect(Rect2i(0, 23, 32, 9), Color("73964c"))
	var hair := [Color("664029"),Color("d4a94f"),Color("332b2b"),Color("a84c32")]
	var skin := [Color("f1bd8b"),Color("ce9460"),Color("98603f"),Color("71462f")]
	var shirt := [Color("4976a5"),Color("a34e42"),Color("54834c"),Color("8961a2")]
	var eyes := [Color("392820"),Color("3b77a3"),Color("648c45"),Color("946539")]
	var pants := [Color("45434d"), Color("705137"), Color("3b6255"), Color("665578")]
	var h: Color = hair[clampi(int(a.get("hair",0)),0,3)]
	var sk: Color = skin[clampi(int(a.get("skin",0)),0,3)]
	var sh: Color = shirt[clampi(int(a.get("shirt",0)),0,3)]
	var ey: Color = eyes[clampi(int(a.get("eyes",0)),0,3)]
	var pa: Color = pants[clampi(int(a.get("pants",0)),0,3)]
	if a.has("hair_color"): h = Color.from_string(str(a.hair_color), h)
	if a.has("eye_color"): ey = Color.from_string(str(a.eye_color), ey)
	if a.has("pants_color"): pa = Color.from_string(str(a.pants_color), pa)
	img.fill_rect(Rect2i(8, 4, 16, 13), h)
	img.fill_rect(Rect2i(10, 9, 12, 9), sk)
	if int(a.get("gender",0)) == 1: img.fill_rect(Rect2i(7, 10, 3, 12), h)
	for x in [12, 19]: img.fill_rect(Rect2i(x, 12, 2, 2), ey)
	img.fill_rect(Rect2i(14, 16, 4, 1), sk.darkened(0.25))
	img.fill_rect(Rect2i(9, 18, 14, 8), sh)
	img.fill_rect(Rect2i(7, 19, 2, 6), sk)
	img.fill_rect(Rect2i(23, 19, 2, 6), sk)
	for x in [10, 18]:
		img.fill_rect(Rect2i(x, 26, 4, 4), pa)
		img.fill_rect(Rect2i(x, 29, 5, 2), Color("594032"))
	if int(a.get("accessory",0)) == 1:
		img.fill_rect(Rect2i(10, 12, 12, 1), Color("4c3020"))
	elif int(a.get("accessory",0)) == 2:
		img.fill_rect(Rect2i(8, 3, 16, 4), Color("a9783e"))
	return ImageTexture.create_from_image(img)
func load_game() -> void:
	heading("CARREGAR JOGO")
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0,390)
	body.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var worlds := Saves.list_worlds()
	if worlds.is_empty(): label(list,"Nenhum salvamento encontrado.")
	for data in worlds:
		var card := PanelContainer.new()
		list.add_child(card)
		var row := HBoxContainer.new()
		card.add_child(row)
		var icon := TextureRect.new()
		icon.texture = character_texture(Saves.character_id(data))
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if icon.texture == null:
			label(row, "[" + ("Homem" if Saves.character_id(data) == "male" else "Mulher") + "]")
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.custom_minimum_size = Vector2(64,64)
		row.add_child(icon)
		var info := label(row,"%s • Nv. %s\n%s | %s G\n%s, dia %s — Ano %s | %d min" % [data.name,data.get("level",1),data.farm,data.get("gold",0),data.get("season","Primavera"),data.get("day",1),data.get("year",1),int(float(data.get("seconds",0))/60)])
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var id := str(data.id)
		button(row,"Carregar",func():
			_load_saved_world(id))
		button(row,"Excluir",func():
			confirm("Excluir esta partida e seu backup?",func():
				if Saves.delete_world(id)==OK: go("LoadGameMenu")
				else: notice.text="Erro ao excluir."))
	notice = label(body,"")
	button(body,"Voltar",back)
func settings() -> void:
	heading("CONFIGURAÇÕES")
	draft = Settings.values.duplicate(true)
	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.custom_minimum_size.y = 100
	tabs.tabs_visible = false
	var tab_buttons := HBoxContainer.new()
	body.add_child(tab_buttons)
	var group := ButtonGroup.new()
	for i in range(5):
		var b := button(tab_buttons, ["Vídeo", "Áudio", "Controles", "Interface", "Geral"][i], func(): tabs.current_tab = i)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = i == 0
	body.add_child(tabs)

	var video := tab(tabs, "Vídeo")
	settings_option(video, "Resolução", ["1280 × 720", "1600 × 900", "1920 × 1080", "2560 × 1440"], int(draft.resolution), func(i: int): draft.resolution = i)
	settings_option(video, "Modo de exibição", ["Janela", "Tela cheia", "Sem bordas"], int(draft.mode), func(i: int): draft.mode = i)
	settings_toggle(video, "VSync", draft.vsync, func(v: bool): draft.vsync = v)
	var fps := [30, 60, 120, 144, 0]
	settings_option(video, "Limite de FPS", ["30 FPS", "60 FPS", "120 FPS", "144 FPS", "Ilimitado"], maxi(0, fps.find(int(draft.fps))), func(i: int): draft.fps = fps[i])

	var audio := tab(tabs, "Áudio")
	for bus in ["Master", "Music", "SFX", "Ambience", "UI"]:
		var titles := {"Master":"Geral", "Music":"Música", "SFX":"Efeitos", "Ambience":"Ambiente", "UI":"Interface"}
		settings_slider(audio, titles[bus], float(draft[bus]), func(v: float): draft[bus] = int(v))

	settings_slider(audio, "Som das falas", float(draft.get("dialogue_volume", 35)), func(v: float): draft.dialogue_volume = int(v))

	var controls := tab(tabs, "Controles")
	var captions := {"move_up":"Cima", "move_down":"Baixo", "move_left":"Esquerda", "move_right":"Direita", "interact":"Interagir", "inventory":"Inventário", "status_menu":"Status", "skills":"Habilidades"}
	for action_name in captions:
		settings_keybind(controls, captions[action_name], action_name, int(draft[action_name]))

	var interface := tab(tabs, "Interface")
	settings_toggle(interface, "Exibir contador de FPS", bool(draft.get("show_fps", false)), func(v: bool): draft.show_fps = v)
	settings_option(interface, "Estilo do relógio", ["Semicircular", "Barra horizontal"], int(draft.get("clock_style", 0)), func(i: int): draft.clock_style = i)
	settings_option(interface, "Interação com NPCs", ["Menu ao lado do NPC", "Caixa de diálogo (anterior)"], int(draft.get("npc_interaction_style", 0)), func(i: int): draft.npc_interaction_style = i)
	settings_option(interface, "Velocidade das falas", ["Lenta", "Normal", "Rápida", "Instantânea"], int(draft.get("dialogue_speed", 1)), func(i: int): draft.dialogue_speed = i)
	settings_toggle(interface, "Avanço automático das falas", bool(draft.get("dialogue_auto", false)), func(v: bool): draft.dialogue_auto = v)
	var scales := [75, 100, 125, 150]
	settings_option(interface, "Escala (futuro)", ["75%", "100%", "125%", "150%"], maxi(0, scales.find(int(draft.scale))), func(i: int): draft.scale = scales[i])
	var flags := {"hints":"Dicas de atalhos", "damage":"Números de dano", "status":"Barras de status", "notifications":"Notificações", "hotbar":"Hotbar"}
	for key in flags:
		var setting_key: String = str(key)
		settings_toggle(interface, flags[setting_key] + " (futuro)", draft[setting_key], func(v: bool): draft[setting_key] = v)

	var general := tab(tabs, "Geral")
	settings_option(general, "Idioma", ["Português (Brasil)", "English (futuro)"], int(draft.language), func(i: int): draft.language = i)
	settings_toggle(general, "Salvar ao sair do mundo", draft.autosave, func(v: bool): draft.autosave = v)
	settings_toggle(general, "Tutoriais (futuro)", draft.tutorials, func(v: bool): draft.tutorials = v)
	var note := PanelContainer.new()
	note.add_theme_stylebox_override("panel", MenuStyle.frame(Color("edc68b"), Color("c28c53"), 2))
	general.add_child(note)
	var note_margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		note_margin.add_theme_constant_override("margin_" + side, 10)
	note.add_child(note_margin)
	label(note_margin, "Exclusão de partidas sempre exige confirmação.")

	notice = label(body, "Alterações são aplicadas ao confirmar.")
	var actions := HBoxContainer.new()
	body.add_child(actions)
	var back_button := button(actions, "Voltar", back)
	back_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var reset_button := button(actions, "Restaurar padrão", func():
		confirm("Restaurar e salvar configurações padrão?", func():
			Settings.values = Settings.DEFAULTS.duplicate(true)
			Settings.apply()
			Settings.persist()
			go("SettingsMenu")
		)
	)
	reset_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset_button.size_flags_stretch_ratio = 2.0
	var apply_button := button(actions, "Aplicar", apply_settings)
	apply_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	apply_button.add_theme_stylebox_override("normal", MenuStyle.frame(Color("955e34"), Color("80502c"), 2))
	apply_button.add_theme_color_override("font_color", Color("fff0cf"))

func tab(tabs: TabContainer, title: String) -> VBoxContainer:
	var scroll := ScrollContainer.new(); scroll.name=title; tabs.add_child(scroll)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var content := VBoxContainer.new(); content.size_flags_horizontal=Control.SIZE_EXPAND_FILL; scroll.add_child(content)
	content.add_theme_constant_override("separation", 8)
	return content
func apply_settings() -> void:
	var previous: Dictionary = Settings.values.duplicate(true)
	Settings.values=draft.duplicate(true); Settings.apply()
	var dialog := ConfirmationDialog.new()
	dialog.dialog_text="Manter as configurações? Reversão em 15 segundos."
	dialog.ok_button_text="Manter"; dialog.cancel_button_text="Reverter"
	add_child(dialog)
	var timer := Timer.new(); timer.one_shot=true; dialog.add_child(timer)
	var revert := func():
		Settings.values=previous; Settings.apply(); draft=previous.duplicate(true); dialog.queue_free(); go("SettingsMenu")
	dialog.canceled.connect(revert)
	timer.timeout.connect(revert)
	dialog.confirmed.connect(func(): timer.stop(); notice.text="Configurações salvas." if Settings.persist()==OK else "Erro ao salvar."; dialog.queue_free())
	dialog.popup_centered(); timer.start(15)
func _input(event: InputEvent) -> void:
	if waiting_key != "" and event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		if event.keycode != KEY_ESCAPE: draft[waiting_key]=event.physical_keycode
		key_button.text=OS.get_keycode_string(int(draft[waiting_key])); key_button.release_focus(); waiting_key=""
func multiplayer() -> void:
	heading("MULTIJOGADOR")
	label(body,"Cooperativo planejado • Rede ainda não implementada.")
	for text in ["Hospedar novo mundo","Hospedar mundo salvo","Entrar em uma partida"]:
		button(body,text,func(): notice.text="Disponível em uma etapa futura.")
	notice=label(body,"")
	button(body,"Voltar",back)
func credits() -> void:
	heading("CRÉDITOS")
	label(body,"Fazenda & Aventura — projeto independente\nMotor: Godot 4\nArte provisória original do protótipo\nDesenvolvimento: em andamento")
	button(body,"Voltar",back)
func pause_page() -> void:
	heading("PAUSA")
	button(body, "Continuar", back)
	button(body, "Salvar", func():
		if return_page == "World" and get_parent().has_method("save_game"):
			var result: int = get_parent().call("save_game")
			notice.text = "Partida salva." if result == OK else "Erro ao salvar: " + error_string(result)
		else:
			notice.text = "Nenhuma partida ativa.")
	button(body, "Configurações", func(): go("SettingsMenu"))
	button(body, "Menu principal", func():
		confirm("Retornar ao menu principal?", func():
			if return_page == "World" and get_parent().has_method("exit_to_main"):
				var result: int = get_parent().call("exit_to_main")
				if result != OK:
					notice.text = "Erro ao salvar. Não foi possível sair."
			else:
				go("MainMenu")))
	notice = label(body, "")
