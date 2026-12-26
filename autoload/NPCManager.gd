extends Node
## Estado lógico por mundo, navegação e execução de agendas V1.14.
signal npc_changed(npc_id: String)
signal roster_changed
signal routine_changed(npc_id: String)
signal friendship_changed(npc_id: String, delta: int, old_points: int, new_points: int)
const INVENTORY = preload("res://scripts/inventory/InventoryManager.gd")
const CALENDAR = preload("res://scripts/npcs/NPCSocialCalendar.gd")
const GIFTS = preload("res://scripts/npcs/NPCGifts.gd")
const EVENTS = preload("res://scripts/npcs/NPCRelationshipEvents.gd")
const EVENT_SESSION = preload("res://scripts/npcs/events/NPCEventSession.gd")
var _event_session = EVENT_SESSION.new()
const MARRIAGE = preload("res://scripts/npcs/NPCMarriage.gd")
const ROMANCE = preload("res://scripts/npcs/NPCRomance.gd")
const FRIENDSHIP = preload("res://scripts/npcs/NPCFriendship.gd")
const PLAYER_DIALOGUE_SELECTOR = preload("res://scripts/npcs/NPCPlayerDialogueSelector.gd")
const DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const FRIENDSHIP_TOAST = preload("res://scripts/npcs/NPCFriendshipToast.gd")
var _friendship_toast: CanvasLayer
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const SCHEDULE_INTERVAL := 0.25
var schedules_enabled := true
var _schedule_elapsed := 0.0
var _routine_info := {}
var _retry_at := {}
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const SAVE_KEY := "npc_system"
const VERSION := 1
const POINT_GROUP := "npc_location_points"
const POPULATION = preload("res://scripts/npcs/NPCVillagePopulation.gd")
var _spawned: Dictionary = {}
var _travel_overrides: Dictionary = {}
var _travel_graph: Dictionary = {}
var _population_elapsed := 0.0
const TRAVEL = preload("res://scripts/npcs/NPCTravelProgress.gd")
var _travel_points: Dictionary = {}
var _read_point_scenes: Dictionary = {}
var _travel_speeds: Dictionary = {}
const SOCIAL = preload("res://scripts/npcs/NPCSocialEncounters.gd")
var _social := SOCIAL.new()
var social_encounters_enabled := true

func _ready() -> void:
	_social.setup(self)
	_friendship_toast = FRIENDSHIP_TOAST.new()
	add_child(_friendship_toast)
	friendship_changed.connect(_on_friendship_changed)
	Saves.world_changed.connect(_on_world_changed)
	_on_world_changed()

func has_world() -> bool:
	return not str(Saves.current.get("id", "")).is_empty()

func _on_world_changed() -> void:
	# Uma cena pendente pertence apenas ao mundo anterior e nunca entra no save.
	_event_session.reset()
	_social.reset()
	if is_instance_valid(_friendship_toast): _friendship_toast.call("clear")
	schedules_enabled = true
	_routine_info.clear()
	_retry_at.clear()
	_schedule_elapsed = 0.0
	_population_elapsed = 0.0
	_clear_population()
	_travel_overrides.clear()
	_travel_points.clear()
	_read_point_scenes.clear()
	_travel_speeds.clear()
	_travel_graph = DB.MAP_LINKS.duplicate(true)
	ensure_state()
	roster_changed.emit()

## Não sobrescrever dados desconhecidos, corrompidos ou de versão futura.
func ensure_state() -> bool:
	if not has_world(): return false
	if not Saves.current.has(SAVE_KEY):
		Saves.current[SAVE_KEY] = {"version": VERSION, "characters": {}}
	var raw: Variant = Saves.current[SAVE_KEY]
	if not raw is Dictionary: return false
	if raw.get("version") != VERSION or not raw.get("characters") is Dictionary: return false
	var characters: Dictionary = raw["characters"]
	for id in DB.ids():
		if not characters.has(id): characters[id] = DB.initial_state(id)
	return true

func _valid_record(raw: Variant) -> bool:
	if not raw is Dictionary: return false
	if not raw.get("map") is String or not raw.get("point") is String or not raw.get("activity") is String: return false
	if not DB.valid_destination(raw["map"], raw["point"]) or str(raw["activity"]).is_empty(): return false
	if not raw.get("met") is bool or not GIFTS.valid_record(raw) or not ROMANCE.valid_record(raw) or not EVENTS.valid_record(raw) or not MARRIAGE.valid_record(raw): return false
	var day: Variant = raw.get("friendship_dialogue_day", -1)
	if not (day is int or day is float) or float(day) < -1.0 or floorf(float(day)) != float(day): return false
	var friendship: Variant = raw.get("friendship")
	return (friendship is int or friendship is float) and float(friendship) >= 0.0 and floorf(float(friendship)) == float(friendship)

func ids() -> Array[String]:
	return DB.ids()

func definition(id: String) -> Dictionary:
	return DB.info(id)

func state(id: String) -> Dictionary:
	if not DB.DEFINITIONS.has(id) or not ensure_state(): return {}
	var raw: Variant = Saves.current[SAVE_KEY]["characters"].get(id)
	if not _valid_record(raw): return {}
	return raw.duplicate(true)

func snapshot() -> Dictionary:
	var result := {}
	for id in ids():
		var record := state(id)
		if not record.is_empty(): result[id] = record
	return result

func _commit(id: String, record: Dictionary) -> bool:
	if not ensure_state() or not DB.DEFINITIONS.has(id) or not _valid_record(record): return false
	Saves.current[SAVE_KEY]["characters"][id] = record.duplicate(true)
	npc_changed.emit(id)
	return true

## API de reposicionamento lógico (spawn, carregamento e depuração).
func set_location(id: String, map_id: String, point_id: String, activity: String = "idle") -> bool:
	var record := state(id)
	if record.is_empty() or not DB.valid_destination(map_id, point_id) or activity.strip_edges().is_empty(): return false
	record["map"] = map_id
	record["point"] = point_id
	record["activity"] = activity
	if not _commit(id, record): return false
	_journeys().erase(id)
	var actor := active_actor(id)
	if actor != null: actor.call("force_refresh")
	return true

## Confirma uma chegada física sem reposicionar o ator.
func complete_walk(id: String, map_id: String, point_id: String, activity: String, actor: Node) -> bool:
	var record := state(id)
	if record.is_empty() or str(record["map"]) != map_id or active_actor(id) != actor: return false
	if not DB.valid_destination(map_id, point_id) or activity.strip_edges().is_empty(): return false
	record["map"] = map_id
	record["point"] = point_id
	record["activity"] = activity
	if not _commit(id, record): return false
	_journeys().erase(id)
	return true

func mark_met(id: String) -> bool:
	var record := state(id)
	if record.is_empty(): return false
	record["met"] = true
	return _commit(id, record)

## Apenas personagens provisórios, acionado explicitamente pelo menu de teste.
func reset_test(id: String) -> bool:
	if not id.begins_with("test_") or state(id).is_empty(): return false
	if not _commit(id, DB.initial_state(id)): return false
	var actor := active_actor(id)
	if actor != null: actor.call("force_refresh")
	return true

## Busca sob demanda: sem referências obsoletas após unload do mapa.
## Pontos duplicados não são resolvidos arbitrariamente.
func find_point(map_id: String, point_id: String) -> Marker2D:
	var found: Marker2D = null
	for node in get_tree().get_nodes_in_group(POINT_GROUP):
		if not node is Marker2D or node.is_queued_for_deletion() or not (node as Marker2D).is_visible_in_tree(): continue
		if str(node.get("map_id")) != map_id or str(node.get("point_id")) != point_id: continue
		if found != null: return null
		found = node as Marker2D
	return found

func point_count() -> int:
	return get_tree().get_nodes_in_group(POINT_GROUP).size()

## Encontra um único ator ativo no mapa atual; não cria nem teleporta atores.
func active_actor(id: String) -> Node:
	var record := state(id)
	if record.is_empty(): return null
	var found: Node = null
	for actor in get_tree().get_nodes_in_group("npc_walk_actors"):
		if actor.is_queued_for_deletion() or not actor is Node2D: continue
		if bool(actor.get("preview_only")) or str(actor.get("npc_id")) != id: continue
		# Instâncias manuais não são alvos da navegação/teleporte das agendas.
		if actor.has_method("is_manual_placement") and bool(actor.call("is_manual_placement")): continue
		if str(actor.get("map_id")) != str(record["map"]) or not (actor as Node2D).is_visible_in_tree(): continue
		if found != null: return null
		found = actor
	return found

func request_walk(id: String, map_id: String, point_id: String, activity: String = "idle") -> bool:
	var record := state(id)
	if record.is_empty() or str(record["map"]) != map_id: return false
	if not DB.valid_destination(map_id, point_id): return false
	var actor := active_actor(id)
	return actor != null and bool(actor.call("walk_to_point", point_id, activity))

func navigation_status(id: String) -> String:
	var actor := active_actor(id)
	if actor == null: return "not_loaded"
	var pending := str(actor.call("pending_point"))
	return str(actor.get("navigation_status")) + (" → " + pending if not pending.is_empty() else "")


## A população automática é exclusiva da partida normal, não das demos/testes legados.
func _population_maps() -> Node:
	var maps := get_tree().get_first_node_in_group("map_manager")
	return maps if is_instance_valid(maps) and maps.has_method("npc_population_root") else null

func population_active() -> bool:
	return has_world() and _population_maps() != null

func _population_root(map_id: String) -> Node2D:
	var maps := _population_maps()
	return maps.call("npc_population_root", map_id) as Node2D if maps != null else null

func _discard_spawn(id: String) -> void:
	stop_social_for(id)
	var actor: Variant = _spawned.get(id)
	_spawned.erase(id)
	if is_instance_valid(actor) and not actor.is_queued_for_deletion():
		actor.hide()
		actor.set_process(false)
		actor.set_physics_process(false)
		actor.queue_free()

func _clear_population() -> void:
	for id in _spawned.keys(): _discard_spawn(str(id))

func _manual_override(id: String, map_root: Node2D) -> bool:
	if not is_instance_valid(map_root): return false
	for actor in get_tree().get_nodes_in_group("npc_walk_actors"):
		if actor.is_queued_for_deletion() or not map_root.is_ancestor_of(actor) or str(actor.get("npc_id")) != id: continue
		if actor.has_method("is_manual_placement") and bool(actor.call("is_manual_placement")):
			# A fazenda permanece residente: não confundir seus NPCs com os da vila/interior.
			var maps := _population_maps()
			if maps != null and maps.has_method("npc_scene_map_id"):
				var physical := str(maps.call("npc_scene_map_id", actor)).trim_prefix("village_")
				if _population_root(physical) != map_root: continue
			return true
	return false

## A viagem tem estado próprio: o registro social continua apontando para o
## último marcador alcançado. Posições e rotas são locais ao mapa e em JSON.
func _journeys() -> Dictionary:
	if not ensure_state(): return {}
	var system: Dictionary = Saves.current[SAVE_KEY]
	if not system.get("journeys") is Dictionary: system["journeys"] = {}
	return system["journeys"]

func _journey(id: String, record: Dictionary) -> Dictionary:
	var raw: Variant = _journeys().get(id, {})
	if not raw is Dictionary or raw.get("map") != record.get("map") or raw.get("origin") != record.get("point"): return {}
	if not TRAVEL.decode(raw.get("position")).is_finite() or not raw.get("path") is Array: return {}
	return raw.duplicate(true)

func _remember_point(map_id: String, point_id: String, position: Vector2) -> void:
	if point_id.is_empty() or not position.is_finite(): return
	if not _travel_points.has(map_id): _travel_points[map_id] = {}
	_travel_points[map_id][point_id] = position

func _remember_live_points() -> void:
	for node in get_tree().get_nodes_in_group(POINT_GROUP):
		if not node is Marker2D or node.is_queued_for_deletion() or not node.is_visible_in_tree(): continue
		var map_id := str(node.get("map_id"))
		var map_root := _population_root(map_id)
		if not is_instance_valid(map_root) or not map_root.is_ancestor_of(node): continue
		_remember_point(map_id, str(node.get("point_id")), map_root.to_local(node.global_position))

## Consulta apenas a estrutura da cena fora da árvore, uma vez por mapa.
## Não carrega o mapa na partida nem executa _ready ou física fora da tela.
func _read_unloaded_points(map_id: String) -> void:
	if _read_point_scenes.has(map_id): return
	_read_point_scenes[map_id] = true
	var scene_path := ""
	if map_id in ["cece_house", "general_store", "tavern", "animal_shop", "blacksmith", "carpentry", "miranda_house", "fishing_shop", "macedo_house", "almeida_house", "atelier", "carvalho_house", "matilda_house", "antonio_house", "town_hall"]:
		scene_path = "res://scenes/world/village/interiors/%s.tscn" % map_id
	elif map_id == "farm": scene_path = str(Saves.current.get("map", "res://scenes/world/test_map.tscn"))
	else: scene_path = "res://scenes/world/regions/%s.tscn" % map_id
	if not ResourceLoader.exists(scene_path, "PackedScene"): return
	var packed := load(scene_path) as PackedScene
	if packed == null: return
	var detached := packed.instantiate()
	if detached == null: return
	for child in detached.get_children(): _collect_detached_points(child, map_id, Transform2D.IDENTITY)
	detached.free()

func _collect_detached_points(node: Node, map_id: String, parent_transform: Transform2D) -> void:
	var pose := parent_transform
	if node is Node2D: pose = parent_transform * (node as Node2D).transform
	if node is Marker2D and node.has_method("marker_data"):
		var data: Dictionary = node.call("marker_data")
		var point_id := str(data.get("point", ""))
		if str(data.get("map", "")) == map_id and not _travel_points.get(map_id, {}).has(point_id):
			_remember_point(map_id, point_id, pose.origin)
	for child in node.get_children(): _collect_detached_points(child, map_id, pose)

func _travel_point(map_id: String, point_id: String) -> Vector2:
	if not _travel_points.get(map_id, {}).has(point_id): _read_unloaded_points(map_id)
	return _travel_points.get(map_id, {}).get(point_id, Vector2(INF, INF))

func _travel_speed(id: String) -> float:
	if _travel_speeds.has(id): return float(_travel_speeds[id])
	var speed := 72.0
	var path := "res://scenes/npcs/characters/%s.tscn" % id
	if ResourceLoader.exists(path, "PackedScene"):
		var packed := load(path) as PackedScene
		if packed != null:
			var scene := packed.get_state()
			if scene.get_node_count() > 0:
				for i in range(scene.get_node_property_count(0)):
					if scene.get_node_property_name(0, i) == &"walk_speed": speed = float(scene.get_node_property_value(0, i))
	_travel_speeds[id] = maxf(1.0, speed)
	return float(_travel_speeds[id])

func is_managed_actor(actor: Node) -> bool:
	return is_instance_valid(actor) and _spawned.get(str(actor.get("npc_id"))) == actor

func managed_travel_clock_stopped() -> bool:
	var clock := get_tree().get_first_node_in_group("world_time_system")
	return is_instance_valid(clock) and clock.has_method("is_clock_stopped") and bool(clock.call("is_clock_stopped"))

func _capture_actor_travel(id: String, actor: Node2D) -> void:
	if not is_instance_valid(actor) or not actor.is_inside_tree() or actor.is_queued_for_deletion() or not actor.is_visible_in_tree(): return
	var record := state(id)
	var map_id := str(record.get("map", ""))
	if record.is_empty() or str(actor.get("map_id")) != map_id: return
	var map_root := actor.get_parent() as Node2D
	if not is_instance_valid(map_root): return
	var feet: Vector2 = actor.call("navigation_foot_position")
	var position := map_root.to_local(feet)
	var pending := str(actor.call("pending_point"))
	var marker := find_point(map_id, str(record["point"]))
	if pending.is_empty() and is_instance_valid(marker) and feet.distance_to(marker.global_position) <= 0.2:
		_journeys().erase(id)
		return
	var path: Array = []
	var route: PackedVector2Array = actor.call("debug_route")
	for i in range(1, route.size()): path.append(TRAVEL.encode(map_root.to_local(route[i])))
	var previous := _journey(id, record)
	var blocked := not pending.is_empty() and path.is_empty() and str(actor.get("navigation_status")) == "waiting"
	var estimated := false
	# Se o mapa descarregar durante o replanejamento, a rota capturada na
	# visita anterior ainda serve quando os pés não saíram da posição salva.
	if not pending.is_empty() and path.is_empty() and str(previous.get("target", "")) == pending:
		var old_position := TRAVEL.decode(previous.get("position"))
		if old_position.is_finite() and old_position.distance_to(position) <= 0.2 and not blocked:
			path = previous["path"].duplicate(true)
			blocked = bool(previous.get("blocked", false))
			estimated = bool(previous.get("estimated", false))
	var facing := "down"
	var visual: Variant = actor.get("visual")
	if actor.has_method("travel_facing"): facing = str(actor.call("travel_facing"))
	elif is_instance_valid(visual): facing = str(visual.get("facing"))
	var speed := maxf(1.0, float(actor.get("walk_speed")))
	_travel_speeds[id] = speed
	_journeys()[id] = {"map": map_id, "origin": record["point"], "position": TRAVEL.encode(position), "target": pending, "activity": str(actor.get("_activity")), "path": path, "speed": speed, "facing": facing, "blocked": blocked, "estimated": estimated}

## Chamado antes do unload e imediatamente antes de gravar o save.
func capture_population_travel() -> void:
	if not has_world(): return
	_remember_live_points()
	for raw_id in _spawned.keys():
		var id := str(raw_id)
		var actor: Variant = _spawned.get(id)
		if is_instance_valid(actor) and actor is Node2D: _capture_actor_travel(id, actor)

func _restore_actor_travel(id: String, actor: Node2D, map_root: Node2D, record: Dictionary) -> bool:
	var journey := _journey(id, record)
	if journey.is_empty(): return false
	var position := TRAVEL.decode(journey.get("position"))
	var target := str(journey.get("target", ""))
	actor.call("restore_travel_position", map_root.to_global(position), str(journey.get("facing", "down")))
	_retry_at.erase(id)
	if not target.is_empty(): actor.call("walk_to_point", target, str(journey.get("activity", "idle")))
	return true

## Sem mapa ativo: avança a rota capturada à velocidade física do NPC.
## Quando ainda não houve uma rota física, usa a distância entre marcadores
## como estimativa; ao voltar, a posição é validada e o trajeto recalculado.
func _advance_offscreen(id: String, record: Dictionary, point: String, activity: String, delta: float) -> bool:
	var map_id := str(record["map"])
	var journey := _journey(id, record)
	if journey.is_empty() and str(record["point"]) == point: return _travel_point(map_id, point).is_finite()
	if journey.is_empty() or str(journey.get("target", "")) != point or (journey["path"].is_empty() and not bool(journey.get("blocked", false))):
		var start := TRAVEL.decode(journey.get("position")) if not journey.is_empty() else _travel_point(map_id, str(record["point"]))
		var end := _travel_point(map_id, point)
		if not start.is_finite() or not end.is_finite(): return false
		journey = {"map": map_id, "origin": record["point"], "position": TRAVEL.encode(start), "target": point, "activity": activity, "path": [TRAVEL.encode(end)], "speed": _travel_speed(id), "facing": str(journey.get("facing", "down")), "blocked": false, "estimated": true}
	if bool(journey.get("blocked", false)): return false
	var before := TRAVEL.decode(journey.get("position"))
	var speed := clampf(float(journey.get("speed", 72.0)), 1.0, 1000.0)
	var moved := TRAVEL.advance(before, journey["path"], maxf(0.0, delta) * speed)
	if moved.is_empty(): return false
	var after := TRAVEL.decode(moved["position"])
	var direction := after - before
	if direction.length_squared() > 0.001:
		journey["facing"] = ("right" if direction.x > 0.0 else "left") if absf(direction.x) > absf(direction.y) else ("down" if direction.y > 0.0 else "up")
	journey["position"] = moved["position"]
	journey["path"] = moved["path"]
	journey["activity"] = activity
	_journeys()[id] = journey
	if not bool(moved["arrived"]): return false
	return set_location(id, map_id, point, activity)

func sync_world_population() -> void:
	if not population_active():
		_clear_population()
		return
	_remember_live_points()
	for id in DB.ids():
		if not POPULATION.is_real(id): continue
		_sync_population_actor(id)

func _sync_population_actor(id: String) -> void:
	if not POPULATION.is_real(id): return
	var record := state(id)
	var map_id := str(record.get("map", ""))
	var map_root := _population_root(map_id)
	var marker := find_point(map_id, str(record.get("point", ""))) if is_instance_valid(map_root) else null
	var can_spawn := is_instance_valid(marker) and map_root.is_ancestor_of(marker) and not _manual_override(id, map_root)
	var existing: Variant = _spawned.get(id)
	if is_instance_valid(existing) and not existing.is_queued_for_deletion():
		if can_spawn and existing.get_parent() == map_root and str(existing.get("map_id")) == map_id: return
		if str(existing.get("map_id")) == map_id: _capture_actor_travel(id, existing as Node2D)
		_discard_spawn(id)
	else:
		_spawned.erase(id)
	if not can_spawn: return
	# Respeita um ator gerenciado já colocado pelo autor do mapa.
	for actor in get_tree().get_nodes_in_group("npc_walk_actors"):
		if not actor.is_queued_for_deletion() and map_root.is_ancestor_of(actor) and str(actor.get("npc_id")) == id and str(actor.get("map_id")) == map_id and not bool(actor.get("preview_only")): return
	var path := "res://scenes/npcs/characters/%s.tscn" % id
	if not ResourceLoader.exists(path, "PackedScene"): return
	var packed := load(path) as PackedScene
	if packed == null: return
	var actor := packed.instantiate() as Node2D
	if actor == null: return
	actor.name = "ManagedNPC_" + id
	actor.set("map_id", map_id)
	actor.set("use_scene_spawn", false)
	actor.set("follow_schedule", true)
	actor.set("manual_test_destination", "")
	actor.position = map_root.to_local(marker.global_position)
	_spawned[id] = actor
	map_root.add_child(actor)
	actor.call("force_refresh")
	if _restore_actor_travel(id, actor, map_root, record): return
	if marker.has_method("marker_data"):
		var data: Dictionary = marker.call("marker_data")
		var facing := str(data.get("facing", "keep"))
		if facing != "keep": actor.call("set_facing", facing)

## Caminho lógico dirigido: mantém conexões vistas em mapas já descarregados.
func _refresh_travel_graph() -> void:
	if _travel_graph.is_empty(): _travel_graph = DB.MAP_LINKS.duplicate(true)
	var found := {}
	for node in get_tree().get_nodes_in_group(POINT_GROUP):
		if not node is Marker2D or node.is_queued_for_deletion() or not node.is_visible_in_tree() or not node.has_method("marker_data"): continue
		var data: Dictionary = node.call("marker_data")
		if data.get("kind") != "transition": continue
		var source := str(data.get("map", ""))
		var target := str(data.get("target_map", ""))
		var exit_point := str(data.get("point", ""))
		var arrival := str(data.get("target_point", ""))
		if source == target or not DB.valid_destination(source, exit_point) or not DB.valid_destination(target, arrival): continue
		if not found.has(source): found[source] = {}
		var links: Dictionary = found[source]
		if links.has(target): links[target] = {} # Ambiguidade: não escolhe uma porta ao acaso.
		else: links[target] = {"exit": exit_point, "arrival": arrival}
	for source in found:
		if not _travel_graph.has(source): _travel_graph[source] = {}
		for target in found[source]: _travel_graph[source][target] = found[source][target]

func travel_route(source: String, target: String) -> Array[String]:
	_refresh_travel_graph()
	return POPULATION.route(_travel_graph, source, target)

## Comando temporário de teste, sem editar a agenda. O save só muda nas chegadas.
func request_travel(id: String, map_id: String, point_id: String) -> bool:
	if not population_active() or not POPULATION.is_real(id) or not DB.valid_destination(map_id, point_id): return false
	var record := state(id)
	if record.is_empty() or travel_route(str(record["map"]), map_id).is_empty(): return false
	var map_root := _population_root(map_id)
	if is_instance_valid(map_root) and find_point(map_id, point_id) == null: return false
	# Para mapas descarregados, exige um destino conhecido do pacote.
	if map_root == null and not _known_population_point(map_id, point_id): return false
	stop_social_for(id)
	_travel_overrides[id] = {"map": map_id, "point": point_id, "activity": "idle", "agenda": "v223b_debug"}
	_retry_at.erase(id)
	return true

func clear_travel_override(id: String) -> void:
	stop_social_for(id)
	_travel_overrides.erase(id)
	_retry_at.erase(id)

func _known_population_point(map_id: String, point_id: String) -> bool:
	# Não aceita IDs só porque pertenciam a uma lista provisória antiga.
	return _travel_point(map_id, point_id).is_finite()

## Distingue uma viagem normal de um bloqueio real; nunca força chegada.
func _offscreen_status(id: String, record: Dictionary, point: String) -> String:
	var trip := _journey(id, record)
	if str(trip.get("target", "")) == point and bool(trip.get("blocked", false)):
		return "rota bloqueada fora do mapa (revalidar ao carregar)"
	var map_id := str(record["map"])
	if not _travel_point(map_id, point).is_finite(): return "marcador de destino ausente: " + point
	if trip.is_empty() and not _travel_point(map_id, str(record["point"])).is_finite():
		return "marcador de origem ausente: " + str(record["point"])
	return "caminhando fora do mapa"

## Só usa o relógio da partida ativa; não executa no menu ou nas demos antigas.
func stop_social_for(id: String) -> void:
	_social.stop_for(id)

func social_session_info(id: String) -> Dictionary:
	return _social.session_info(id)

func social_diagnostics(id: String) -> Dictionary:
	return _social.diagnostics(id)

## Sinal síncrono do MapManager: encerra até em entrada/saída rápida.
func on_social_map_changed(_map_id: String) -> void:
	_social.finish("Troca de mapa")

func social_groups_enabled() -> bool:
	return _social.groups_enabled

func set_social_groups_enabled(enabled: bool) -> void:
	_social.set_groups_enabled(enabled)

func set_social_encounters_enabled(enabled: bool) -> void:
	social_encounters_enabled = enabled
	if not enabled: _social.finish("Conversas desativadas")

func _process(delta: float) -> void:
	if not has_world():
		_social.finish()
		return
	_population_elapsed += delta
	var population_synced := false
	if _population_elapsed >= SCHEDULE_INTERVAL:
		_population_elapsed = 0.0
		sync_world_population()
		population_synced = true
	if not schedules_enabled and _travel_overrides.is_empty():
		_social.finish()
		return
	var clocks := get_tree().get_nodes_in_group("world_time_system")
	if clocks.size() != 1:
		_social.finish()
		_schedule_elapsed = 0.0
		return
	var clock: Node = clocks[0]
	if clock.is_queued_for_deletion() or str(clock.get("_world_id")) != str(Saves.current.get("id", "")) or managed_travel_clock_stopped():
		_social.finish()
		_schedule_elapsed = 0.0
		return
	var ctx := SCHEDULE.context_from_clock(clock)
	var maps := _population_maps()
	var social_map := str(maps.call("current_map_id")) if is_instance_valid(maps) else ""
	if is_instance_valid(maps) and bool(maps.call("in_shop")): social_map = social_map.trim_prefix("village_")
	_schedule_elapsed += delta
	if _schedule_elapsed >= SCHEDULE_INTERVAL:
		var elapsed := _schedule_elapsed
		_schedule_elapsed = 0.0
		tick_schedules(ctx, elapsed, population_synced)
	# Atualiza compromissos antes de admitir novas conversas. A interface
	# do jogador tem prioridade, inclusive enquanto o menu de ações está aberto.
	var player_dialogue := get_tree().get_first_node_in_group("npc_interaction_active") != null
	_social.step(delta, social_map, ctx, social_encounters_enabled and schedules_enabled and is_instance_valid(maps) and not player_dialogue)

func set_schedules_enabled(enabled: bool) -> void:
	if schedules_enabled == enabled: return
	_social.finish()
	schedules_enabled = enabled
	_retry_at.clear()
	for id in ids():
		var actor := active_actor(id)
		if actor != null: actor.call("cancel_walk")
		_routine_info.erase(id)
		routine_changed.emit(id)

func routine_info(id: String) -> Dictionary:
	var info: Dictionary = _routine_info.get(id, {})
	return info.duplicate(true)

func _publish_routine(id: String, goal: Dictionary, status: String) -> void:
	var info := goal.duplicate(true)
	info["status"] = status
	if _routine_info.get(id, {}) == info: return
	_routine_info[id] = info
	routine_changed.emit(id)

func _map_loaded(map_id: String) -> bool:
	for group in [POINT_GROUP, "npc_navigation_areas"]:
		for node in get_tree().get_nodes_in_group(group):
			if not node is Node2D or node.is_queued_for_deletion(): continue
			if str(node.get("map_id")) == map_id and (node as Node2D).is_visible_in_tree(): return true
	return false

## Explicit context also supports isolated demos and automated tests.
func tick_schedules(ctx: Dictionary, travel_delta: float = 0.0, population_synced: bool = false) -> void:
	if (not schedules_enabled and _travel_overrides.is_empty()) or not SCHEDULE.valid_context(ctx) or not ensure_state(): return
	var managed := population_active()
	if managed:
		_refresh_travel_graph()
		if not population_synced:
			sync_world_population()
			_population_elapsed = 0.0
	var interaction_active := get_tree().get_first_node_in_group("npc_interaction_active") != null
	for id in ids():
		if managed and not POPULATION.is_real(id): continue # As demos antigas mantêm seus atores próprios.
		if not schedules_enabled and not _travel_overrides.has(id): continue
		# Protege o destino também em chamadas explícitas de agenda (demos/debug).
		if interaction_active:
			var actor_in_dialogue := active_actor(id)
			if actor_in_dialogue != null and actor_in_dialogue.has_method("is_interaction_suspended") and bool(actor_in_dialogue.call("is_interaction_suspended")): continue
		var record := state(id)
		if record.is_empty(): continue
		var goal := SCHEDULE.goal(DB.DEFINITIONS[id], ctx)
		if managed and goal.is_empty(): goal = POPULATION.provisional_goal(id, ctx)
		goal = MARRIAGE.spouse_goal(record, goal, ctx, spouse_residence_ready(id) if ROMANCE.married(record) else false)
		if _travel_overrides.has(id): goal = _travel_overrides[id].duplicate(true)
		if goal.is_empty():
			_social.stop_for(id, "Sem compromisso válido")
			continue
		if managed and _manual_override(id, _population_root(str(record["map"]))):
			_social.stop_for(id, "Instância manual")
			continue
		var last: Dictionary = _routine_info.get(id, {})
		if _social.contains(id):
			if last.get("map") == goal["map"] and last.get("point") == goal["point"] and last.get("activity") == goal["activity"] and last.get("agenda") == goal["agenda"]: continue
			_social.stop_for(id, "Novo compromisso da rotina") # Um novo compromisso tem prioridade.
		if last.get("map") != goal["map"] or last.get("point") != goal["point"] or last.get("activity") != goal["activity"] or last.get("agenda") != goal["agenda"]:
			_retry_at.erase(id)
			var actor := active_actor(id)
			if actor != null and not managed: actor.call("cancel_walk")
		_execute_goal(id, record, goal, {}, travel_delta)

func _walk_for_schedule(id: String, record: Dictionary, goal: Dictionary, point: String, activity: String) -> void:
	var actor := active_actor(id)
	if actor == null:
		_publish_routine(id, goal, "aguardando ator")
		return
	if bool(actor.call("is_walking")) and str(actor.call("pending_point")) == point:
		if actor.has_method("update_walk_activity"): actor.call("update_walk_activity", point, activity)
		_publish_routine(id, goal, "caminhando")
		return
	if bool(actor.call("is_walking")): actor.call("cancel_walk")
	var now := Time.get_ticks_msec()
	if now < int(_retry_at.get(id, 0)):
		_publish_routine(id, goal, "aguardando nova tentativa")
		return
	# Limita novos pedidos após bloqueios ou configuração incompleta.
	_retry_at[id] = now + 5000
	if request_walk(id, str(record["map"]), point, activity):
		_publish_routine(id, goal, "caminhando")
	else:
		_publish_routine(id, goal, "rota indisponível")

func _at_marker(id: String, map_id: String, point: String) -> bool:
	var actor := active_actor(id) as Node2D
	var marker := find_point(map_id, point)
	if actor == null or marker == null or bool(actor.call("is_walking")): return false
	var feet: Vector2 = actor.call("navigation_foot_position") if actor.has_method("navigation_foot_position") else actor.global_position
	return feet.distance_to(marker.global_position) <= 0.2

## Conexões declaradas nos marcadores carregados têm prioridade sobre o catálogo legado.
## Mapas descarregados usam o catálogo estável, sem carregar cenas só para consultar.
func map_link(from_map: String, to_map: String) -> Dictionary:
	var found := {}
	for node in get_tree().get_nodes_in_group(POINT_GROUP):
		if not node is Marker2D or node.is_queued_for_deletion() or not (node as Marker2D).is_visible_in_tree(): continue
		if str(node.get("map_id")) != from_map or not node.has_method("marker_data"): continue
		var data: Dictionary = node.call("marker_data")
		if data.get("kind") != "transition" or str(data.get("target_map", "")) != to_map: continue
		if not found.is_empty(): return {}
		var exit := str(data.get("point", ""))
		var arrival := str(data.get("target_point", ""))
		if exit.is_empty() or arrival.is_empty(): return {}
		found = {"exit": exit, "arrival": arrival}
	return found if not found.is_empty() else DB.map_link(from_map, to_map)

func _execute_goal(id: String, record: Dictionary, goal: Dictionary, final_goal: Dictionary = {}, travel_delta: float = 0.0) -> void:
	var status_goal: Dictionary = goal if final_goal.is_empty() else final_goal
	var from_map := str(record["map"])
	var to_map := str(goal["map"])
	var point := str(goal["point"])
	var activity := str(goal["activity"])
	var managed := population_active() and POPULATION.is_real(id)
	var source_loaded := _population_root(from_map) != null if managed else _map_loaded(from_map)
	var dest_loaded := _population_root(to_map) != null if managed else _map_loaded(to_map)
	if from_map == to_map:
		if not source_loaded:
			if managed:
				if _advance_offscreen(id, record, point, activity, travel_delta):
					if state(id).get("activity") != activity: set_location(id, to_map, point, activity)
					_publish_routine(id, status_goal, "no destino")
				else: _publish_routine(id, status_goal, _offscreen_status(id, record, point))
			else:
				if record["point"] != point or record["activity"] != activity: set_location(id, to_map, point, activity)
				_publish_routine(id, status_goal, "simulado")
		elif record["point"] == point and _at_marker(id, to_map, point):
			if record["activity"] != activity: complete_walk(id, to_map, point, activity, active_actor(id))
			_retry_at.erase(id)
			_publish_routine(id, status_goal, "no destino")
		else:
			_walk_for_schedule(id, record, status_goal, point, activity)
		return
	if managed:
		var route := POPULATION.route(_travel_graph, from_map, to_map)
		if route.size() < 2:
			_publish_routine(id, status_goal, "conexão entre mapas não cadastrada")
			return
		var next_map := route[1]
		var edge: Dictionary = _travel_graph[from_map][next_map]
		var exit_id := str(edge["exit"])
		var arrival_id := str(edge["arrival"])
		var next_loaded := _population_root(next_map) != null
		if (next_loaded and find_point(next_map, arrival_id) == null) or (not next_loaded and not _known_population_point(next_map, arrival_id)):
			_publish_routine(id, status_goal, "marcador de chegada ausente: " + next_map + "/" + arrival_id)
			return
		if source_loaded and (record["point"] != exit_id or not _at_marker(id, from_map, exit_id)):
			_walk_for_schedule(id, record, status_goal, exit_id, "travel")
			return
		if not source_loaded and not _advance_offscreen(id, record, exit_id, "travel", travel_delta):
			_publish_routine(id, status_goal, _offscreen_status(id, record, exit_id))
			return
		# Só cruza a porta após chegar; o próximo trecho inicia na entrada.
		if set_location(id, next_map, arrival_id, "travel"):
			_retry_at.erase(id)
			_sync_population_actor(id)
			_publish_routine(id, status_goal, "mudando de mapa" if next_loaded else "simulado entre mapas")
		return
	# Fora de cena, só guarda o destino atual da agenda; não cria mapas.
	if not source_loaded and not dest_loaded:
		set_location(id, to_map, point, activity)
		_retry_at.erase(id)
		_publish_routine(id, status_goal, "simulado entre mapas")
		return
	var link := map_link(from_map, to_map)
	if link.is_empty() and from_map != "village" and to_map != "village":
		# Encaminha por uma região intermediária sem alterar o destino final da agenda.
		if not map_link(from_map, "village").is_empty() and not map_link("village", to_map).is_empty():
			var via := map_link(from_map, "village")
			_execute_goal(id, record, {"map": "village", "point": via["arrival"], "activity": "travel", "agenda": goal["agenda"]}, status_goal)
			return
	if link.is_empty():
		_publish_routine(id, status_goal, "conexão entre mapas não cadastrada")
		return
	var exit_point := str(link["exit"])
	var arrival := str(link["arrival"])
	if dest_loaded and find_point(to_map, arrival) == null:
		_publish_routine(id, status_goal, "marcador de chegada ausente")
		return
	if source_loaded and (record["point"] != exit_point or not _at_marker(id, from_map, exit_point)):
		_walk_for_schedule(id, record, status_goal, exit_point, "travel")
		return
	# A saída física foi alcançada, ou o mapa de origem não está carregado.
	# Se o destino está ativo, entra pelo marcador e caminha até o destino final.
	if dest_loaded: set_location(id, to_map, arrival, "travel")
	else: set_location(id, to_map, point, activity)
	_retry_at.erase(id)
	_publish_routine(id, status_goal, "mudando de mapa" if dest_loaded else "simulado entre mapas")

## Grava a conversa e a amizade em uma única operação. Contexto opcional
## preserva os chamadores antigos, que não podem pontuar sem um dia válido.
func complete_dialogue(id: String, dialogue_id: String, absolute_day: int, ctx: Dictionary = {}) -> bool:
	var record := state(id)
	if record.is_empty() or dialogue_id.strip_edges().is_empty(): return false
	var previous := int(record["friendship"])
	var individual_topic := dialogue_id.begins_with("player_topic_")
	if (individual_topic or DIALOGUES.has_individual_topics(id)) and (not SCHEDULE.valid_context(ctx) or int(ctx.get("absolute_day", -1)) != absolute_day): return false
	if SCHEDULE.valid_context(ctx) and int(ctx["absolute_day"]) == absolute_day:
		var entry := DIALOGUES.select(id, record, ctx)
		if dialogue_id.begins_with("personality_topic_"):
			entry = DIALOGUES.select_topic(id, record, ctx, dialogue_id.trim_prefix("personality_topic_"))
		elif individual_topic:
			var topic := dialogue_id.trim_prefix("player_topic_").get_slice(":", 0)
			entry = DIALOGUES.select_topic(id, record, ctx, topic)
		if str(entry.get("id", "")) != dialogue_id: return false
		record = FRIENDSHIP.apply_dialogue(record, entry, absolute_day)
	record["met"] = true
	# Guarda apenas diálogos concluídos; saves antigos não precisam de migração.
	record["dialogue_history"] = PLAYER_DIALOGUE_SELECTOR.remember(record, dialogue_id)
	record["last_dialogue_id"] = dialogue_id
	if absolute_day > 0: record["last_dialogue_day"] = absolute_day
	if not _commit(id, record): return false
	var current := int(record["friendship"])
	if current != previous: friendship_changed.emit(id, current - previous, previous, current)
	return true

func _on_friendship_changed(id: String, delta: int, old_points: int, new_points: int) -> void:
	if is_instance_valid(_friendship_toast):
		_friendship_toast.call("announce", str(DB.info(id).get("name", id)), delta, FRIENDSHIP.hearts(old_points, FRIENDSHIP.max_hearts(state(id))), FRIENDSHIP.hearts(new_points, FRIENDSHIP.max_hearts(state(id))), FRIENDSHIP.max_hearts(state(id)))

## Lista real de conhecidos. Não lê ou modifica a antiga lista de demonstração.
func relationship_entries() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/items/items_database.json"))
	var gift_catalog: Dictionary = parsed if parsed is Dictionary else {}
	for id in ids():
		var record := state(id)
		if record.is_empty() or not bool(record["met"]): continue
		var info := DB.info(id)
		var points := int(record["friendship"])
		var birthday: Dictionary = info.get("birthday", {})
		result.append({"id": id, "name": info.get("name", id), "portrait": info.get("portrait", ""), "friendship": points, "hearts": FRIENDSHIP.hearts(points, FRIENDSHIP.max_hearts(record)), "max_hearts": FRIENDSHIP.max_hearts(record), "max_points": FRIENDSHIP.max_points(record), "romanceable": ROMANCE.available(info), "dating": ROMANCE.dating(record), "relationship_level": ROMANCE.label(record) if ROMANCE.partnered(record) else FRIENDSHIP.level_name(points), "romance_status": record.get("romance_status", "single"), "wedding_day": record.get("wedding_day", -1), "married_day": record.get("married_day", -1), "birthday": "%d de %s" % [int(birthday.get("day", 0)), str(birthday.get("season", ""))] if not birthday.is_empty() else "", "friendship_dialogue_day": record.get("friendship_dialogue_day", -1), "completed_events": EVENTS.completed_titles(info, record), "favorite_gifts": GIFTS.discovered(record, "love", info, gift_catalog), "liked_gifts": GIFTS.discovered(record, "like", info, gift_catalog), "neutral_gifts": GIFTS.discovered(record, "neutral", info, gift_catalog), "disliked_gifts": GIFTS.discovered(record, "dislike", info, gift_catalog), "hated_gifts": GIFTS.discovered(record, "hate", info, gift_catalog)})
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["friendship"] != b["friendship"]: return int(a["friendship"]) > int(b["friendship"])
		return str(a["name"]) < str(b["name"]))
	return result

## F9: alteração explícita de amizade somente em build de desenvolvimento.
func debug_adjust_friendship(id: String, delta: int) -> bool:
	if not OS.is_debug_build() or id.is_empty() or not DB.DEFINITIONS.has(id): return false
	if abs(delta) > 5000: return false
	var record := state(id)
	if record.is_empty(): return false
	record["met"] = true
	record["friendship"] = clampi(int(record["friendship"]) + delta, 0, FRIENDSHIP.max_points(record))
	return _commit(id, record)


## Oferta não revela o gosto antes de consumir. Inv é o InventoryManager do jogador.
func gift_offer(id: String, ctx: Dictionary, inv: INVENTORY, index: int) -> Dictionary:
	if not SCHEDULE.valid_context(ctx) or inv == null or not has_world(): return {"ok": false, "message": "Presentes indisponíveis."}
	if inv.save_blocked or inv.world_id != str(Saves.current.get("id", "")) or not inv._validate_save(inv.inventory) or inv.inventory.size() != inv.SLOT_COUNT:
		return {"ok": false, "message": "Inventário indisponível."}
	if index < inv.BACKPACK_COUNT or index >= inv.SLOT_COUNT: return {"ok": false, "message": "Selecione um item na hotbar."}
	var stack: Dictionary = inv.inventory[index]
	var item_id := str(stack.get("id", ""))
	if stack.is_empty() or not inv.item_db.has(item_id): return {"ok": false, "message": "Selecione um item na hotbar."}
	var item: Dictionary = inv.item_db[item_id]
	var record := state(id)
	var day := int(ctx["absolute_day"])
	var birthday := CALENDAR.is_birthday(DB.info(id), ctx)
	var reason := GIFTS.refusal(record, day, item, birthday)
	return {"ok": reason.is_empty(), "message": reason, "item": stack.duplicate(true), "index": index, "name": str(item.get("name", item_id)), "count": GIFTS.count_this_week(record, day), "birthday": birthday, "multiplier": CALENDAR.BIRTHDAY_MULTIPLIER if birthday else 1}

## Transação síncrona: consome exatamente a pilha confirmada, atualiza ambos os snapshots
## antes de emitir notificações; restaura o inventário se a gravação lógica falhar.
func give_gift(id: String, ctx: Dictionary, inv: INVENTORY, index: int, expected: Dictionary) -> Dictionary:
	var offer := gift_offer(id, ctx, inv, index)
	if not bool(offer.get("ok", false)): return offer
	if expected.is_empty() or offer["item"] != expected: return {"ok": false, "message": "O item selecionado mudou."}
	var record := state(id)
	var item_id := str(expected["id"])
	var info := DB.info(id)
	var item: Dictionary = inv.item_db[item_id]
	var updated := GIFTS.apply(record, info, int(ctx["absolute_day"]), item_id, item, bool(offer["birthday"]))
	if updated.is_empty() or not _valid_record(updated): return {"ok": false, "message": "Não foi possível entregar o presente."}
	var had_inventory := Saves.current.has("inventory")
	var saved_inventory: Variant = Saves.current.get("inventory", [])
	if saved_inventory is Array or saved_inventory is Dictionary: saved_inventory = saved_inventory.duplicate(true)
	var remaining := int(expected["quantity"]) - 1
	var stack := expected.duplicate(true)
	stack["quantity"] = remaining
	inv.inventory[index] = stack if remaining > 0 else {}
	inv._save_inventory()
	if Saves.current.get("inventory", []) != inv.inventory or not _commit(id, updated):
		inv.inventory[index] = expected.duplicate(true)
		if had_inventory: Saves.current["inventory"] = saved_inventory
		else: Saves.current.erase("inventory")
		return {"ok": false, "message": "Não foi possível registrar o presente."}
	var previous := int(record["friendship"])
	var current := int(updated["friendship"])
	if current != previous: friendship_changed.emit(id, current - previous, previous, current)
	var preference := GIFTS.taste(info, item_id, str(item.get("category", "")))
	return {"ok": true, "name": offer["name"], "taste": preference, "delta": current - previous, "reaction": GIFTS.reaction(info, preference, record, bool(offer["birthday"])), "count": updated["gift_count"], "birthday": offer["birthday"], "multiplier": offer["multiplier"]}


## Calendário público apenas dos personagens conhecidos neste mundo.
func social_calendar(season: String) -> Array[Dictionary]:
	var definitions: Array[Dictionary] = []
	for id in ids():
		if not bool(state(id).get("met", false)): continue
		var info := DB.info(id)
		info["id"] = id
		definitions.append(info)
	return CALENDAR.season_entries(definitions, season)

func social_date() -> Dictionary:
	if not has_world(): return {}
	var clocks := get_tree().get_nodes_in_group("world_time_system")
	if clocks.size() == 1:
		var ctx := SCHEDULE.context_from_clock(clocks[0])
		if SCHEDULE.valid_context(ctx) and str(clocks[0].get("_world_id")) == str(Saves.current.get("id", "")):
			return CALENDAR.date_from_day(int(ctx["absolute_day"]))
	# Dados persistidos pelo TimeSystem, caso a interface seja criada antes do relógio.
	var season := str(Saves.current.get("season", "Primavera"))
	var day := clampi(int(Saves.current.get("day", 1)), 1, CALENDAR.DAYS_PER_SEASON)
	var year := maxi(1, int(Saves.current.get("year", 1)))
	if season not in SCHEDULE.SEASONS: return {}
	return {"year": year, "season": season, "day": day}


## Estado do namoro é salvo no mesmo registro que a amizade; saves antigos são solteiros.
func romance_offer(id: String, ctx: Dictionary) -> Dictionary:
	var record := state(id)
	var info := DB.info(id)
	var action := "break_up" if ROMANCE.dating(record) else "declare"
	var visible := ROMANCE.available(info) and bool(record.get("met", false)) and not ROMANCE.engaged(record) and not ROMANCE.married(record)
	if not visible or not SCHEDULE.valid_context(ctx): return {"visible": visible, "ok": false, "message": "Romance indisponível."}
	var other_partner := false
	for other in ids():
		if other == id: continue
		if ROMANCE.partnered(state(other)):
			other_partner = true
			break
	var reason := ROMANCE.refusal(record, info, int(ctx["absolute_day"]), other_partner, action)
	return {"visible": true, "ok": reason.is_empty(), "action": action, "message": reason, "day": int(ctx["absolute_day"])}

func change_romance(id: String, ctx: Dictionary, action: String) -> Dictionary:
	var offer := romance_offer(id, ctx)
	if not bool(offer.get("ok", false)) or str(offer.get("action", "")) != action:
		return {"ok": false, "message": str(offer.get("message", "O estado do relacionamento mudou."))}
	var record := state(id)
	var info := DB.info(id)
	var updated := ROMANCE.apply(record, info, int(ctx["absolute_day"]), false, action)
	if updated.is_empty() or not _commit(id, updated): return {"ok": false, "message": "Não foi possível salvar o relacionamento."}
	var profile: Dictionary = info.get("romance_lines", {})
	var fallback := ["Também quero estar com você."] if action == "declare" else ["Entendo. Espero que fiquemos bem."]
	var lines: Array = profile.get(action, fallback)
	return {"ok": true, "action": action, "lines": lines.duplicate() if not lines.is_empty() else fallback, "friendship": int(updated["friendship"])}


## Eventos narrativos não consomem o limite diário de conversas ou presentes.
## Retorna todas as opções elegíveis na ordem definida no catálogo.
func relationship_event_offers(id: String, ctx: Dictionary, trigger: String = "dialogue") -> Array[Dictionary]:
	return EVENTS.eligible(DB.info(id), state(id), ctx, trigger)

func relationship_event_offer(id: String, ctx: Dictionary, trigger: String = "dialogue") -> Dictionary:
	return EVENTS.offer(DB.info(id), state(id), ctx, trigger)

func relationship_event_by_id(id: String, ctx: Dictionary, event_id: String, trigger: String = "dialogue") -> Dictionary:
	return EVENTS.event_by_id(DB.info(id), state(id), ctx, event_id, trigger)

## Somente reserva o evento: nenhuma alteração de amizade ou save.
## Gatilhos de localização e de história serão conectados às cenas na V2.8.1B.
func begin_relationship_event(id: String, ctx: Dictionary, event_id: String, trigger: String = "dialogue") -> Dictionary:
	if not has_world() or _event_session.active(): return {}
	var event := relationship_event_by_id(id, ctx, event_id, trigger)
	if event.is_empty(): return {}
	if not _event_session.begin(str(Saves.current["id"]), id, event_id, ctx, trigger): return {}
	return event

func relationship_event_session() -> Dictionary:
	return _event_session.snapshot()

func cancel_relationship_event(id: String, event_id: String, world_id: String = "") -> bool:
	var source_world := str(Saves.current.get("id", "")) if world_id.is_empty() else world_id
	return _event_session.cancel(source_world, id, event_id)

## Compatibilidade V1.12: testes e demonstrações antigas concluem diretamente.
## Quando uma sessão está reservada, nenhuma conclusão diferente é permitida.
func complete_relationship_event(id: String, ctx: Dictionary, event_id: String, choice_id: String, trigger: String = "dialogue") -> bool:
	if not has_world(): return false
	if _event_session.active() and not _event_session.matches(str(Saves.current["id"]), id, event_id, ctx, trigger): return false
	var record := state(id)
	var updated := EVENTS.apply(DB.info(id), record, ctx, event_id, choice_id, trigger)
	if updated.is_empty() or not _commit(id, updated): return false
	var previous := int(record["friendship"])
	var current := int(updated["friendship"])
	if previous != current: friendship_changed.emit(id, current - previous, previous, current)
	return true

## Fluxo seguro da interface nova: só confirma o evento reservado.
func finish_relationship_event(id: String, ctx: Dictionary, event_id: String, choice_id: String, trigger: String = "dialogue") -> bool:
	if not has_world() or not _event_session.matches(str(Saves.current["id"]), id, event_id, ctx, trigger): return false
	var done := complete_relationship_event(id, ctx, event_id, choice_id, trigger)
	# Mesmo que o evento tenha sido invalidado por uma mudança de estado,
	# não mantemos uma reserva órfã depois que a cena termina.
	_event_session.reset()
	return done

func completed_relationship_events(id: String) -> Array[String]:
	return EVENTS.completed_titles(DB.info(id), state(id))


## A fazenda fica residente na partida normal. Não inventa posições nem atores.
## Só troca a agenda quando o conjunto de integração foi instalado no mapa.
func spouse_residence_ready(id: String) -> bool:
	for point in [MARRIAGE.HOME, MARRIAGE.YARD, MARRIAGE.GATE]:
		if find_point(MARRIAGE.FARM_MAP, point) == null: return false
	var areas := 0
	for node in get_tree().get_nodes_in_group("npc_navigation_areas"):
		if node is Node2D and not node.is_queued_for_deletion() and node.is_visible_in_tree() and str(node.get("map_id")) == MARRIAGE.FARM_MAP: areas += 1
	var actors := 0
	for actor in get_tree().get_nodes_in_group("npc_walk_actors"):
		if not actor.is_queued_for_deletion() and not bool(actor.get("preview_only")) and str(actor.get("npc_id")) == id and str(actor.get("map_id")) == MARRIAGE.FARM_MAP: actors += 1
	if areas != 1 or actors != 1: return false
	# Se a vila está carregada, exige a ligação nos dois sentidos.
	return not _map_loaded("village") or find_point("village", MARRIAGE.VILLAGE_GATE) != null

func marriage_offer(id: String, ctx: Dictionary, requested: String = "") -> Dictionary:
	var record := state(id)
	var info := DB.info(id)
	var action := requested if not requested.is_empty() else MARRIAGE.action(record)
	var visible := ROMANCE.available(info) and bool(record.get("met", false)) and not action.is_empty()
	var other_partner := false
	for other in ids():
		if other != id and ROMANCE.partnered(state(other)): other_partner = true
	var reason := MARRIAGE.refusal(record, info, ctx, other_partner, action)
	return {"visible": visible, "ok": visible and reason.is_empty(), "action": action, "message": reason, "wedding_day": record.get("wedding_day", -1)}

func change_marriage(id: String, ctx: Dictionary, action: String) -> Dictionary:
	var offer := marriage_offer(id, ctx, action)
	if not bool(offer.get("ok", false)): return {"ok": false, "message": offer["message"]}
	var updated := MARRIAGE.apply(state(id), DB.info(id), ctx, false, action)
	if updated.is_empty() or not _commit(id, updated): return {"ok": false, "message": "Não foi possível registrar a ação."}
	return {"ok": true, "action": action, "wedding_day": updated.get("wedding_day", -1), "married_day": updated.get("married_day", -1)}


## Diagnóstico somente leitura, sob demanda; não cria atores nem modifica o save.
func integration_report(id: String) -> PackedStringArray:
	var lines := PackedStringArray()
	var record := state(id)
	if record.is_empty():
		lines.append("Registro indisponível.")
		return lines
	var points := {}
	var areas := {}
	var actors := {}
	for node in get_tree().get_nodes_in_group(POINT_GROUP):
		if not node is Marker2D or node.is_queued_for_deletion() or not node.is_visible_in_tree(): continue
		var key := "%s / %s" % [node.get("map_id"), node.get("point_id")]
		points[key] = int(points.get(key, 0)) + 1
	for node in get_tree().get_nodes_in_group("npc_navigation_areas"):
		if not node is Node2D or node.is_queued_for_deletion() or not node.is_visible_in_tree(): continue
		var key := str(node.get("map_id"))
		areas[key] = int(areas.get(key, 0)) + 1
	for node in get_tree().get_nodes_in_group("npc_walk_actors"):
		if not node is Node2D or node.is_queued_for_deletion() or bool(node.get("preview_only")) or str(node.get("npc_id")) != id: continue
		var key := str(node.get("map_id"))
		actors[key] = int(actors.get(key, 0)) + 1
	var map_id := str(record["map"])
	if _map_loaded(map_id):
		var point_key := "%s / %s" % [map_id, record["point"]]
		if int(points.get(point_key, 0)) == 0: lines.append("Marcador ausente: " + point_key)
		if int(areas.get(map_id, 0)) == 0: lines.append("Área de navegação ausente: " + map_id)
		if int(actors.get(map_id, 0)) == 0: lines.append("Ator ausente: " + id + " / " + map_id)
	else:
		lines.append("Mapa atual não carregado: " + map_id + " (simulação lógica)")
	for key in points:
		if int(points[key]) > 1: lines.append("Marcador duplicado: " + str(key))
	for key in areas:
		if int(areas[key]) > 1: lines.append("Área de navegação duplicada: " + str(key))
	for key in actors:
		if int(actors[key]) > 1: lines.append("Ator duplicado: " + id + " / " + str(key))
	if lines.is_empty(): lines.append("Nenhuma ausência ou duplicidade detectada nos registros carregados.")
	return lines
