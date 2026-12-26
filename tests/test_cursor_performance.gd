extends SceneTree
const Manager = preload("res://autoload/CursorManager.gd")

func _initialize() -> void:
	assert(Manager.WORLD_QUERY_INTERVAL_MS == 83)
	assert(Manager.world_query_due(0, 0))
	assert(not Manager.world_query_due(82, 83))
	assert(Manager.world_query_due(83, 83))
	var calls: int = 0
	var next_ms: int = 0
	# Simula 120 FPS por um segundo, com resultado inclusive vazio.
	for frame in range(120):
		var now_ms: int = floori(float(frame) * 1000.0 / 120.0)
		if Manager.world_query_due(now_ms, next_ms):
			calls += 1
			next_ms = now_ms + Manager.WORLD_QUERY_INTERVAL_MS
	assert(calls <= 13 and calls >= 10)
	# UI e overlay mantêm prioridade sobre resultados de mundo em cache.
	var candidates: Array = [{"cursor":"pickup", "scope":"world", "priority":100}, {"cursor":"point", "scope":"ui", "priority":10}]
	assert(Manager.select_cursor(candidates, false, false) == "pickup")
	assert(Manager.select_cursor(candidates, true, false) == "point")
	assert(Manager.select_cursor(candidates, false, true) == "default")
	assert(Manager.select_cursor([], false, false) == "default")
	var manager := Manager.new()
	manager._world_candidates.append({"cursor":"axe", "scope":"world"})
	manager._world_next_query_ms = 1000
	manager._invalidate_world_query()
	assert(manager._world_candidates.is_empty())
	assert(manager._world_next_query_ms == 0)
	manager.free()
	print("Cursor V1.6.1: intervalo e prioridades OK")
	quit()
