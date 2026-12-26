extends Node2D
## Camada de solo sobre o Ground. Coordenadas e dimensões seguem o TileMap.
const ATLAS: Texture2D = preload("res://assets/world/farming/soil_atlas.png")
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
var ground: Node2D
var allowed_atlas: Array[Vector2i] = [Vector2i(1, 9)]
var allow_any_ground_tile: bool = true
var soil: Dictionary = {}
var fertilized: Dictionary = {}
var preview: Array[Vector2i] = []
var preview_action: String = ""
var preview_valid: Dictionary = {}
var preview_node: Node2D
const PREVIEW_REFRESH_MS := 83
var _preview_next_ms := 0
var _preview_seed := ""
var _preview_available := true
var _preview_water_limit := -1
const DROP_SCENE = preload("res://scenes/world/resources/ItemDrop.tscn")
const SEASON_RULES = preload("res://scripts/world/SeasonRules.gd")
const CROPS := {
	"semente_tomate": {"id": "tomate", "days": 11, "regrow": 4, "scythe": false, "xp": 8},
	"semente_cenoura": {"id": "cenoura", "days": 6, "regrow": 0, "scythe": false, "xp": 5},
	"semente_trigo": {"id": "trigo", "days": 4, "regrow": 0, "scythe": true, "xp": 4},
	"semente_batata": {"id": "batata", "days": 6, "regrow": 0, "scythe": false, "xp": 6, "stages": 5, "yield_min": 1, "yield_max": 3, "visual_reference": 330.0},
	"semente_cebola": {"id": "cebola", "days": 5, "regrow": 0, "scythe": false, "xp": 5, "stages": 5, "visual_reference": 330.0},
	"semente_beterraba": {"id": "beterraba", "days": 6, "regrow": 0, "scythe": false, "xp": 6, "stages": 5, "visual_reference": 400.0},
	"semente_repolho": {"id": "repolho", "days": 9, "regrow": 0, "scythe": false, "xp": 9, "stages": 5, "visual_reference": 310.0},
	"semente_alface": {"id": "alface", "days": 5, "regrow": 0, "scythe": false, "xp": 4, "stages": 5, "visual_reference": 315.0},
	"semente_alho": {"id": "alho", "days": 4, "regrow": 0, "scythe": false, "xp": 4, "stages": 5, "visual_reference": 310.0},
	"semente_abobora": {"id": "abobora", "days": 13, "regrow": 0, "scythe": false, "xp": 15, "stages": 5, "visual_reference": 335.0},
	"semente_pimenta": {"id": "pimenta", "days": 5, "regrow": 3, "scythe": false, "xp": 5, "stages": 5, "yield_min": 1, "yield_max": 2, "visual_reference": 285.0},
	"semente_berinjela": {"id": "berinjela", "days": 5, "regrow": 5, "scythe": false, "xp": 6, "stages": 5, "visual_reference": 305.0},
	"semente_milho": {"id": "milho", "days": 14, "regrow": 4, "scythe": false, "xp": 10, "stages": 5, "yield_min": 1, "yield_max": 2, "visual_reference": 220.0},
	"semente_feijao": {"id": "feijao", "days": 10, "regrow": 3, "scythe": false, "xp": 8, "stages": 5, "yield_min": 1, "yield_max": 3, "visual_reference": 200.0, "trellis": true},
	"semente_cana_de_acucar": {"id": "cana_de_acucar", "days": 10, "regrow": 4, "scythe": true, "xp": 9, "stages": 5, "yield_min": 1, "yield_max": 3, "visual_reference": 200.0},
	"semente_lirio_branco": {"id": "lirio_branco", "days": 6, "regrow": 0, "scythe": false, "xp": 6, "visual_reference": 32.0},
	"semente_flores_campo": {"id": "flores_campo", "days": 4, "regrow": 0, "scythe": false, "xp": 4, "visual_reference": 32.0},
	"semente_uvas": {"id": "uvas", "days": 9, "regrow": 4, "scythe": false, "xp": 9, "visual_reference": 32.0},
	"semente_algodao": {"id": "algodao", "days": 7, "regrow": 0, "scythe": false, "xp": 7, "visual_reference": 32.0},
	"semente_morango": {"id": "morango", "days": 7, "regrow": 4, "scythe": false, "xp": 7, "visual_reference": 32.0},
	"semente_grao_cafe": {"id": "grao_cafe", "days": 9, "regrow": 4, "scythe": false, "xp": 9, "visual_reference": 32.0},
	"semente_folha_cha": {"id": "folha_cha", "days": 6, "regrow": 4, "scythe": false, "xp": 6, "visual_reference": 32.0},
	"semente_arroz": {"id": "arroz", "days": 6, "regrow": 0, "scythe": true, "xp": 6, "visual_reference": 32.0}
}
const TREE_PLANTING = preload("res://scripts/world/TreePlanting.gd")
var tree_planting: Node2D
const CROP_PATH := "res://assets/world/farming/crops/"
var crops: Dictionary = {}
var crop_sprites: Dictionary = {}
var crop_trellises: Dictionary = {}
var crop_textures: Dictionary = {}
var crop_layer: Node2D
var test_day: int = 1
var crop_clock: float = 0.0
# Mesmo save JSON do inventário/calendário; chave por cena, coordenadas locais do Ground.
const FARM_SAVE_KEY := "farm_maps"
const FARM_SAVE_VERSION := 1
var _farm_world_id: String = ""
var _farm_map_id: String = ""
var _farm_load_error: String = ""


func setup(map: Node2D, allowed: Array[Vector2i], allow_any: bool = true) -> void:
	ground = map
	allowed_atlas = allowed.duplicate()
	allow_any_ground_tile = allow_any
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Filho do Ground, herda a escala do mapa.
	z_index = 0
	preview_node = Node2D.new()
	preview_node.z_index = 3
	preview_node.z_as_relative = false
	add_child(preview_node)
	preview_node.draw.connect(_draw_preview)
	# Camada independente do chão, para compartilhar a ordenação Y com o jogador.
	crop_layer = Node2D.new()
	crop_layer.name = "FarmCropVisuals"
	crop_layer.y_sort_enabled = true
	crop_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ground.get_parent().add_child(crop_layer)
	crop_layer.global_transform = ground.global_transform
	_farm_world_id = str(Saves.current.get("id", ""))
	_farm_map_id = ground.get_parent().scene_file_path
	_restore_farm_snapshot()
	tree_planting = TREE_PLANTING.new()
	tree_planting.name = "TreePlanting"
	add_child(tree_planting)
	tree_planting.call("setup", self)
	# Ao entrar em um mapa durante chuva, inclusive ao carregar um save.
	if _rain_active():
		water_all_from_rain()

func cell_at(world_point: Vector2) -> Vector2i:
	return ground.call("local_to_map", ground.to_local(world_point))

func _atlas_at(layer: Node2D, cell: Vector2i) -> Vector2i:
	if layer is TileMap:
		return layer.get_cell_atlas_coords(0, cell)
	if layer is TileMapLayer:
		return layer.get_cell_atlas_coords(cell)
	return Vector2i(-1, -1)

func _source_at(layer: Node2D, cell: Vector2i) -> int:
	if layer is TileMap:
		return layer.get_cell_source_id(0, cell)
	if layer is TileMapLayer:
		return layer.get_cell_source_id(cell)
	return -1

func _is_plantable_ground(cell: Vector2i) -> bool:
	var atlas: Vector2i = _atlas_at(ground, cell)
	if atlas == Vector2i(-1, -1):
		return false
	if allow_any_ground_tile:
		return _source_at(ground, cell) != -1
	return atlas in allowed_atlas

# Indexação local à consulta de uma área; não persiste entre confirmações.
func resource_cells_for_area(area: Rect2i) -> Dictionary:
	var result := {}
	for resource in get_tree().get_nodes_in_group("tool_resources"):
		if is_instance_valid(resource) and resource is Node2D and not resource.is_queued_for_deletion():
			var resource_cell := cell_at(resource.global_position)
			if area.has_point(resource_cell): result[resource_cell] = true
	return result

func _occupied(cell: Vector2i, ignore_building: String = "", resource_cells: Variant = null) -> bool:
	# Bloqueia também pisos e tochas, que não possuem colisão física.
	for placed in get_tree().get_nodes_in_group("placed_object_manager"):
		if placed.get("ground") == ground and bool(placed.call("occupies_cell", cell, ignore_building)):
			return true
	if resource_cells is Dictionary:
		if resource_cells.has(cell): return true
	else:
		for resource in get_tree().get_nodes_in_group("tool_resources"):
			if is_instance_valid(resource) and resource is Node2D and not resource.is_queued_for_deletion():
				if cell_at(resource.global_position) == cell:
					return true
	var center: Vector2 = ground.call("map_to_local", cell)
	var world_center: Vector2 = ground.to_global(center)
	for name in ["Objects", "Builds", "Above"]:
		var layer: Node2D = ground.get_parent().get_node_or_null(name) as Node2D
		if not is_instance_valid(layer):
			continue
		if not (layer is TileMap or layer is TileMapLayer):
			continue
		if layer is TileMap and layer.tile_set == null:
			continue
		if layer is TileMapLayer and layer.tile_set == null:
			continue
		var other: Vector2i = layer.call("local_to_map", layer.to_local(world_center))
		if _atlas_at(layer, other) != Vector2i(-1, -1):
			return true
	# Também respeita as colisões físicas de construções.
	var query := PhysicsPointQueryParameters2D.new()
	query.position = world_center
	query.collide_with_bodies = true
	query.collide_with_areas = false
	for hit in get_world_2d().direct_space_state.intersect_point(query, 8):
		var collider: Object = hit.get("collider")
		if collider is StaticBody2D and not collider.has_meta("farm_trellis"):
			if not ignore_building.is_empty() and str(collider.get_meta("building_id", "")) == ignore_building: continue
			return true
	return false

func valid(cell: Vector2i, action: String) -> bool:
	match action:
		"enxada":
			return not soil.has(cell) and _is_plantable_ground(cell) and not _occupied(cell) and not has_sapling(cell)
		"regador":
			return soil.has(cell) and not bool(soil[cell]) and not is_water_source(cell) and not _occupied(cell)
		"picareta":
			return soil.has(cell) and not crops.has(cell) and not _occupied(cell)
		"fertilizante":
			return fertilizer_rejection(cell).is_empty()
	return false

func is_water_source(cell: Vector2i) -> bool:
	if not is_instance_valid(ground): return false
	var layer: Node2D = ground.get_parent().get_node_or_null("Water") as Node2D
	if not (layer is TileMap or layer is TileMapLayer): return false
	if layer.get("tile_set") == null: return false
	var center: Vector2 = ground.call("map_to_local", cell)
	var water_cell: Vector2i = layer.call("local_to_map", layer.to_local(ground.to_global(center)))
	if layer is TileMap:
		for layer_index in range(layer.get_layers_count()):
			if layer.get_cell_source_id(layer_index, water_cell) != -1:
				return true
		return false
	return _source_at(layer, water_cell) != -1

func apply_cells(cells: Array[Vector2i], action: String, energy: int, water_limit: int = -1) -> int:
	var accepted: Array[Vector2i] = []
	for cell in cells:
		if valid(cell, action) and (action != "regador" or water_limit < 0 or accepted.size() < water_limit):
			accepted.append(cell)
	if accepted.is_empty():
		return 0
	if not PlayerManager.spend("energy", energy):
		return -1
	for cell in accepted:
		match action:
			"enxada": soil[cell] = _rain_active()
			"regador": soil[cell] = true
			"picareta":
				soil.erase(cell)
				fertilized.erase(cell)
		_particles(cell, action)
	queue_redraw()
	commit_farm_snapshot()
	return accepted.size()

func set_preview(cells: Array[Vector2i], action: String, seed_id: String = "", seed_available: bool = true, water_limit: int = -1) -> void:
	var now := Time.get_ticks_msec()
	var changed := preview != cells or preview_action != action or _preview_seed != seed_id or _preview_available != seed_available or _preview_water_limit != water_limit
	# Apenas a prévia é limitada; valid()/apply_cells() continuam imediatos.
	if not changed and preview_valid.size() == cells.size() and (cells.is_empty() or now < _preview_next_ms): return
	_preview_next_ms = now + PREVIEW_REFRESH_MS
	_preview_seed = seed_id
	_preview_available = seed_available
	_preview_water_limit = water_limit
	preview = cells.duplicate()
	preview_action = action
	var old_valid := preview_valid.duplicate()
	preview_valid.clear()
	var water_left: int = water_limit
	for cell in preview:
		if action == "fertilizante":
			preview_valid[cell] = seed_available and valid(cell, action)
		elif action == "plantio":
			preview_valid[cell] = seed_available and can_plant(cell, seed_id)
		elif action == "reabastecer":
			preview_valid[cell] = is_water_source(cell) and seed_available
		elif action == "regador" and water_limit >= 0:
			var allowed: bool = water_left > 0 and valid(cell, action)
			preview_valid[cell] = allowed
			if allowed: water_left -= 1
		else:
			preview_valid[cell] = valid(cell, action)
	if is_instance_valid(preview_node) and (changed or old_valid != preview_valid):
		preview_node.queue_redraw()

func _cell_rect(cell: Vector2i) -> Rect2:
	var center: Vector2 = ground.call("map_to_local", cell)
	var right: Vector2 = ground.call("map_to_local", cell + Vector2i.RIGHT)
	var down: Vector2 = ground.call("map_to_local", cell + Vector2i.DOWN)
	var dims := Vector2(center.distance_to(right), center.distance_to(down))
	return Rect2(center - dims * 0.5, dims)

func _draw() -> void:
	if not is_instance_valid(ground):
		return
	for key in soil:
		var cell: Vector2i = key
		var mask: int = 0
		for i in range(4):
			if soil.has(cell + SIDES[i]):
				mask |= 1 << i
		var row: int = floori(float(mask) / 4.0) + (4 if bool(soil[cell]) else 0)
		var region := Rect2(Vector2(mask % 4 * 32, row * 32), Vector2(32, 32))
		draw_texture_rect_region(ATLAS, _cell_rect(cell), region)
		if fertilized.has(cell):
			var rect := _cell_rect(cell)
			var dots: Array[Vector2] = [Vector2(0.21, 0.29), Vector2(0.70, 0.24), Vector2(0.32, 0.74), Vector2(0.78, 0.67), Vector2(0.53, 0.46)]
			for pos in dots:
				var dot: Vector2 = rect.position + rect.size * pos
				draw_rect(Rect2(dot, Vector2(1.5, 1.5)), Color("#4c482b"))
				draw_rect(Rect2(dot, Vector2(0.8, 0.8)), Color("#aebd66"))

func _draw_preview() -> void:
	for cell in preview:
		var color: Color = Color(0.35, 0.95, 0.20, 0.9) if bool(preview_valid.get(cell, false)) else Color(1.0, 0.25, 0.2, 0.85)
		var rect: Rect2 = _cell_rect(cell).grow(-0.7)
		preview_node.draw_rect(rect, Color(color.r, color.g, color.b, 0.12))
		preview_node.draw_rect(rect, color, false, 0.8)

func _particles(cell: Vector2i, action: String) -> void:
	var center: Vector2 = ground.call("map_to_local", cell)
	for i in range(5):
		var p := Polygon2D.new()
		p.polygon = PackedVector2Array([Vector2(-0.7,-0.7), Vector2(0.7,-0.7), Vector2(0.7,0.7), Vector2(-0.7,0.7)])
		p.color = Color("#83c9ee") if action == "regador" else (Color("#72a542") if action == "colheita" else Color("#a36c38"))
		p.z_index = 2
		p.z_as_relative = false
		add_child(p)
		p.position = center + Vector2(randf_range(-3,3), randf_range(-3,3))
		var tween := p.create_tween().set_parallel(true)
		tween.tween_property(p, "position", p.position + Vector2(randf_range(-8,8), randf_range(-10,3)), 0.25)
		tween.tween_property(p, "modulate:a", 0.0, 0.25)
		tween.chain().tween_callback(p.queue_free)


func _exit_tree() -> void:
	if is_instance_valid(crop_layer) and not crop_layer.is_queued_for_deletion():
		crop_layer.queue_free()

func fertilizer_rejection(cell: Vector2i) -> String:
	if not _farm_load_error.is_empty(): return _farm_load_error
	if not _farm_world_id.is_empty() and not persistence_status().is_empty(): return persistence_status()
	if not soil.has(cell): return "Prepare o solo com a enxada!"
	if fertilized.has(cell): return "Este solo já está adubado!"
	if _occupied(cell): return "Terreno ocupado!"
	if crops.has(cell):
		var crop: Dictionary = crops[cell]
		if bool(crop.get("dead", false)): return "A planta está seca!"
		if _crop_mature(crop): return "A planta já está pronta para colher!"
	return ""

func apply_fertilizer(cell: Vector2i) -> bool:
	if not fertilizer_rejection(cell).is_empty(): return false
	fertilized[cell] = true
	_particles(cell, "colheita")
	_play_farming_sound("crop_plant", cell)
	queue_redraw()
	commit_farm_snapshot()
	return true

# Um bônus por aplicação, somente num dia de crescimento válido e regado.
func _fertilized_growth(cell: Vector2i, age: int, goal: int) -> int:
	var step: int = 1
	if fertilized.has(cell) and age + 1 < goal:
		step = 2
		fertilized.erase(cell)
	return mini(goal, age + step)

func supports_seed(seed_id: String) -> bool:
	return CROPS.has(seed_id) or TREE_PLANTING.SEEDS.has(seed_id)

func _season_index() -> int:
	var clock: Node = get_tree().get_first_node_in_group("world_time_system")
	return int(clock.get("season_index")) if is_instance_valid(clock) else 0

func _debug_season_flag(flag: String) -> bool:
	var clock: Node = get_tree().get_first_node_in_group("world_time_system")
	return OS.is_debug_build() and is_instance_valid(clock) and bool(clock.get(flag))

func _season_allows(seed_id: String, season: int) -> bool:
	return _debug_season_flag("debug_ignore_seasons") or SEASON_RULES.allows(seed_id, season)

func plant_rejection(cell: Vector2i, seed_id: String) -> String:
	if TREE_PLANTING.SEEDS.has(seed_id):
		return str(tree_planting.call("rejection", cell, seed_id)) if is_instance_valid(tree_planting) else "Sistema de mudas indisponível!"
	if not supports_seed(seed_id):
		return "Semente ainda não disponível para cultivo!"
	if not _season_allows(seed_id, _season_index()):
		return "Estação inválida! Cultivo: " + SEASON_RULES.seed_season_text(seed_id)
	if not soil.has(cell):
		return "Prepare o solo com a enxada!"
	if crops.has(cell):
		return "Já existe uma plantação aqui!"
	if _occupied(cell):
		return "Terreno ocupado!"
	return ""

func can_plant(cell: Vector2i, seed_id: String) -> bool:
	return plant_rejection(cell, seed_id).is_empty()

func plant(cell: Vector2i, seed_id: String) -> void:
	if TREE_PLANTING.SEEDS.has(seed_id):
		tree_planting.call("plant", cell, seed_id)
		_play_farming_sound("tree_plant", cell)
		_particles(cell, "enxada")
		return
	crops[cell] = {"seed": seed_id, "age": 0, "regrowing": false, "dead": false}
	_update_crop_sprite(cell)
	_play_farming_sound("crop_plant", cell)
	_particles(cell, "enxada")
	commit_farm_snapshot()

func _crop_stage(state: Dictionary) -> int:
	var data: Dictionary = CROPS[str(state["seed"])]
	var age: int = int(state["age"])
	if bool(state["regrowing"]):
		if int(data.get("stages", 4)) == 5:
			var regrow_days: int = int(data["regrow"])
			if age >= regrow_days:
				return 5
			return 4 if age >= ceili(float(regrow_days) * 0.6) else 6
		return 4 if age >= int(data["regrow"]) else (3 if age >= 3 else 5)
	var days: int = int(data["days"])
	if int(data.get("stages", 4)) == 5:
		return mini(5, floori(float(age) * 5.0 / float(days))) if age == 0 or age >= days else clampi(1 + floori(float(age - 1) * 4.0 / float(days - 1)), 1, 4)
	if age >= days:
		return 4
	if age == 0:
		return 0
	if age >= ceili(float(days) * 0.75):
		return 3
	if age >= ceili(float(days) * 0.5):
		return 2
	return 1

func _crop_mature(state: Dictionary) -> bool:
	var data: Dictionary = CROPS[str(state["seed"])]
	var goal: int = int(data["regrow"]) if bool(state["regrowing"]) else int(data["days"])
	return int(state["age"]) >= goal

func _update_crop_sprite(cell: Vector2i) -> void:
	if not crops.has(cell) or not is_instance_valid(crop_layer):
		return
	var state: Dictionary = crops[cell]
	var data: Dictionary = CROPS[str(state["seed"])]
	var stage: int = _crop_stage(state)
	var key: String = str(data["id"]) + "_" + str(stage)
	if not crop_textures.has(key):
		crop_textures[key] = load(CROP_PATH + key + ".png") as Texture2D
	var tex: Texture2D = crop_textures[key] as Texture2D
	if tex == null:
		return
	var sprite: Sprite2D = crop_sprites.get(cell) as Sprite2D
	if not is_instance_valid(sprite):
		sprite = Sprite2D.new()
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		crop_layer.add_child(sprite)
		crop_sprites[cell] = sprite
	var tile: Rect2 = _cell_rect(cell)
	# Imagens originais, sem redução destrutiva. Escala uniforme no mundo.
	var factor: float = minf(tile.size.x, tile.size.y) / float(data.get("visual_reference", 250.0))
	if stage == 0:
		factor = minf(tile.size.x, tile.size.y) / 335.0 * 0.65 if bool(data.get("trellis", false)) or str(data["id"]) in ["milho", "cana_de_acucar"] else factor * 0.65
	sprite.texture = tex
	sprite.scale = Vector2.ONE * factor
	sprite.offset = Vector2(0.0, -float(tex.get_height()) * 0.5)
	sprite.position = tile.get_center() + Vector2(0.0, tile.size.y * 0.18)
	sprite.rotation = 0.0
	# Arte provisória de planta seca, sem editar as texturas originais.
	sprite.modulate = Color(0.68, 0.49, 0.28, 0.85) if bool(state.get("dead", false)) else Color.WHITE
	if bool(data.get("trellis", false)) and stage >= 3:
		_ensure_trellis(cell, tile)

func _ensure_trellis(cell: Vector2i, tile: Rect2) -> void:
	if is_instance_valid(crop_trellises.get(cell)):
		return
	var body := StaticBody2D.new()
	body.set_meta("farm_trellis", true)
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = tile.size * Vector2(0.66, 0.66)
	shape.shape = rect
	body.add_child(shape)
	body.position = tile.get_center()
	crop_layer.add_child(body)
	crop_trellises[cell] = body


func _process(delta: float) -> void:
	crop_clock += delta
	for cell in crop_sprites:
		var sprite: Sprite2D = crop_sprites[cell] as Sprite2D
		if is_instance_valid(sprite) and crops.has(cell) and not bool(crops[cell].get("dead", false)) and _crop_stage(crops[cell]) > 0:
			sprite.rotation = sin(crop_clock * 1.7 + float(cell.x) * 0.7 + float(cell.y) * 1.1) * 0.008

func advance_day() -> int:
	test_day += 1
	var clock: Node = get_tree().get_first_node_in_group("world_time_system")
	var current: int = _season_index()
	# TimeSystem já incrementou a data; crescimento corresponde ao dia encerrado.
	var previous: int = posmod(current - 1, 4) if is_instance_valid(clock) and int(clock.get("day")) == 1 else current
	for cell in crops:
		var state: Dictionary = crops[cell]
		if bool(state.get("dead", false)):
			continue
		var seed_id: String = str(state["seed"])
		if not _season_allows(seed_id, current):
			if not _debug_season_flag("debug_protect_crops"):
				state["dead"] = true
				_update_crop_sprite(cell)
			continue
		if not _season_allows(seed_id, previous):
			continue
		var data: Dictionary = CROPS[str(state["seed"])]
		var goal: int = int(data["regrow"]) if bool(state["regrowing"]) else int(data["days"])
		if bool(soil.get(cell, false)) and int(state["age"]) < goal:
			state["age"] = _fertilized_growth(cell, int(state["age"]), goal)
			_update_crop_sprite(cell)
	for cell in soil:
		soil[cell] = false
	queue_redraw()
	commit_farm_snapshot()
	if is_instance_valid(tree_planting):
		tree_planting.call("advance_day")
	return test_day

func has_crop(cell: Vector2i) -> bool:
	return crops.has(cell)

func is_dead_crop(cell: Vector2i) -> bool:
	return crops.has(cell) and bool(crops[cell].get("dead", false))

func can_harvest(cell: Vector2i, scythe: bool) -> bool:
	if not crops.has(cell):
		return false
	var state: Dictionary = crops[cell]
	var data: Dictionary = CROPS[str(state["seed"])]
	if is_dead_crop(cell):
		return scythe
	return _season_allows(str(state["seed"]), _season_index()) and _crop_mature(state) and bool(data["scythe"]) == scythe

func harvest(cell: Vector2i, scythe: bool, ui: Node, player: Node2D) -> bool:
	if not can_harvest(cell, scythe) or not is_instance_valid(ui):
		return false
	var state: Dictionary = crops[cell]
	var data: Dictionary = CROPS[str(state["seed"])]
	if is_dead_crop(cell):
		_remove_crop(cell)
		_play_farming_sound("crop_dead", cell)
		_particles(cell, "colheita")
		commit_farm_snapshot()
		return true
	var id: String = str(data["id"])
	var database: Dictionary = ui.get("item_db")
	if not database.has(id):
		return false
	var drop: Node2D = DROP_SCENE.instantiate() as Node2D
	ground.get_parent().add_child(drop)
	drop.global_position = ground.to_global(_cell_rect(cell).get_center())
	var amount: int = randi_range(int(data.get("yield_min", 1)), int(data.get("yield_max", 1)))
	drop.call("setup", id, amount, database[id], ui, player)
	PlayerManager.add_xp(int(data["xp"]))
	_play_farming_sound("crop_harvest", cell)
	_particles(cell, "colheita")
	if int(data["regrow"]) > 0:
		state["age"] = 0
		state["regrowing"] = true
		_update_crop_sprite(cell)
	else:
		_remove_crop(cell)
	commit_farm_snapshot()
	return true

func _remove_crop(cell: Vector2i) -> void:
	var trellis: StaticBody2D = crop_trellises.get(cell) as StaticBody2D
	if is_instance_valid(trellis):
		trellis.queue_free()
	crop_trellises.erase(cell)
	crops.erase(cell)
	var sprite: Sprite2D = crop_sprites.get(cell) as Sprite2D
	if is_instance_valid(sprite):
		sprite.queue_free()
	crop_sprites.erase(cell)


func _rain_active() -> bool:
	var clock: Node = get_tree().get_first_node_in_group("world_time_system")
	return is_instance_valid(clock) and clock.has_method("is_raining") and bool(clock.call("is_raining"))

func water_all_from_rain() -> void:
	# Sem energia, consumo de regador ou crescimento imediato.
	var changed: bool = false
	for cell in soil:
		if not bool(soil[cell]):
			soil[cell] = true
			changed = true
	if changed:
		queue_redraw()
		commit_farm_snapshot()


# Persistência: apenas snapshots em memória durante o jogo. O gerenciador
# Saves grava no disco pelo fluxo existente de salvar/sair com autosave.
func persistence_status() -> String:
	if not _farm_load_error.is_empty():
		return _farm_load_error
	if _farm_world_id.is_empty():
		return "Sessão de teste sem mundo salvo."
	if _farm_world_id != str(Saves.current.get("id", "")):
		return "O mundo ativo mudou."
	if not _farm_map_id.begins_with("res://"):
		return "Mapa sem caminho de cena persistente."
	return ""

func commit_farm_snapshot() -> bool:
	if not persistence_status().is_empty():
		return false
	var raw_maps: Variant = Saves.current.get(FARM_SAVE_KEY, {})
	if not raw_maps is Dictionary:
		_farm_load_error = "Dados agrícolas inválidos; sobrescrita bloqueada."
		return false
	var maps: Dictionary = raw_maps
	var rows: Array[Dictionary] = []
	for key in soil:
		var cell: Vector2i = key
		var entry: Dictionary = {"x": cell.x, "y": cell.y, "wet": bool(soil[cell])}
		if fertilized.has(cell): entry["fertilized"] = true
		if crops.has(cell):
			var state: Dictionary = crops[cell]
			entry["crop"] = {"seed": str(state["seed"]), "age": int(state["age"]), "regrowing": bool(state["regrowing"]), "dead": bool(state.get("dead", false))}
		rows.append(entry)
	# Uma lista vazia é um estado válido: solo limpo não reaparece ao recarregar.
	maps[_farm_map_id] = {"version": FARM_SAVE_VERSION, "tiles": rows}
	Saves.current[FARM_SAVE_KEY] = maps
	return true

func _save_integer(value: Variant, low: int, high: int) -> bool:
	if not (value is int or value is float):
		return false
	var n: float = float(value)
	return is_finite(n) and n == floor(n) and n >= low and n <= high

func _invalid_farm(reason: String) -> void:
	_farm_load_error = "Save agrícola incompatível: " + reason + ". Sobrescrita bloqueada."
	push_warning(_farm_load_error)

func _restore_farm_snapshot() -> void:
	if not persistence_status().is_empty():
		return
	var raw_maps: Variant = Saves.current.get(FARM_SAVE_KEY, {})
	if not raw_maps is Dictionary:
		_invalid_farm("lista de mapas inválida")
		return
	var maps: Dictionary = raw_maps
	if not maps.has(_farm_map_id):
		return # saves antigos e mapas ainda não cultivados
	var raw: Variant = maps[_farm_map_id]
	if not raw is Dictionary:
		_invalid_farm("registro do mapa inválido")
		return
	var record: Dictionary = raw
	if not _save_integer(record.get("version"), FARM_SAVE_VERSION, FARM_SAVE_VERSION) or not record.get("tiles") is Array:
		_invalid_farm("versão ou lista de terrenos inválida")
		return
	var loaded_soil: Dictionary = {}
	var loaded_crops: Dictionary = {}
	var loaded_fertilized: Dictionary = {}
	for value in record["tiles"]:
		if not value is Dictionary:
			_invalid_farm("terreno inválido")
			return
		var entry: Dictionary = value
		if not _save_integer(entry.get("x"), -2147483648, 2147483647) or not _save_integer(entry.get("y"), -2147483648, 2147483647) or not entry.get("wet") is bool:
			_invalid_farm("coordenadas ou irrigação inválidas")
			return
		var cell := Vector2i(int(entry["x"]), int(entry["y"]))
		if loaded_soil.has(cell):
			_invalid_farm("terrenos duplicados")
			return
		if not _is_plantable_ground(cell):
			_invalid_farm("terreno salvo não existe no Ground atual")
			return
		loaded_soil[cell] = entry["wet"]
		if entry.has("fertilized"):
			if not entry["fertilized"] is bool:
				_invalid_farm("adubação inválida")
				return
			if entry["fertilized"]: loaded_fertilized[cell] = true
		if not entry.has("crop"):
			continue
		var raw_crop: Variant = entry["crop"]
		if not raw_crop is Dictionary:
			_invalid_farm("plantação inválida")
			return
		var state: Dictionary = raw_crop
		var seed: String = str(state.get("seed", ""))
		if not CROPS.has(seed) or not state.get("regrowing") is bool or not state.get("dead") is bool:
			_invalid_farm("semente ou estado desconhecido")
			return
		var data: Dictionary = CROPS[seed]
		var regrowing: bool = state["regrowing"]
		var goal: int = int(data["regrow"]) if regrowing else int(data["days"])
		if goal <= 0 or not _save_integer(state.get("age"), 0, goal):
			_invalid_farm("idade ou rebrota inválida")
			return
		loaded_crops[cell] = {"seed": seed, "age": int(state["age"]), "regrowing": regrowing, "dead": bool(state["dead"])}
	# Só aplica após validar todo o registro, evitando restauração parcial.
	soil = loaded_soil
	crops = loaded_crops
	fertilized = loaded_fertilized
	for key in crops:
		_update_crop_sprite(key)
	queue_redraw()

func debug_farm_stats() -> Dictionary:
	var wet: int = 0
	var mature: int = 0
	var dead: int = 0
	for cell in soil:
		if bool(soil[cell]):
			wet += 1
	for cell in crops:
		if is_dead_crop(cell):
			dead += 1
		elif _crop_mature(crops[cell]):
			mature += 1
	return {"soil": soil.size(), "wet": wet, "planted": crops.size(), "mature": mature, "dead": dead}

func debug_farm_action(action: String) -> int:
	if not OS.is_debug_build():
		return -1
	var count: int = 0
	match action:
		"water":
			for cell in soil:
				if not bool(soil[cell]):
					soil[cell] = true
					count += 1
		"mature", "stage":
			for cell in crops:
				var state: Dictionary = crops[cell]
				if bool(state.get("dead", false)):
					continue
				var data: Dictionary = CROPS[str(state["seed"])]
				var goal: int = int(data["regrow"]) if bool(state["regrowing"]) else int(data["days"])
				if int(state["age"]) >= goal:
					continue
				if action == "mature":
					state["age"] = goal
				else:
					var old_stage: int = _crop_stage(state)
					while int(state["age"]) < goal and _crop_stage(state) == old_stage:
						state["age"] = int(state["age"]) + 1
				_update_crop_sprite(cell)
				count += 1
		"revive":
			for cell in crops:
				if is_dead_crop(cell):
					crops[cell]["dead"] = false
					_update_crop_sprite(cell)
					count += 1
		"clear_crops", "clear_soil":
			count = soil.size() if action == "clear_soil" else crops.size()
			# keys() é uma cópia; remover durante a iteração é seguro.
			for cell in crops.keys():
				_remove_crop(cell)
			if action == "clear_soil":
				soil.clear()
				fertilized.clear()
			preview.clear()
			preview_valid.clear()
			if is_instance_valid(preview_node):
				preview_node.queue_redraw()
		_:
			return -1
	if count > 0:
		queue_redraw()
		commit_farm_snapshot()
	return count

func has_sapling(cell: Vector2i) -> bool:
	return is_instance_valid(tree_planting) and bool(tree_planting.call("has_sapling", cell))

func remove_sapling(cell: Vector2i) -> bool:
	return is_instance_valid(tree_planting) and bool(tree_planting.call("remove_young", cell))

func _play_farming_sound(id: String, cell: Vector2i) -> void:
	if not is_inside_tree():
		return
	var sound := get_tree().get_first_node_in_group("world_sound_manager")
	if is_instance_valid(sound) and sound.has_method("play_at"):
		sound.call("play_at", id, ground.to_global(_cell_rect(cell).get_center()))
	elif is_instance_valid(sound) and sound.has_method("play_sfx"):
		sound.call("play_sfx", id)
