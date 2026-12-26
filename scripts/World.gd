extends Control
const MenuStyle = preload("res://scripts/MenuTheme.gd")
const Menu = preload("res://scripts/Menu.gd")
var player: TextureRect
var overlay: PanelContainer
var info: Label
var paused_world := false
func _ready() -> void:
	theme= MenuStyle.make()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var bg := TextureRect.new(); bg.texture=preload("res://assets/ui/background.png"); bg.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(bg)
	player=TextureRect.new(); player.texture=Menu.make_portrait(Saves.current.get("appearance",{})); player.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; player.size=Vector2(64,64); player.position=Vector2(float(Saves.current.get("x",640)),float(Saves.current.get("y",380))); add_child(player)
	info=Label.new(); info.position=Vector2(20,20); info.text="Área provisória • WASD (configurável) • ESC: pausa"; info.add_theme_color_override("font_color",Color.WHITE); info.add_theme_color_override("font_outline_color",Color("382419")); info.add_theme_constant_override("outline_size",6); add_child(info)
	overlay=PanelContainer.new(); overlay.position=Vector2(440,170); overlay.custom_minimum_size=Vector2(400,0); add_child(overlay)
	var box := VBoxContainer.new(); overlay.add_child(box)
	var title := Label.new(); title.text="JOGO PAUSADO"; title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(title)
	for text in ["Continuar", "Salvar", "Configurações", "Menu principal"]:
		var b := Button.new()
		b.text = text
		box.add_child(b)
		b.pressed.connect(MenuAudio.play_click)
		b.pressed.connect(func():
			match text:
				"Continuar":
					set_pause(false)
				"Salvar":
					info.text = "Partida salva." if save_world() == OK else "Erro ao salvar."
				"Configurações":
					capture()
					open_settings()
				"Menu principal":
					capture()
					if Settings.values.autosave:
						Saves.save_current()
					get_tree().change_scene_to_file("res://scenes/menus/MainMenu.tscn")
		)
	overlay.hide()
func _process(delta: float) -> void:
	if paused_world: return
	var direction := Input.get_vector("move_left","move_right","move_up","move_down")
	player.position=(player.position+direction*180*delta).clamp(Vector2.ZERO,(size-player.size).max(Vector2.ZERO))
	Saves.current["seconds"]=float(Saves.current.get("seconds",0))+delta
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and get_child_count() == 4: set_pause(not paused_world)
func set_pause(value: bool) -> void:
	paused_world=value; overlay.visible=value
func capture() -> void:
	Saves.current["x"]=player.position.x; Saves.current["y"]=player.position.y
func save_world() -> Error:
	capture(); return Saves.save_current()
func open_settings() -> void:
	var screen := preload("res://scenes/menus/SettingsMenu.tscn").instantiate()
	# Settings overlay remains in the world; its Voltar button is redirected below.
	screen.set("return_page", "World")
	add_child(screen)
