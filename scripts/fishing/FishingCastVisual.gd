extends Node2D
## Desenho leve, sem nós de física, luzes ou consultas ao mapa.
var _mode: int = 0
var _feet: Vector2
var _direction: Vector2 = Vector2.DOWN
var _destination: Vector2
var _progress: float = 0.0
var _charge: float = 0.0
var _elapsed: float = 0.0
var _bite_remaining: float = 1.0
var _tug: Vector2 = Vector2.ZERO
var _perfect_zone := Vector2(-1.0, -1.0)
var _perfect_cast := false

func show_charge(feet: Vector2, direction: Vector2, power: float, charge: float, perfect_zone: Vector2 = Vector2(-1.0, -1.0)) -> void:
	_mode = 0
	_feet = feet
	_direction = direction
	_progress = power
	_charge = clampf(charge, 0.0, 1.0)
	_perfect_zone = perfect_zone
	_perfect_cast = false
	queue_redraw()

func show_cast(feet: Vector2, direction: Vector2, destination: Vector2, progress: float, perfect: bool = false) -> void:
	_mode = 1
	_perfect_cast = perfect
	_feet = feet
	_direction = direction
	_destination = destination
	_progress = progress
	queue_redraw()

func show_wait(feet: Vector2, direction: Vector2, destination: Vector2, elapsed: float) -> void:
	_mode = 2
	_feet = feet
	_direction = direction
	_destination = destination
	_elapsed = elapsed
	queue_redraw()

func show_bite(feet: Vector2, direction: Vector2, destination: Vector2, elapsed: float, remaining: float, tug: Vector2) -> void:
	_mode = 3
	_feet = feet
	_direction = direction
	_destination = destination
	_elapsed = elapsed
	_bite_remaining = clampf(remaining, 0.0, 1.0)
	_tug = tug
	queue_redraw()

func show_hooked(feet: Vector2, direction: Vector2, destination: Vector2) -> void:
	_mode = 4
	_feet = feet
	_direction = direction
	_destination = destination
	_elapsed = 0.0
	queue_redraw()

func _draw() -> void:
	var foot := to_local(_feet).round()
	var hand := foot + Vector2(0.0, -22.0) + _direction * 7.0
	var tip := (hand + _direction * 23.0 + Vector2(0.0, -15.0)).round()
	if _mode == 0:
		tip = (hand - _direction * (8.0 + _charge * 9.0) + Vector2(0.0, -24.0)).round()
	elif _mode == 1:
		tip += Vector2(0.0, -sin(_progress * PI) * 9.0)
	elif _mode == 3:
		tip += Vector2(0.0, roundf(_tug.y * 0.6))
	elif _mode == 4:
		tip += Vector2(0.0, -12.0)
	# Vara provisória desenhada na mão, sem girar o sprite de inventário.
	draw_line(hand, tip, Color("#493222"), 4.0)
	draw_line(hand + Vector2(0, -1), tip, Color("#c69450"), 2.0)
	draw_line(hand, hand.lerp(tip, 0.24), Color("#765139"), 4.0)
	if _mode == 0:
		_draw_charge_bar(foot)
		return
	var destination := to_local(_destination).round()
	var bobber := destination
	if _mode == 1:
		bobber = tip.lerp(destination, _progress) + Vector2(0.0, -sin(PI * _progress) * 42.0)
	else:
		if _mode == 3:
			bobber += _tug.round()
		else:
			bobber.y += roundf(sin(_elapsed * 3.8) * 1.5)
		var ripple_speed := 1.8 if _mode == 3 else 0.75
		for i in range(2):
			var phase := fposmod(_elapsed * ripple_speed + float(i) * 0.5, 1.0)
			var radius := 3.0 + phase * (17.0 if _mode == 3 else 11.0)
			var points := PackedVector2Array()
			for j in range(17):
				var angle := TAU * float(j) / 16.0
				points.append((destination + Vector2(cos(angle) * radius, sin(angle) * radius * 0.48)).round())
			draw_polyline(points, Color(0.76, 0.92, 0.97, (1.0 - phase) * 0.65), 1.0)
		if _elapsed < 0.32 and _mode != 4:
			for i in range(6):
				var angle := float(i) * TAU / 6.0
				var p := destination + Vector2(cos(angle) * _elapsed * 48.0, sin(angle) * _elapsed * 17.0 - sin(_elapsed / 0.32 * PI) * 12.0)
				draw_rect(Rect2(p.round(), Vector2(2, 2)), Color(0.83, 0.96, 1.0, 1.0 - _elapsed / 0.32))
	bobber = bobber.round()
	# Linha curva discreta em três segmentos.
	var middle := (tip.lerp(bobber, 0.5) + Vector2(0.0, 5.0 if _mode == 2 else (-1.0 if _mode == 3 or _mode == 4 else -5.0))).round()
	draw_polyline(PackedVector2Array([tip, middle, bobber]), Color("#343839"), 2.0)
	draw_polyline(PackedVector2Array([tip, middle, bobber]), Color("#e2dfbd"), 1.0)
	# Boia em pixel art, 6x10 unidades.
	draw_rect(Rect2(bobber + Vector2(-3, -7), Vector2(6, 9)), Color("#523936"))
	draw_rect(Rect2(bobber + Vector2(-2, -6), Vector2(4, 4)), Color("#e96b53"))
	draw_rect(Rect2(bobber + Vector2(-2, -2), Vector2(4, 3)), Color("#fff2d3"))
	draw_rect(Rect2(bobber + Vector2(-1, -10), Vector2(2, 3)), Color("#bda881"))
	if _mode == 1 and _perfect_cast:
		for i in range(5):
			var angle := TAU * float(i) / 5.0 + _progress * 2.0
			var spark := bobber + Vector2(cos(angle), sin(angle)) * (4.0 + 12.0 * _progress)
			draw_rect(Rect2(spark.round(), Vector2(2, 2)), Color(1.0, 0.86, 0.35, 1.0 - _progress * 0.6))
	if _mode == 2 and _perfect_cast and _elapsed < 0.65:
		draw_arc(destination, 4.0 + _elapsed * 18.0, 0.0, TAU, 16, Color(1.0, 0.86, 0.35, 0.8 * (1.0 - _elapsed / 0.65)), 1.0)
	if _mode == 3:
		_draw_bite_marker(foot)

# Moldura de madeira em pixel art; a escala visual continua usando a força real.
func _draw_charge_bar(foot: Vector2) -> void:
	var p := (foot + Vector2(-36, -82)).round()
	var track := Rect2(p + Vector2(5, 4), Vector2(62, 8))
	var outer := Rect2(p, Vector2(72, 16))
	var ink := Color("#38271e")
	var gold := Color("#ffdf70")
	# Sombra, madeira e acabamento dourado discreto.
	draw_rect(Rect2(p + Vector2(2, 3), outer.size), Color(0.0, 0.0, 0.0, 0.28))
	draw_rect(Rect2(p + Vector2(2, 0), Vector2(68, 16)), ink)
	draw_rect(Rect2(p + Vector2(0, 2), Vector2(72, 12)), ink)
	draw_rect(Rect2(p + Vector2(2, 2), Vector2(68, 12)), Color("#98623b"))
	draw_rect(Rect2(p + Vector2(3, 2), Vector2(66, 1)), Color("#e1b777"))
	draw_rect(Rect2(p + Vector2(3, 13), Vector2(66, 1)), Color("#624029"))
	draw_rect(Rect2(track.position - Vector2.ONE, track.size + Vector2(2, 2)), Color("#503924"))
	draw_rect(track, Color("#282e29"))
	var width := roundf(track.size.x * clampf(_progress, 0.0, 1.0))
	var perfect_now := _perfect_zone.x >= 0.0 and _progress >= _perfect_zone.x and _progress <= _perfect_zone.y
	# Cores indicam o carregamento, sem mudar a distância ou a precisão reais.
	var fill := Color("#c2aa54").lerp(Color("#83c75c"), _charge)
	if perfect_now: fill = Color("#e6be4f")
	if width > 0.0:
		draw_rect(Rect2(track.position, Vector2(width, 8)), fill.darkened(0.27))
		draw_rect(Rect2(track.position, Vector2(width, 6)), fill)
		draw_rect(Rect2(track.position, Vector2(width, 1)), fill.lightened(0.35))
	for i in range(1, 4):
		var x := track.position.x + roundf(track.size.x * float(i) / 4.0)
		draw_rect(Rect2(x, track.position.y + 6, 1, 2), Color(0.12, 0.12, 0.08, 0.55))
	if _perfect_zone.x >= 0.0:
		var left := track.position.x + roundf(track.size.x * _perfect_zone.x)
		var right := track.position.x + roundf(track.size.x * _perfect_zone.y)
		var zone := Rect2(left, track.position.y - 1, maxf(1.0, right - left), track.size.y + 2)
		draw_rect(zone, Color(1.0, 0.83, 0.26, 0.22))
		draw_rect(zone, gold, false, 1.0)
		var mid := roundf((left + right) * 0.5)
		draw_colored_polygon(PackedVector2Array([Vector2(mid - 3, p.y - 5), Vector2(mid + 3, p.y - 5), Vector2(mid, p.y - 1)]), gold)
	# Ponteiro de força visível mesmo sem a habilidade de lançamento perfeito.
	var pointer := clampf(track.position.x + width, track.position.x, track.end.x - 1.0)
	draw_rect(Rect2(pointer, track.position.y, 1, track.size.y), Color("#fff4d2"))
	if perfect_now:
		draw_rect(Rect2(p + Vector2(-3, 6), Vector2(2, 3)), gold)
		draw_rect(Rect2(p + Vector2(73, 6), Vector2(2, 3)), gold)

func _draw_bite_marker(foot: Vector2) -> void:
	# Exclamação em pixel art com contorno escuro e barra de reação.
	var bounce := roundf(absf(sin(_elapsed * 8.0)) * 3.0)
	var center := foot + Vector2(0.0, -85.0 - bounce)
	var outline := Color("#422c23")
	var gold := Color("#ffe16b")
	draw_rect(Rect2(center + Vector2(-4, -10), Vector2(8, 14)), outline)
	draw_rect(Rect2(center + Vector2(-3, 5), Vector2(6, 6)), outline)
	draw_rect(Rect2(center + Vector2(-2, -8), Vector2(4, 10)), gold)
	draw_rect(Rect2(center + Vector2(-1, 7), Vector2(2, 2)), gold)
	draw_rect(Rect2(center + Vector2(-16, 15), Vector2(32, 5)), outline)
	var width := roundf(28.0 * _bite_remaining)
	if width > 0.0:
		var meter_color := Color("#e96b53").lerp(gold, _bite_remaining)
		draw_rect(Rect2(center + Vector2(-14, 16), Vector2(width, 3)), meter_color)
