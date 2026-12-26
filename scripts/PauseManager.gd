extends CanvasLayer

const ScreenFade = preload("res://scripts/ui/ScreenFade.gd")

@export var player: Node2D
var active_menu: Control
var owns_pause := false
var exit_in_progress := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	if not is_instance_valid(player):
		player = get_parent().get_node_or_null("Player") as Node2D
	if is_instance_valid(player) and not Saves.current.is_empty():
		var data: Dictionary = Saves.current
		if bool(data.get("position_saved", false)) and str(data.get("map", "")) == get_parent().scene_file_path and data.has("x") and data.has("y"):
			player.global_position = Vector2(float(data.x), float(data.y))
			var camera := player.get_node_or_null("Camera2D") as Camera2D
			if camera != null: camera.reset_smoothing()


func _unhandled_input(event: InputEvent) -> void:
	if exit_in_progress or get_tree().get_first_node_in_group("map_transition_active") != null: return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if is_instance_valid(active_menu):
			# Let settings and confirmation dialogs handle their own input.
			if str(active_menu.get("page")) != "PauseMenu":
				return
			for child in active_menu.get_children():
				if child is Window and child.visible:
					return
			get_viewport().set_input_as_handled()
			resume_game()
		elif not get_tree().paused:
			for ui in get_tree().get_nodes_in_group("player_inventory_ui"):
				if bool(ui.get("inventory_visible")): return
			get_viewport().set_input_as_handled()
			show_page("PauseMenu")

func show_page(target: String) -> void:
	if exit_in_progress: return
	if target != "PauseMenu" and target != "SettingsMenu":
		return
	var scene := load("res://scenes/menus/" + target + ".tscn") as PackedScene
	if scene == null:
		return
	var next := scene.instantiate() as Control
	if next == null:
		return
	if is_instance_valid(active_menu):
		active_menu.hide()
		active_menu.queue_free()
	if not get_tree().paused:
		owns_pause = true
		get_tree().paused = true
	next.process_mode = Node.PROCESS_MODE_ALWAYS
	next.set("return_page", "World")
	active_menu = next
	add_child(next)

func resume_game() -> void:
	if exit_in_progress: return
	if is_instance_valid(active_menu):
		active_menu.hide()
		active_menu.queue_free()
	active_menu = null
	if owns_pause:
		get_tree().paused = false
		owns_pause = false

func save_game() -> Error:
	if Saves.current.is_empty():
		return ERR_INVALID_DATA
	if not is_instance_valid(player):
		return ERR_INVALID_DATA
	var maps := get_tree().get_first_node_in_group("map_manager")
	if is_instance_valid(maps):
		maps.call("capture_location")
	elif is_instance_valid(player):
		Saves.current["map"] = get_parent().scene_file_path
		Saves.current["position_saved"] = true
		Saves.current["x"] = player.global_position.x
		Saves.current["y"] = player.global_position.y
	return Saves.save_current()

func exit_to_main() -> Error:
	if exit_in_progress:
		return OK
	if bool(Settings.values.get("autosave", true)):
		var result := save_game()
		if result != OK:
			return result
	exit_in_progress = true
	# Keep the pause menu and the world frozen until the screen is opaque.
	var fade := ScreenFade.new()
	fade.failed.connect(_exit_transition_failed)
	get_tree().root.add_child(fade)
	fade.return_to_main()
	return OK

func _exit_transition_failed(error: int) -> void:
	exit_in_progress = false
	if is_instance_valid(active_menu):
		var label := active_menu.get("notice") as Label
		if is_instance_valid(label):
			label.text = "Não foi possível abrir o menu: " + error_string(error)
