extends Node2D
@export var attraction_radius: float = 48.0
var item_id: String
var amount: int
var _ui: Node
var _player: Node2D
var _icon: Texture2D
var _color := Color.WHITE
var _age := 0.0
var _origin: Vector2
var _landing: Vector2
var _height := 0.0
var _speed := 0.0
var _retry := 0.0
var _ready_to_collect := false
var _manual_key: String = ""
var _manual_armed := false
var _manual_returning := false
const HOVER_GROUP := "ground_item_hover_targets"
var _display_name: String = ""
var _hover_label: Label

func setup(id: String, quantity: int, data: Dictionary, ui: Node, player: Node2D) -> void:
	# Above terrain (-3) and placed floors (-2), below player (0).
	z_as_relative = false
	z_index = -1
	item_id = id
	_display_name = str(data.get("name", id))
	if _display_name.is_empty(): _display_name = id
	add_to_group(HOVER_GROUP)
	amount = quantity
	_ui = ui
	_player = player
	_color = Color(str(data.get("color", "#ffffff")))
	var path := str(data.get("icon", ""))
	if not path.is_empty() and ResourceLoader.exists(path): _icon = load(path) as Texture2D
	_origin = global_position
	_landing = _origin + Vector2.RIGHT.rotated(randf() * TAU) * randf_range(8.0, 24.0)
	_ready_to_collect = true
	queue_redraw()

func setup_manual(key: String, stack: Dictionary, data: Dictionary, ui: Node, player: Node2D, restored: bool, landing: Vector2) -> void:
	setup(str(stack["id"]), int(stack["quantity"]), data, ui, player)
	_manual_key = key
	_landing = landing # Persist the destination, not the launch position.
	if restored:
		_age = 0.35
		global_position = _landing
	queue_redraw()

func _process(delta: float) -> void:
	_advance_drop(delta)
	_update_item_hover()

# O hover usa o mesmo retângulo do desenho, incluindo a altura do salto.
func _hover_rect() -> Rect2:
	return Rect2(Vector2(-9.0, -_height - 17.0), Vector2(18.0, 18.0))

func _hover_distance_squared(point: Vector2) -> float:
	if not _ready_to_collect or is_queued_for_deletion() or not is_visible_in_tree(): return INF
	if not _hover_rect().has_point(to_local(point)): return INF
	return to_global(_hover_rect().get_center()).distance_squared_to(point)

func _hide_item_hover() -> void:
	if is_instance_valid(_hover_label): _hover_label.hide()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_VISIBILITY_CHANGED:
		_hide_item_hover()

# Mesma autorização para o nome e o cursor de coleta. Não executa coleta.
func can_hover_drop() -> bool:
	if not _ready_to_collect or is_queued_for_deletion() or not is_visible_in_tree() or get_tree().paused or not is_instance_valid(_ui): return false
	if bool(_ui.get("inventory_visible")) or bool(_ui.get("dragging")): return false
	var hotbar := _ui.get("hotbar_panel") as Control
	if is_instance_valid(hotbar) and hotbar.is_visible_in_tree() and Rect2(Vector2.ZERO, hotbar.size).has_point(hotbar.get_local_mouse_position()): return false
	var cursor_manager: Node = get_node_or_null("/root/CursorManager")
	if is_instance_valid(cursor_manager) and cursor_manager.has_method("world_pointer_blocked"):
		return not bool(cursor_manager.call("world_pointer_blocked", get_viewport(), _ui))
	var hovered := get_viewport().gui_get_hovered_control()
	return not (hovered is BaseButton or hovered is LineEdit or hovered is TextEdit)

func _update_item_hover() -> void:
	var point: Vector2 = get_global_mouse_position()
	var distance: float = _hover_distance_squared(point)
	# A maioria dos drops está fora do cursor; não consulta HUD para cada um.
	if distance == INF or not can_hover_drop():
		_hide_item_hover()
		return
	# Desempate estável: apenas um nome quando dois drops se sobrepõem.
	for other in get_tree().get_nodes_in_group(HOVER_GROUP):
		if other == self or other.get_viewport() != get_viewport(): continue
		var other_distance: float = other.call("_hover_distance_squared", point)
		if other_distance < distance or (other_distance == distance and other.get_instance_id() > get_instance_id()):
			_hide_item_hover()
			return
	if not is_instance_valid(_hover_label):
		_hover_label = Label.new()
		_hover_label.name = "GroundItemName"
		_hover_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hover_label.z_as_relative = false
		_hover_label.z_index = 6
		_hover_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_hover_label.add_theme_font_size_override("font_size", 13)
		_hover_label.add_theme_color_override("font_color", Color("#fff3d7"))
		_hover_label.add_theme_color_override("font_outline_color", Color("#2c1c13"))
		_hover_label.add_theme_constant_override("outline_size", 5)
		_hover_label.text = _display_name
		add_child(_hover_label)
	var label_size: Vector2 = _hover_label.get_combined_minimum_size()
	_hover_label.size = label_size
	_hover_label.position = Vector2(-label_size.x * 0.5, _hover_rect().position.y - label_size.y - 5.0)
	_hover_label.show()

func _advance_drop(delta: float) -> void:
	if not _ready_to_collect: return
	var was_falling := _age < 0.35
	_age += delta
	if _age < 0.35:
		var t := _age / 0.35
		var is_throw := not _manual_key.is_empty()
		var travel := 1.0 - (1.0 - t) * (1.0 - t) if is_throw else t
		global_position = _origin.lerp(_landing, travel)
		_height = sin(t * PI) * (18.0 if is_throw else 12.0)
		queue_redraw()
		return
	if was_falling or _height > 0.0:
		global_position = _landing
		_height = 0.0
		queue_redraw()
	if not is_instance_valid(_player) or not is_instance_valid(_ui): return
	_retry = maxf(0.0, _retry - delta)
	if bool(_ui.get("inventory_visible")) or bool(_ui.get("dragging")): return
	# A manual drop always keeps its saved landing position until pickup succeeds.
	if _manual_returning:
		global_position = global_position.move_toward(_landing, 180.0 * delta)
		if global_position.distance_to(_landing) <= 0.5:
			global_position = _landing
			_manual_returning = false
		return
	if _retry > 0.0: return
	var target := _player.to_global(Vector2(0, 24.76))
	var manual := not _manual_key.is_empty()
	if global_position.distance_to(target) > attraction_radius:
		_speed = 0.0
		if manual:
			_manual_armed = true
			if global_position.distance_to(_landing) > 0.5:
				_manual_returning = true
		return
	if manual:
		if not _manual_armed: return
		# Don't repeatedly attract a stack when there is no room to receive it.
		if _speed <= 0.0 and not bool(_ui.call("can_attract_manual_drop", _manual_key, amount)):
			_retry = 0.5
			return
	# Both resource drops and discarded inventory items fly toward the player.
	_speed = minf(220.0, _speed + delta * 550.0)
	global_position = global_position.move_toward(target, _speed * delta)
	if global_position.distance_to(target) <= 5.0:
		var previous_amount: int = amount
		if manual:
			amount = int(_ui.call("collect_manual_drop", _manual_key, amount))
		else:
			amount = int(_ui.call("add_item", item_id, amount))
		if amount < previous_amount:
			_play_farming_sound("item_collect")
		if amount <= 0:
			_ready_to_collect = false
			queue_free()
		else:
			_retry = 1.0
			_speed = 0.0
			if manual:
				# Return any uncollected remainder to its persistent ground position.
				_manual_returning = true
			else:
				global_position = target + Vector2(12, 0)
			queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 7.0, Color(0,0,0,0.28))
	draw_set_transform(Vector2(0, -_height - 8.0))
	if _icon != null:
		draw_texture_rect(_icon, Rect2(-9,-9,18,18), false)
	else:
		draw_rect(Rect2(-5,-5,10,10), _color)

func _play_farming_sound(id: String) -> void:
	if not is_inside_tree():
		return
	var sound := get_tree().get_first_node_in_group("world_sound_manager")
	if is_instance_valid(sound) and sound.has_method("play_sfx"):
		sound.call("play_sfx", id)
