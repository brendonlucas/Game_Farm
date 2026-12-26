@tool
extends "res://scripts/world/ResourceNode.gd"

@export var walk_through: bool = false
@export var alternate_texture: Texture2D
@export var use_alternate: bool = false
@export var leaf_texture: Texture2D
@export var contact_radius: float = 19.0
var _phase: float = 0.0
var _contact: float = 0.0
var _player_ref: Node2D
var _last_foot: Vector2
const GRASS_ATLAS: Texture2D = preload("res://assets/world/bushes/grass_connected.png")
const GRASS_GROUP: String = "connected_tall_grass"
const NEIGHBORS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
var _grass_mask: int = 0
var _grass_timer: float = 0.0
var _grass_dims: Vector2 = Vector2(32, 32)
var _grass_variant: int = 0
static var _grass_index_frame: int = -1
static var _grass_index: Dictionary = {}

func _grass_grid_key(grid: Node2D) -> String:
	if is_instance_valid(grid):
		return str(grid.get_instance_id())
	return str(get_tree().get_instance_id()) + ":" + str(grid_size) + ":" + str(grid_offset)

func _grass_cell(grid: Node2D) -> Vector2i:
	if is_instance_valid(grid):
		return grid.call("local_to_map", grid.to_local(global_position - grid_offset))
	var step: Vector2 = Vector2(maxf(1.0, grid_size.x), maxf(1.0, grid_size.y))
	var relative: Vector2 = (global_position - grid_offset) / step
	return Vector2i(floori(relative.x), floori(relative.y))

func _refresh_grass_connections() -> void:
	if not walk_through or not is_inside_tree():
		return
	# Shared cell index: rebuilt once per frame, not once per grass prop.
	var frame: int = Engine.get_process_frames()
	if _grass_index_frame != frame:
		_grass_index_frame = frame
		_grass_index.clear()
		for node in get_tree().get_nodes_in_group(GRASS_GROUP):
			if not is_instance_valid(node) or node.is_queued_for_deletion() or bool(node.get("_broken")):
				continue
			var other_grid: Node2D = node.call("_find_grid")
			var key: String = node.call("_grass_grid_key", other_grid)
			var cell: Vector2i = node.call("_grass_cell", other_grid)
			if not _grass_index.has(key):
				_grass_index[key] = {}
			_grass_index[key][cell] = true
	var grid: Node2D = _find_grid()
	var cell: Vector2i = _grass_cell(grid)
	var occupied: Dictionary = _grass_index.get(_grass_grid_key(grid), {})
	_grass_mask = 0
	for i in range(4):
		if occupied.has(cell + NEIGHBORS[i]):
			_grass_mask |= 1 << i
	_grass_variant = 1 if use_alternate else posmod(cell.x + cell.y, 2)
	if is_instance_valid(grid):
		var center: Vector2 = grid.call("map_to_local", cell)
		var right: Vector2 = grid.call("map_to_local", cell + Vector2i.RIGHT)
		var down: Vector2 = grid.call("map_to_local", cell + Vector2i.DOWN)
		var origin: Vector2 = to_local(grid.to_global(center))
		_grass_dims = Vector2(origin.distance_to(to_local(grid.to_global(right))), origin.distance_to(to_local(grid.to_global(down))))
	else:
		_grass_dims = Vector2(maxf(1.0, grid_size.x), maxf(1.0, grid_size.y))
	queue_redraw()


func _ready() -> void:
	super._ready()
	if not Engine.is_editor_hint():
		add_to_group(VEGETATION_GROUP)
		_restore_vegetation_state()
		if _broken:
			return
	if walk_through:
		add_to_group(GRASS_GROUP)
		_grass_index_frame = -1
		call_deferred("_refresh_grass_connections")
	if Engine.is_editor_hint():
		return
	_phase = randf() * TAU
	_player_ref = get_tree().get_first_node_in_group("mining_player") as Node2D
	if is_instance_valid(_player_ref):
		_last_foot = _player_ref.to_global(Vector2(0, 24.76))
	_update_collision()

func _update_collision() -> void:
	if is_instance_valid(_body) and walk_through:
		_body.collision_layer = 0
		_body.collision_mask = 0

func _process(delta: float) -> void:
	if walk_through:
		_grass_timer -= delta
		if _grass_timer <= 0.0:
			_grass_timer = 0.12
			_refresh_grass_connections()
	if Engine.is_editor_hint():
		return
	super._process(delta)
	_update_collision()
	_phase += delta
	_contact = move_toward(_contact, 0.0, delta * 5.0)
	if not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("mining_player") as Node2D
	if is_instance_valid(_player_ref):
		var foot: Vector2 = _player_ref.to_global(Vector2(0, 24.76))
		if walk_through and not _broken and foot.distance_to(global_position) <= contact_radius and foot.distance_to(_last_foot) > 0.05:
			_contact = 1.0
		_last_foot = foot
	queue_redraw()

func _draw() -> void:
	if _broken:
		return
	if walk_through:
		_draw_connected_grass()
		return
	var tex: Texture2D = alternate_texture if use_alternate and alternate_texture != null else custom_texture
	if tex == null:
		return
	var dims: Vector2 = tex.get_size() * texture_scale
	draw_set_transform(Vector2(0, dims.y * 0.30), 0.0, Vector2(1.0, 0.40))
	draw_circle(Vector2.ZERO, dims.x * 0.38, Color(0.22, 0.13, 0.04, 0.18))
	var sway: float = sin(_phase * 2.0) * 0.009 + sin(_phase * 24.0) * _contact * 0.09
	if _flash > 0.0:
		sway += sin(_flash * 130.0) * 0.12
	var pivot := Vector2(0, dims.y * 0.5)
	draw_set_transform(pivot, sway)
	draw_texture_rect(tex, Rect2(-dims * 0.5 - pivot, dims), false)
	draw_set_transform(Vector2.ZERO)

func _spawn_fragments(count: int) -> void:
	if leaf_texture == null:
		return
	for i in range(count):
		var leaf := Sprite2D.new()
		leaf.texture = leaf_texture
		leaf.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		leaf.z_index = 4
		get_parent().add_child(leaf)
		leaf.global_position = global_position + Vector2(randf_range(-10, 10), randf_range(-12, 4))
		var duration: float = randf_range(0.35, 0.75)
		var tween := leaf.create_tween().set_parallel(true)
		tween.tween_property(leaf, "position", leaf.position + Vector2(randf_range(-22,22), randf_range(-8,20)), duration)
		tween.tween_property(leaf, "rotation", randf_range(-PI, PI), duration)
		tween.tween_property(leaf, "modulate:a", 0.0, duration)
		tween.chain().tween_callback(leaf.queue_free)

@export_range(1.0, 2.0, 0.05) var grass_height_factor: float = 1.5
@export_range(1.0, 1.5, 0.05) var grass_width_factor: float = 1.15

func _draw_connected_grass() -> void:
	var dims: Vector2 = _grass_dims
	var region: Rect2 = Rect2(Vector2((_grass_mask % 4) * 32, (_grass_variant * 4 + floori(float(_grass_mask) / 4.0)) * 48), Vector2(32, 48))
	var sway: float = sin(_phase * 2.0) * 0.006 + sin(_phase * 24.0) * _contact * 0.035
	if _flash > 0.0:
		sway += sin(_flash * 130.0) * 0.045
	var tall_size: Vector2 = Vector2(dims.x * grass_width_factor, dims.y * grass_height_factor)
	var pivot: Vector2 = Vector2(0, dims.y * 0.5)
	var rect: Rect2 = Rect2(Vector2(-tall_size.x * 0.5, -tall_size.y), tall_size)
	# Single drawing pass, anchored at the ground; no doubled texture on contact.
	draw_set_transform(pivot, sway)
	draw_texture_rect_region(GRASS_ATLAS, rect, region, Color.WHITE, false, true)
	draw_set_transform(Vector2.ZERO)


# Persistência independente de ore_maps e tree_maps.
const VEGETATION_GROUP: String = "persistent_vegetation_nodes"
const VEGETATION_SAVE_KEY: String = "vegetation_maps"
var _vegetation_map_id: String = ""
var _vegetation_world_id: String = ""
var _vegetation_key: String = ""
var _vegetation_identity_initialized: bool = false
var _vegetation_load_error: bool = false

func _is_vegetation_resource() -> bool:
	return true

func _init_vegetation_identity() -> void:
	if Engine.is_editor_hint() or _vegetation_identity_initialized:
		return
	_vegetation_identity_initialized = true
	_vegetation_world_id = str(Saves.current.get("id", ""))
	var ancestor: Node = get_parent()
	while ancestor != null:
		if ancestor.has_node("Ground") and ancestor.scene_file_path.begins_with("res://"):
			_vegetation_map_id = ancestor.scene_file_path
			_vegetation_key = str(ancestor.get_path_to(self)) + "|" + scene_file_path
			return
		ancestor = ancestor.get_parent()

func vegetation_persistence_available() -> bool:
	return not _vegetation_load_error and not _vegetation_key.is_empty() and not _vegetation_world_id.is_empty() and _vegetation_world_id == str(Saves.current.get("id", "")) and _vegetation_map_id.begins_with("res://")

func _read_vegetation_state() -> Dictionary:
	_init_vegetation_identity()
	if not vegetation_persistence_available():
		return {}
	var maps: Variant = Saves.current.get(VEGETATION_SAVE_KEY, {})
	if not maps is Dictionary:
		_vegetation_load_error = true
		return {}
	var records: Variant = maps.get(_vegetation_map_id, {})
	if not records is Dictionary:
		_vegetation_load_error = true
		return {}
	if not records.has(_vegetation_key):
		return {}
	var record: Variant = records[_vegetation_key]
	if not record is Dictionary:
		_vegetation_load_error = true
		return {}
	var broken: Variant = record.get("broken")
	var hp: Variant = record.get("hp")
	if not broken is bool or not (hp is int or hp is float):
		_vegetation_load_error = true
		return {}
	if not is_finite(float(hp)) or float(hp) != floorf(float(hp)) or float(hp) < 0.0 or float(hp) > 999.0 or (bool(broken) != (int(hp) == 0)):
		_vegetation_load_error = true
		return {}
	return record

func _write_vegetation_state() -> void:
	_init_vegetation_identity()
	if not vegetation_persistence_available():
		return
	var raw: Variant = Saves.current.get(VEGETATION_SAVE_KEY, {})
	if not raw is Dictionary:
		_vegetation_load_error = true
		return
	var maps: Dictionary = raw
	var raw_records: Variant = maps.get(_vegetation_map_id, {})
	if not raw_records is Dictionary:
		_vegetation_load_error = true
		return
	var records: Dictionary = raw_records
	records[_vegetation_key] = {"broken": _broken, "hp": 0 if _broken else _hp}
	maps[_vegetation_map_id] = records
	Saves.current[VEGETATION_SAVE_KEY] = maps

func _disable_vegetation() -> void:
	_broken = true
	_hp = 0
	hide()
	if is_in_group("tool_resources"):
		remove_from_group("tool_resources")
	if is_in_group(GRASS_GROUP):
		remove_from_group(GRASS_GROUP)
	_grass_index_frame = -1
	if is_instance_valid(_body):
		_body.collision_layer = 0
		_body.collision_mask = 0
	set_process(false)
	queue_redraw()

func _restore_vegetation_state() -> void:
	var record: Dictionary = _read_vegetation_state()
	if record.is_empty():
		return
	# Não repetir drops, partículas nem XP na restauração.
	if bool(record["broken"]):
		_disable_vegetation()
	else:
		_hp = clampi(int(record["hp"]), 1, resistance)

func _on_vegetation_state_changed() -> void:
	_write_vegetation_state()
	if _broken:
		_disable_vegetation()
