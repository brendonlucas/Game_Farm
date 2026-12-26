extends RefCounted
## Cadastro separado dos animais de produção; uma companhia de cada tipo.
const SAVE_KEY := "farm_companions"
const KINDS := ["dog", "horse"]
const NAMES := {"dog": "Cachorro", "horse": "Cavalo"}
const RIDE_MULTIPLIER := 1.65

static func snapshot() -> Dictionary:
	var raw: Variant = Saves.current.get(SAVE_KEY, {})
	return raw.duplicate(true) if raw is Dictionary else {}

static func adopt(kind: String) -> bool:
	if kind not in KINDS or str(Saves.current.get("id", "")).is_empty(): return false
	var data := snapshot()
	if data.has(kind): return false
	data[kind] = {"name": NAMES[kind], "friendship": 0, "last_pet_day": -1, "follow": true}
	Saves.current[SAVE_KEY] = data
	return true

static func record(kind: String) -> Dictionary:
	var data: Variant = Saves.current.get(SAVE_KEY, {})
	if not data is Dictionary: return {}
	var value: Variant = data.get(kind, {})
	return value if value is Dictionary else {}

static func pet(kind: String, day: int) -> bool:
	var item := record(kind)
	if item.is_empty() or int(item.get("last_pet_day", -1)) == day: return false
	item["last_pet_day"] = day
	item["friendship"] = clampi(int(item.get("friendship", 0)) + 5, 0, 100)
	return true

static func position_for(kind: String) -> Vector2:
	var item := record(kind)
	if not item.has("x") or not item.has("y"): return Vector2(INF, INF)
	var x: Variant = item["x"]
	var y: Variant = item["y"]
	if not (x is float or x is int) or not (y is float or y is int): return Vector2(INF, INF)
	return Vector2(float(x), float(y))

static func store_position(kind: String, point: Vector2) -> void:
	var item := record(kind)
	if item.is_empty() or not point.is_finite(): return
	item["x"] = point.x
	item["y"] = point.y
