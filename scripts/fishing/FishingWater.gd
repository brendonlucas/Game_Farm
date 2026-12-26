extends RefCounted
## Consulta pontual de tiles; não percorre o mapa e não tem _process.
const SHORE_TEXTURE := "res://assets/sprites/tilesets/SV-Tilesets.png"
# Centro transparente (4x4 pixels) confirmado no atlas atual.
const OPEN_SHORE_CENTERS := [Vector2i(38, 36)]

static func _occupied(layer: Node, point: Vector2) -> bool:
	if layer is TileMapLayer:
		var single := layer as TileMapLayer
		return single.enabled and single.tile_set != null and single.get_cell_source_id(single.local_to_map(single.to_local(point))) != -1
	if layer is TileMap:
		var map := layer as TileMap
		if map.tile_set == null:
			return false
		var cell := map.local_to_map(map.to_local(point))
		for index in range(map.get_layers_count()):
			if map.is_layer_enabled(index) and map.get_cell_source_id(index, cell) != -1:
				return true
	return false

static func _open_shore(tileset: TileSet, source_id: int, atlas: Vector2i, alternative: int) -> bool:
	if tileset == null or source_id < 0 or alternative != 0 or not (atlas in OPEN_SHORE_CENTERS):
		return false
	var source := tileset.get_source(source_id) as TileSetAtlasSource
	return source != null and source.texture != null and source.texture.resource_path == SHORE_TEXTURE

static func _ground_covers(layer: Node, point: Vector2) -> bool:
	if not _occupied(layer, point):
		return false
	if layer is TileMapLayer:
		var single := layer as TileMapLayer
		var cell := single.local_to_map(single.to_local(point))
		return not _open_shore(single.tile_set, single.get_cell_source_id(cell), single.get_cell_atlas_coords(cell), single.get_cell_alternative_tile(cell))
	if layer is TileMap:
		var map := layer as TileMap
		var cell := map.local_to_map(map.to_local(point))
		for index in range(map.get_layers_count()):
			if not map.is_layer_enabled(index):
				continue
			var source_id := map.get_cell_source_id(index, cell)
			if source_id != -1 and not _open_shore(map.tile_set, source_id, map.get_cell_atlas_coords(index, cell), map.get_cell_alternative_tile(index, cell)):
				return true
	return false

static func _result(reason: String, point: Vector2, cell: Vector2i = Vector2i.ZERO, habitat: String = "") -> Dictionary:
	return {"valid": reason == "ok", "reason": reason, "position": point, "cell": cell, "habitat": habitat}

static func target_at(world: Node, point: Vector2, origin: Vector2, max_distance: float) -> Dictionary:
	if not is_instance_valid(world):
		return _result("no_water_layer", point)
	var water: Node = world.get_node_or_null("Water")
	var cell: Vector2i
	var center: Vector2
	if water is TileMapLayer:
		var single := water as TileMapLayer
		if not single.enabled or single.tile_set == null:
			return _result("no_water_layer", point)
		cell = single.local_to_map(single.to_local(point))
		center = single.to_global(single.map_to_local(cell))
	elif water is TileMap:
		var map := water as TileMap
		if map.tile_set == null:
			return _result("no_water_layer", point)
		cell = map.local_to_map(map.to_local(point))
		center = map.to_global(map.map_to_local(cell))
	else:
		return _result("no_water_layer", point)
	if not _occupied(water, center):
		return _result("not_water", center, cell)
	if _ground_covers(world.get_node_or_null("Ground"), center):
		return _result("covered_water", center, cell)
	for layer_name in ["Builds", "Objects", "NonFarmable", "Above"]:
		if _occupied(world.get_node_or_null(layer_name), center):
			return _result("blocked_tile", center, cell)
	# Metadado por camada de água, útil para os mapas futuros.
	var habitat := str(water.get_meta("fishing_habitat", "lake"))
	if origin.distance_to(center) > maxf(0.0, max_distance):
		return _result("out_of_range", center, cell, habitat)
	return _result("ok", center, cell, habitat)
