extends Node2D
## Efeito transitório, sem responsabilidade sobre inventário ou produção.
signal landed
const FLIGHT_SECONDS := 0.24
const IMPACT_SECONDS := 0.18
var origin: Vector2
var destination: Vector2
var height: float
var elapsed := 0.0
var icon: Sprite2D
var emitted := false

static func arc_point(start: Vector2, finish: Vector2, t: float, arc_height: float) -> Vector2:
	var progress := clampf(t, 0.0, 1.0)
	return start.lerp(finish, progress) - Vector2(0.0, 4.0 * arc_height * progress * (1.0 - progress))

func setup(texture: Texture2D, start: Vector2, finish: Vector2, side: float) -> void:
	origin = start
	destination = finish
	height = clampf(start.distance_to(finish) * 0.22, 10.0, 24.0)
	position = start
	z_as_relative = false
	z_index = 8
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon = Sprite2D.new()
	icon.texture = texture
	var image_size := texture.get_size()
	icon.scale = Vector2.ONE * side / maxf(image_size.x, image_size.y)
	var shadow := Sprite2D.new()
	shadow.texture = texture
	shadow.position = Vector2(2, 2) / icon.scale
	shadow.modulate = Color(0, 0, 0, 0.20)
	shadow.show_behind_parent = true
	icon.add_child(shadow)
	add_child(icon)

func _process(delta: float) -> void:
	elapsed += maxf(delta, 0.0)
	if elapsed < FLIGHT_SECONDS:
		var t := elapsed / FLIGHT_SECONDS
		position = arc_point(origin, destination, t, height)
		return
	position = destination
	if not emitted:
		emitted = true
		icon.hide()
		landed.emit()
	if elapsed >= FLIGHT_SECONDS + IMPACT_SECONDS:
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	if not emitted: return
	var t := clampf((elapsed - FLIGHT_SECONDS) / IMPACT_SECONDS, 0.0, 1.0)
	for i in range(5):
		var angle := PI + float(i) * PI / 4.0
		var p := Vector2(cos(angle), sin(angle)) * (3.0 + t * 12.0)
		var color := Color(1.0, 0.83, 0.48, (1.0 - t) * 0.85)
		draw_rect(Rect2(p, Vector2.ONE * (2.0 if i % 2 == 0 else 1.0)), color)
