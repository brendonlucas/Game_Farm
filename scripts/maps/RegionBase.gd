extends Node2D
## A cena contém os terrenos e marcadores editáveis. Nenhum tile é repintado por script.
@export var region_id: String = ""
@export var map_size: Vector2 = Vector2(1536, 1024)

func bounds() -> Rect2:
	return Rect2(Vector2.ZERO, map_size)

func spawn_foot() -> Vector2:
	var marker := get_node_or_null("DefaultSpawn") as Marker2D
	return marker.position if is_instance_valid(marker) else map_size * 0.5

func valid_foot(point: Vector2) -> bool:
	return point.is_finite() and bounds().grow(-16.0).has_point(point)

func transition_points() -> Node2D:
	return get_node_or_null("MapTransitions") as Node2D
