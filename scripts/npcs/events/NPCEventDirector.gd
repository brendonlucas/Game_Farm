extends Node
## V2.8.1B — diretor transitório da sessão. Não serializa câmera, atores ou cenas.
## Apenas interpreta ações declaradas nos eventos aprovados; nenhum ponto é criado.
signal scene_ended(success: bool, reason: String)
const ACTIVE_GROUP := "npc_event_active"
const NAV = preload("res://scripts/npcs/NPCNavigationArea.gd")
const INTERACTION = preload("res://scripts/npcs/NPCDialogueInteraction.gd")
var _maps: Node
var _player: CharacterBody2D
var _camera: Camera2D
var _world_id := ""
var _npc_id := ""
var _event_id := ""
var _active := false
var _sequence := 0
var _actors: Array[Node2D] = []
var _camera_before: Dictionary = {}
var _camera_tween: Tween
var _actor_origins: Dictionary = {}
var _player_physics_before := true
var _player_origin := Vector2.ZERO
var _player_facing_before := "down"
var _map_before := ""

func setup(maps: Node, player: CharacterBody2D, camera: Camera2D) -> void:
	_maps = maps
	add_to_group("npc_event_director")
	_player = player
	_camera = camera
	Saves.world_changed.connect(_on_world_changed)

func active() -> bool:
	return _active

func snapshot() -> Dictionary:
	return {"active": _active, "npc_id": _npc_id, "event_id": _event_id, "world_id": _world_id, "actors": _actors.size()}

func _on_world_changed() -> void:
	cancel("world_changed")

func _current(token: int) -> bool:
	return _active and token == _sequence and _world_id == str(Saves.current.get("id", "")) and is_instance_valid(_maps) and is_instance_valid(_player)

func begin(npc_id: String, event_id: String, actor: Node2D) -> bool:
	if _active or not is_instance_valid(_maps) or not is_instance_valid(_player) or not is_instance_valid(actor): return false
	if not actor.is_inside_tree() or not actor.is_visible_in_tree() or not actor.has_method("begin_event_control"): return false
	if str(actor.get("npc_id")) != npc_id or str(Saves.current.get("id", "")).is_empty(): return false
	if not bool(actor.call("begin_event_control")): return false
	_world_id = str(Saves.current["id"])
	_npc_id = npc_id
	_event_id = event_id
	_actors.clear()
	_actors.append(actor)
	_actor_origins.clear()
	remember_actor(actor)
	_map_before = str(_maps.call("current_map_id"))
	_player_origin = _player.global_position
	_player_physics_before = _player.is_physics_processing()
	_player_facing_before = str(_player.get("last_direction")) if _player.has_method("update_animation") else "down"
	_player.velocity = Vector2.ZERO
	_player.set_physics_process(false)
	_camera_before.clear()
	if is_instance_valid(_camera):
		_camera_before = {"offset": _camera.offset, "zoom": _camera.zoom, "smoothing": _camera.position_smoothing_enabled}
	_active = true
	_sequence += 1
	add_to_group(ACTIVE_GROUP)
	return true

func _find_actor(npc_id: String) -> Node2D:
	var found: Node2D = null
	for candidate in get_tree().get_nodes_in_group("npc_walk_actors"):
		if not candidate is Node2D or candidate.is_queued_for_deletion() or not candidate.is_visible_in_tree(): continue
		if str(candidate.get("npc_id")) != npc_id or bool(candidate.get("preview_only")): continue
		if str(_maps.call("npc_scene_map_id", candidate)) != str(_maps.call("current_map_id")): continue
		if not candidate.has_method("begin_event_control"): continue
		if is_instance_valid(found): return null # Dois atores possíveis: não escolher ao acaso.
		found = candidate
	return found

func _actor_for(step: Dictionary) -> Node2D:
	var id := str(step.get("npc", _npc_id))
	for actor in _actors:
		if is_instance_valid(actor) and str(actor.get("npc_id")) == id: return actor
	var actor := _find_actor(id)
	if not is_instance_valid(actor) or not bool(actor.call("begin_event_control")): return null
	_actors.append(actor)
	remember_actor(actor)
	return actor

func remember_actor(actor: Node2D) -> void:
	if actor.has_method("navigation_foot_position"):
		_actor_origins[actor.get_instance_id()] = Vector2(actor.call("navigation_foot_position"))

func _player_foot() -> Vector2:
	return Vector2(_player.call("navigation_foot_position")) if _player.has_method("navigation_foot_position") else _player.global_position

func _face_pair(actor: Node2D) -> bool:
	if not is_instance_valid(actor) or not _player.has_method("update_animation"): return false
	INTERACTION.face_player(actor, _player_foot())
	var direction := Vector2(actor.call("navigation_foot_position")) - _player_foot()
	if direction.length_squared() > 0.01:
		var facing := "right" if direction.x > 0 else "left"
		if absf(direction.y) >= absf(direction.x): facing = "down" if direction.y > 0 else "up"
		_player.set("last_direction", facing)
		_player.call("update_animation", Vector2.ZERO)
	return true

func _nav() -> Node2D:
	var found: Node2D
	var logical := INTERACTION.logical_map(str(_maps.call("current_map_id")))
	for candidate in get_tree().get_nodes_in_group(NAV.GROUP):
		if not candidate is NAV or not candidate.is_visible_in_tree() or candidate.is_queued_for_deletion() or str(candidate.get("map_id")) != logical: continue
		if is_instance_valid(found): return null
		found = candidate
	return found

## Destinos próximos testados fisicamente: nenhuma coordenada gravada no mapa.
func _approach_candidates(start: Vector2, target: Vector2, distance: float) -> Array[Vector2]:
	var result: Array[Vector2] = []
	var toward := (start - target).normalized()
	if toward.is_zero_approx(): toward = Vector2.DOWN
	for angle in [0.0, PI / 2, -PI / 2, PI, PI / 4, -PI / 4, 3 * PI / 4, -3 * PI / 4]:
		result.append(target + toward.rotated(angle) * distance)
	return result

func _player_walk(step: Dictionary, token: int, approach: bool) -> bool:
	if not _player.has_method("navigation_foot_position") or not _player.has_method("update_animation"): return false
	await get_tree().physics_frame
	if not _current(token): return false
	var area := _nav()
	if not is_instance_valid(area): return false
	var start := _player_foot()
	var candidates: Array[Vector2] = []
	if approach:
		var actor := _actor_for(step)
		if not is_instance_valid(actor): return false
		var target := Vector2(actor.call("navigation_foot_position"))
		var distance := clampf(float(step.get("distance", 60.0)), 30.0, 100.0)
		if start.distance_to(target) <= distance: return true
		candidates = _approach_candidates(start, target, distance)
	else:
		var marker := NPCManager.find_point(INTERACTION.logical_map(str(_maps.call("current_map_id"))), str(step.get("point", "")))
		if not is_instance_valid(marker): return false
		candidates.append(marker.global_position)
	var route := PackedVector2Array()
	for candidate in candidates:
		if start.distance_to(candidate) <= 0.2: return true
		route = area.call("route", start, candidate, _player, PackedVector2Array())
		if not route.is_empty(): break
	if route.is_empty(): return false
	var elapsed := 0.0
	for destination in route:
		while _current(token) and _player_foot().distance_to(destination) > 0.2:
			var delta := get_physics_process_delta_time()
			elapsed += delta
			if elapsed > 12.0 or not is_instance_valid(area): return false
			var offset := destination - _player_foot()
			if not bool(area.call("segment_clear", _player, _player_foot(), destination)): return false
			var motion := offset.limit_length(100.0 * delta)
			var before := _player.global_position
			var collision := _player.move_and_collide(motion)
			var actual := _player.global_position - before
			_player.call("update_animation", actual.normalized())
			if collision != null and actual.dot(offset.normalized()) < motion.length() - 0.05: return false
			if actual.length_squared() < 0.00001: return false
			await get_tree().physics_frame
		if not _current(token): return false
	_player.velocity = Vector2.ZERO
	_player.call("update_animation", Vector2.ZERO)
	return true

## A espera não fica suspensa para sempre caso Esc ou troca de mundo mate o tween/ator.
func _await_walk(actor: Node2D, action_id: String, token: int, start: Callable) -> bool:
	var result := {"done": false, "ok": false}
	var callback := func(id: String, success: bool, _reason: String):
		if id == action_id:
			result["done"] = true
			result["ok"] = success
	actor.connect("event_walk_finished", callback)
	if not bool(start.call()):
		actor.disconnect("event_walk_finished", callback)
		return false
	var elapsed := 0.0
	while _current(token) and is_instance_valid(actor) and not bool(result["done"]) and elapsed < 22.0:
		await get_tree().physics_frame
		elapsed += get_physics_process_delta_time()
	if is_instance_valid(actor) and actor.is_connected("event_walk_finished", callback): actor.disconnect("event_walk_finished", callback)
	return _current(token) and bool(result["done"]) and bool(result["ok"])

func _npc_position(step: Dictionary, token: int, retreat: bool) -> bool:
	var actor := _actor_for(step)
	if not is_instance_valid(actor) or not actor.has_method("event_walk_to_position"): return false
	await get_tree().physics_frame
	if not _current(token) or not is_instance_valid(actor): return false
	var start := Vector2(actor.call("navigation_foot_position"))
	var candidates: Array[Vector2] = []
	if retreat:
		if not _actor_origins.has(actor.get_instance_id()): return false
		candidates.append(_actor_origins[actor.get_instance_id()])
	else:
		var target := _player_foot()
		var distance := clampf(float(step.get("distance", 34.0)), 24.0, 80.0)
		if start.distance_to(target) <= distance + 2.0: return true
		candidates = _approach_candidates(start, target, distance)
	# Pré-valida os candidatos antes de iniciar o percurso, nunca teleporta.
	var area := _nav()
	if not is_instance_valid(area) or not actor is CharacterBody2D: return false
	for candidate in candidates:
		if start.distance_to(candidate) <= 0.2: return true
		var route: PackedVector2Array = area.call("route", start, candidate, actor, PackedVector2Array())
		if route.is_empty(): continue
		return await _await_walk(actor, "cinematic_position", token, actor.call.bind("event_walk_to_position", candidate, "cinematic_position"))
	return false

func _face(actor: Node2D, direction: String) -> bool:
	if direction not in ["down", "left", "up", "right"]: return false
	actor.call("set_facing", direction)
	return true

func _restore_camera() -> void:
	if is_instance_valid(_camera_tween) and _camera_tween.is_running(): _camera_tween.kill()
	if not is_instance_valid(_camera) or _camera_before.is_empty(): return
	_camera.offset = _camera_before["offset"]
	_camera.zoom = _camera_before["zoom"]
	_camera.position_smoothing_enabled = bool(_camera_before["smoothing"])
	_camera.reset_smoothing()
	_camera.force_update_scroll()

func _camera_action(step: Dictionary, reset: bool, token: int) -> bool:
	if not is_instance_valid(_camera) or _camera_before.is_empty(): return false
	var desired_offset: Vector2 = _camera_before["offset"]
	var desired_zoom: Vector2 = _camera_before["zoom"]
	if not reset:
		var actor := _actor_for(step)
		if not is_instance_valid(actor): return false
		var target: Vector2 = actor.call("navigation_foot_position")
		desired_zoom *= clampf(float(step.get("zoom", 1.15)), 0.8, 1.25)
		var midpoint := (target + _player_foot()) * 0.5
		# Deixa espaço abaixo para a caixa de diálogo, sem perder os dois atores.
		var screen_bias := Vector2(0, get_viewport().get_visible_rect().size.y * 0.10 / maxf(0.1, desired_zoom.y))
		desired_offset = _camera.offset + (midpoint + screen_bias - _camera.get_screen_center_position()).limit_length(150.0)
	var seconds := clampf(float(step.get("duration", 0.35)), 0.0, 1.5)
	if is_instance_valid(_camera_tween) and _camera_tween.is_running(): _camera_tween.kill()
	if seconds <= 0.0:
		_camera.offset = desired_offset
		_camera.zoom = desired_zoom
		return true
	_camera_tween = create_tween().set_parallel(true)
	_camera_tween.tween_property(_camera, "offset", desired_offset, seconds)
	_camera_tween.tween_property(_camera, "zoom", desired_zoom, seconds)
	while _current(token) and is_instance_valid(_camera_tween) and _camera_tween.is_running():
		await get_tree().process_frame
	return _current(token)

func _run_step(step: Dictionary, token: int) -> bool:
	if not _current(token): return false
	var only_map := str(step.get("map", ""))
	if not only_map.is_empty() and INTERACTION.logical_map(str(_maps.call("current_map_id"))) != only_map: return true
	match str(step.get("type", "")):
		"player_walk":
			return await _player_walk(step, token, false)
		"player_approach":
			return await _player_walk(step, token, true)
		"npc_approach":
			return await _npc_position(step, token, false)
		"npc_return":
			return await _npc_position(step, token, true)
		"face_pair":
			return _face_pair(_actor_for(step))
		"face":
			var facing_actor := _actor_for(step)
			return is_instance_valid(facing_actor) and _face(facing_actor, str(step.get("direction", "")))
		"walk":
			var walking_actor := _actor_for(step)
			if not is_instance_valid(walking_actor): return false
			var point := str(step.get("point", ""))
			if point.is_empty(): return false
			return await _await_walk(walking_actor, point, token, walking_actor.call.bind("event_walk_to_point", point))
		"camera_focus":
			var focused: bool = await _camera_action(step, false, token)
			return _current(token) and focused
		"camera_reset":
			var restored: bool = await _camera_action(step, true, token)
			return _current(token) and restored
		"wait":
			var seconds := clampf(float(step.get("seconds", 0.2)), 0.0, 3.0)
			if seconds > 0.0: await get_tree().create_timer(seconds, false).timeout
			return _current(token)
	return false

func play_steps(steps: Array) -> bool:
	if not _active: return false
	var token := _sequence
	for entry in steps:
		if not _current(token) or not entry is Dictionary: return false
		var ok: bool = await _run_step(entry, token)
		if not ok or not _current(token): return false
	return _current(token)

func play_intro(event: Dictionary) -> bool:
	return await play_steps(event.get("intro_steps", []))

func play_outro(event: Dictionary, option: Dictionary) -> bool:
	var ok: bool = await play_steps(event.get("outro_steps", []))
	if not ok: return false
	return await play_steps(option.get("outro_steps", []))

func end_scene(success: bool = false, reason: String = "cancelled") -> void:
	if not _active: return
	_active = false
	_sequence += 1
	_restore_camera()
	var same_world := is_instance_valid(_maps) and str(Saves.current.get("id", "")) == _world_id and str(_maps.call("current_map_id")) == _map_before
	for actor in _actors:
		if not is_instance_valid(actor) or actor.is_queued_for_deletion(): continue
		actor.call("end_event_control")
		# Cancelamento restaura a posição anterior apenas se ainda for fisicamente segura.
		if not success and same_world and actor.has_method("restore_travel_position") and _actor_origins.has(actor.get_instance_id()):
			var facing := str(actor.call("travel_facing")) if actor.has_method("travel_facing") else "down"
			actor.call("restore_travel_position", _actor_origins[actor.get_instance_id()], facing)
	_actors.clear()
	_actor_origins.clear()
	if is_instance_valid(_player):
		_player.velocity = Vector2.ZERO
		if not success and same_world and _player.is_inside_tree():
			var pose := _player.global_transform
			pose.origin = _player_origin
			if not _player.test_move(pose, Vector2.ZERO, null, _player.safe_margin, true):
				_player.global_position = _player_origin
		if _player.has_method("update_animation"):
			if not success: _player.set("last_direction", _player_facing_before)
			_player.call("update_animation", Vector2.ZERO)
		_player.set_physics_process(_player_physics_before)
	_world_id = ""
	_npc_id = ""
	_event_id = ""
	if is_in_group(ACTIVE_GROUP): remove_from_group(ACTIVE_GROUP)
	scene_ended.emit(success, reason)

func cancel(reason: String = "cancelled") -> void:
	end_scene(false, reason)

func _exit_tree() -> void:
	cancel("scene_unloaded")
