extends RefCounted
## V2.8.1A: reserva transitória de evento. Nunca é serializada no save.
## Na V2.8.1B o diretor de cenas usará esta sessão para controlar atores e câmera.
var _current: Dictionary = {}

func active() -> bool:
	return not _current.is_empty()

func snapshot() -> Dictionary:
	return _current.duplicate(true)

func begin(world_id: String, npc_id: String, event_id: String, ctx: Dictionary, trigger: String = "dialogue") -> bool:
	if active() or world_id.is_empty() or npc_id.is_empty() or event_id.is_empty(): return false
	if int(ctx.get("absolute_day", 0)) < 1 or trigger not in ["dialogue", "location", "story"]: return false
	_current = {"world_id": world_id, "npc_id": npc_id, "event_id": event_id, "day": int(ctx["absolute_day"]), "trigger": trigger}
	return true

func matches(world_id: String, npc_id: String, event_id: String, ctx: Dictionary, trigger: String = "dialogue") -> bool:
	return active() and str(_current["world_id"]) == world_id and str(_current["npc_id"]) == npc_id and str(_current["event_id"]) == event_id and int(_current["day"]) == int(ctx.get("absolute_day", -1)) and str(_current["trigger"]) == trigger

func cancel(world_id: String, npc_id: String, event_id: String) -> bool:
	if not active() or str(_current["world_id"]) != world_id or str(_current["npc_id"]) != npc_id or str(_current["event_id"]) != event_id: return false
	reset()
	return true

func reset() -> void:
	_current.clear()
