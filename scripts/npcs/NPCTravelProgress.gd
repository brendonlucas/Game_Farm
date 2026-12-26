extends RefCounted
## Progresso em coordenadas locais do mapa, serializável em JSON.
static func encode(point: Vector2) -> Array:
	return [point.x, point.y]

static func decode(raw: Variant) -> Vector2:
	if not raw is Array or raw.size() != 2: return Vector2(INF, INF)
	for component in raw:
		if not (component is int or component is float): return Vector2(INF, INF)
	return Vector2(float(raw[0]), float(raw[1]))

## Consome distância ao longo da polilinha, jamais por porcentagem global.
## Não altera a entrada; remove somente segmentos efetivamente percorridos.
static func advance(position: Vector2, raw_path: Array, distance: float) -> Dictionary:
	var path: Array = raw_path.duplicate(true)
	var remaining := maxf(0.0, distance)
	if not position.is_finite() or not is_finite(remaining): return {}
	while not path.is_empty():
		var target := decode(path[0])
		if not target.is_finite(): return {}
		var length := position.distance_to(target)
		if length <= 0.001:
			position = target
			path.pop_front()
			continue
		if remaining < length:
			position = position.move_toward(target, remaining)
			break
		position = target
		remaining -= length
		path.pop_front()
	return {"position": encode(position), "path": path, "arrived": path.is_empty()}
