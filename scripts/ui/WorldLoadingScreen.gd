extends CanvasLayer
## Root-owned overlay: survives replacing the menu with the world.
signal failed(message: String)
const MenuStyle = preload("res://scripts/MenuTheme.gd")
const ScreenFade = preload("res://scripts/ui/ScreenFade.gd")
var screen: Control
var status: Label
var progress: ProgressBar
var detail: Label
var active := true

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	screen = Control.new()
	screen.theme = MenuStyle.make()
	add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_STOP
	var backdrop := ColorRect.new()
	backdrop.color = Color("241b15")
	screen.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var landscape := TextureRect.new()
	landscape.texture = preload("res://assets/ui/menu_animated/day.png")
	landscape.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	landscape.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	landscape.modulate = Color(0.47, 0.43, 0.37, 1.0)
	landscape.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	landscape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(landscape)
	landscape.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	screen.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 340
	panel.add_theme_stylebox_override("panel", MenuStyle.frame(Color("533520"), Color("c28d50"), 4))
	center.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 13)
	margin.add_child(column)
	var title := _caption("Fazenda & Aventura", 28, Color("ffe3a1"))
	column.add_child(title)
	status = _caption("Preparando partida...", 19, Color("fff1d7"))
	column.add_child(status)
	progress = ProgressBar.new()
	progress.custom_minimum_size.y = 18
	progress.show_percentage = false
	progress.max_value = 100.0
	progress.add_theme_stylebox_override("background", MenuStyle.frame(Color("302318"), Color("9d693a"), 2))
	progress.add_theme_stylebox_override("fill", MenuStyle.frame(Color("d8aa55"), Color("e9c67e"), 1))
	column.add_child(progress)
	detail = _caption("Aguarde...", 14, Color("d9bd91"))
	column.add_child(detail)

func _caption(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _input(_event: InputEvent) -> void:
	if active: get_viewport().set_input_as_handled()

func begin(operation: Callable, creating: bool) -> void:
	status.text = "Criando partida..." if creating else "Lendo salvamento..."
	progress.hide()
	# Give the overlay a rendered frame before synchronous save I/O.
	await get_tree().process_frame
	await get_tree().process_frame
	var error_message := str(operation.call())
	if not error_message.is_empty():
		_fail(error_message)
		return
	status.text = "Carregando mapa..."
	progress.show()
	progress.value = 0
	detail.text = "0% dos recursos do mapa"
	var path := Saves.map_path()
	var request := ResourceLoader.load_threaded_request(path, "PackedScene")
	if request != OK:
		_fail("Erro ao iniciar carregamento: " + error_string(request))
		return
	while true:
		var fraction: Array = []
		var state := ResourceLoader.load_threaded_get_status(path, fraction)
		if state == ResourceLoader.THREAD_LOAD_LOADED: break
		if state != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_fail("Não foi possível carregar o mapa.")
			return
		if not fraction.is_empty():
			progress.value = clampf(float(fraction[0]) * 100.0, 0.0, 100.0)
			detail.text = "%d%% dos recursos do mapa" % floori(progress.value)
		await get_tree().process_frame
	var packed := ResourceLoader.load_threaded_get(path) as PackedScene
	if packed == null:
		_fail("Cena do mapa inválida.")
		return
	progress.value = 100
	status.text = "Preparando a fazenda..."
	detail.text = "Recursos carregados"
	await get_tree().process_frame
	await get_tree().process_frame
	var tree := get_tree()
	var fade := ScreenFade.new()
	tree.root.add_child(fade)
	await fade.cover()
	await tree.process_frame
	var result := tree.change_scene_to_packed(packed)
	if result != OK:
		await fade.reveal()
		fade.queue_free()
		_fail("Erro ao abrir o mapa: " + error_string(result))
		return
	# Do not reveal the loading panel or an uninitialized world during the fade.
	screen.hide()
	await tree.scene_changed
	await tree.process_frame
	await tree.process_frame
	await fade.reveal()
	fade.queue_free()
	active = false
	queue_free()

func _fail(message: String) -> void:
	active = false
	screen.hide()
	failed.emit(message)
	queue_free()
