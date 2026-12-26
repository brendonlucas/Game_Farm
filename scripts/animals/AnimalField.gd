extends Node2D
## Uma representação por ID. O cadastro continua sendo a fonte única dos animais.
## A localização lógica é derivada do horário, clima e instalação, inclusive em saves antigos.
const ANIMALS = preload("res://scripts/animals/AnimalManager.gd")
const ACTOR = preload("res://scripts/animals/AnimalActor.gd")
const DB = preload("res://scripts/animals/AnimalDatabase.gd")
const SEASONS = preload("res://scripts/world/SeasonRules.gd")
const AUDIO = preload("res://scripts/audio/AnimalAudio.gd")
const SYNC_INTERVAL := 0.4
const RETRY_MS := 1500
var clock: Node
var player: Node2D
var ground: TileMap
var water: TileMap
var buildings: Array[TileMap] = []
var world_id: String
var actors: Dictionary = {}
var elapsed: float = SYNC_INTERVAL
var _retry: Dictionary = {}
var _voice_wait: float = 8.0

func setup(world: Node2D, time: Node, owner_player: Node2D) -> void:
	clock = time
	player = owner_player
	ground = world.get_node_or_null("Ground") as TileMap
	water = world.get_node_or_null("Water") as TileMap
	for layer_name in ["Builds", "Objects"]:
		var layer := world.get_node_or_null(layer_name) as TileMap
		if is_instance_valid(layer) and layer.tile_set != null: buildings.append(layer)
	world_id = str(Saves.current.get("id", ""))
	y_sort_enabled = true
	process_mode = Node.PROCESS_MODE_PAUSABLE
	add_to_group("animal_field")

static func should_shelter(minute: int, season: int, weather: String) -> bool:
	var periods := SEASONS.light_periods(season)
	return minute < int(periods[0]) or minute >= int(periods[3]) or weather in ["Chuva", "Tempestade", "Neve"]

static func has_real_home(record: Dictionary) -> bool:
	var site: Dictionary = record.get("site", {})
	return str(record.get("phase", "")) == "ready" and int(record.get("level", 0)) > 0 and not site.is_empty() and not bool(site.get("provisional", true))

func _physics_process(delta: float) -> void:
	if not is_instance_valid(ground) or not is_instance_valid(player) or not is_instance_valid(clock): return
	if world_id.is_empty() or world_id != str(Saves.current.get("id", "")):
		_clear()
		return
	elapsed += delta
	if elapsed < SYNC_INTERVAL: return
	elapsed = 0.0
	_sync()
	_try_grazing()
	_voice_wait -= SYNC_INTERVAL
	if _voice_wait <= 0.0:
		_voice_wait = randf_range(8.0, 15.0)
		_play_nearby_voice()

func _sync() -> void:
	var snapshot := ANIMALS.snapshot()
	if snapshot.is_empty():
		_clear()
		return
	var records: Dictionary = snapshot["animals"]
	for id in actors.keys():
		if not records.has(id): _remove(str(id))
	for id in _retry.keys():
		if not records.has(id): _retry.erase(id)
	var shelter := should_shelter(int(clock.get("minute_of_day")), int(clock.get("season_index")), str(clock.get("weather")))
	# Somente duas instalações: consulta de marcadores uma vez por ciclo.
	var arrivals: Dictionary = {}
	for candidate in get_tree().get_nodes_in_group("building_entrances"):
		var entrance := candidate as Marker2D
		if not is_instance_valid(entrance) or entrance.is_queued_for_deletion(): continue
		var body := entrance.get_parent()
		if not is_instance_valid(body) or body.is_queued_for_deletion(): continue
		var arrival := body.get_node_or_null("ExteriorArrival") as Marker2D
		if is_instance_valid(arrival): arrivals[str(entrance.get_meta("building_id", ""))] = arrival.global_position
	var maps := get_tree().get_first_node_in_group("map_manager")
	var room: Node2D = null
	if is_instance_valid(maps) and maps.has_method("active_animal_room"):
		room = maps.call("active_animal_room") as Node2D
	var active_home := str(room.get_meta("building_id", "")) if is_instance_valid(room) else ""
	for id in records:
		var data: Dictionary = records[id]
		var home := str(data["building"])
		var building: Dictionary = snapshot["buildings"].get(home, {})
		if not has_real_home(building) or not arrivals.has(home):
			_remove(str(id))
			continue
		var anchor: Vector2 = arrivals[home]
		var actor := actors.get(id) as CharacterBody2D
		var target_room: Node2D = room if shelter and active_home == home else null
		# Um animal abrigado em sala não visitada continua no cadastro, sem nó físico.
		if shelter and not is_instance_valid(target_room):
			_remove(str(id))
			continue
		var zone := home + (":inside:" + str(target_room.get_instance_id()) if is_instance_valid(target_room) else ":outside")
		if is_instance_valid(actor):
			actor.call("refresh", data)
			if str(actor.get("zone_key")) == zone and (is_instance_valid(target_room) or actor.get("site_anchor") == anchor):
				# Crescimento pode aumentar o raio; não mantenha o animal preso em móveis.
				var fits := true
				if is_instance_valid(target_room):
					fits = bool(target_room.call("animal_can_walk", target_room.to_local(actor.global_position), float(actor.get("radius"))))
				if fits:
					_retry.erase(id)
					continue
		# Quando não há vaga física, limita tentativas para não pesar no FPS.
		var retry: Dictionary = _retry.get(id, {})
		var now := Time.get_ticks_msec()
		if retry.get("zone") == zone and retry.get("anchor") == anchor and now < int(retry.get("until", 0)): continue
		var radius := _radius_for(data)
		var point := _find_spawn(str(id), anchor, target_room, radius, actor)
		if not point.is_finite():
			_retry[id] = {"zone": zone, "anchor": anchor, "until": now + RETRY_MS}
			# Não deixa um ator ativo em uma sala já descarregada ou terreno antigo.
			# Se a saída estiver ocupada, o animal aguarda no interior ainda carregado.
			if is_instance_valid(actor) and not (not shelter and active_home == home and bool(actor.get("in_home")) and is_instance_valid(actor.get("home_room")) and actor.get("home_room") == room):
				_remove(str(id), false)
			continue
		_retry.erase(id)
		if not is_instance_valid(actor):
			actor = ACTOR.new()
			actor.name = str(id)
			add_child(actor)
			actor.global_position = point
			actor.call("setup", data, self, clock, player, point)
			actors[id] = actor
		actor.call("relocate", point, anchor, target_room, zone)

func _remove(id: String, clear_retry: bool = true) -> void:
	var actor := actors.get(id) as Node2D
	if is_instance_valid(actor):
		actor.hide()
		actor.set_physics_process(false)
		actor.queue_free()
	actors.erase(id)
	if clear_retry: _retry.erase(id)

func _clear() -> void:
	for id in actors.keys(): _remove(str(id))
	_retry.clear()

func _cell_exists(layer: TileMap, point: Vector2) -> bool:
	if not is_instance_valid(layer) or layer.tile_set == null: return false
	var cell := layer.local_to_map(layer.to_local(point))
	for index in range(layer.get_layers_count()):
		if layer.get_cell_source_id(index, cell) != -1: return true
	return false

func can_walk(point: Vector2, radius: float) -> bool:
	for offset in [Vector2.ZERO, Vector2.LEFT * radius, Vector2.RIGHT * radius, Vector2.UP * radius, Vector2.DOWN * radius]:
		var sample: Vector2 = point + offset
		if not _cell_exists(ground, sample) or _cell_exists(water, sample): return false
		for layer in buildings:
			if _cell_exists(layer, sample): return false
	return true

func can_step(actor: Node2D, point: Vector2, radius: float) -> bool:
	if bool(actor.get("in_home")):
		var room := actor.get("home_room") as Node2D
		if not is_instance_valid(room) or room.is_queued_for_deletion(): return false
		if not bool(room.call("animal_can_walk", room.to_local(point), radius)): return false
	else:
		if not can_walk(point, radius): return false
	for other in actors.values():
		if not is_instance_valid(other) or other == actor: continue
		var gap: float = radius + float(other.get("radius")) + 2.0
		var before: float = actor.global_position.distance_to(other.global_position)
		var after: float = point.distance_to(other.global_position)
		if after < gap and after < before: return false
	return true

static func _radius_for(data: Dictionary) -> float:
	var species := str(data["species"])
	var adult := DB.is_adult(species, data)
	return (13.0 if adult else 9.0) if species == "cow" else (8.0 if adult else 5.0)

func _free_spawn(point: Vector2, radius: float, ignore: Node2D, room: Node2D, query: PhysicsShapeQueryParameters2D) -> bool:
	if is_instance_valid(room):
		if not bool(room.call("animal_can_walk", room.to_local(point), radius)): return false
	elif not can_walk(point, radius): return false
	for actor in actors.values():
		if is_instance_valid(actor) and actor != ignore and point.distance_to(actor.global_position) < radius + float(actor.get("radius")) + 3.0: return false
	if point.distance_to(player.to_global(Vector2(0, 28))) < radius + 12.0: return false
	query.transform = Transform2D(0.0, point)
	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()

func _find_spawn(id: String, anchor: Vector2, room: Node2D, radius: float, ignore: Node2D) -> Vector2:
	var shape := CircleShape2D.new()
	shape.radius = radius
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = 1
	query.collide_with_bodies = true
	query.collide_with_areas = false
	if is_instance_valid(room):
		# Preferência pelos pontos de surgimento próprios de cada instalação.
		for child in room.get_children():
			if child is Marker2D and str(child.name).begins_with("AnimalSpawn"):
				if _free_spawn(child.global_position, radius, ignore, room, query): return child.global_position
		var bounds: Rect2 = room.call("bounds")
		for y in range(48, int(bounds.size.y) - 30, 24):
			for x in range(32, int(bounds.size.x) - 24, 24):
				var point := room.to_global(Vector2(x, y))
				if _free_spawn(point, radius, ignore, room, query): return point
	else:
		# Começa pela frente da porta e se espalha na área próxima, nunca no jogador.
		var phase := float(posmod(hash(id), 360)) * PI / 180.0
		for ring in range(1, 6):
			for step in range(16):
				var angle := phase + TAU * float(step) / 16.0
				var point := (anchor + Vector2.from_angle(angle) * (14.0 + ring * 23.0)).round()
				if _free_spawn(point, radius, ignore, null, query): return point
	return Vector2(INF, INF)

# Só no solo de grama identificado, sem lavoura, no período externo.
# O estado diário evita consumo repetido; consulta em cadência de 0,4 s.
func _try_grazing() -> void:
	if int(clock.get("season_index")) == 3 or str(clock.get("weather")) != "Ensolarado": return
	if int(clock.get("minute_of_day")) < 480 or should_shelter(int(clock.get("minute_of_day")), int(clock.get("season_index")), str(clock.get("weather"))): return
	var raw: Dictionary = Saves.current.get(ANIMALS.SAVE_KEY, {})
	var records: Dictionary = raw.get("animals", {})
	var eligible: Array = []
	for id in actors:
		var actor := actors[id] as Node2D
		if not is_instance_valid(actor) or bool(actor.get("in_home")) or not records.has(id) or bool(records[id].get("fed_today", false)): continue
		var point := actor.global_position
		var cell := ground.local_to_map(ground.to_local(point))
		var farm := ground.get_node_or_null("FarmSoil")
		if is_instance_valid(farm) and (farm.get("soil") as Dictionary).has(cell): continue
		var blocked := false
		for layer_name in ["NonFarmable", "Paths", "Walkable", "FootstepSurface"]:
			var layer := ground.get_parent().get_node_or_null(layer_name) as TileMap
			if _cell_exists(layer, point):
				blocked = true
				break
		if blocked: continue
		var data := ground.get_cell_tile_data(0, cell)
		if data != null and ground.tile_set.get_custom_data_layer_by_name("footstep_surface") >= 0:
			if str(data.get_custom_data("footstep_surface")).to_lower() in ["grass", "grama"]: eligible.append(id)
	ANIMALS.mark_grazed(eligible)

# No máximo um chamado por intervalo para toda a fazenda. Sem áudio de outra sala.
func _play_nearby_voice() -> void:
	if bool(clock.call("is_clock_stopped")) or get_tree().get_first_node_in_group("map_transition_active") != null: return
	var room_active := get_tree().get_first_node_in_group("interior_active") != null
	var foot := player.to_global(Vector2(0, 28))
	var candidates: Array[Node2D] = []
	for node in actors.values():
		var actor := node as Node2D
		if not is_instance_valid(actor) or actor.is_queued_for_deletion() or not actor.visible: continue
		if bool(actor.get("in_home")) != room_active or str(actor.get("state")) == "sleep": continue
		if actor.global_position.distance_to(foot) <= 180.0: candidates.append(actor)
	if not room_active:
		for node in get_tree().get_nodes_in_group("farm_companion_audio"):
			var actor := node as Node2D
			if is_instance_valid(actor) and not actor.is_queued_for_deletion() and actor.visible and actor.global_position.distance_to(foot) <= 180.0:
				candidates.append(actor)
	if candidates.is_empty(): return
	var chosen: Node2D = candidates[randi_range(0, candidates.size() - 1)]
	var kind := str(chosen.get_meta("companion_kind", ""))
	var id := AUDIO.voice_id(kind, true) if not kind.is_empty() else AUDIO.voice_id(str(chosen.get("species")), bool(chosen.get("adult")))
	if not id.is_empty(): AUDIO.play(self, id, chosen.global_position)
