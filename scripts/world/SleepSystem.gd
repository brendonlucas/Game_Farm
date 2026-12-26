extends CanvasLayer
## Gerencia confirmação, transição e recuperação. O calendário continua no TimeSystem.
@export_range(0.0, 1.0, 0.05) var forced_energy_fraction: float = 0.5
@export_range(1.0, 10.0, 0.1) var sleep_black_seconds: float = 3.0
@export var autosave_on_sleep: bool = true
const FOOT_OFFSET := Vector2(0.0, 24.76)
var _clock: Node
var _controller: Node
var _player: CharacterBody2D
var _entry_position: Vector2
var _owns_pause: bool = false
var _state: int = 0 # 0 livre, 1 confirmação, 2 transição, 3 relatório
const SALES_REPORT = preload("res://scripts/economy/SalesReportPanel.gd")
var _sales_report: Dictionary = {}
var _report_panel: Panel
var _report_date := ""
var _selected_bed: Node2D
var _root: Control
var _prompt: Label
var _modal: ColorRect
var _fade: ColorRect
var _message: Label
var _sleep_fx: Control
var _sleep_letters: Array[Label] = []
var _sleep_elapsed: float = 0.0
var _wake_summary: String = ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100
	_clock = get_parent()
	_controller = _clock.get_parent()
	_player = _controller.get_parent() as CharacterBody2D
	if is_instance_valid(_player):
		_entry_position = _player.global_position
		_capture_entry.call_deferred()
	_build_ui()

func _capture_entry() -> void:
	if is_instance_valid(_player):
		_entry_position = _player.global_position

func _ui_clear() -> bool:
	if get_tree().paused or not is_instance_valid(_player):
		return false
	var ui: Node = get_tree().get_first_node_in_group("player_inventory_ui")
	if not is_instance_valid(ui) or bool(ui.get("inventory_visible")) or bool(ui.get("dragging")):
		return false
	return not bool(_controller.call("is_busy")) and not bool(_player.call("is_mounted"))

func _nearest_bed(require_near: bool, only_home: bool = false) -> Node2D:
	if not is_instance_valid(_player):
		return null
	var best: Node2D = null
	var distance: float = INF
	var foot: Vector2 = _player.to_global(FOOT_OFFSET)
	for candidate in get_tree().get_nodes_in_group("sleep_beds"):
		var bed: Node2D = candidate as Node2D
		if not is_instance_valid(bed) or bed.is_queued_for_deletion():
			continue
		if only_home and not bool(bed.get("home_bed")):
			continue
		var d: float = foot.distance_to(bed.global_position)
		if require_near and d > float(bed.get("interaction_radius")):
			continue
		if d < distance:
			best = bed
			distance = d
	return best

func _process(delta: float) -> void:
	var maps := get_tree().get_first_node_in_group("map_manager")
	var door_near := is_instance_valid(maps) and maps.has_method("has_nearby_entrance") and bool(maps.call("has_nearby_entrance"))
	_prompt.visible = _state == 0 and _ui_clear() and not door_near and is_instance_valid(_nearest_bed(true))
	if _prompt.visible: _prompt.text = "[%s] Dormir" % OS.get_keycode_string(int(Settings.values.get("interact", KEY_F)))
	if _state == 2 and _sleep_fx.visible:
		_sleep_elapsed += delta
		_animate_sleep_letters()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if _state == 3:
		if event.keycode in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			_close_sales_report()
		return
	if _state == 1 and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_cancel()
		return
	if _state != 0 or not event.is_action_pressed("interact") or not _ui_clear():
		return
	var bed: Node2D = _nearest_bed(true)
	if not is_instance_valid(bed):
		return
	get_viewport().set_input_as_handled()
	request_sleep(bed)

func request_sleep(bed: Node2D) -> bool:
	if _state != 0 or not _ui_clear() or not is_instance_valid(bed) or bed.is_queued_for_deletion(): return false
	if not bed.is_in_group("sleep_beds"): return false
	if _player.to_global(FOOT_OFFSET).distance_to(bed.global_position) > float(bed.get("interaction_radius")) + (32.0 if bed.has_meta("placed_bed") else 0.0): return false
	_selected_bed = bed
	_state = 1
	_take_pause()
	_prompt.hide()
	_modal.show()
	return true

func _safe_placed_wake(bed: Node2D) -> Vector2:
	var collider := _player.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if not is_instance_valid(collider) or collider.shape == null: return _player.global_position
	var foot_delta := _player.to_global(FOOT_OFFSET) - _player.global_position
	for candidate in bed.get_meta("wake_candidates", []):
		var placeables := _controller.get("_placeables") as Node2D
		if is_instance_valid(placeables):
			var ground := placeables.get("ground") as Node2D
			if is_instance_valid(ground) and not bool(placeables.call("_layer_has_tile", ground, candidate)): continue
		var position: Vector2 = candidate - foot_delta
		var query := PhysicsShapeQueryParameters2D.new()
		query.shape = collider.shape
		var pose := collider.global_transform
		pose.origin += position - _player.global_position
		query.transform = pose
		query.exclude = [_player.get_rid()]
		query.collision_mask = _player.collision_mask
		if _player.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty():
			return position
	# Sem espaço livre junto à cama: permanece onde iniciou o sono.
	return _player.global_position

func _take_pause() -> void:
	if not get_tree().paused:
		_owns_pause = true
		get_tree().paused = true

func _release_pause() -> void:
	if _owns_pause:
		_owns_pause = false
		get_tree().paused = false

func _cancel() -> void:
	if _state != 1:
		return
	_modal.hide()
	_selected_bed = null
	_state = 0
	_release_pause()

func _confirm() -> void:
	if _state == 1:
		begin_sleep(false, _selected_bed)

func begin_sleep(forced: bool, bed: Node2D = null) -> bool:
	if _state >= 2 or not is_instance_valid(_player):
		return false
	if get_tree().paused and not _owns_pause:
		return false
	_player.call("dismount_companion")
	_state = 2
	_sales_report = {}
	_report_date = ""
	_selected_bed = bed
	if forced:
		_selected_bed = _nearest_bed(false, true)
	# Desmaiar não pode deixar uma ferramenta carregada ou um golpe pendente.
	if bool(_controller.call("is_busy")):
		_controller.set("_charging", false)
		_controller.set("_charge_elapsed", 0.0)
		_controller.set("_charge_data", {})
		_controller.set("_charge_id", "")
		_controller.set("_charge_slot", -1)
		_controller.call("_finish_action")
	_player.velocity = Vector2.ZERO
	_take_pause()
	_prompt.hide()
	_modal.hide()
	_fade.modulate.a = 0.0
	_message.text = "Você desmaiou de cansaço..." if forced else "Dormindo..."
	_message.offset_right = -96.0
	_sleep_elapsed = 0.0
	_sleep_fx.show()
	_animate_sleep_letters()
	_fade.show()
	var transition: Tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	transition.tween_property(_fade, "modulate:a", 1.0, 0.5)
	# A mensagem e os Zs ficam visíveis por toda a pausa de tela preta.
	transition.tween_interval(sleep_black_seconds)
	transition.tween_callback(_wake.bind(forced))
	# Deixa o texto de salvamento aparecer antes de escrever no disco.
	transition.tween_interval(0.2)
	transition.tween_callback(_save_after_sleep)
	transition.tween_interval(0.8)
	transition.tween_callback(_after_sleep_save)
	return true

func _wake(forced: bool) -> void:
	var maps := get_tree().get_first_node_in_group("map_manager")
	if forced and is_instance_valid(maps): maps.call("leave_for_sleep")
	if is_instance_valid(_selected_bed):
		var foot_delta: Vector2 = _player.to_global(FOOT_OFFSET) - _player.global_position
		if _selected_bed.has_meta("placed_bed"):
			_player.global_position = _safe_placed_wake(_selected_bed)
		else:
			_player.global_position = _selected_bed.global_position - foot_delta
	elif forced:
		_player.global_position = _entry_position
	_player.velocity = Vector2.ZERO
	var camera: Camera2D = _player.get_node_or_null("Camera2D") as Camera2D
	if is_instance_valid(camera):
		camera.reset_smoothing()
		camera.force_update_scroll()
	for resource in ["hp", "mp"]:
		PlayerManager.restore(resource, PlayerManager.maximum(resource))
	var maximum: int = PlayerManager.maximum("energy")
	PlayerManager.restore("energy", maximum)
	if forced:
		var target: int = floori(float(maximum) * clampf(forced_energy_fraction, 0.0, 1.0))
		PlayerManager.spend("energy", maximum - target)
	# Exatamente a mesma virada do F7, com um único sinal de crescimento.
	var ended_day: int = int(_clock.call("absolute_day"))
	_report_date = "Dia %d de %s · Ano %d" % [int(_clock.get("day")), str(_clock.call("season_name")), int(_clock.get("year"))]
	var paid: int = int(_clock.call("advance_day"))
	_sales_report = Economy.shipping_report(ended_day, paid)
	_sleep_fx.hide()
	_message.offset_right = 0.0
	_wake_summary = "Dia %d de %s — 06:00\n%s" % [int(_clock.get("day")), str(_clock.call("season_name")), "Energia recuperada parcialmente." if forced else "Vida, mana e energia restauradas."]
	if paid > 0:
		_wake_summary += "\nVendas: +%d G" % paid
	_message.text = _wake_summary
	if _can_autosave():
		_message.text += "\nSalvando..."

func _can_autosave() -> bool:
	return autosave_on_sleep and is_instance_valid(_clock) and bool(_clock.call("_matches_world"))

func _save_after_sleep() -> void:
	if not _can_autosave():
		return
	# O novo dia já publicou clima/calendário e os sinais atualizaram a fazenda.
	var farm: Node = _controller.get("_farm") as Node
	if is_instance_valid(farm) and farm.has_method("commit_farm_snapshot"):
		if not bool(farm.call("commit_farm_snapshot")):
			_message.text = _wake_summary + "\nFalha ao salvar a agricultura."
			push_warning("Autosave: " + str(farm.call("persistence_status")))
			return
	# Reutiliza o fluxo de salvamento normal, incluindo mapa, posição e backup.
	var world: Node = _player.get_parent()
	for child in world.get_children():
		if child.has_method("save_game"):
			var result: int = int(child.call("save_game"))
			if result == OK:
				_message.text = _wake_summary + "\nJogo salvo!"
			else:
				_message.text = _wake_summary + "\nFalha ao salvar. Salve manualmente."
				push_warning("Autosave: " + error_string(result))
			return
	_message.text = _wake_summary + "\nFalha ao salvar. Salve manualmente."
	push_warning("Autosave: gerenciador de pausa não localizado.")

func _animate_sleep_letters() -> void:
	var font: Font = _message.get_theme_font("font")
	var font_size: int = _message.get_theme_font_size("font_size")
	var width: float = font.get_string_size(_message.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var base_x: float = width * 0.5 - 48.0 + 10.0
	for i in range(_sleep_letters.size()):
		var letter: Label = _sleep_letters[i]
		var phase: float = fposmod(_sleep_elapsed / 1.5 - float(i) * 0.22, 1.0)
		letter.position = Vector2(base_x + float(i) * 21.0 + phase * 5.0, -5.0 - float(i) * 8.0 - phase * 14.0)
		letter.modulate.a = smoothstep(0.0, 0.15, phase) * (1.0 - smoothstep(0.65, 1.0, phase))

func _after_sleep_save() -> void:
	if not _sales_report.is_empty():
		_state = 3
		_message.hide()
		_report_panel = SALES_REPORT.new()
		_fade.add_child(_report_panel)
		_report_panel.call("setup", _sales_report, _report_date, _message.text)
		_report_panel.connect("continued", _close_sales_report)
	else:
		_fade_out_sleep()

func _close_sales_report() -> void:
	if _state != 3: return
	_state = 2
	if is_instance_valid(_report_panel):
		_report_panel.hide()
		_report_panel.queue_free()
	_report_panel = null
	_sales_report = {}
	_fade_out_sleep()

func _fade_out_sleep() -> void:
	var transition := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	transition.tween_property(_fade, "modulate:a", 0.0, 0.6)
	transition.tween_callback(_finish)

func _finish() -> void:
	_message.show()
	_sleep_fx.hide()
	_fade.hide()
	_selected_bed = null
	_state = 0
	_release_pause()

func _exit_tree() -> void:
	if _owns_pause and is_instance_valid(get_tree()):
		get_tree().paused = false
		_owns_pause = false

func _build_ui() -> void:
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_prompt = Label.new()
	_prompt.text = "[F] Dormir"
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.add_theme_font_size_override("font_size", 20)
	_prompt.add_theme_color_override("font_color", Color("#ffe2ae"))
	_prompt.add_theme_color_override("font_outline_color", Color("#302015"))
	_prompt.add_theme_constant_override("outline_size", 6)
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_prompt)
	_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.offset_left = -130
	_prompt.offset_right = 130
	_prompt.offset_top = -125
	_prompt.offset_bottom = -95
	_prompt.hide()
	_modal = ColorRect.new()
	_modal.color = Color(0.03, 0.02, 0.02, 0.64)
	_root.add_child(_modal)
	_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	_modal.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#503322")
	style.border_color = Color("#d6a45d")
	style.set_border_width_all(3)
	style.set_corner_radius_all(6)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	panel.add_child(content)
	var title := Label.new()
	title.text = "Dormir até amanhã?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("#ffe2ae"))
	content.add_child(title)
	var note := Label.new()
	note.text = "O próximo dia começará às 06:00."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(note)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(row)
	var yes := Button.new()
	yes.text = "Dormir"
	yes.pressed.connect(_confirm)
	row.add_child(yes)
	var no := Button.new()
	no.text = "Cancelar"
	no.pressed.connect(_cancel)
	row.add_child(no)
	_modal.hide()
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_root.add_child(_fade)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_message = Label.new()
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_message.add_theme_font_size_override("font_size", 24)
	_message.add_theme_color_override("font_color", Color("#ffe2ae"))
	_message.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.add_child(_message)
	_message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sleep_fx = Control.new()
	_sleep_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.add_child(_sleep_fx)
	_sleep_fx.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	for i in range(3):
		var letter := Label.new()
		letter.text = "z" if i == 0 else "Z"
		letter.add_theme_font_size_override("font_size", 17 + i * 5)
		letter.add_theme_color_override("font_color", Color("#d8e5f8"))
		letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_sleep_fx.add_child(letter)
		_sleep_letters.append(letter)
	_sleep_fx.hide()
	_fade.hide()
