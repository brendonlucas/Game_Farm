extends Node2D
## Vila reutilizável: câmera de demonstração ou sessão integrada ao mapa da fazenda.
const MAP_SIZE := Vector2i(64, 48)
const CELL := 32
const MASKS := [0, 1, 4, 5, 7, 16, 17, 20, 21, 23, 28, 29, 31, 64, 65, 68, 69, 71, 80, 81, 84, 85, 87, 92, 93, 95, 112, 113, 116, 117, 119, 124, 125, 127, 193, 197, 199, 209, 213, 215, 221, 223, 241, 245, 247, 253, 255]
const OFFSETS := [Vector2i(0,-1), Vector2i(1,-1), Vector2i(1,0), Vector2i(1,1), Vector2i(0,1), Vector2i(-1,1), Vector2i(-1,0), Vector2i(-1,-1)]
const DIRT := [
	"................###.............................................",
	"................###.............................................",
	"................###.............................................",
	"................###.............................................",
	"................###.............................................",
	"................###.............................................",
	"................###.............................................",
	".........###....###......##.....................................",
	".........##################.....................................",
	".........##################.....................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"..........................###...................................",
	"........###...............###...................................",
	"........###...............###...................................",
	"#############.............###...................................",
	"#############.............###........................######.....",
	"#####################.....###........................#######....",
	"#####################................................#######....",
	"..........###########....................................###....",
	"............#########....................................###....",
	".........................................................###....",
	".........................................................###....",
	".........................................................###....",
	"............................###.....................############",
	"............................######.................#############",
	"......................###...######.................#############",
	"......................###...###....................###..........",
	"......................###...###....................###..........",
	"...........###........###...###....................###..........",
	".......##################...############.....#########..........",
	"......###################...############.....#########..........",
	"......##....#############....###########.....########...........",
	"......##..............###.......................................",
	"......##..............###.......................................",
	"......##..............#########.................................",
	"......##..............##########................................",
	"..######...............#########................................",
	"..######.....................###................................",
	".............................###................................",
	".............................###................................",
	".............................###................................",
]
const STONE := [
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................###.............................................",
	"................###.............................................",
	"................###.............................................",
	"................###.............................................",
	"................########............................###.........",
	"................#########...........................###.........",
	".................########...........................###.........",
	"....................########........................###.........",
	"..................#########################.....#######.........",
	"..................#########################.....#######.........",
	"..................#########################.....######..........",
	"..................############..................................",
	"..................############..................................",
	"..................############..................................",
	"..................############..................................",
	"..................############..................................",
	"..................############..................................",
	"..................############..................................",
	"....................########....................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
	"................................................................",
]
const WATER := [
	".........................................#####..................",
	"..........................................#####.................",
	"...........................................#####................",
	"............................................######..............",
	"............................................######..............",
	".............................................######.............",
	".............................................######.............",
	".............................................######.............",
	"............................................######..............",
	"............................................######..............",
	"............................................######..............",
	"............................................######..............",
	"...........................................#####................",
	"...........................................#####................",
	"...........................................#####................",
	"............................................#####...............",
	"............................................#####...............",
	"............................................#####...............",
	"...........................................#####................",
	"...........................................#####................",
	"...........................................#####................",
	"...........................................#####................",
	"...........................................#####................",
	"...........................................#####................",
	"...........................................#####................",
	"...........................................#####................",
	"........................................######..................",
	"........................................######..................",
	".......................................######...................",
	"......................................######....................",
	"......................................######....................",
	"......................................######....................",
	"......................................#####.....................",
	".......................................#####....................",
	".......................................#####....................",
	"........................................#####...................",
	"........................................#####...................",
	"........................................#####...................",
	"........................................#####...................",
	"........................................#####...................",
	"........................................#####...................",
	"..........................................#####.................",
	".........................................#####..................",
	".........................................#####..................",
	".........................................#####..................",
	".........................................#####..................",
	".........................................#####..................",
	"..........................................#####.................",
]
const CLIFFS := [
	[4, 10, 0, 0],
	[4, 11, 0, 1],
	[4, 12, 0, 2],
	[4, 13, 0, 3],
	[5, 10, 2, 0],
	[5, 11, 2, 1],
	[5, 12, 2, 2],
	[5, 13, 2, 3],
	[6, 10, 1, 0],
	[6, 11, 1, 1],
	[6, 12, 1, 2],
	[6, 13, 1, 3],
	[7, 10, 2, 0],
	[7, 11, 2, 1],
	[7, 12, 2, 2],
	[7, 13, 2, 3],
	[8, 10, 1, 0],
	[8, 11, 1, 1],
	[8, 12, 1, 2],
	[8, 13, 1, 3],
	[9, 10, 2, 0],
	[9, 11, 2, 1],
	[9, 12, 2, 2],
	[9, 13, 2, 3],
	[10, 10, 1, 0],
	[10, 11, 1, 1],
	[10, 12, 1, 2],
	[10, 13, 1, 3],
	[11, 10, 2, 0],
	[11, 11, 2, 1],
	[11, 12, 2, 2],
	[11, 13, 2, 3],
	[12, 10, 1, 0],
	[12, 11, 1, 1],
	[12, 12, 1, 2],
	[12, 13, 1, 3],
	[13, 10, 2, 0],
	[13, 11, 2, 1],
	[13, 12, 2, 2],
	[13, 13, 2, 3],
	[14, 10, 1, 0],
	[14, 11, 1, 1],
	[14, 12, 1, 2],
	[14, 13, 1, 3],
	[15, 10, 2, 0],
	[15, 11, 2, 1],
	[15, 12, 2, 2],
	[15, 13, 2, 3],
	[19, 10, 2, 0],
	[19, 11, 2, 1],
	[19, 12, 2, 2],
	[19, 13, 2, 3],
	[20, 10, 1, 0],
	[20, 11, 1, 1],
	[20, 12, 1, 2],
	[20, 13, 1, 3],
	[21, 10, 2, 0],
	[21, 11, 2, 1],
	[21, 12, 2, 2],
	[21, 13, 2, 3],
	[22, 10, 1, 0],
	[22, 11, 1, 1],
	[22, 12, 1, 2],
	[22, 13, 1, 3],
	[23, 10, 2, 0],
	[23, 11, 2, 1],
	[23, 12, 2, 2],
	[23, 13, 2, 3],
	[24, 10, 1, 0],
	[24, 11, 1, 1],
	[24, 12, 1, 2],
	[24, 13, 1, 3],
	[25, 10, 2, 0],
	[25, 11, 2, 1],
	[25, 12, 2, 2],
	[25, 13, 2, 3],
	[26, 10, 1, 0],
	[26, 11, 1, 1],
	[26, 12, 1, 2],
	[26, 13, 1, 3],
	[27, 10, 2, 0],
	[27, 11, 2, 1],
	[27, 12, 2, 2],
	[27, 13, 2, 3],
	[28, 10, 1, 0],
	[28, 11, 1, 1],
	[28, 12, 1, 2],
	[28, 13, 1, 3],
	[29, 10, 2, 0],
	[29, 11, 2, 1],
	[29, 12, 2, 2],
	[29, 13, 2, 3],
	[30, 10, 1, 0],
	[30, 11, 1, 1],
	[30, 12, 1, 2],
	[30, 13, 1, 3],
	[31, 10, 2, 0],
	[31, 11, 2, 1],
	[31, 12, 2, 2],
	[31, 13, 2, 3],
	[32, 10, 1, 0],
	[32, 11, 1, 1],
	[32, 12, 1, 2],
	[32, 13, 1, 3],
	[33, 10, 2, 0],
	[33, 11, 2, 1],
	[33, 12, 2, 2],
	[33, 13, 2, 3],
	[34, 10, 3, 0],
	[34, 11, 3, 1],
	[34, 12, 3, 2],
	[34, 13, 3, 3],
]
const STAIRS := [
	[16, 10, 0, 0],
	[16, 11, 0, 1],
	[16, 12, 0, 2],
	[16, 13, 0, 3],
	[17, 10, 1, 0],
	[17, 11, 1, 1],
	[17, 12, 1, 2],
	[17, 13, 1, 3],
	[18, 10, 2, 0],
	[18, 11, 2, 1],
	[18, 12, 2, 2],
	[18, 13, 2, 3],
]
const BRIDGES := [
	[39, 36, 0, 3],
	[39, 37, 0, 4],
	[39, 38, 0, 5],
	[40, 36, 1, 3],
	[40, 37, 1, 4],
	[40, 38, 1, 5],
	[41, 36, 1, 3],
	[41, 37, 1, 4],
	[41, 38, 1, 5],
	[42, 22, 0, 3],
	[42, 23, 0, 4],
	[42, 24, 0, 5],
	[42, 36, 1, 3],
	[42, 37, 1, 4],
	[42, 38, 1, 5],
	[43, 22, 1, 3],
	[43, 23, 1, 4],
	[43, 24, 1, 5],
	[43, 36, 1, 3],
	[43, 37, 1, 4],
	[43, 38, 1, 5],
	[44, 22, 1, 3],
	[44, 23, 1, 4],
	[44, 24, 1, 5],
	[44, 36, 1, 3],
	[44, 37, 1, 4],
	[44, 38, 1, 5],
	[45, 22, 1, 3],
	[45, 23, 1, 4],
	[45, 24, 1, 5],
	[45, 36, 2, 3],
	[45, 37, 2, 4],
	[45, 38, 2, 5],
	[46, 22, 1, 3],
	[46, 23, 1, 4],
	[46, 24, 1, 5],
	[47, 22, 1, 3],
	[47, 23, 1, 4],
	[47, 24, 1, 5],
	[48, 22, 2, 3],
	[48, 23, 2, 4],
	[48, 24, 2, 5],
]

@export var preview_mode := true
var _overview := true
const AMBIENCE = preload("res://scripts/maps/VillageAmbience.gd")
var _ambience: Node2D
const SEASON_NAMES := ["spring", "summer", "autumn", "winter"]
const SEASON_ART := "res://assets/tilesets/village/"
const TERRAIN_RESOURCE := "res://resources/tilesets/village_terrain"
const WATER_RESOURCE := "res://resources/tilesets/village_water_elevation"
var _season_index := -1
var _original_sprites: Dictionary = {}
var _season_resources: Dictionary = {}

func _bind_season() -> void:
	for object in $Objects.get_children():
		var sprite := object.get_node_or_null("Sprite") as Sprite2D
		if sprite != null and sprite.texture != null:
			_original_sprites[sprite] = sprite.texture
	var clock := get_tree().get_first_node_in_group("world_time_system")
	if not preview_mode and is_instance_valid(clock) and clock.has_signal("season_changed"):
		clock.connect("season_changed", set_village_season)
		set_village_season(int(clock.get("season_index")))
	else:
		set_village_season(0)

func village_season() -> int:
	return _season_index

func set_village_season(season: int) -> void:
	season = clampi(season, 0, 3)
	if season == _season_index: return
	var suffix := "" if season == 0 else "_" + str(SEASON_NAMES[season])
	var terrain := load(TERRAIN_RESOURCE + suffix + ".tres") as TileSet
	var water := load(WATER_RESOURCE + suffix + ".tres") as TileSet
	if terrain == null or water == null: return
	# Os recursos sazonais têm IDs, atlas, animações e colisões idênticos.
	# Não modificar os TileSets compartilhados nem reconstruir o layout.
	for layer in [$Ground, $Dirt, $Stone]:
		layer.tile_set = terrain
	for layer in [$Water, $Cliffs, $Stairs, $Bridges]:
		layer.tile_set = water
	for raw in _original_sprites:
		var sprite := raw as Sprite2D
		if not is_instance_valid(sprite): continue
		var original: Texture2D = _original_sprites[sprite]
		var variant: Texture2D = original
		if season != 0 and original.resource_path.begins_with(SEASON_ART):
			var relative := original.resource_path.trim_prefix(SEASON_ART)
			var path := SEASON_ART + "seasons/" + str(SEASON_NAMES[season]) + "/" + relative
			if not _season_resources.has(path):
				_season_resources[path] = load(path) if ResourceLoader.exists(path, "Texture2D") else original
			variant = _season_resources[path] as Texture2D
		sprite.texture = variant
	_season_index = season
	if is_instance_valid(_ambience): _ambience.call("season_updated")

func _ready() -> void:
	_bind_season()
	for y in range(MAP_SIZE.y):
		for x in range(MAP_SIZE.x):
			var c := Vector2i(x,y)
			$Ground.set_cell(c, 0, Vector2i(_variant(c), 0))
	var bridge_cells := {}
	for row in BRIDGES: bridge_cells[Vector2i(row[0],row[1])] = true
	_paint($Dirt, DIRT, 1, false, {})
	_paint($Stone, STONE, 2, false, {})
	_paint($Water, WATER, 0, true, bridge_cells)
	_pieces($Cliffs, CLIFFS, 1)
	_pieces($Stairs, STAIRS, 2)
	_pieces($Bridges, BRIDGES, 3)
	# O mesmo cenário serve para F6 e para exploração com o jogador real.
	y_sort_enabled = true
	var layers: Array[TileMapLayer] = [$Ground, $Dirt, $Stone, $Water, $Cliffs, $Stairs, $Bridges]
	for i in range(layers.size()):
		layers[i].z_index = -7 + i
	# Todas as superfícies ficam abaixo do jogador e dos objetos.
	_create_boundaries()
	_ambience = AMBIENCE.new()
	_ambience.name = "VillageAmbience"
	add_child(_ambience)
	_ambience.call("setup", self, preview_mode)
	if preview_mode:
		get_viewport().size_changed.connect(_fit_if_overview)
		_fit_camera()
	else:
		$Camera2D.enabled = false
		set_process(false)
		set_process_unhandled_input(false)

func _variant(c: Vector2i) -> int:
	return ((c.x * 92821) ^ (c.y * 68917) ^ (c.x * c.y * 53)) % 8

func _paint(layer: TileMapLayer, rows: Array, source: int, is_water: bool, bridge_cells: Dictionary) -> void:
	var cells := {}
	for y in range(rows.size()):
		for x in range(rows[y].length()):
			if rows[y][x] == "#": cells[Vector2i(x,y)] = true
	for raw in cells:
		var c: Vector2i = raw
		var mask := 0
		for i in range(8):
			if cells.has(c + OFFSETS[i]): mask |= 1 << i
		for i in [1,3,5,7]:
			if (mask & (1 << (i-1))) == 0 or (mask & (1 << ((i+1)%8))) == 0: mask &= ~(1 << i)
		var index := MASKS.find(mask)
		if not is_water and mask == 255 and _variant(c) < 3: index = 47 + _variant(c)
		var atlas := Vector2i((index % 10) * (4 if is_water else 1), floori(float(index)/10.0))
		layer.set_cell(c, source, atlas, 1 if is_water and bridge_cells.has(c) else 0)

func _pieces(layer: TileMapLayer, rows: Array, source: int) -> void:
	for row in rows:
		layer.set_cell(Vector2i(row[0],row[1]),source,Vector2i(row[2],row[3]))

func _fit_if_overview() -> void:
	if preview_mode and _overview: _fit_camera()

func _fit_camera() -> void:
	_overview = true
	var view := get_viewport_rect().size
	var extent := Vector2(MAP_SIZE * CELL)
	$Camera2D.position = extent * 0.5
	$Camera2D.zoom = Vector2.ONE * maxf(0.05, minf(view.x/extent.x, view.y/extent.y))

func _unhandled_input(event: InputEvent) -> void:
	if not preview_mode: return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F:
			_fit_camera()
		elif event.keycode == KEY_N:
			_ambience.call("toggle_preview_night")
		elif event.keycode == KEY_M:
			_ambience.call("toggle_preview_audio")
		elif event.keycode >= KEY_1 and event.keycode <= KEY_4:
			set_village_season(int(event.keycode) - int(KEY_1))
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_overview = false
			var factor := 1.2 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0/1.2
			$Camera2D.zoom = Vector2.ONE * clampf($Camera2D.zoom.x * factor, 0.1, 3.0)

func _process(delta: float) -> void:
	if not preview_mode: return
	var direction := Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)), float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)))
	if direction != Vector2.ZERO:
		_overview = false
		$Camera2D.position += direction.normalized() * 450.0 * delta / $Camera2D.zoom.x
		$Camera2D.position = $Camera2D.position.clamp(Vector2.ZERO,Vector2(MAP_SIZE * CELL))

# Coordenadas locais independentes da localização da vila na sessão.
func bounds() -> Rect2:
	return Rect2(Vector2.ZERO, Vector2(MAP_SIZE * CELL))

func farm_gate() -> Vector2:
	return $Connections/Farm.position

func spawn_foot() -> Vector2:
	return farm_gate() + Vector2(48, 0)

func _create_boundaries() -> void:
	var extent := bounds().size
	var body := StaticBody2D.new()
	body.name = "MapBoundary"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	for area in [Rect2(-32, -32, extent.x + 64, 32), Rect2(-32, extent.y, extent.x + 64, 32), Rect2(-32, 0, 32, extent.y), Rect2(extent.x, 0, 32, extent.y)]:
		var shape := RectangleShape2D.new()
		shape.size = area.size
		var collider := CollisionShape2D.new()
		collider.shape = shape
		collider.position = area.get_center()
		body.add_child(collider)

# Validação conservadora antes de restaurar uma posição de save, inclusive
# quando as formas físicas do TileMap ainda não foram sincronizadas.
func valid_foot(point: Vector2) -> bool:
	if not point.is_finite(): return false
	var footprint := Rect2(point - Vector2(10, 5), Vector2(20, 10))
	if not bounds().encloses(footprint): return false
	for layer in [$Water, $Cliffs, $Stairs, $Bridges]:
		var first: Vector2i = layer.local_to_map(footprint.position)
		var last: Vector2i = layer.local_to_map(footprint.end)
		for y in range(first.y, last.y + 1):
			for x in range(first.x, last.x + 1):
				var cell := Vector2i(x, y)
				var data: TileData = layer.get_cell_tile_data(cell)
				if data == null: continue
				for polygon in range(data.get_collision_polygons_count(0)):
					var points := data.get_collision_polygon_points(0, polygon)
					if points.is_empty(): continue
					var rect := Rect2(points[0], Vector2.ZERO)
					for p in points: rect = rect.expand(p)
					rect.position += layer.map_to_local(cell)
					if rect.intersects(footprint): return false
	for object in $Objects.get_children():
		if not object is StaticBody2D: continue
		for child in object.get_children():
			var collider := child as CollisionShape2D
			if collider == null or collider.disabled or collider.shape == null: continue
			var shape := collider.shape as RectangleShape2D
			if shape == null: continue # As cenas V1.3–V1.5 usam retângulos.
			var rect := Rect2(-shape.size * 0.5, shape.size)
			var transform: Transform2D = global_transform.affine_inverse() * collider.global_transform
			if (transform * rect).intersects(footprint): return false
	return true
