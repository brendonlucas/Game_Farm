extends RefCounted
## Estado serializável. Duração e saldo em segundos reais de partida.

static func capacity(tier: int) -> int:
	return 20 if tier == 1 else 50

static func make_order(recipe: Dictionary, cost: Dictionary, duration: int, batches: int) -> Dictionary:
	return {"recipe_id": str(recipe["id"]), "output_id": str(recipe["output"]["id"]), "unit_cost": cost.duplicate(true), "duration": duration, "total": batches, "pending": batches, "completed": 0, "ready": 0, "remaining": duration, "time_unit": "seconds"}

static func integer(value: Variant, low: int, high: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value == floor(float(value)) and value >= low and value <= high

static func valid(state: Dictionary, tier: int, core: RefCounted) -> bool:
	if state.is_empty(): return true
	if not state.get("recipe_id") is String or not state.get("output_id") is String or not state.get("unit_cost") is Dictionary: return false
	var recipe: Dictionary = core.call("get_recipe", state["recipe_id"])
	if recipe.is_empty() or recipe.get("station") != "furnace" or recipe.get("mode") != "timed" or int(recipe["min_station_tier"]) > tier: return false
	if state["output_id"] != recipe["output"]["id"] or int(recipe["output"]["quantity"]) != 1: return false
	var cost: Dictionary = core.call("get_cost", state["recipe_id"], 1)
	var stored: Dictionary = state["unit_cost"]
	if stored.size() != cost.size(): return false
	for id in cost:
		if not integer(stored.get(id), int(cost[id]), int(cost[id])): return false
	var cap := capacity(tier)
	for key in ["total", "pending", "completed", "ready"]:
		if not integer(state.get(key), 0, cap): return false
	if not integer(state.get("duration"), 1, 1440): return false
	if state.get("time_unit", "seconds") != "seconds": return false
	var raw_remaining: Variant = state.get("remaining")
	if not (raw_remaining is int or raw_remaining is float): return false
	var remaining := float(raw_remaining)
	if not is_finite(remaining) or remaining < 0.0 or remaining > float(state["duration"]): return false
	var pending := int(state["pending"])
	var completed := int(state["completed"])
	var ready := int(state["ready"])
	return int(state["total"]) == pending + completed and ready <= completed and pending + ready > 0 and (remaining > 0.0 if pending > 0 else remaining == 0.0)

static func advance(state: Dictionary, seconds: float) -> bool:
	if state.is_empty() or not is_finite(seconds) or seconds <= 0.0 or int(state["pending"]) <= 0: return false
	var left := seconds
	while left > 0.0 and int(state["pending"]) > 0:
		var used := minf(left, float(state["remaining"]))
		left -= used
		state["remaining"] = maxf(0.0, float(state["remaining"]) - used)
		if float(state["remaining"]) <= 0.000001:
			state["remaining"] = 0.0
			state["pending"] = int(state["pending"]) - 1
			state["completed"] = int(state["completed"]) + 1
			state["ready"] = int(state["ready"]) + 1
			if int(state["pending"]) > 0: state["remaining"] = int(state["duration"])
	return true
