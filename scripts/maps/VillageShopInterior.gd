extends Node2D
## Sala comercial reutilizável. Móveis são cenários, não máquinas da fazenda.
@export var room_size := Vector2(512, 384)
var _occupied: Array[Rect2] = []

func _ready() -> void:
	var backdrop := Polygon2D.new()
	backdrop.name = "Backdrop"
	backdrop.z_index = -10
	backdrop.color = Color("#28211d")
	backdrop.polygon = PackedVector2Array([Vector2(-4096, -4096), Vector2(room_size.x + 4096, -4096), room_size + Vector2(4096, 4096), Vector2(-4096, room_size.y + 4096)])
	add_child(backdrop)
	for node in get_children():
		var body := node as StaticBody2D
		if body != null and body.has_meta("footprint"):
			var area: Rect2 = body.get_meta("footprint")
			_occupied.append(Rect2(body.position + area.position, area.size))
			_add_shape(body, area)
	var boundary := StaticBody2D.new()
	boundary.name = "Boundary"
	boundary.collision_layer = 1
	boundary.collision_mask = 0
	add_child(boundary)
	for area in [Rect2(0, 0, room_size.x, 80), Rect2(0, 80, 16, room_size.y - 80), Rect2(room_size.x - 16, 80, 16, room_size.y - 80), Rect2(0, room_size.y - 12, room_size.x, 12)]:
		_add_shape(boundary, area)
	if get_tree().get_first_node_in_group("map_manager") == null:
		$Camera2D.enabled = true
		$Camera2D.make_current()
		get_viewport().size_changed.connect(_fit_preview)
		_fit_preview()

func _add_shape(body: StaticBody2D, area: Rect2) -> void:
	var rectangle := RectangleShape2D.new()
	rectangle.size = area.size
	var collider := CollisionShape2D.new()
	collider.shape = rectangle
	collider.position = area.get_center()
	body.add_child(collider)

func _fit_preview() -> void:
	var view := get_viewport_rect().size
	$Camera2D.zoom = Vector2.ONE * minf(3.0, minf(view.x / (room_size.x + 32.0), view.y / (room_size.y + 32.0)))

func bounds() -> Rect2:
	return Rect2(Vector2.ZERO, room_size)

func visual_bounds() -> Rect2:
	return bounds()

func spawn_foot() -> Vector2:
	return Vector2(room_size.x * 0.5, room_size.y - 62.0)

func exit_zone() -> Rect2:
	return Rect2(room_size.x * 0.5 - 40, room_size.y - 34, 80, 20)

func valid_foot(point: Vector2) -> bool:
	if not point.is_finite(): return false
	var foot := Rect2(point - Vector2(10, 5), Vector2(20, 10))
	if not Rect2(16, 80, room_size.x - 32, room_size.y - 92).encloses(foot): return false
	for area in _occupied:
		if area.intersects(foot): return false
	return true

func merchant_point() -> Vector2:
	return $Merchant.position

func customer_point() -> Vector2:
	return $Customer.position
