extends Node2D
## Cena isolada: não altera o save. Rotas e obstáculos de exemplo.
@onready var merchant = $NPCs/Merchant
@onready var resident = $NPCs/Resident
@onready var status: Label = $Status
var show_routes := true

func _ready() -> void:
	merchant.walk_finished.connect(_on_finished.bind("Comerciante"))
	resident.walk_finished.connect(_on_finished.bind("Moradora"))

func _process(_delta: float) -> void:
	if show_routes and (merchant.is_walking() or resident.is_walking()): queue_redraw()
	$State.text = "Comerciante: %s    •    Moradora: %s" % [merchant.navigation_status, resident.navigation_status]

func _on_finished(point_id: String, success: bool, reason: String, actor_name: String) -> void:
	status.text = "%s: %s (%s)" % [actor_name, "chegou a " + point_id if success else "não conseguiu chegar", reason]
	queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_1:
			merchant.walk_to_point("town_square", "leisure")
			resident.walk_to_point("garden", "leisure")
			status.text = "Caminhando até os destinos do outro lado dos obstáculos."
		KEY_2:
			merchant.walk_to_point("merchant_home", "home")
			resident.walk_to_point("resident_home", "home")
			status.text = "Voltando para casa."
		KEY_3:
			merchant.walk_to_point("blocked_point")
			status.text = "Destino dentro de um obstáculo; a rota deverá falhar."
		KEY_SPACE:
			merchant.cancel_walk()
			resident.cancel_walk()
			status.text = "Caminhada interrompida."
		KEY_R:
			show_routes = not show_routes
		_:
			return
	queue_redraw()
	get_viewport().set_input_as_handled()

func _draw() -> void:
	draw_rect(Rect2(12, 12, 1000, 640), Color("#262e26"))
	draw_rect(Rect2(48, 144, 896, 432), Color("#6b8352"))
	for y in range(144, 577, 16):
		draw_line(Vector2(48, y), Vector2(944, y), Color(0.15, 0.22, 0.13, 0.16))
	for x in range(48, 945, 16):
		draw_line(Vector2(x, 144), Vector2(x, 576), Color(0.15, 0.22, 0.13, 0.16))
	for rect in [Rect2(400, 218, 192, 260), Rect2(650, 296, 96, 108)]:
		draw_rect(rect, Color("#594537"))
		draw_rect(Rect2(rect.position + Vector2(5, 5), rect.size - Vector2(10, 10)), Color("#927456"))
	for node in $Points.get_children():
		draw_circle(node.position, 7, Color("#edc678") if node.point_id != "blocked_point" else Color("#dc7061"))
		draw_circle(node.position, 3, Color("#362a20"))
	if show_routes and is_instance_valid(merchant) and is_instance_valid(resident):
		for actor in [merchant, resident]:
			var route: PackedVector2Array = actor.debug_route()
			if route.size() >= 2:
				var local_route := PackedVector2Array()
				for point in route: local_route.append(to_local(point))
				draw_polyline(local_route, Color("#ffdd88") if actor == merchant else Color("#c9f5ec"), 2.0)
