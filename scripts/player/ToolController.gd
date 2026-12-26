extends Node2D
## A animação começa independentemente de existir um alvo válido.
@export var use_range: float = 40.0
@export var hit_half_width: float = 16.0
@export var cooldown: float = 0.30
@export_range(0.05, 0.95, 0.05) var impact_fraction: float = 0.55
var _remaining: float = 0.0
var _impact_remaining: float = 0.0
var _impact_done: bool = true
var _target: Node2D
var _swing_direction: Vector2 = Vector2.DOWN
var _tool_data: Dictionary = {}
var _feedback: Label
var _feedback_time: float = 0.0
var _player: CharacterBody2D
const SEASON_RULES = preload("res://scripts/world/SeasonRules.gd")
const FARM_SCRIPT = preload("res://scripts/world/FarmSoil.gd")
const TIME_SCRIPT = preload("res://scripts/world/TimeSystem.gd")
const PLACEABLE_SCRIPT = preload("res://scripts/world/PlaceableManager.gd")
var _placeables: Node2D
var _world_clock: Node
var _maps: Node
const ANIMAL_CARE = preload("res://scripts/animals/AnimalCareInteraction.gd")
const MAP_MANAGER = preload("res://scripts/maps/MapManager.gd")
@export_range(0.1, 60.0, 0.1) var clock_seconds_per_step: float = 7.0
@export var show_debug_clock: bool = true
@export var farm_allowed_atlas: Array[Vector2i] = [Vector2i(1, 9)]
@export var farm_allow_any_ground_tile: bool = true
@export var charge_step_seconds: float = 0.45
@export var show_farm_preview: bool = true
@export var farm_test_shortcuts: bool = true
var _farm: Node2D
var _crop_metadata_ui: Node
var _charging: bool = false
var _charge_elapsed: float = 0.0
var _sound_charge_tier: int = 1
var _charge_data: Dictionary = {}
var _charge_id: String = ""
var _charge_slot: int = -1
var _watering_slot: int = -1
var _watering_id: String = ""
var _farm_cells: Array[Vector2i] = []
const ACTIONS := ["machado", "picareta", "enxada", "foice", "regador", "espada"]
const RESOURCE_CURSOR = preload("res://scripts/cursors/ResourceCursor.gd")
const FARM_CURSOR = preload("res://scripts/cursors/FarmCursor.gd")

func _ready() -> void:
	_player = get_parent() as CharacterBody2D
	_feedback = Label.new()
	_feedback.position = Vector2(-150, -78)
	_feedback.size = Vector2(300, 26)
	_feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_feedback.add_theme_font_size_override("font_size", 14)
	_feedback.add_theme_color_override("font_outline_color", Color("#302015"))
	_feedback.add_theme_constant_override("outline_size", 5)
	_feedback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_feedback.z_index = 10
	_feedback.hide()
	add_child(_feedback)
	_world_clock = TIME_SCRIPT.new()
	_world_clock.name = "TimeSystem"
	_world_clock.set("seconds_per_step", clock_seconds_per_step)
	_world_clock.set("show_debug_clock", show_debug_clock)
	_world_clock.connect("day_changed", _on_world_day_changed)
	add_child(_world_clock)
	_setup_maps.call_deferred()
	var cursor_manager: Node = get_node_or_null("/root/CursorManager")
	if is_instance_valid(cursor_manager):
		cursor_manager.call("register_provider", self, Callable(self, "_resource_cursor"), 10, "world")

func _setup_maps() -> void:
	var world := _player.get_parent() as Node2D
	if not is_instance_valid(world) or world.scene_file_path != "res://scenes/world/test_map.tscn": return
	_maps = MAP_MANAGER.new()
	_maps.name = "MapManager"
	world.add_child(_maps)
	_maps.call("setup", world, _player, self, _world_clock)

func _inside_or_transitioning() -> bool:
	return get_tree().get_first_node_in_group("interior_active") != null or get_tree().get_first_node_in_group("village_active") != null or get_tree().get_first_node_in_group("map_transition_active") != null

func _exit_tree() -> void:
	var cursor_manager: Node = get_node_or_null("/root/CursorManager")
	if is_instance_valid(cursor_manager): cursor_manager.call("unregister_provider", self, "world")

func _resource_cursor() -> String:
	if _building_mode(): return ""
	var ui: Node = _inventory_ui()
	if not is_instance_valid(_player) or _blocked(ui) or _pointer_over_ui(ui): return ""
	var point: Vector2 = get_global_mouse_position()
	var selected: Dictionary = ui.call("get_selected_item")
	var database: Dictionary = ui.get("item_db")
	var data: Dictionary = database.get(str(selected.get("id", "")), {})
	# Um único provedor de mundo: objetos posicionados têm prioridade sobre recursos.
	if is_instance_valid(_placeables):
		var object_id: String = _placeables.call("object_at", point)
		if not object_id.is_empty():
			return str(_placeables.call("station_cursor", object_id, ui, selected, Input.is_key_pressed(KEY_SHIFT), is_busy()))
		if bool(_placeables.call("supports", str(selected.get("id", "")))): return ""
	var resource_cursor: String = RESOURCE_CURSOR.resolve(self, point, data)
	if not resource_cursor.is_empty(): return resource_cursor
	# A cama fixa usa um marcador de interação; não possui sprite própria.
	for candidate in get_tree().get_nodes_in_group("sleep_beds"):
		var bed := candidate as Node2D
		if not is_instance_valid(bed) or bed.is_queued_for_deletion() or bed.get_viewport() != get_viewport(): continue
		if bool(bed.get("home_bed")) and Rect2(-12, -16, 24, 24).has_point(bed.to_local(point)): return "sleep"
	return FARM_CURSOR.resolve(_farm, point, ui, selected, data, _seed_slot_error(ui, str(selected.get("id", ""))).is_empty())

func _inventory_ui() -> Node:
	return get_tree().get_first_node_in_group("player_inventory_ui")

func is_busy() -> bool:
	if _remaining > 0.0 or _charging:
		return true
	var fishing := _player.get_node_or_null("FishingController") if is_instance_valid(_player) else null
	return is_instance_valid(fishing) and fishing.has_method("is_busy") and bool(fishing.call("is_busy"))

func _building_mode() -> bool:
	return is_instance_valid(_placeables) and bool(_placeables.call("building_mode_active"))

func _blocked(ui: Node) -> bool:
	return bool(_player.call("is_mounted")) or _inside_or_transitioning() or _building_mode() or get_tree().paused or get_tree().get_first_node_in_group("npc_interaction_active") != null or ui == null or bool(ui.get("inventory_visible")) or bool(ui.get("dragging"))

func _finish_action() -> void:
	_remaining = 0.0
	_impact_done = true
	_target = null
	_tool_data.clear()
	_farm_cells.clear()
	_watering_slot = -1
	_watering_id = ""
	_player.call("finish_tool_animation")

func _process(delta: float) -> void:
	_update_farming(delta)
	if _remaining > 0.0:
		var ui := _inventory_ui()
		if _blocked(ui):
			_finish_action()
		else:
			_remaining -= delta
			_impact_remaining -= delta
			if not _impact_done and _impact_remaining <= 0.0:
				_impact_done = true
				_apply_impact(ui)
			if _remaining <= 0.0:
				_finish_action()
	if _feedback_time > 0.0:
		_feedback_time -= delta
		if _feedback_time <= 0.0:
			_feedback.hide()

func _ensure_placeables() -> void:
	if is_instance_valid(_placeables) or not is_instance_valid(_farm): return
	var world: Node = _player.get_parent()
	var ground := world.get_node_or_null("Ground") as Node2D
	if not is_instance_valid(ground): return
	_placeables = world.get_node_or_null("PlacedObjects") as Node2D
	if not is_instance_valid(_placeables):
		_placeables = PLACEABLE_SCRIPT.new()
		_placeables.name = "PlacedObjects"
		world.add_child(_placeables)
		_placeables.call("setup", ground, _farm, _player, self)

func _pointer_over_ui(ui: Node) -> bool:
	if ui == null: return false
	var hotbar := ui.get("hotbar_panel") as Control
	if is_instance_valid(hotbar) and hotbar.is_visible_in_tree():
		var local_mouse := hotbar.get_local_mouse_position()
		if Rect2(Vector2.ZERO, hotbar.size).has_point(local_mouse): return true
	var hovered := get_viewport().gui_get_hovered_control()
	return hovered is BaseButton or hovered is LineEdit or hovered is TextEdit

func _physics_process(_delta: float) -> void:
	_ensure_placeables()
	if not is_instance_valid(_placeables): return
	var ui := _inventory_ui()
	if _building_mode():
		_placeables.call("update_preview", ui, true, get_global_mouse_position(), true)
		return
	_placeables.call("update_preview", ui, _blocked(ui) or _pointer_over_ui(ui), get_global_mouse_position(), is_busy())

func _say(value: String, success: bool = false) -> void:
	_feedback.text = value
	_feedback.modulate = Color("#c8f29c") if success else Color("#ffcf92")
	_feedback_time = 2.0
	_feedback.show()

func _target_ahead(direction: Vector2) -> Node2D:
	var target: Node2D = null
	var closest := INF
	var origin := _foot()
	for candidate in get_tree().get_nodes_in_group("tool_resources"):
		var resource := candidate as Node2D
		if not is_instance_valid(resource) or resource.is_queued_for_deletion():
			continue
		var offset := resource.global_position - origin
		var forward := offset.dot(direction)
		var lateral := absf(offset.cross(direction))
		if forward <= 0.0 or forward > use_range or lateral > hit_half_width:
			continue
		var distance := offset.length_squared()
		if distance < closest:
			closest = distance
			target = resource
	return target

func _foot() -> Vector2:
	return _player.to_global(Vector2(0, 24.76))

# A semente recebe o clique antes da GUI, exceto sobre controles interativos.
# O mesmo tile é calculado para a prévia e para o plantio.
func _input(event: InputEvent) -> void:
	if get_tree().get_first_node_in_group("village_active") != null: return
	if _building_mode():
		_placeables.get("building_placement").call("handle_input", event)
		return
	if not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_RIGHT:
		return
	var ui: Node = _inventory_ui()
	# Cuidados são permitidos no interior, mas ferramentas agrícolas continuam bloqueadas.
	if ui != null and not bool(_player.call("is_mounted")) and not get_tree().paused and get_tree().get_first_node_in_group("npc_interaction_active") == null and not bool(ui.get("inventory_visible")) and not bool(ui.get("dragging")) and not is_busy() and get_tree().get_first_node_in_group("map_transition_active") == null and not _pointer_over_ui(ui):
		if ANIMAL_CARE.interact(self, ui, _maps, _player, get_global_mouse_position(), event.shift_pressed):
			get_viewport().set_input_as_handled()
			return
	if _blocked(ui) or is_busy():
		return
	if not event.shift_pressed and not _pointer_over_ui(ui) and is_instance_valid(_maps) and bool(_maps.call("is_door_at", get_global_mouse_position())):
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(_placeables):
		var point := get_global_mouse_position()
		if event.shift_pressed and not str(_placeables.call("object_at", point)).is_empty(): return
		if not event.shift_pressed:
			if not str(_placeables.call("decor_at", point)).is_empty(): return
			if not str(_placeables.call("chest_at", point)).is_empty(): return
			if not str(_placeables.call("station_at", point)).is_empty(): return
			if not str(_placeables.call("processor_at", point)).is_empty(): return
	var selected: Dictionary = ui.call("get_selected_item")
	var seed_id: String = str(selected.get("id", ""))
	var database: Dictionary = ui.get("item_db")
	var data: Dictionary = database.get(seed_id, {})
	if seed_id != "fertilizante_basico" and not FARM_SCRIPT.CROPS.has(seed_id) and str(data.get("category", "")) != "Semente":
		return
	var hotbar: Control = ui.get("hotbar_panel") as Control
	if is_instance_valid(hotbar) and hotbar.is_visible_in_tree():
		var local_mouse: Vector2 = hotbar.get_global_transform_with_canvas().affine_inverse() * event.position
		if Rect2(Vector2.ZERO, hotbar.size).has_point(local_mouse):
			return
	var hovered: Control = get_viewport().gui_get_hovered_control()
	if hovered is BaseButton or hovered is LineEdit or hovered is TextEdit:
		return
	get_viewport().set_input_as_handled()
	_ensure_farm()
	if not is_instance_valid(_farm):
		_say("Área de cultivo indisponível!")
		return
	var direction: Vector2 = _player.call("get_facing_direction")
	var cells: Array[Vector2i] = _cells_for(direction, 1)
	if cells.is_empty():
		return
	if not _interact_crop(cells[0], ui):
		_say("Semente ainda não disponível para cultivo!")

static func is_processor_insert_event(event: InputEvent) -> bool:
	if not event is InputEventMouseButton: return false
	return event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.shift_pressed

func _unhandled_input(event: InputEvent) -> void:
	if _building_mode(): return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_R:
		var rotation_ui := _inventory_ui()
		if not _blocked(rotation_ui) and not is_busy() and is_instance_valid(_placeables) and not _pointer_over_ui(rotation_ui):
			if bool(_placeables.call("rotate_lamp_preview", rotation_ui)):
				get_viewport().set_input_as_handled()
				_placeables.call("update_preview", rotation_ui, false, get_global_mouse_position())
				return
	if not event is InputEventMouseButton or not event.pressed or event.button_index not in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		return
	var ui := _inventory_ui()
	if _blocked(ui) or is_busy():
		return
	var hotbar := ui.get("hotbar_panel") as Control
	if is_instance_valid(hotbar) and hotbar.is_visible_in_tree() and hotbar.get_global_rect().has_point(hotbar.get_global_mouse_position()):
		return
	if is_instance_valid(_placeables) and not _pointer_over_ui(ui):
		var point := get_global_mouse_position()
		# Shift + esquerdo é exclusivo para inserir material quando o alvo é uma máquina.
		# Consome o evento mesmo se o material for incompatível, evitando uso de ferramenta.
		if is_processor_insert_event(event):
			var insert_id: String = _placeables.call("processor_at", point)
			if not insert_id.is_empty():
				get_viewport().set_input_as_handled()
				var insertion: Dictionary = _placeables.call("processor_insert_hotbar", insert_id, ui)
				if not bool(insertion.get("handled", false)):
					_say("Selecione um material compatível na hotbar.")
				elif not bool(insertion.get("ok", false)):
					_say(str(insertion.get("reason", "Não foi possível inserir o material.")))
				return
		if event.button_index == MOUSE_BUTTON_RIGHT and event.shift_pressed:
			if not str(_placeables.call("object_at", point)).is_empty():
				get_viewport().set_input_as_handled()
				var removal_error: String = _placeables.call("remove_at", point, ui)
				_say("Objeto recolhido!" if removal_error.is_empty() else removal_error, removal_error.is_empty())
				return
		if event.button_index == MOUSE_BUTTON_RIGHT and not event.shift_pressed:
			var decor_id: String = _placeables.call("decor_at", point)
			if not decor_id.is_empty():
				get_viewport().set_input_as_handled()
				var decor_error: String = _placeables.call("interact_decor", decor_id, ui)
				if not decor_error.is_empty(): _say(decor_error)
				return
			var chest_id: String = _placeables.call("chest_at", point)
			if not chest_id.is_empty():
				get_viewport().set_input_as_handled()
				var chest_error: String = ui.call("open_storage", _placeables, chest_id)
				if not chest_error.is_empty(): _say(chest_error)
				return
			var processor_id: String = _placeables.call("processor_at", point)
			if not processor_id.is_empty():
				get_viewport().set_input_as_handled()
				var processor_error: String = ui.call("open_processor", _placeables, processor_id)
				if not processor_error.is_empty(): _say(processor_error)
				return
			var station_id: String = _placeables.call("station_at", point)
			if not station_id.is_empty():
				get_viewport().set_input_as_handled()
				var error: String = ui.call("open_crafting_station", _placeables, station_id)
				if not error.is_empty(): _say(error)
				return
		if event.button_index == MOUSE_BUTTON_LEFT:
			var placement_item: Dictionary = ui.call("get_selected_item")
			var placement_id := str(placement_item.get("id", ""))
			if bool(_placeables.call("supports", placement_id)):
				get_viewport().set_input_as_handled()
				var placement_error: String = _placeables.call("place", placement_id, point, ui)
				_say("Objeto posicionado!" if placement_error.is_empty() else placement_error, placement_error.is_empty())
				return
	if event.button_index == MOUSE_BUTTON_RIGHT and not event.shift_pressed and not _pointer_over_ui(ui):
		var selected: Dictionary = ui.call("get_selected_item")
		if str(selected.get("id", "")) == "catalogo_pesca" and ui.has_method("open_fishing_catalog"):
			get_viewport().set_input_as_handled()
			ui.call("open_fishing_catalog")
			return
	if event.button_index == MOUSE_BUTTON_LEFT and not event.shift_pressed:
		var fishing := _player.get_node_or_null("FishingController")
		if is_instance_valid(fishing) and fishing.has_method("handle_world_press") and bool(fishing.call("handle_world_press", event)):
			get_viewport().set_input_as_handled()
			return
	var direction: Vector2 = _player.call("get_facing_direction")
	var target := _target_ahead(direction)
	if event.button_index == MOUSE_BUTTON_RIGHT:
		if is_instance_valid(target) and target.has_method("shake_fruit"):
			get_viewport().set_input_as_handled()
			_say(str(target.call("shake_fruit", ui, _player)), true)
			return
		if is_instance_valid(_farm):
			var cells: Array[Vector2i] = _cells_for(direction, 1)
			if not cells.is_empty():
				if _interact_crop(cells[0], ui):
					get_viewport().set_input_as_handled()
		return
	# Preserve a coleta de recompensas pendentes mesmo sem ferramenta selecionada.
	if is_instance_valid(target) and bool(target.call("has_pending_reward")):
		get_viewport().set_input_as_handled()
		_say(str(target.call("collect_reward", ui)), true)
		return
	var selected: Dictionary = ui.call("get_selected_item")
	var database: Dictionary = ui.get("item_db")
	var data: Dictionary = database.get(str(selected.get("id", "")), {})
	var action := str(data.get("subcategory", ""))
	if action not in ACTIONS or str(data.get("category", "")) not in ["Ferramenta", "Arma"]:
		return
	get_viewport().set_input_as_handled()
	if action in ["enxada", "regador"] and is_instance_valid(_farm):
		_charging = true
		_charge_elapsed = 0.0
		_sound_charge_tier = 1
		_charge_data = data.duplicate(true)
		_charge_id = str(selected.get("id", ""))
		_charge_slot = int(ui.call("hotbar_inventory_index"))
		_swing_direction = direction
		return
	_farm_cells.clear()
	if action == "picareta" and not is_instance_valid(target) and is_instance_valid(_farm):
		_farm_cells = _cells_for(direction, 1)
	_begin_swing(action, direction, data, target)

# Sons curtos usam o gerenciador do mesmo mapa e respeitam o canal SFX.
func _play_tool_sound(id: String) -> void:
	if not is_instance_valid(_world_clock):
		return
	var sound: Node = _world_clock.get_node_or_null("SoundManager")
	if not is_instance_valid(sound):
		return
	if sound.has_method("play_at") and id in ["tool_axe", "tool_pickaxe", "tool_hoe", "tool_water", "tool_scythe", "tool_refill"]:
		var point: Vector2 = _foot() + _swing_direction * 32.0
		if is_instance_valid(_target) and id in ["tool_axe", "tool_pickaxe"]:
			point = _target.global_position
		sound.call("play_at", id, point)
	elif sound.has_method("play_sfx"):
		sound.call("play_sfx", id)

func _begin_swing(action: String, direction: Vector2, data: Dictionary, target: Node2D) -> void:
	_target = target
	_swing_direction = direction
	_tool_data = data.duplicate(true)
	var animation_duration: float = _player.call("play_tool_animation", action, direction)
	_remaining = maxf(0.01, maxf(cooldown, animation_duration))
	_impact_remaining = maxf(0.01, (animation_duration if animation_duration > 0.0 else _remaining) * impact_fraction)
	_impact_done = false

func _scythe_targets() -> Array[Node2D]:
	var hits: Array[Node2D] = []
	var front := Vector2i(roundi(_swing_direction.x), roundi(_swing_direction.y))
	var side := Vector2i(-front.y, front.x)
	var cells: Array[Vector2i] = [front, front + side, front - side, side, -side]
	for candidate in get_tree().get_nodes_in_group("tool_resources"):
		var resource := candidate as Node2D
		if not is_instance_valid(resource) or resource.is_queued_for_deletion():
			continue
		if str(resource.get("required_tool")) != "foice":
			continue
		var grid: Node2D = resource.call("_find_grid")
		var offset: Vector2i
		if is_instance_valid(grid):
			var player_cell: Vector2i = grid.call("local_to_map", grid.to_local(_foot()))
			var resource_cell: Vector2i = grid.call("local_to_map", grid.to_local(resource.global_position))
			offset = resource_cell - player_cell
		else:
			var step: Vector2 = resource.get("grid_size")
			var origin: Vector2 = resource.get("grid_offset")
			step = Vector2(maxf(1.0, step.x), maxf(1.0, step.y))
			var a: Vector2 = (_foot() - origin) / step
			var b: Vector2 = (resource.global_position - origin) / step
			offset = Vector2i(floori(b.x) - floori(a.x), floori(b.y) - floori(a.y))
		if offset in cells and str(resource.call("validate_tool", _tool_data)).is_empty():
			hits.append(resource)
	return hits

func _apply_scythe(ui: Node) -> void:
	var hits := _scythe_targets()
	var crop_hits: Array[Vector2i] = []
	if is_instance_valid(_farm):
		var front := Vector2i(roundi(_swing_direction.x), roundi(_swing_direction.y))
		var side := Vector2i(-front.y, front.x)
		var origin: Vector2i = _farm.call("cell_at", _foot())
		var offsets: Array[Vector2i] = [front, front + side, front - side, side, -side]
		for offset in offsets:
			if bool(_farm.call("can_harvest", origin + offset, true)):
				crop_hits.append(origin + offset)
	if hits.is_empty() and crop_hits.is_empty():
		_play_tool_sound("tool_swing")
		return
	var energy_cost := maxi(0, int(_tool_data.get("energy_cost", 5)))
	if not PlayerManager.spend("energy", energy_cost):
		_say("Energia insuficiente!")
		return
	_play_tool_sound("tool_scythe")
	var power := maxi(1, int(_tool_data.get("efficiency", 1)))
	for resource in hits:
		if is_instance_valid(resource) and not resource.is_queued_for_deletion():
			resource.call("apply_tool_hit", power, ui)
	var harvested: int = 0
	for cell in crop_hits:
		if bool(_farm.call("harvest", cell, true, ui, _player)):
			harvested += 1
	_say("Vegetação atingida: %d" % (hits.size() + harvested), true)

func _apply_impact(ui: Node) -> void:
	var sound_action: String = str(_tool_data.get("subcategory", ""))
	if sound_action == "espada":
		_play_tool_sound("tool_sword")
	elif sound_action == "enxada":
		_play_tool_sound("tool_swing")
	var has_miss_sound: bool = sound_action in ["machado", "picareta"]
	if str(_tool_data.get("subcategory", "")) == "regador" and is_instance_valid(_farm) and not _farm_cells.is_empty():
		_apply_watering(ui)
		return
	if not _farm_cells.is_empty() and is_instance_valid(_farm):
		var count: int = _farm.call("apply_cells", _farm_cells, str(_tool_data.get("subcategory", "")), maxi(0, int(_tool_data.get("energy_cost", 5))))
		if count > 0:
			# A picareta desfaz o solo; conserva o som de terra, sem golpe no ar.
			_play_tool_sound("tool_hoe")
		else:
			if has_miss_sound: _play_tool_sound("tool_swing")
			if count < 0: _say("Energia insuficiente!")
		return
	if str(_tool_data.get("subcategory", "")) == "foice":
		_apply_scythe(ui)
		return
	# Prioriza a muda no tile frontal; não acerta árvore mais distante por engano.
	if str(_tool_data.get("subcategory", "")) == "machado" and is_instance_valid(_farm):
		var cells: Array[Vector2i] = _cells_for(_swing_direction, 1)
		if not cells.is_empty() and bool(_farm.call("has_sapling", cells[0])):
			if PlayerManager.spend("energy", maxi(0, int(_tool_data.get("energy_cost", 5)))):
				_play_tool_sound("tool_axe")
				_farm.call("remove_sapling", cells[0])
				_say("Muda removida!", true)
			else:
				_play_tool_sound("tool_swing")
				_say("Energia insuficiente!")
			return
	# Golpes no vazio, fora do alcance ou com tier insuficiente nunca gastam energia.
	if not is_instance_valid(_target) or _target.is_queued_for_deletion():
		if has_miss_sound: _play_tool_sound("tool_swing")
		return
	if _target_ahead(_player.call("get_facing_direction")) != _target:
		if has_miss_sound: _play_tool_sound("tool_swing")
		_say("Muito longe!")
		return
	if bool(_target.call("has_pending_reward")):
		if has_miss_sound: _play_tool_sound("tool_swing")
		return
	var rejection: String = _target.call("validate_tool", _tool_data)
	if not rejection.is_empty():
		if has_miss_sound: _play_tool_sound("tool_swing")
		_say(rejection)
		return
	var energy_cost := maxi(0, int(_tool_data.get("energy_cost", 5)))
	if not PlayerManager.spend("energy", energy_cost):
		if has_miss_sound: _play_tool_sound("tool_swing")
		_say("Energia insuficiente!")
		return
	if sound_action == "machado":
		_play_tool_sound("tool_axe")
	elif sound_action == "picareta":
		_play_tool_sound("tool_pickaxe")
	var result: String = _target.call("apply_tool_hit", maxi(1, int(_tool_data.get("efficiency", 1))), ui)
	_say(result, true)


func _apply_watering(ui: Node) -> void:
	if not bool(ui.call("can_change_selected_water", _watering_slot, _watering_id)):
		var manager: Object = ui.get("manager") as Object
		var reason: String = ""
		if manager != null:
			reason = str(manager.call("water_change_error", _watering_slot, _watering_id))
		if reason.is_empty():
			reason = "Mantenha o regador selecionado durante o golpe!"
		_say(reason)
		return
	var amount: int = ui.call("selected_water")
	var capacity: int = ui.call("selected_water_capacity")
	if bool(_farm.call("is_water_source", _farm_cells[0])):
		if amount >= capacity:
			_say("Regador já está cheio!")
		elif bool(ui.call("set_selected_water", _watering_slot, _watering_id, capacity)):
			_play_tool_sound("tool_refill")
			_say("Regador cheio!", true)
		else:
			_say("Não foi possível reabastecer o regador!")
		return
	if amount <= 0:
		_say("Regador sem água!")
		return
	var count: int = _farm.call("apply_cells", _farm_cells, "regador", maxi(0, int(_tool_data.get("energy_cost", 5))), amount)
	if count < 0:
		_say("Energia insuficiente!")
	elif count > 0:
		_play_tool_sound("tool_water")
		ui.call("set_selected_water", _watering_slot, _watering_id, amount - count)

func _watering_preview(ui: Node, cells: Array[Vector2i]) -> void:
	if not cells.is_empty() and bool(_farm.call("is_water_source", cells[0])):
		var first: Array[Vector2i] = [cells[0]]
		_farm.call("set_preview", first, "reabastecer", "", int(ui.call("selected_water")) < int(ui.call("selected_water_capacity")))
	else:
		_farm.call("set_preview", cells, "regador", "", true, int(ui.call("selected_water")))

func _ensure_farm() -> void:
	if is_instance_valid(_farm):
		return
	var world: Node = _player.get_parent()
	var ground: Node2D = world.get_node_or_null("Ground") as Node2D
	if not (ground is TileMap or ground is TileMapLayer):
		return
	_farm = ground.get_node_or_null("FarmSoil") as Node2D
	if not is_instance_valid(_farm):
		_farm = FARM_SCRIPT.new()
		_farm.name = "FarmSoil"
		ground.add_child(_farm)
		_farm.call("setup", ground, farm_allowed_atlas, farm_allow_any_ground_tile)
		if is_instance_valid(_world_clock):
			_farm.set("test_day", int(_world_clock.call("absolute_day")))

func _cells_for(direction: Vector2, tier: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if not is_instance_valid(_farm):
		return cells
	var front := Vector2i(roundi(direction.x), roundi(direction.y))
	var side := Vector2i(-front.y, front.x)
	var origin: Vector2i = _farm.call("cell_at", _foot())
	var widths: Array[int] = [1, 1, 1, 3, 3]
	var depths: Array[int] = [1, 3, 5, 3, 6]
	var index: int = clampi(tier - 1, 0, 4)
	var half: int = floori(float(widths[index]) / 2.0)
	for depth in range(1, depths[index] + 1):
		for lateral in range(-half, half + 1):
			cells.append(origin + front * depth + side * lateral)
	return cells

func _update_farming(delta: float) -> void:
	_ensure_farm()
	if not is_instance_valid(_farm):
		return
	var ui: Node = _inventory_ui()
	if is_instance_valid(ui) and ui != _crop_metadata_ui:
		var crop_db: Dictionary = ui.get("item_db")
		if not crop_db.is_empty():
			for seed_id in FARM_SCRIPT.CROPS:
				if crop_db.has(seed_id):
					crop_db[seed_id]["growth_days"] = FARM_SCRIPT.CROPS[seed_id]["days"]
					crop_db[seed_id]["regrow_days"] = FARM_SCRIPT.CROPS[seed_id]["regrow"]
			for seed_id in SEASON_RULES.SEED_SEASONS:
				if crop_db.has(seed_id):
					crop_db[seed_id]["season"] = SEASON_RULES.seed_season_text(str(seed_id))
			for seed_id in FARM_SCRIPT.TREE_PLANTING.SEEDS:
				if crop_db.has(seed_id):
					crop_db[seed_id]["growth_days"] = FARM_SCRIPT.TREE_PLANTING.SEEDS[seed_id]["days"]
					crop_db[seed_id]["season"] = "Todas"
					crop_db[seed_id]["description"] = "Plante em terra livre, sem arar. Não precisa regar."
			_crop_metadata_ui = ui
	var empty: Array[Vector2i] = []
	if _blocked(ui):
		_charging = false
		_charge_data.clear()
		_farm.call("set_preview", empty, "")
		return
	var selected: Dictionary = ui.call("get_selected_item")
	var database: Dictionary = ui.get("item_db")
	var data: Dictionary = database.get(str(selected.get("id", "")), {})
	var action: String = str(data.get("subcategory", ""))
	if _charging:
		if str(selected.get("id", "")) != _charge_id or int(ui.call("hotbar_inventory_index")) != _charge_slot:
			_charging = false
			_charge_data.clear()
			_farm.call("set_preview", empty, "")
			return
		_charge_elapsed += delta
		var tier: int = mini(clampi(int(_charge_data.get("tier", 1)), 1, 5), 1 + floori(_charge_elapsed / maxf(0.1, charge_step_seconds)))
		if tier > _sound_charge_tier:
			_sound_charge_tier = tier
			_play_tool_sound("tool_charge")
		var cells: Array[Vector2i] = _cells_for(_swing_direction, tier)
		if action == "regador":
			_watering_preview(ui, cells if show_farm_preview else empty)
		else:
			_farm.call("set_preview", cells if show_farm_preview else empty, action)
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_charging = false
			_farm_cells = cells
			if action == "regador":
				_watering_slot = _charge_slot
				_watering_id = _charge_id
			_begin_swing(action, _swing_direction, _charge_data, null)
			_charge_data.clear()
		return
	if _remaining > 0.0 or not show_farm_preview:
		_farm.call("set_preview", empty, "")
		return
	var direction: Vector2 = _player.call("get_facing_direction")
	var seed_id: String = str(selected.get("id", ""))
	if seed_id == "fertilizante_basico":
		_farm.call("set_preview", _cells_for(direction, 1), "fertilizante", "", _seed_slot_error(ui, seed_id).is_empty())
	elif FARM_SCRIPT.CROPS.has(seed_id) or str(data.get("category", "")) == "Semente":
		var available: bool = _seed_slot_error(ui, seed_id).is_empty()
		_farm.call("set_preview", _cells_for(direction, 1), "plantio", seed_id, available)
	elif action == "regador":
		_watering_preview(ui, _cells_for(direction, 1))
	elif action == "enxada":
		_farm.call("set_preview", _cells_for(direction, 1), action)
	else:
		_farm.call("set_preview", empty, "")


func _seed_slot_error(ui: Node, seed_id: String) -> String:
	var inventory: Array = ui.get("inventory")
	var index: int = int(ui.call("hotbar_inventory_index"))
	var inventory_manager: Object = ui.get("manager") as Object
	if inventory_manager == null or index < 0 or index >= inventory.size():
		return "Slot de semente indisponível!"
	if bool(inventory_manager.get("save_blocked")):
		return "Inventário bloqueado para alterações!"
	var item: Dictionary = inventory[index]
	if str(item.get("id", "")) != seed_id or int(item.get("quantity", 0)) < 1:
		return "Sem sementes no slot selecionado!"
	return ""

func _interact_crop(cell: Vector2i, ui: Node) -> bool:
	var chosen: Dictionary = ui.call("get_selected_item")
	if str(chosen.get("id", "")) == "fertilizante_basico":
		var error: String = _farm.call("fertilizer_rejection", cell)
		if not error.is_empty():
			_say(error)
			return true
		if not _seed_slot_error(ui, "fertilizante_basico").is_empty():
			_say("Fertilizante indisponível no slot selecionado!")
			return true
		if bool(_farm.call("apply_fertilizer", cell)):
			var slots: Array = ui.get("inventory")
			var slot: int = int(ui.call("hotbar_inventory_index"))
			var manager: Object = ui.get("manager") as Object
			var amount: int = int(slots[slot].get("quantity", 0))
			if amount == 1: slots[slot] = {}
			else: slots[slot]["quantity"] = amount - 1
			manager.call("_save_inventory")
			ui.call("_refresh_all")
			_say("Solo adubado!", true)
		return true
	if bool(_farm.call("has_crop", cell)):
		if bool(_farm.call("harvest", cell, false, ui, _player)):
			_say("Colheita!", true)
		else:
			if bool(_farm.call("is_dead_crop", cell)):
				_say("Planta seca! Remova com a foice.")
			else:
				_say("Use a foice!" if bool(_farm.call("can_harvest", cell, true)) else "Ainda crescendo ou fora da estação!")
		return true
	var selected: Dictionary = ui.call("get_selected_item")
	var seed_id: String = str(selected.get("id", ""))
	if not bool(_farm.call("supports_seed", seed_id)):
		return false
	var rejection: String = _farm.call("plant_rejection", cell, seed_id)
	if not rejection.is_empty():
		_say(rejection)
		return true
	var slot_error: String = _seed_slot_error(ui, seed_id)
	if not slot_error.is_empty():
		_say(slot_error)
		return true
	# Inventário V6.4: consome somente o slot selecionado.
	var inventory: Array = ui.get("inventory")
	var index: int = int(ui.call("hotbar_inventory_index"))
	var inventory_manager: Object = ui.get("manager") as Object
	var item: Dictionary = inventory[index]
	var quantity: int = int(item.get("quantity", 0))
	if quantity == 1:
		inventory[index] = {}
	else:
		inventory[index]["quantity"] = quantity - 1
	inventory_manager.call("_save_inventory")
	ui.call("_refresh_all")
	_farm.call("plant", cell, seed_id)
	_say("Semente plantada!", true)
	return true

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if not farm_test_shortcuts or event.keycode not in [KEY_F7, KEY_F8]:
		return
	var ui: Node = _inventory_ui()
	if _blocked(ui) or is_busy():
		return
	_ensure_farm()
	if not is_instance_valid(_farm):
		return
	if event.keycode == KEY_F7:
		if not is_instance_valid(_world_clock):
			return
		_world_clock.call("advance_day")
	else:
		for resource in ["hp", "mp", "energy"]:
			PlayerManager.restore(resource, PlayerManager.maximum(resource))
		_say("Status restaurados!", true)
	get_viewport().set_input_as_handled()

func _on_world_day_changed(absolute_day: int) -> void:
	_ensure_farm()
	if is_instance_valid(_farm):
		_farm.call("advance_day")
		_farm.set("test_day", absolute_day)
	for resource in get_tree().get_nodes_in_group("tool_resources"):
		if is_instance_valid(resource) and not resource.is_queued_for_deletion() and resource.has_method("renew_daily_fruit"):
			resource.call("renew_daily_fruit")
	_say("Dia %d de %s — crescimento atualizado" % [int(_world_clock.get("day")), str(_world_clock.call("season_name"))], true)
