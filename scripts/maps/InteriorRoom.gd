extends Node2D
## Sala provisória. Nas próximas etapas, substituir o desenho por TileMapLayers.
@export var room_size := Vector2i(10, 8)
@export var room_name := "Interior"
const TILE := 32

func bounds() -> Rect2:
	return Rect2(Vector2.ZERO, Vector2(room_size * TILE))

func spawn_foot() -> Vector2:
	var dimensions := bounds().size
	return Vector2(dimensions.x * 0.5, dimensions.y - 65.0)

func exit_zone() -> Rect2:
	var dimensions := bounds().size
	return Rect2(dimensions.x * 0.5 - 23.0, dimensions.y - 31.0, 46.0, 19.0)

func valid_foot(point: Vector2) -> bool:
	var dimensions := bounds().size
	return Rect2(25, 36, dimensions.x - 50, dimensions.y - 52).has_point(point) and not exit_zone().has_point(point)

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = -4
	var dimensions := bounds().size
	_wall(Rect2(0, 0, dimensions.x, 32))
	_wall(Rect2(0, 32, 16, dimensions.y - 32))
	_wall(Rect2(dimensions.x - 16, 32, 16, dimensions.y - 32))
	_wall(Rect2(0, dimensions.y - 12, dimensions.x, 12))
	var label := Label.new()
	label.text = room_name + " • Interior provisório"
	label.position = Vector2(0, 6)
	label.size = Vector2(dimensions.x, 20)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color("#ffebc9"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)

func _wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var collider := CollisionShape2D.new()
	collider.shape = shape
	body.position = rect.get_center()
	body.add_child(collider)
	add_child(body)

func _draw() -> void:
	var dimensions := bounds().size
	draw_rect(bounds().grow(4096), Color("#201916"))
	draw_rect(bounds(), Color("#6b4530"))
	for y in range(1, room_size.y):
		for x in range(room_size.x):
			var point := Vector2(x * TILE, y * TILE)
			var color := Color("#b88956") if (x + y) % 2 == 0 else Color("#c39560")
			draw_rect(Rect2(point, Vector2(TILE, TILE)), color)
			draw_line(point + Vector2(0, TILE - 1), point + Vector2(TILE, TILE - 1), Color("#94683f"))
			draw_line(point + Vector2(16, 0), point + Vector2(16, TILE - 1), Color("#a37849"))
	draw_rect(Rect2(0, 0, dimensions.x, 32), Color("#71472e"))
	draw_rect(Rect2(0, 32, 16, dimensions.y - 32), Color("#755137"))
	draw_rect(Rect2(dimensions.x - 16, 32, 16, dimensions.y - 32), Color("#755137"))
	draw_rect(Rect2(0, dimensions.y - 12, dimensions.x, 12), Color("#69472e"))
	draw_rect(exit_zone(), Color("#76533a"))
	var center := exit_zone().get_center()
	draw_colored_polygon(PackedVector2Array([center + Vector2(-7,-4), center + Vector2(7,-4), center + Vector2(0,5)]), Color("#f7d79a"))
