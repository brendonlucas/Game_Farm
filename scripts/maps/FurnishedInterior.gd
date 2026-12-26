extends "res://scripts/maps/InteriorRoom.gd"
## Base para interiores mobiliados. A identidade e os móveis pertencem à cena específica.
const INTERIOR_TILES: TileSet = preload("res://resources/tilesets/coop_interior.tres")
const FOOT_HALF := Vector2(9, 4)
const BACK_WALL_ART = preload("res://assets/tilesets/interiors/tall_back_wall.png")
const WALL_EXTENSION := 32.0

func visual_bounds() -> Rect2:
	var area := bounds()
	return Rect2(area.position - Vector2(0, WALL_EXTENSION), area.size + Vector2(0, WALL_EXTENSION))
var _fixture_bounds: Array[Rect2] = []
@export_range(1, 3) var building_level: int = 1

func _build_shell() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = -4
	var dimensions := bounds().size
	var floor_layer := _tile_layer("Floor")
	var wall_layer := _tile_layer("Walls")
	var front_layer := _tile_layer("FrontTrim")
	for y in range(room_size.y):
		for x in range(room_size.x):
			floor_layer.set_cell(Vector2i(x, y), 0, Vector2i((x * 3 + y * 7 + x * y) % 4, 0))
	for x in range(room_size.x):
		_visual("BackWall%d" % x, BACK_WALL_ART, Vector2(x * TILE, -WALL_EXTENSION))
	for y in range(1, room_size.y):
		wall_layer.set_cell(Vector2i(0, y), 0, Vector2i(5, 0))
		wall_layer.set_cell(Vector2i(room_size.x - 1, y), 0, Vector2i(6, 0))
	for x in range(room_size.x):
		var tile_index := 7
		if x == floori(float(room_size.x) / 2.0) - 1: tile_index = 8
		elif x == floori(float(room_size.x) / 2.0): tile_index = 9
		front_layer.set_cell(Vector2i(x, room_size.y - 1), 0, Vector2i(tile_index, 0))
	# Mesma área de saída e limites físicos da sala anterior.
	_wall(Rect2(0, 0, dimensions.x, 32))
	_wall(Rect2(0, 32, 16, dimensions.y - 32))
	_wall(Rect2(dimensions.x - 16, 32, 16, dimensions.y - 32))
	_wall(Rect2(0, dimensions.y - 12, dimensions.x, 12))

func _exit_indicator() -> void:
	var center := exit_zone().get_center()
	var arrow := Polygon2D.new()
	arrow.name = "ExitIndicator"
	arrow.polygon = PackedVector2Array([center + Vector2(-5, -2), center + Vector2(5, -2), center + Vector2(0, 4)])
	arrow.color = Color("#f7d79a")
	add_child(arrow)

func _tile_layer(layer_name: String) -> TileMapLayer:
	var tiles := TileMapLayer.new()
	tiles.name = layer_name
	tiles.tile_set = INTERIOR_TILES
	tiles.collision_enabled = false
	tiles.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(tiles)
	return tiles

func _visual(node_name: String, texture: Texture2D, origin: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = texture
	sprite.centered = false
	sprite.position = origin
	add_child(sprite)
	if node_name == "Lantern":
		_add_lantern_light(origin + texture.get_size() * 0.5)

func _add_lantern_light(point: Vector2) -> void:
	# Textura radial única por sala, sem animação ou processamento a cada frame.
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	gradient.add_point(0.45, Color(1, 1, 1, 0.35))
	var glow := GradientTexture2D.new()
	glow.width = 128
	glow.height = 128
	glow.gradient = gradient
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 0.5)
	var lamp := PointLight2D.new()
	lamp.name = "LanternLight"
	lamp.texture = glow
	lamp.position = point + Vector2(0, 12)
	lamp.texture_scale = 1.2
	lamp.color = Color("#ffd29a")
	lamp.energy = 0.28
	lamp.shadow_enabled = false
	add_child(lamp)

func _fixture(node_name: String, texture: Texture2D, origin: Vector2, local_bounds: Rect2) -> void:
	_visual(node_name, texture, origin)
	var occupied := Rect2(origin + local_bounds.position, local_bounds.size)
	_fixture_bounds.append(occupied)
	_wall(occupied)

func _marker(node_name: String, point: Vector2, group_name: String) -> void:
	var marker := Marker2D.new()
	marker.name = node_name
	marker.position = point
	marker.add_to_group(group_name)
	add_child(marker)

func valid_foot(point: Vector2) -> bool:
	if not super.valid_foot(point): return false
	# Um save anterior pode apontar para dentro de um móvel novo.
	# O MapManager usa o spawn seguro quando esta validação falha.
	for occupied in _fixture_bounds:
		var expanded := Rect2(occupied.position - FOOT_HALF, occupied.size + FOOT_HALF * 2.0)
		if expanded.has_point(point): return false
	return true

# Animais têm raios distintos do jogador. Não podem cruzar móveis ou a saída.
func animal_can_walk(point: Vector2, radius: float) -> bool:
	var dimensions := bounds().size
	var free_area := Rect2(16 + radius, 32 + radius, dimensions.x - 32 - radius * 2, dimensions.y - 44 - radius * 2)
	if not free_area.has_point(point) or exit_zone().grow(radius).has_point(point): return false
	for occupied in _fixture_bounds:
		if occupied.grow(radius).has_point(point): return false
	return true

func _draw() -> void:
	draw_rect(bounds().grow(4096), Color("#201916"))

# Estoque persistente lido em intervalo curto. O hover usa apenas dois retângulos,
# sem consultar a árvore de cenas, validar o terreno ou reconstruir texturas por frame.
const SUPPLY_ANIMALS = preload("res://scripts/animals/AnimalManager.gd")
const SUPPLY_OUTLINE = preload("res://scripts/storage/ChestVisual.gd")
const SUPPLY_EMPTY := {
	"coop_food": preload("res://assets/sprites/interiors/coop/feeder_empty.png"),
	"coop_water": preload("res://assets/sprites/interiors/coop/water_empty.png"),
	"barn_food": preload("res://assets/sprites/interiors/barn/feeder_empty.png"),
	"barn_water": preload("res://assets/sprites/interiors/barn/water_empty.png")
}
const COOP_FOOD_FULL = preload("res://assets/sprites/interiors/coop/feeder_full.png")
var _supply_views: Dictionary = {}
var _supply_ui: Node
var _supply_poll := 0.0
var _supply_hover: Label

func _setup_supply_visuals() -> void:
	var home := str(get_meta("building_id", ""))
	if home not in ["coop", "barn"]: return
	_supply_ui = get_tree().get_first_node_in_group("player_inventory_ui")
	for fixture_name in ["Feeder", "Water"]:
		var sprite := get_node_or_null(fixture_name) as Sprite2D
		if sprite == null: continue
		var kind := "food" if fixture_name == "Feeder" else "water"
		var full := sprite.texture
		if home == "coop" and kind == "food": full = COOP_FOOD_FULL
		var dry: Texture2D = SUPPLY_EMPTY[home + "_" + kind]
		var mask := SUPPLY_OUTLINE.outline_image(full.get_image())
		var outline := Sprite2D.new()
		outline.texture = ImageTexture.create_from_image(mask)
		outline.centered = false
		outline.position = Vector2(-1, -1)
		outline.show_behind_parent = true
		outline.modulate = Color("#fff0a2")
		outline.hide()
		sprite.add_child(outline)
		var warning := Label.new()
		warning.text = "!"
		warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		warning.add_theme_font_size_override("font_size", 11)
		warning.add_theme_color_override("font_color", Color("#ffd574"))
		warning.add_theme_color_override("font_outline_color", Color("#633824"))
		warning.add_theme_constant_override("outline_size", 3)
		warning.position = Vector2(full.get_width() * 0.5 - 8.0, -9)
		warning.size = Vector2(16, 14)
		warning.z_as_relative = false
		warning.z_index = 6
		warning.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sprite.add_child(warning)
		_supply_views[kind] = {"sprite": sprite, "full": full, "dry": dry, "outline": outline, "warning": warning, "amount": -1, "limit": -1}
	_supply_hover = Label.new()
	_supply_hover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_supply_hover.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_supply_hover.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_supply_hover.add_theme_font_size_override("font_size", 11)
	_supply_hover.add_theme_color_override("font_color", Color("#fff0d2"))
	var bubble := StyleBoxFlat.new()
	bubble.bg_color = Color("#493021")
	bubble.border_color = Color("#d6ae67")
	bubble.set_border_width_all(1)
	bubble.set_corner_radius_all(2)
	_supply_hover.add_theme_stylebox_override("normal", bubble)
	_supply_hover.z_as_relative = false
	_supply_hover.z_index = 7
	_supply_hover.hide()
	add_child(_supply_hover)
	refresh_supply_visuals()

func refresh_supply_visuals() -> void:
	var info := SUPPLY_ANIMALS.supply_info(str(get_meta("building_id", "")))
	for kind in _supply_views:
		var entry: Dictionary = _supply_views[kind]
		var amount := int(info.get(kind, 0))
		var limit := int(info.get("capacity", 0))
		if amount == int(entry["amount"]) and limit == int(entry["limit"]): continue
		entry["amount"] = amount
		entry["limit"] = limit
		var sprite: Sprite2D = entry["sprite"]
		sprite.texture = entry["full"] if amount > 0 else entry["dry"]
		var warning: Label = entry["warning"]
		warning.visible = limit > 0 and amount == 0

func _process(delta: float) -> void:
	if not is_instance_valid(_supply_hover): return
	_supply_poll += delta
	if _supply_poll >= 0.25:
		_supply_poll = 0.0
		refresh_supply_visuals()
	var mouse := get_global_mouse_position()
	var hovered := ""
	var gui := get_viewport().gui_get_hovered_control()
	var blocked := is_instance_valid(_supply_ui) and bool(_supply_ui.get("inventory_visible"))
	if not blocked and not (gui is BaseButton or gui is LineEdit or gui is TextEdit):
		for kind in _supply_views:
			var sprite: Sprite2D = _supply_views[kind]["sprite"]
			if sprite.get_rect().has_point(sprite.to_local(mouse)):
				hovered = str(kind)
				break
	for kind in _supply_views:
		var outline: Sprite2D = _supply_views[kind]["outline"]
		outline.visible = kind == hovered
	_supply_hover.visible = not hovered.is_empty()
	if hovered.is_empty(): return
	var entry: Dictionary = _supply_views[hovered]
	var sprite: Sprite2D = entry["sprite"]
	var text := "%s: %d/%d" % ["Comida" if hovered == "food" else "Água", entry["amount"], entry["limit"]]
	if int(entry["amount"]) == 0: text += " • Vazio"
	if _supply_hover.text != text:
		_supply_hover.text = text
		_supply_hover.size = Vector2(maxf(100.0, _supply_hover.get_minimum_size().x + 10.0), 18.0)
	_supply_hover.position = sprite.position + Vector2(sprite.texture.get_width() * 0.5 - _supply_hover.size.x * 0.5, -24)
