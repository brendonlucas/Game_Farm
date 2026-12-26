extends RefCounted
## V2.2.3B: destinos provisórios apenas na partida; agendas definitivas têm prioridade.
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const PLACEMENTS := {
	"cece": ["cece_house", "cece_home", "home"],
	"luiz": ["general_store", "general_store_counter", "work"],
	"elizabeth": ["animal_shop", "animal_shop_counter", "work"],
	"eduardo": ["blacksmith", "blacksmith_counter", "work"],
	"luna": ["blacksmith", "luna_work", "work"],
	"matilda": ["tavern", "tavern_counter", "work"],
	"matheus": ["carpentry", "matheus_workbench", "work"],
	"liza": ["carpentry", "carpentry_counter", "work"]
}
const OWNERS := {"agriculture": "luiz", "animals": "elizabeth", "blacksmith": "eduardo", "tavern": "matilda", "carpenter": "liza"}

static func is_real(id: String) -> bool:
	return DB.DEFINITIONS.has(id) and not id.begins_with("test_")

static func provisional_goal(id: String, ctx: Dictionary) -> Dictionary:
	if not is_real(id) or not SCHEDULE.valid_context(ctx): return {}
	var spot: Array = PLACEMENTS.get(id, ["village", id + "_start", "idle"])
	# Apenas uma agenda experimental de deslocamento, não horários narrativos finais.
	if id == "cece" and SCHEDULE.weekday(ctx) < 5 and int(ctx["minute"]) >= 540 and int(ctx["minute"]) < 1020:
		spot = ["general_store", "cece_work", "work"]
	return {"map": spot[0], "point": spot[1], "activity": spot[2], "agenda": "v223b_provisional"}

static func route(graph: Dictionary, source: String, target: String) -> Array[String]:
	var result: Array[String] = []
	if source.is_empty() or target.is_empty(): return result
	if source == target:
		result.append(source)
		return result
	var queue: Array[String] = [source]
	var previous := {}
	previous[source] = ""
	var index := 0
	while index < queue.size():
		var current: String = queue[index]
		index += 1
		var links: Dictionary = graph.get(current, {})
		var neighbors: Array = links.keys()
		neighbors.sort()
		for raw in neighbors:
			var next := str(raw)
			var link: Dictionary = links[next]
			if previous.has(next) or str(link.get("exit", "")).is_empty() or str(link.get("arrival", "")).is_empty(): continue
			previous[next] = current
			if next == target:
				var step := target
				while not step.is_empty():
					result.push_front(step)
					step = str(previous[step])
				return result
			queue.append(next)
	return result
