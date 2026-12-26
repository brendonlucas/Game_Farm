extends SceneTree
## godot --headless --path . --script res://tests/test_village_seasons_v1_10.gd
class MockClock extends Node:
	signal season_changed(season: int)
	var season_index := 2

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var clock := MockClock.new()
	root.add_child(clock)
	clock.add_to_group("world_time_system")
	var packed := load("res://scenes/world/village.tscn") as PackedScene
	if packed == null:
		push_error("Cena ausente")
		quit(1)
		return
	var village := packed.instantiate() as Node2D
	village.set("preview_mode", false)
	root.add_child(village)
	var ok := int(village.call("village_season")) == 2
	var paths := ["Ground", "Dirt", "Stone", "Water", "Cliffs", "Stairs", "Bridges"]
	var before := {}
	var original_foot := bool(village.call("valid_foot", village.call("spawn_foot")))
	for path in paths:
		var layer := village.get_node(path) as TileMapLayer
		var cells := {}
		for cell in layer.get_used_cells():
			cells[cell] = [layer.get_cell_source_id(cell), layer.get_cell_atlas_coords(cell), layer.get_cell_alternative_tile(cell)]
		before[path] = cells
	var suffixes := ["", "_summer", "_autumn", "_winter"]
	for index in [3, 0, 1, 2, 3]:
		clock.season_index = index
		clock.season_changed.emit(index)
		await process_frame
		ok = ok and int(village.call("village_season")) == index
		for path in paths:
			var layer := village.get_node(path) as TileMapLayer
			var cells: Dictionary = before[path]
			ok = ok and layer.get_used_cells().size() == cells.size()
			for cell in cells:
				ok = ok and cells[cell] == [layer.get_cell_source_id(cell), layer.get_cell_atlas_coords(cell), layer.get_cell_alternative_tile(cell)]
			ok = ok and layer.tile_set.resource_path.ends_with(str(suffixes[index]) + ".tres")
		var atlas := (village.get_node("Water") as TileMapLayer).tile_set.get_source(0) as TileSetAtlasSource
		ok = ok and atlas.get_tile_animation_frames_count(Vector2i.ZERO) == 4
		ok = ok and bool(village.call("valid_foot", village.call("spawn_foot"))) == original_foot
		ok = ok and not bool(village.call("valid_foot", Vector2(1392, 16)))
		ok = ok and bool(village.call("valid_foot", Vector2(1392, 752)))
		var sprite := village.get_node("Objects/general_store/Sprite") as Sprite2D
		ok = ok and (not sprite.texture.resource_path.contains("/seasons/") if index == 0 else sprite.texture.resource_path.contains("/seasons/"))
	village.free()
	clock.free()
	if not ok: push_error("Mudança sazonal alterou a geometria ou não aplicou a arte")
	quit(0 if ok else 1)
