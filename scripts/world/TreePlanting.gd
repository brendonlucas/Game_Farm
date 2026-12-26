extends Node2D
## Mudas plantadas pelo jogador; não regenera recursos naturais.
const SEEDS := {
	"semente_arvore": {"days": 7, "scene": "OakTree"},
	"semente_pinheiro": {"days": 10, "scene": "PineTree"},
	"semente_coqueiro": {"days": 10, "scene": "PalmTree"}
}
const SCENE_DIR := "res://scenes/world/resources/trees/"
const SAVE_KEY := "planted_tree_maps"
var farm: Node2D
var world: Node2D
var records: Dictionary = {}
var visuals: Dictionary = {}
var next_id: int = 1
var world_id: String = ""
var map_id: String = ""
var load_error: bool = false

func setup(owner_farm: Node2D) -> void:
	farm = owner_farm
	var ground: Node2D = farm.get("ground") as Node2D
	world = ground.get_parent() as Node2D
	world_id = str(Saves.current.get("id", ""))
	map_id = world.scene_file_path
	_restore()

func _saved_world() -> bool:
	return not world_id.is_empty() and world_id == str(Saves.current.get("id", "")) and map_id.begins_with("res://")

func _cell(record: Dictionary) -> Vector2i:
	return Vector2i(int(record["x"]), int(record["y"]))

func _position(cell: Vector2i) -> Vector2:
	var ground: Node2D = farm.get("ground")
	return ground.to_global(ground.call("map_to_local", cell))

func _young_id(cell: Vector2i) -> String:
	for id in records:
		var r: Dictionary = records[id]
		if not bool(r["grown"]) and _cell(r) == cell:
			return str(id)
	return ""

func has_sapling(cell: Vector2i) -> bool:
	return not _young_id(cell).is_empty()

func rejection(cell: Vector2i, seed: String) -> String:
	if not SEEDS.has(seed):
		return "Semente inválida!"
	if load_error or next_id >= 2147483647 or (not world_id.is_empty() and not _saved_world()):
		return "Save de árvores indisponível!"
	if not bool(farm.call("_is_plantable_ground", cell)) or bool(farm.call("is_water_source", cell)):
		return "Plante em terreno livre!"
	var soil: Dictionary = farm.get("soil")
	if soil.has(cell):
		return "Use terra sem arar!"
	if has_sapling(cell) or bool(farm.call("_occupied", cell)):
		return "Terreno ocupado!"
	var player: Node2D = get_tree().get_first_node_in_group("mining_player") as Node2D
	if is_instance_valid(player) and farm.call("cell_at", player.to_global(Vector2(0,24.76))) == cell:
		return "Terreno ocupado pelo jogador!"
	return ""

func plant(cell: Vector2i, seed: String) -> void:
	var id: String = str(next_id)
	next_id += 1
	records[id] = {"x": cell.x, "y": cell.y, "seed": seed, "age": 0, "grown": false}
	_show_young(id)
	_commit()

func _scene(record: Dictionary) -> PackedScene:
	return load(SCENE_DIR + str(SEEDS[str(record["seed"])]["scene"]) + ".tscn") as PackedScene

func _node_name(id: String) -> String:
	return "PlayerPlantedTree_" + id

func _show_young(id: String) -> void:
	var r: Dictionary = records[id]
	if visuals.has(id) and is_instance_valid(visuals[id]):
		visuals[id].queue_free()
	# Arte provisória: usa a mesma copa/base da árvore adulta, sem alterar PNGs.
	var prototype: Node2D = _scene(r).instantiate() as Node2D
	var base: Texture2D = prototype.get("base_texture")
	var upper: Texture2D = prototype.get("upper_texture")
	var days: int = int(SEEDS[str(r["seed"])]["days"])
	var age: int = int(r["age"])
	var size_factor: float = 0.16 if age < ceili(days / 3.0) else (0.32 if age < ceili(days * 2.0 / 3.0) else 0.55)
	var anchor := Node2D.new()
	anchor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var scale_factor: float = float(prototype.get("texture_scale")) * size_factor
	for value in [base, upper]:
		var texture: Texture2D = value as Texture2D
		if texture == null:
			continue
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.centered = false
		sprite.scale = Vector2.ONE * scale_factor
		sprite.position = Vector2(-texture.get_width() * scale_factor * 0.5, -texture.get_height() * scale_factor + 2.0)
		anchor.add_child(sprite)
	prototype.free()
	world.add_child(anchor)
	anchor.global_position = _position(_cell(r))
	visuals[id] = anchor

func _spawn_adult(id: String) -> void:
	var r: Dictionary = records[id]
	var scene: PackedScene = _scene(r)
	if world.has_node(_node_name(id)):
		return
	# Nome estável: ResourceNode guarda dano, toco e remoção com esta identidade.
	var key: String = _node_name(id) + "|" + scene.resource_path
	if _saved_world():
		var maps: Variant = Saves.current.get("tree_maps", {})
		if maps is Dictionary:
			var map_records: Variant = maps.get(map_id, {})
			if map_records is Dictionary:
				var state: Variant = map_records.get(key, {})
				if state is Dictionary and str(state.get("state", "")) == "removed":
					return
	var tree: Node2D = scene.instantiate() as Node2D
	tree.name = _node_name(id)
	tree.position = world.to_local(_position(_cell(r)))
	# Não usar respawn antigo por segundos.
	tree.set("respawn_seconds", 0.0)
	world.add_child(tree)

func _mature(id: String) -> bool:
	var r: Dictionary = records[id]
	var cell: Vector2i = _cell(r)
	if bool(farm.call("_occupied", cell)):
		return false
	var player: Node2D = get_tree().get_first_node_in_group("mining_player") as Node2D
	if is_instance_valid(player) and farm.call("cell_at", player.to_global(Vector2(0,24.76))) == cell:
		return false
	r["grown"] = true
	if visuals.has(id) and is_instance_valid(visuals[id]):
		visuals[id].queue_free()
	visuals.erase(id)
	_spawn_adult(id)
	return true

func advance_day() -> int:
	return _grow(false)

func debug_mature() -> int:
	if not OS.is_debug_build():
		return 0
	return _grow(true)

func _grow(force: bool) -> int:
	var count: int = 0
	for id in records:
		var r: Dictionary = records[id]
		if bool(r["grown"]):
			continue
		var days: int = int(SEEDS[str(r["seed"])]["days"])
		r["age"] = days if force else mini(days, int(r["age"]) + 1)
		if int(r["age"]) >= days and _mature(str(id)):
			count += 1
		else:
			_show_young(str(id))
	_commit()
	return count

func remove_young(cell: Vector2i) -> bool:
	var id: String = _young_id(cell)
	if id.is_empty():
		return false
	if visuals.has(id) and is_instance_valid(visuals[id]):
		visuals[id].queue_free()
	visuals.erase(id)
	records.erase(id)
	_commit()
	return true

func young_count() -> int:
	var count: int = 0
	for r in records.values():
		if not bool(r["grown"]):
			count += 1
	return count

func _commit() -> void:
	if load_error or not _saved_world():
		return
	var raw: Variant = Saves.current.get(SAVE_KEY, {})
	if not raw is Dictionary:
		load_error = true
		return
	raw[map_id] = {"version": 1, "next_id": next_id, "records": records.duplicate(true)}
	Saves.current[SAVE_KEY] = raw

func _integer(value: Variant, low: int, high: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floor(float(value)) and float(value) >= low and float(value) <= high

func _restore() -> void:
	if not _saved_world():
		return
	var raw: Variant = Saves.current.get(SAVE_KEY, {})
	if not raw is Dictionary:
		load_error = true
		return
	if not raw.has(map_id):
		return
	var data: Variant = raw[map_id]
	if not data is Dictionary or int(data.get("version", 0)) != 1 or not data.get("records") is Dictionary or not _integer(data.get("next_id"), 1, 2147483647):
		load_error = true
		return
	var loaded: Dictionary = data["records"]
	var young_cells: Dictionary = {}
	for id in loaded:
		var r: Variant = loaded[id]
		if not str(id).is_valid_int() or int(id) < 1 or int(id) >= int(data["next_id"]) or not r is Dictionary:
			load_error = true
			return
		var seed: String = str(r.get("seed", ""))
		if not SEEDS.has(seed) or not _integer(r.get("x"), -2147483648, 2147483647) or not _integer(r.get("y"), -2147483648, 2147483647) or not _integer(r.get("age"), 0, int(SEEDS[seed]["days"])) or not r.get("grown") is bool:
			load_error = true
			return
		if not bool(r["grown"]):
			var cell: Vector2i = _cell(r)
			if young_cells.has(cell) or not bool(farm.call("_is_plantable_ground", cell)):
				load_error = true
				return
			young_cells[cell] = true
	records = loaded.duplicate(true)
	next_id = int(data["next_id"])
	for id in records:
		if bool(records[id]["grown"]):
			_spawn_adult(str(id))
		else:
			_show_young(str(id))

func _exit_tree() -> void:
	for visual in visuals.values():
		if is_instance_valid(visual) and not visual.is_queued_for_deletion():
			visual.queue_free()
