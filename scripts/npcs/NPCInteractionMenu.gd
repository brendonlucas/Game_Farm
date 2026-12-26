extends CanvasLayer

const DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const SHOP = preload("res://scripts/npcs/NPCShopService.gd")

signal selected(action: String)
signal closed

var inventory_visible := true
var _id := ""
var _actor: Node2D
var _context := {}
var _root: Control
var _frame: PanelContainer
var _shadow: PanelContainer
var _title: Label
var _list: VBoxContainer
var _buttons: Array[Button] = []
var _button_actions: Array[String] = []
var _selected_index := 0

func _ready() -> void:
	layer = 87
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	set_process_input(false)
	_build()
	_root.hide()

func open_menu(id: String, actor: Node2D, ctx: Dictionary) -> bool:
	if not is_instance_valid(actor) or get_tree().get_first_node_in_group("npc_interaction_active") != null:
		return false
	_id = id
	_actor = actor
	_context = ctx.duplicate(true)
	var record := NPCManager.state(id)
	var info := DB.info(id)
	var actions: Array[Dictionary] = []
	if not DIALOGUES.select(id, record, ctx).is_empty():
		actions.append({"id": "talk", "text": "Conversar  ›"})
	var inventory_ui := get_tree().get_first_node_in_group("player_inventory_ui")
	if is_instance_valid(inventory_ui) and record.get("met", false) and inventory_ui.has_method("npc_gift_offer"):
		var offer: Dictionary = inventory_ui.call("npc_gift_offer", id, ctx)
		if bool(offer.get("ok", false)):
			actions.append({"id": "gift", "text": "Presentear"})
	var shop_id := str(info.get("shop", ""))
	if not shop_id.is_empty():
		var service := SHOP.status(shop_id, ctx)
		if bool(service.get("can_trade", false)) and (shop_id not in ["blacksmith", "carpenter"] or str(service.get("owner", "")) == id):
			actions.append({"id": "shop", "text": "Loja"})
	actions.append({"id": "close", "text": "Sair  •  Esc"})
	if actions.is_empty():
		return false
	_title.text = str(info.get("name", id))
	_rebuild_buttons(actions)
	NPCManager.stop_social_for(id)
	_root.show()
	add_to_group("npc_interaction_active")
	set_process(true)
	set_process_input(true)
	_reposition()
	_grab_current()
	return true

func _style(fill: Color, edge: Color, border: int = 2, margin: int = 8, radius: int = 7) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(border)
	s.set_corner_radius_all(radius)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		s.set_content_margin(side, margin)
	return s

func _button_style(fill: Color, edge: Color, accent: Color) -> StyleBoxFlat:
	var s := _style(fill, edge, 2, 8, 5)
	s.shadow_size = 1
	s.shadow_color = accent
	return s

func _build() -> void:
	_root = Control.new()
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_shadow = PanelContainer.new()
	_shadow.add_theme_stylebox_override("panel", _style(Color(0, 0, 0, 0.14), Color(0, 0, 0, 0), 0, 0, 8))
	_root.add_child(_shadow)
	_frame = PanelContainer.new()
	_frame.add_theme_stylebox_override("panel", _style(Color("#f3dfbb"), Color("#8f6741"), 2, 10, 8))
	_root.add_child(_frame)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 6)
	_frame.add_child(content)
	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 15)
	_title.add_theme_color_override("font_color", Color("#6b462c"))
	content.add_child(_title)
	var rule := ColorRect.new()
	rule.color = Color("#b99467")
	rule.custom_minimum_size = Vector2(0, 2)
	content.add_child(rule)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 4)
	content.add_child(_list)

func _rebuild_buttons(actions: Array[Dictionary]) -> void:
	for child in _list.get_children():
		child.queue_free()
	_buttons.clear()
	_button_actions.clear()
	_selected_index = 0
	for data in actions:
		var action_id := str(data.get("id", ""))
		var button := Button.new()
		button.text = str(data.get("text", action_id))
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(138, 25 if action_id == "close" else 28)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT if action_id != "close" else HORIZONTAL_ALIGNMENT_CENTER
		button.add_theme_stylebox_override("normal", _button_style(Color("#8b6045"), Color("#61402d"), Color(0, 0, 0, 0.05)))
		button.add_theme_stylebox_override("hover", _button_style(Color("#9c6f52"), Color("#6f4b35"), Color(0, 0, 0, 0.07)))
		button.add_theme_stylebox_override("pressed", _button_style(Color("#74513d"), Color("#523828"), Color(0, 0, 0, 0.04)))
		for key in ["font_color", "font_hover_color", "font_pressed_color"]:
			button.add_theme_color_override(key, Color("#fff4dc"))
		button.add_theme_font_size_override("font_size", 14)
		button.pressed.connect(_activate.bind(action_id))
		button.mouse_entered.connect(_hover.bind(_buttons.size()))
		_list.add_child(button)
		_buttons.append(button)
		_button_actions.append(action_id)
	_update_selection()
	call_deferred("_fit_frame")

func _fit_frame() -> void:
	var width := 166.0
	var height := 0.0
	for child in _frame.get_children():
		if child is Control:
			height = maxf(height, (child as Control).get_combined_minimum_size().y)
	_frame.size = Vector2(width, maxf(72.0, height + 4.0))
	_shadow.size = _frame.size
	_reposition()

func _hover(index: int) -> void:
	_selected_index = clampi(index, 0, max(0, _buttons.size() - 1))
	_update_selection()

func _update_selection() -> void:
	for i in range(_buttons.size()):
		var button := _buttons[i]
		if i == _selected_index:
			button.add_theme_stylebox_override("normal", _button_style(Color("#9f7353"), Color("#6d4933"), Color(0, 0, 0, 0.08)))
		else:
			button.add_theme_stylebox_override("normal", _button_style(Color("#8b6045"), Color("#61402d"), Color(0, 0, 0, 0.05)))

func _reposition() -> void:
	if not is_instance_valid(_actor) or not _root.visible:
		return
	var anchor := _actor.get_global_transform_with_canvas().origin + Vector2(0, -16)
	var view := get_viewport().get_visible_rect().size
	var side_offset := Vector2(42, -_frame.size.y * 0.5)
	var target := anchor + side_offset
	if target.x + _frame.size.x > view.x - 10.0:
		target.x = anchor.x - _frame.size.x - 18.0
	if target.y + _frame.size.y > view.y - 10.0:
		target.y = view.y - _frame.size.y - 10.0
	if target.y < 10.0:
		target.y = 10.0
	target.x = clampf(target.x, 10.0, maxf(10.0, view.x - _frame.size.x - 10.0))
	_frame.position = target
	_shadow.position = target + Vector2(3, 4)

func _process(_delta: float) -> void:
	_reposition()

func _input(event: InputEvent) -> void:
	if not _root.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE or event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			_close("close")
			return
		if event.keycode in [KEY_UP, KEY_W]:
			_selected_index = posmod(_selected_index - 1, max(1, _buttons.size()))
			_update_selection()
			get_viewport().set_input_as_handled()
			return
		if event.keycode in [KEY_DOWN, KEY_S]:
			_selected_index = posmod(_selected_index + 1, max(1, _buttons.size()))
			_update_selection()
			get_viewport().set_input_as_handled()
			return
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER] or event.is_action_pressed("interact"):
			get_viewport().set_input_as_handled()
			if _selected_index >= 0 and _selected_index < _button_actions.size():
				_activate(_button_actions[_selected_index])

func _grab_current() -> void:
	if _selected_index >= 0 and _selected_index < _buttons.size():
		_buttons[_selected_index].grab_focus()

func _activate(action: String) -> void:
	_close(action)

func _close(action: String) -> void:
	if is_in_group("npc_interaction_active"):
		remove_from_group("npc_interaction_active")
	set_process(false)
	set_process_input(false)
	_root.hide()
	closed.emit()
	selected.emit(action)
	queue_free()
