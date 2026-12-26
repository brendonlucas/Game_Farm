extends RefCounted
## V2.4.6: encontros locais, revisão de ciclo de vida e diagnóstico. Sem escrita no save ou na agenda.
const POP = preload("res://scripts/npcs/NPCVillagePopulation.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const AFFINITY = preload("res://scripts/npcs/NPCSocialAffinity.gd")
const GROUPS = preload("res://scripts/npcs/NPCSocialGroups.gd")
const DIALOGUE = preload("res://scripts/npcs/NPCSocialDialogue.gd")
const CHECK_INTERVAL := 0.65
const MAX_DISTANCE := 76.0
const MIN_DISTANCE := 26.0
const DOOR_DISTANCE := 44.0
const NPC_COOLDOWN := 25.0
const LEISURE := ["idle", "home", "leisure", "rest", "socialize", "commute_leisure"]
const OUTDOORS := ["village", "farm", "forest", "beach", "lake", "mountain", "path_village_lake"]
const GREETINGS := [["Olá!", "Oi, tudo bem?"], ["Tudo bem?", "Tudo ótimo!"], ["Até mais!", "Até logo!"]]
var _manager: Node
var _rng := RandomNumberGenerator.new()
var _elapsed := 0.0
var _time := 0.0
var _npc_until: Dictionary = {}
var _pair_until: Dictionary = {}
var _session: Dictionary = {}
var _last_dialogue: Dictionary = {}
var groups_enabled := true
var _last_result: Dictionary = {}
var _completed := 0
var _interrupted := 0

func setup(manager: Node) -> void:
	_manager = manager
	_rng.randomize()

static func pair_key(a: String, b: String) -> String:
	return a + "/" + b if a < b else b + "/" + a

static func permits_activity(activity: String) -> bool:
	return activity in LEISURE

static func permits_distance(distance: float) -> bool:
	return distance >= MIN_DISTANCE and distance <= MAX_DISTANCE

func reset() -> void:
	finish()
	_elapsed = 0.0
	_time = 0.0
	_npc_until.clear()
	_pair_until.clear()
	_last_dialogue.clear()
	_last_result.clear()
	_completed = 0
	_interrupted = 0

func contains(id: String) -> bool:
	return id in _session.get("ids", [])

func session_info(id: String) -> Dictionary:
	if not contains(id): return {}
	var kind := str(_session.get("kind", ""))
	return {"kind": kind, "label": GROUPS.label(kind), "ids": _session["ids"].duplicate(), "speaker": _session["ids"][int(_session["turn"])], "topic": str(_session.get("topic", "Cotidiano")), "remaining": maxf(0.0, float(_session["turn_seconds"]) * _session["ids"].size() - float(_session["elapsed"]))}

func diagnostics(id: String) -> Dictionary:
	return {"completed": _completed, "interrupted": _interrupted, "last": str(_last_result.get(id, "—")), "cooldown": maxf(0.0, float(_npc_until.get(id, 0.0)) - _time)}

func set_groups_enabled(enabled: bool) -> void:
	groups_enabled = enabled
	if not enabled and not str(_session.get("kind", "")).is_empty(): finish("Grupos desativados")

func stop_for(id: String, reason: String = "Interação ou mudança de destino") -> void:
	if contains(id): finish(reason)

func finish(reason: String = "Interrompida") -> void:
	if _session.is_empty(): return
	var ended := _session
	_session = {}
	if reason == "Concluída": _completed += 1
	else: _interrupted += 1
	for id in ended["ids"]: _last_result[id] = reason
	for actor in ended["actors"]:
		if is_instance_valid(actor) and not actor.is_queued_for_deletion(): actor.call("end_social_pause")

func _valid_actor(actor: Variant, map_id: String) -> bool:
	if not is_instance_valid(actor) or not actor is Node2D or actor.is_queued_for_deletion() or not actor.is_inside_tree(): return false
	if not actor.is_visible_in_tree() or str(actor.get("map_id")) != map_id: return false
	if not bool(_manager.call("is_managed_actor", actor)) or not actor.has_method("begin_social_pause"): return false
	return not bool(actor.call("is_interaction_suspended"))

func _near_door(actor: Node2D, doors: Array[Vector2]) -> bool:
	var feet: Vector2 = actor.call("navigation_foot_position")
	for point in doors:
		if feet.distance_to(point) < DOOR_DISTANCE: return true
	return false

func _available(actor: Node2D, map_id: String, doors: Array[Vector2]) -> bool:
	if not _valid_actor(actor, map_id) or bool(actor.call("is_social_paused")): return false
	var id := str(actor.get("npc_id"))
	return POP.is_real(id) and _time >= float(_npc_until.get(id, 0.0)) and not _near_door(actor, doors)

func _eligible(actor: Node2D, map_id: String, doors: Array[Vector2]) -> bool:
	if not _available(actor, map_id, doors): return false
	var id := str(actor.get("npc_id"))
	var routine: Dictionary = _manager.call("routine_info", id)
	if routine.is_empty() or not permits_activity(str(routine.get("activity", ""))): return false
	if str(routine.get("agenda", "")) == "v223b_debug": return false
	if bool(actor.call("is_walking")):
		if str(actor.get("navigation_status")) != "walking": return false
	elif str(routine.get("status", "")) != "no destino": return false
	return true

func _planned_context(actor: Node2D, map_id: String, doors: Array[Vector2]) -> String:
	if not _available(actor, map_id, doors) or bool(actor.call("is_walking")): return ""
	var id := str(actor.get("npc_id"))
	var routine: Dictionary = _manager.call("routine_info", id)
	var kind := GROUPS.context_for(id, map_id, routine)
	if kind.is_empty(): return ""
	# O estado da agenda pode estar entre ticks. Confere também os pés no marcador real.
	var marker: Variant = _manager.call("find_point", map_id, str(routine.get("point", "")))
	if not is_instance_valid(marker) or not marker is Marker2D: return ""
	var feet: Vector2 = actor.call("navigation_foot_position")
	return kind if feet.distance_to(marker.global_position) <= 2.0 else ""

func _pair_ready(a: Node2D, b: Node2D) -> bool:
	var a_id := str(a.get("npc_id"))
	var b_id := str(b.get("npc_id"))
	return a_id != b_id and _time >= float(_pair_until.get(pair_key(a_id, b_id), 0.0))

func _group_compatible(actor: Node2D, members: Array[Node2D], kind: String) -> bool:
	var pos: Vector2 = actor.call("navigation_foot_position")
	for member in members:
		var other: Vector2 = member.call("navigation_foot_position")
		if not _pair_ready(actor, member) or not GROUPS.permits_distance(pos.distance_to(other)): return false
		# Mesas de refeição são obstáculos físicos intencionais entre assentos cadastrados.
		# Nas demais atividades, exige a mesma visibilidade usada nas conversas casuais.
		if kind != "meal" and not bool(actor.call("social_line_clear", other)): return false
	return true

func _try_planned(actors: Array[Node2D], map_id: String, doors: Array[Vector2], ctx: Dictionary = {}) -> bool:
	if not groups_enabled: return false
	var buckets: Dictionary = {}
	for actor in actors:
		var kind := _planned_context(actor, map_id, doors)
		if kind.is_empty(): continue
		if not buckets.has(kind): buckets[kind] = []
		buckets[kind].append(actor)
	var kinds := buckets.keys()
	kinds.shuffle()
	for key in kinds:
		var kind := str(key)
		var candidates: Array = buckets[kind]
		candidates.shuffle()
		var best: Array[Node2D] = []
		for anchor_actor in candidates:
			var members: Array[Node2D] = [anchor_actor as Node2D]
			for candidate in candidates:
				if members.size() >= GROUPS.MAX_MEMBERS: break
				if candidate != anchor_actor and _group_compatible(candidate, members, kind): members.append(candidate)
			if members.size() > best.size(): best = members
		if best.size() < 2 or _rng.randf() >= 0.55: continue
		if _start_contextual(best, map_id, ctx, GROUPS.TURN_SECONDS, kind, true): return true
	return false

func _start_contextual(members: Array[Node2D], map_id: String, ctx: Dictionary, seconds: float, kind: String, casual: bool) -> bool:
	var ids: Array[String] = []
	var activities: Array[String] = []
	for actor in members:
		var id := str(actor.get("npc_id"))
		ids.append(id)
		if _manager.has_method("routine_info"):
			var routine: Dictionary = _manager.call("routine_info", id)
			activities.append(str(routine.get("activity", "")))
	var sorted_ids := ids.duplicate()
	sorted_ids.sort()
	var key := "/".join(PackedStringArray(sorted_ids))
	var options := DIALOGUE.candidates(ids, map_id, ctx, activities, kind, casual)
	var choice := DIALOGUE.choose(options, _rng.randi_range(0, 1000000), str(_last_dialogue.get(key, "")))
	if choice.is_empty():
		var fallback: Array = GROUPS.lines(kind, 0, members.size()) if not kind.is_empty() else GREETINGS[0]
		return _start(members, map_id, fallback, seconds, kind)
	if not _start(members, map_id, choice["lines"], seconds, kind, str(choice["label"])): return false
	_last_dialogue[key] = str(choice["id"])
	return true

func _begin(a: Node2D, b: Node2D, map_id: String, ctx: Dictionary = {}) -> void:
	var a_id := str(a.get("npc_id"))
	var b_id := str(b.get("npc_id"))
	var casual := _rng.randf() < AFFINITY.casual_chance(a_id, b_id)
	var members: Array[Node2D] = [a, b]
	_start_contextual(members, map_id, ctx, 2.2 if casual else 1.1, "", casual)

func _start(members: Array[Node2D], map_id: String, lines: Array, turn_seconds: float, kind: String, topic: String = "Cotidiano") -> bool:
	if not _session.is_empty() or members.size() < 2 or members.size() > GROUPS.MAX_MEMBERS or lines.size() != members.size() or turn_seconds <= 0.0: return false
	var ids: Array[String] = []
	for actor in members:
		if not _valid_actor(actor, map_id) or bool(actor.call("is_social_paused")): return false
		var id := str(actor.get("npc_id"))
		if id in ids: return false
		ids.append(id)
	var paused: Array[Node2D] = []
	for i in range(members.size()):
		var actor := members[i]
		var other := members[(i + 1) % members.size()]
		if not bool(actor.call("begin_social_pause", other.call("navigation_foot_position"))):
			for previous in paused: previous.call("end_social_pause")
			return false
		paused.append(actor)
	_session = {"actors": paused, "ids": ids, "map": map_id, "lines": lines.duplicate(), "turn_seconds": turn_seconds, "elapsed": 0.0, "turn": 0, "kind": kind, "topic": topic}
	var cooldown := NPC_COOLDOWN if kind.is_empty() else GROUPS.COOLDOWN
	for i in range(ids.size()):
		_npc_until[ids[i]] = _time + cooldown
		for j in range(i + 1, ids.size()):
			_pair_until[pair_key(ids[i], ids[j])] = _time + AFFINITY.pair_cooldown(ids[i], ids[j])
	_show_turn(0)
	return true

func _show_turn(turn: int) -> void:
	var actors: Array = _session["actors"]
	var speaker: Node2D = actors[turn]
	var speaker_pos: Vector2 = speaker.call("navigation_foot_position")
	for i in range(actors.size()):
		var actor: Node2D = actors[i]
		actor.call("hide_social_line")
		if actor.has_method("face_social_target"):
			if i == turn:
				var next: Node2D = actors[(i + 1) % actors.size()]
				actor.call("face_social_target", next.call("navigation_foot_position"))
			else: actor.call("face_social_target", speaker_pos)
	speaker.call("show_social_line", str(_session["lines"][turn]))

## Chamado no processo do gerenciador. Apenas o mapa que o jogador está visitando.
func step(delta: float, map_id: String, ctx: Dictionary, allowed: bool) -> void:
	if not allowed or map_id.is_empty() or not SCHEDULE.valid_context(ctx) or (str(ctx.get("weather")) == "Tempestade" and map_id in OUTDOORS):
		finish("Mapa, clima ou interação indisponível")
		_elapsed = 0.0
		return
	_time += delta
	if not _session.is_empty():
		if _session["map"] != map_id:
			finish("Troca de mapa")
			return
		for actor in _session["actors"]:
			if not _valid_actor(actor, map_id) or not bool(actor.call("is_social_paused")):
				finish("Participante indisponível")
				return
		_session["elapsed"] = float(_session["elapsed"]) + delta
		var duration := float(_session["turn_seconds"])
		var turn := floori(float(_session["elapsed"]) / duration)
		var actors: Array = _session["actors"]
		if turn >= actors.size(): finish("Concluída")
		elif turn != int(_session["turn"]):
			_session["turn"] = turn
			_show_turn(turn)
		return
	_elapsed += delta
	if _elapsed < CHECK_INTERVAL: return
	_elapsed = 0.0
	# Primeiro filtra atores reais e disponíveis. Não consulta portas/física
	# quando não há nem dois candidatos no mapa atual.
	var actors: Array[Node2D] = []
	for actor in _manager.get_tree().get_nodes_in_group("npc_walk_actors"):
		if not _valid_actor(actor, map_id): continue
		var id := str(actor.get("npc_id"))
		if POP.is_real(id) and _time >= float(_npc_until.get(id, 0.0)) and not bool(actor.call("is_social_paused")):
			actors.append(actor as Node2D)
	if actors.size() < 2: return
	var doors: Array[Vector2] = []
	for marker in _manager.get_tree().get_nodes_in_group("npc_location_points"):
		if marker is Marker2D and not marker.is_queued_for_deletion() and marker.is_visible_in_tree() and str(marker.get("map_id")) == map_id and str(marker.get("marker_kind")) == "transition":
			doors.append(marker.global_position)
	if _try_planned(actors, map_id, doors, ctx): return
	var candidates: Array[Node2D] = []
	for actor in actors:
		if _eligible(actor, map_id, doors): candidates.append(actor)
	candidates.shuffle()
	for i in range(candidates.size()):
		var first := candidates[i]
		var first_pos: Vector2 = first.call("navigation_foot_position")
		for j in range(i + 1, candidates.size()):
			var second := candidates[j]
			var second_pos: Vector2 = second.call("navigation_foot_position")
			if not permits_distance(first_pos.distance_to(second_pos)): continue
			var first_id := str(first.get("npc_id"))
			var second_id := str(second.get("npc_id"))
			if _time < float(_pair_until.get(pair_key(first_id, second_id), 0.0)): continue
			if _rng.randf() >= AFFINITY.encounter_chance(first_id, second_id): continue
			if not bool(first.call("social_line_clear", second_pos)): continue
			_begin(first, second, map_id, ctx)
			return
