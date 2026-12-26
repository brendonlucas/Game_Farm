@tool
extends Node2D
## Minérios centralizados no tile; árvores e troncos mantêm a origem na base.
@export var resource_name: String = "Pedra"
@export_enum("machado", "picareta", "enxada", "foice", "regador") var required_tool: String = "picareta"
@export_range(1, 5) var minimum_tier: int = 1
@export_range(1, 999) var resistance: int = 6
@export var reward_id: String = "pedra"
@export_range(1, 999) var reward_min: int = 2
@export_range(1, 999) var reward_max: int = 4
@export_range(0, 9999) var reward_xp: int = 5
@export var destructible: bool = true
@export_enum("Rocha", "Árvore", "Tronco") var visual_kind: int = 0
@export var ore_color: Color = Color("#92929a")
@export var custom_texture: Texture2D
@export var ore_icon_path: String = ""
@export var loot_table: Array[Resource] = []
@export_range(0.0, 3600.0) var respawn_seconds: float = 0.0
var _ore_icon: Texture2D
var _respawn_left: float = 0.0
const DROP_SCENE = preload("res://scenes/world/resources/ItemDrop.tscn")
@export var texture_scale: float = 2.0
@export_group("Alinhamento à grade")
@export var snap_to_grid: bool = true
@export var grid_tilemap: NodePath
@export var grid_size: Vector2 = Vector2(32, 32)
@export var grid_offset: Vector2 = Vector2.ZERO
@export_group("")
var _grid_snap_queued: bool = false
var _grid_snapping: bool = false

func _find_grid() -> Node2D:
	if not grid_tilemap.is_empty():
		var selected := get_node_or_null(grid_tilemap)
		if selected is TileMap or selected is TileMapLayer:
			return selected as Node2D
	var ancestor := get_parent()
	while ancestor != null:
		if ancestor is TileMap or ancestor is TileMapLayer:
			return ancestor as Node2D
		var ground := ancestor.get_node_or_null("Ground")
		if ground is TileMap or ground is TileMapLayer:
			return ground as Node2D
		ancestor = ancestor.get_parent()
	return null

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED and Engine.is_editor_hint():
		_queue_grid_snap()

func _queue_grid_snap() -> void:
	if not is_inside_tree() or not snap_to_grid or _grid_snap_queued or _grid_snapping:
		return
	_grid_snap_queued = true
	call_deferred("_snap_position_to_grid")

func _snap_position_to_grid() -> void:
	_grid_snap_queued = false
	if not is_inside_tree() or not snap_to_grid or _grid_snapping:
		return
	if Engine.is_editor_hint():
		var edited_root := get_tree().edited_scene_root
		if edited_root == null or edited_root == self or not edited_root.is_ancestor_of(self):
			return
	var grid := _find_grid()
	var target: Vector2
	if is_instance_valid(grid):
		var local_point := grid.to_local(global_position - grid_offset)
		var cell: Vector2i = grid.call("local_to_map", local_point)
		var center: Vector2 = grid.call("map_to_local", cell)
		target = grid.to_global(center) + grid_offset
	else:
		var step := Vector2(maxf(1.0, grid_size.x), maxf(1.0, grid_size.y))
		var relative := global_position - grid_offset
		target = Vector2(floorf(relative.x / step.x), floorf(relative.y / step.y)) * step + step * 0.5 + grid_offset
	if not global_position.is_equal_approx(target):
		_grid_snapping = true
		global_position = target
		_grid_snapping = false

# Persistência de árvores/tocos e minérios em registros separados.
const ORE_SAVE_KEY := "ore_maps"
const ORE_GROUP := "persistent_ore_nodes"
var _ore_map_id: String = ""
var _ore_world_id: String = ""
var _ore_key: String = ""
var _ore_load_error: bool = false
var _ore_identity_initialized: bool = false
const TREE_SAVE_KEY := "tree_maps"
var _tree_map_id: String = ""
var _tree_world_id: String = ""
var _tree_key: String = ""
var _tree_load_error: bool = false
var _hp: int = 1
var _pending: int = 0
var _broken: bool = false
var _body: StaticBody2D
var _flash: float = 0.0
const MATERIAL_NAMES := ["Cobre", "Ferro", "Ouro", "Mithril", "Diamante"]
const TOOL_NAMES := {"machado": "Machado", "picareta": "Picareta", "enxada": "Enxada", "foice": "Foice", "regador": "Regador"}

func _ready() -> void:
	_hp = maxi(1, resistance)
	if not ore_icon_path.is_empty() and ResourceLoader.exists(ore_icon_path):
		_ore_icon = load(ore_icon_path) as Texture2D
	if Engine.is_editor_hint():
		set_notify_transform(true)
		_queue_grid_snap()
		queue_redraw()
		return
	_snap_position_to_grid()
	add_to_group("tool_resources")
	_body = StaticBody2D.new()
	_body.name = "ResourceCollision"
	_body.collision_layer = 1
	_body.collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	# Colisão centralizada no mesmo ponto do sprite de minério.
	var texture: Texture2D = custom_texture if custom_texture != null else _ore_icon
	if visual_kind == 0 and texture != null:
		var dims := texture.get_size() * texture_scale
		rectangle.size = Vector2(maxf(8.0, dims.x * 0.85), maxf(8.0, dims.y * 0.75))
		shape_node.position = Vector2.ZERO
	elif visual_kind == 0:
		rectangle.size = Vector2(38, 32)
		shape_node.position = Vector2.ZERO
	else:
		rectangle.size = Vector2(30, 13)
		shape_node.position = Vector2(0, -2.5)
	shape_node.shape = rectangle
	_body.add_child(shape_node)
	add_child(_body)
	if visual_kind == 2:
		_restore_stump_state()
	elif _is_ore_resource():
		add_to_group(ORE_GROUP)
		_restore_ore_state()
	queue_redraw()

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if _broken and not _is_ore_resource() and not _is_vegetation_resource() and respawn_seconds > 0.0:
		_respawn_left -= delta
		if _respawn_left <= 0.0:
			_broken = false
			_hp = resistance
			_body.collision_layer = 1
			_body.collision_mask = 1
			add_to_group("tool_resources")
			queue_redraw()
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta)
		queue_redraw()

func contains_world_point(point: Vector2) -> bool:
	if _broken and _pending <= 0:
		return false
	var texture: Texture2D = custom_texture if custom_texture != null else _ore_icon
	if visual_kind == 0 and texture != null:
		var dims := texture.get_size() * texture_scale
		return Rect2(-dims / 2.0, dims).has_point(to_local(point))
	if visual_kind == 0:
		return Rect2(-22, -21, 44, 42).has_point(to_local(point))
	var height := 76.0 if visual_kind == 1 and not _broken else 42.0
	var width := 58.0 if visual_kind == 1 else 44.0
	if custom_texture != null and not _broken:
		height = maxf(height, custom_texture.get_height() * texture_scale)
		width = maxf(width, custom_texture.get_width() * texture_scale)
	return Rect2(Vector2(-width / 2.0, -height), Vector2(width, height + 10)).has_point(to_local(point))

func validate_tool(data: Dictionary) -> String:
	if not destructible or _broken:
		return "Recurso indestrutível!"
	var tool_name: String = TOOL_NAMES.get(required_tool, required_tool)
	if str(data.get("category", "")) != "Ferramenta" or str(data.get("subcategory", "")) != required_tool:
		return "Requer %s!" % tool_name
	if int(data.get("tier", 0)) < minimum_tier:
		return "Requer %s de %s ou superior!" % [tool_name, MATERIAL_NAMES[clampi(minimum_tier - 1, 0, 4)]]
	return ""

func has_pending_reward() -> bool:
	return _broken and _pending > 0

func _play_resource_sound(id: String) -> void:
	if Engine.is_editor_hint() or not is_inside_tree():
		return
	var sound := get_tree().get_first_node_in_group("world_sound_manager")
	if not is_instance_valid(sound):
		return
	# Deixa o impacto da ferramenta terminar antes de tocar a quebra final.
	# O callback pertence ao gerenciador do mapa, pois o recurso pode desaparecer.
	var delay: float = 0.0
	if id == "ore_break":
		delay = 0.40 # WAV da picareta: 0,36 s, incluindo variação de pitch.
	elif id in ["stump_break", "tree_crack"]:
		delay = 0.32 # WAV do machado: 0,29 s, incluindo variação de pitch.
	var playback: Callable
	if sound.has_method("play_at"):
		playback = Callable(sound, "play_at").bind(id, global_position)
	elif sound.has_method("play_sfx"):
		playback = Callable(sound, "play_sfx").bind(id)
	else:
		return
	if delay > 0.0:
		get_tree().create_timer(delay, false).timeout.connect(playback, CONNECT_ONE_SHOT)
	else:
		playback.call()

func apply_tool_hit(power: int, ui: Node) -> String:
	if _broken or not destructible:
		return "Recurso indisponível!"
	_hp = maxi(0, _hp - maxi(1, power))
	_flash = 0.12
	_spawn_fragments(4)
	queue_redraw()
	if _hp > 0:
		if visual_kind == 2:
			_write_tree_state("stump", _hp)
		elif _is_ore_resource():
			_write_ore_state(false)
		elif _is_vegetation_resource():
			_on_vegetation_state_changed()
		return "%s: %d/%d" % [resource_name, _hp, resistance]
	_broken = true
	if visual_kind == 2:
		_play_resource_sound("stump_break")
	elif _is_ore_resource():
		_play_resource_sound("ore_break")
	elif _is_vegetation_resource():
		_play_resource_sound("grass_cut" if bool(get("walk_through")) else "bush_break")
	if visual_kind == 2:
		_write_tree_state("removed", 0)
	elif _is_ore_resource():
		_write_ore_state(true)
	remove_from_group("tool_resources")
	if is_instance_valid(_body):
		_body.collision_layer = 0
		_body.collision_mask = 0
	PlayerManager.add_xp(reward_xp)
	var rewards: Dictionary = {}
	if loot_table.is_empty():
		rewards[reward_id] = randi_range(mini(reward_min, reward_max), maxi(reward_min, reward_max))
	else:
		for entry in loot_table:
			if entry == null: continue
			var id := str(entry.get("item_id"))
			var chance := float(entry.get("chance_percent"))
			if id.is_empty() or chance <= 0.0 or (chance < 100.0 and randf() * 100.0 >= chance): continue
			var low := maxi(0, int(entry.get("min_amount")))
			var high := maxi(low, int(entry.get("max_amount")))
			rewards[id] = int(rewards.get(id, 0)) + randi_range(low, high)
	var database: Dictionary = ui.get("item_db")
	var player := get_tree().get_first_node_in_group("mining_player") as Node2D
	for id in rewards:
		if not database.has(id):
			push_warning("Loot ID inválido: " + str(id))
			continue
		var count := int(rewards[id])
		for i in range(mini(count, 4)):
			var amount := 1 if i < mini(count, 4) - 1 else count - i
			var drop := DROP_SCENE.instantiate()
			get_parent().add_child(drop)
			drop.global_position = global_position
			drop.call("setup", str(id), amount, database[id], ui, player)
	_spawn_fragments(15)
	_respawn_left = respawn_seconds
	queue_redraw()
	if _is_ore_resource():
		_disable_ore()
	elif _is_vegetation_resource():
		_on_vegetation_state_changed()
	elif respawn_seconds <= 0.0:
		queue_free()
	return resource_name + " quebrado!"

func collect_reward(_ui: Node) -> String:
	return "Recolha os itens no chão."

func _spawn_fragments(count: int) -> void:
	var parent := get_parent()
	for i in range(count):
		var fragment := Polygon2D.new()
		fragment.polygon = PackedVector2Array([Vector2(-2,-2), Vector2(2,-2), Vector2(2,2), Vector2(-2,2)])
		fragment.color = ore_color if i % 3 == 0 else Color("#929096")
		parent.add_child(fragment)
		fragment.global_position = global_position + (Vector2.ZERO if visual_kind == 0 else Vector2(0,-12))
		fragment.z_index = 2
		var tween := fragment.create_tween().set_parallel(true)
		tween.tween_property(fragment, "position", fragment.position + Vector2(randf_range(-25,25), randf_range(-24,10)), 0.28)
		tween.tween_property(fragment, "modulate:a", 0.0, 0.28)
		tween.chain().tween_callback(fragment.queue_free)

func _draw() -> void:
	if _broken:
		if _pending > 0:
			draw_rect(Rect2(-10, -12, 20, 17), Color("#a67b3f"))
			draw_rect(Rect2(-10, -12, 20, 17), Color("#4b3020"), false, 2.0)
			draw_rect(Rect2(-2, -12, 4, 17), Color("#f4d088"))
		return
	var shake := Vector2(sin(_flash * 140.0) * 2.0, 0) if _flash > 0.0 else Vector2.ZERO
	draw_set_transform(shake)
	if custom_texture != null:
		var dims := custom_texture.get_size() * texture_scale
		var origin := -dims / 2.0 if visual_kind == 0 else Vector2(-dims.x / 2.0, -dims.y + 4)
		draw_texture_rect(custom_texture, Rect2(origin, dims), false)
	elif visual_kind == 1:
		draw_rect(Rect2(-7, -37, 14, 41), Color("#623c23"))
		draw_rect(Rect2(-4, -35, 5, 37), Color("#aa7242"))
		draw_colored_polygon(PackedVector2Array([Vector2(-28,-29),Vector2(-28,-52),Vector2(-17,-52),Vector2(-17,-70),Vector2(16,-70),Vector2(16,-60),Vector2(28,-60),Vector2(28,-32),Vector2(16,-22),Vector2(-16,-22)]), Color("#315a2c"))
		draw_rect(Rect2(-18,-62,31,29), Color("#538c3b"))
		draw_rect(Rect2(-10,-64,14,10), Color("#82b34b"))
	elif visual_kind == 2:
		draw_rect(Rect2(-23,-20,46,25), Color("#714329"))
		draw_rect(Rect2(-18,-20,36,5), Color("#bd8751"))
		draw_rect(Rect2(-5,-14,26,14), Color("#986034"))
	else:
		if _ore_icon != null:
			var dims := _ore_icon.get_size() * texture_scale
			draw_texture_rect(_ore_icon, Rect2(-dims / 2.0, dims), false)
		else:
			draw_set_transform(shake + Vector2(0, 15.5))
			draw_colored_polygon(PackedVector2Array([Vector2(-22,-4),Vector2(-22,-21),Vector2(-10,-34),Vector2(9,-36),Vector2(21,-23),Vector2(22,-4),Vector2(9,5),Vector2(-11,5)]), Color("#45464b"))
			draw_colored_polygon(PackedVector2Array([Vector2(-18,-6),Vector2(-18,-20),Vector2(-8,-30),Vector2(8,-32),Vector2(17,-21),Vector2(18,-6),Vector2(8,1),Vector2(-10,1)]), Color("#777980"))
			draw_colored_polygon(PackedVector2Array([Vector2(-16,-20),Vector2(-7,-29),Vector2(7,-30),Vector2(12,-25),Vector2(-8,-14)]), Color("#a0a2a5"))
			for p in [Vector2(-10,-17), Vector2(6,-24), Vector2(10,-9)]:
				draw_rect(Rect2(p, Vector2(7, 6)), ore_color)
				draw_rect(Rect2(p, Vector2(7, 2)), ore_color.lightened(0.35))
	draw_set_transform(Vector2.ZERO)
	if not Engine.is_editor_hint() and _hp < resistance:
		var top := -82.0 if visual_kind == 1 else (-29.0 if visual_kind == 0 else -46.0)
		var texture: Texture2D = custom_texture if custom_texture != null else _ore_icon
		if visual_kind == 0 and texture != null:
			top = -texture.get_height() * texture_scale / 2.0 - 8.0
		draw_rect(Rect2(-22, top, 44, 6), Color("#32231b"))
		draw_rect(Rect2(-20, top + 1, 40.0 * float(_hp) / float(maxi(1, resistance)), 4), Color("#e9b64d"))
	if _flash > 0.0:
		draw_circle(Vector2.ZERO if visual_kind == 0 else Vector2(0,-15), 7.0, Color(1, 0.9, 0.6, _flash * 4.0))


# A chave do toco gerado é a mesma da árvore original, e não seu nome temporário.
func _init_tree_identity() -> void:
	if Engine.is_editor_hint() or not _tree_key.is_empty():
		return
	_tree_world_id = str(Saves.current.get("id", ""))
	if has_meta("tree_origin_key"):
		_tree_key = str(get_meta("tree_origin_key"))
		_tree_map_id = str(get_meta("tree_origin_map"))
		_tree_world_id = str(get_meta("tree_origin_world"))
		return
	var ancestor: Node = get_parent()
	while ancestor != null:
		if ancestor.has_node("Ground") and ancestor.scene_file_path.begins_with("res://"):
			_tree_map_id = ancestor.scene_file_path
			_tree_key = str(ancestor.get_path_to(self)) + "|" + scene_file_path
			return
		ancestor = ancestor.get_parent()

func tree_persistence_available() -> bool:
	return not _tree_load_error and not _tree_key.is_empty() and not _tree_world_id.is_empty() and _tree_world_id == str(Saves.current.get("id", "")) and _tree_map_id.begins_with("res://")

func _read_tree_state() -> Dictionary:
	_init_tree_identity()
	if not tree_persistence_available():
		return {}
	var maps: Variant = Saves.current.get(TREE_SAVE_KEY, {})
	if not maps is Dictionary:
		_tree_load_error = true
		return {}
	var records: Variant = maps.get(_tree_map_id, {})
	if not records is Dictionary:
		_tree_load_error = true
		return {}
	if not records.has(_tree_key):
		return {}
	var record: Variant = records[_tree_key]
	if not record is Dictionary:
		_tree_load_error = true
		return {}
	var state: String = str(record.get("state", ""))
	var hp: Variant = record.get("hp")
	if state not in ["standing", "stump", "removed"] or not (hp is int or hp is float) or not is_finite(float(hp)) or float(hp) < 0.0 or float(hp) > 999.0 or (state != "removed" and float(hp) < 1.0):
		_tree_load_error = true
		return {}
	return record

func _write_tree_state(state: String, hp: int, fruit_ready: bool = true) -> void:
	_init_tree_identity()
	if not tree_persistence_available():
		return
	var raw: Variant = Saves.current.get(TREE_SAVE_KEY, {})
	if not raw is Dictionary:
		_tree_load_error = true
		return
	var maps: Dictionary = raw
	var raw_records: Variant = maps.get(_tree_map_id, {})
	if not raw_records is Dictionary:
		_tree_load_error = true
		return
	var records: Dictionary = raw_records
	records[_tree_key] = {"state": state, "hp": hp, "fruit_ready": fruit_ready, "fruit_day_serial": maxi(0, int(Saves.current.get("tree_day_serial", 0)))}
	maps[_tree_map_id] = records
	Saves.current[TREE_SAVE_KEY] = maps

func _disable_restored_tree() -> void:
	_broken = true
	hide()
	set_process(false)
	if is_in_group("tool_resources"):
		remove_from_group("tool_resources")
	if is_instance_valid(_body):
		_body.collision_layer = 0
		_body.collision_mask = 0

func _restore_stump_state() -> void:
	var record: Dictionary = _read_tree_state()
	if record.is_empty():
		return
	if str(record["state"]) == "removed":
		_disable_restored_tree()
		queue_free()
	elif str(record["state"]) == "stump":
		_hp = clampi(int(record["hp"]), 1, resistance)

func _spawn_persistent_stump(scene: PackedScene, restoring: bool) -> void:
	if scene == null:
		if not restoring:
			_write_tree_state("removed", 0)
		return
	var stump: Node2D = scene.instantiate() as Node2D
	if stump == null:
		return
	stump.position = position
	stump.set_meta("tree_origin_key", _tree_key)
	stump.set_meta("tree_origin_map", _tree_map_id)
	stump.set_meta("tree_origin_world", _tree_world_id)
	if not restoring:
		_write_tree_state("stump", maxi(1, int(stump.get("resistance"))))
	get_parent().add_child(stump)

func _restore_cut_tree(scene: PackedScene) -> void:
	# Chamado fora do _ready: o pai já terminou de adicionar seus filhos.
	if not is_inside_tree():
		return
	_spawn_persistent_stump(scene, true)
	queue_free()


# Minérios: manter o nó original após a quebra, sem renderização, colisão ou alvo.
# Isso preserva a identidade para o futuro sistema de regeneração por dias.
func _is_ore_resource() -> bool:
	return visual_kind == 0 and required_tool == "picareta"

func _init_ore_identity() -> void:
	if Engine.is_editor_hint() or _ore_identity_initialized:
		return
	_ore_identity_initialized = true
	_ore_world_id = str(Saves.current.get("id", ""))
	var ancestor: Node = get_parent()
	while ancestor != null:
		if ancestor.has_node("Ground") and ancestor.scene_file_path.begins_with("res://"):
			_ore_map_id = ancestor.scene_file_path
			_ore_key = str(ancestor.get_path_to(self)) + "|" + scene_file_path
			return
		ancestor = ancestor.get_parent()

func ore_persistence_available() -> bool:
	return _is_ore_resource() and not _ore_load_error and not _ore_key.is_empty() and not _ore_world_id.is_empty() and _ore_world_id == str(Saves.current.get("id", "")) and _ore_map_id.begins_with("res://")

func _read_ore_state() -> Dictionary:
	_init_ore_identity()
	if not ore_persistence_available():
		return {}
	var maps: Variant = Saves.current.get(ORE_SAVE_KEY, {})
	if not maps is Dictionary:
		_ore_load_error = true
		return {}
	var records: Variant = maps.get(_ore_map_id, {})
	if not records is Dictionary:
		_ore_load_error = true
		return {}
	if not records.has(_ore_key):
		return {}
	var record: Variant = records[_ore_key]
	if not record is Dictionary:
		_ore_load_error = true
		return {}
	var broken: Variant = record.get("broken")
	var hp: Variant = record.get("hp")
	if not broken is bool or not (hp is int or hp is float):
		_ore_load_error = true
		return {}
	if not is_finite(float(hp)) or float(hp) != floorf(float(hp)) or float(hp) < 0.0 or float(hp) > 999.0 or (bool(broken) != (int(hp) == 0)):
		_ore_load_error = true
		return {}
	return record

func _write_ore_state(broken: bool) -> void:
	_init_ore_identity()
	if not ore_persistence_available():
		return
	var raw: Variant = Saves.current.get(ORE_SAVE_KEY, {})
	if not raw is Dictionary:
		_ore_load_error = true
		return
	var maps: Dictionary = raw
	var raw_records: Variant = maps.get(_ore_map_id, {})
	if not raw_records is Dictionary:
		_ore_load_error = true
		return
	var records: Dictionary = raw_records
	records[_ore_key] = {"broken": broken, "hp": 0 if broken else _hp}
	maps[_ore_map_id] = records
	Saves.current[ORE_SAVE_KEY] = maps

func _disable_ore() -> void:
	_broken = true
	_hp = 0
	hide()
	if is_in_group("tool_resources"):
		remove_from_group("tool_resources")
	if is_instance_valid(_body):
		_body.collision_layer = 0
		_body.collision_mask = 0
	set_process(false)
	queue_redraw()

func _restore_ore_state() -> void:
	var record: Dictionary = _read_ore_state()
	if record.is_empty():
		return
	# Não chamar apply_tool_hit durante o carregamento: sem loot, partículas ou XP.
	if bool(record["broken"]):
		_disable_ore()
	else:
		_hp = clampi(int(record["hp"]), 1, resistance)


# Hooks exclusivos de BushResource. Árvores e minérios não mudam de comportamento.
func _is_vegetation_resource() -> bool:
	return false

func _on_vegetation_state_changed() -> void:
	pass
