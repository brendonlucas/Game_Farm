extends SceneTree
## godot --headless --path . --script res://tests/test_npc_groups_v244.gd
const SOCIAL = preload("res://scripts/npcs/NPCSocialEncounters.gd")
const GROUPS = preload("res://scripts/npcs/NPCSocialGroups.gd")

class FakeManager extends Node:
	var routines: Dictionary = {}
	var markers: Dictionary = {}
	func is_managed_actor(_actor: Node) -> bool: return true
	func routine_info(id: String) -> Dictionary: return routines.get(id, {})
	func find_point(_map: String, point: String) -> Marker2D: return markers.get(point) as Marker2D

class FakeActor extends Node2D:
	var npc_id := ""
	var map_id := "miranda_house"
	var paused_social := false
	var player_dialogue := false
	var walking := false
	var reject_pause := false
	var clear_line := false # A mesa impede passagem física, mas não impede conversa.
	var line := ""
	func navigation_foot_position() -> Vector2: return global_position
	func is_interaction_suspended() -> bool: return player_dialogue
	func is_social_paused() -> bool: return paused_social
	func is_walking() -> bool: return walking
	func social_line_clear(_other: Vector2) -> bool: return clear_line
	func begin_social_pause(_other: Vector2) -> bool:
		if reject_pause or player_dialogue or paused_social: return false
		paused_social = true
		return true
	func end_social_pause() -> void:
		paused_social = false
		line = ""
	func show_social_line(text: String) -> void: line = text
	func hide_social_line() -> void: line = ""

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var manager := FakeManager.new()
	root.add_child(manager)
	var actors: Array[Node2D] = []
	var ids := ["luiz", "elizabeth", "julia", "rodrigo"]
	var positions := [Vector2(272, 320), Vector2(368, 320), Vector2(320, 346), Vector2(320, 274)]
	for i in range(ids.size()):
		var actor := FakeActor.new()
		actor.npc_id = str(ids[i])
		actor.position = positions[i]
		manager.add_child(actor)
		actors.append(actor)
		var point := actor.npc_id + "_meal"
		var marker := Marker2D.new()
		marker.position = actor.position
		manager.add_child(marker)
		manager.markers[point] = marker
		manager.routines[actor.npc_id] = {"map": "miranda_house", "point": point, "activity": "meal", "status": "no destino", "agenda": "base"}
	var social := SOCIAL.new()
	social.setup(manager)
	social._rng.seed = 42
	var doors: Array[Vector2] = []
	var a := actors[0] as FakeActor
	var b := actors[1] as FakeActor
	assert(GROUPS.context_for("luiz", "miranda_house", manager.routines["luiz"]) == "meal")
	assert(GROUPS.context_for("cece", "miranda_house", manager.routines["luiz"]).is_empty())
	assert(social._planned_context(a, "miranda_house", doors) == "meal")
	a.walking = true
	assert(social._planned_context(a, "miranda_house", doors).is_empty())
	a.walking = false
	a.position += Vector2(3, 0)
	assert(social._planned_context(a, "miranda_house", doors).is_empty())
	a.position -= Vector2(3, 0)
	var blocked_doors: Array[Vector2] = [a.position]
	assert(social._planned_context(a, "miranda_house", blocked_doors).is_empty())
	var members: Array[Node2D] = [a]
	assert(social._group_compatible(b, members, "meal"))
	assert(not social._group_compatible(b, members, "fishing"))
	var work: Dictionary = manager.routines["luiz"].duplicate()
	work["activity"] = "work"
	assert(GROUPS.context_for("luiz", "miranda_house", work).is_empty())
	work["activity"] = "meal"
	work["agenda"] = "v223b_debug"
	assert(GROUPS.context_for("luiz", "miranda_house", work).is_empty())
	var lines := GROUPS.lines("meal", 0, 4)
	assert(lines.size() == 4)
	b.reject_pause = true
	assert(not social._start(actors, "miranda_house", lines, 2.4, "meal"))
	assert(not a.paused_social and not b.paused_social)
	b.reject_pause = false
	for attempt in range(20):
		if social._try_planned(actors, "miranda_house", doors): break
	assert(social.session_info("luiz").get("ids", []).size() == 4)
	var ctx := {"minute": 450, "absolute_day": 1, "season": "Primavera", "weather": "Ensolarado"}
	for turn in range(4):
		var shown := 0
		for actor in actors:
			assert(bool(actor.get("paused_social")))
			if not str(actor.get("line")).is_empty(): shown += 1
		assert(shown == 1)
		social.step(2.41, "miranda_house", ctx, true)
	assert(social.session_info("luiz").is_empty())
	for actor in actors: assert(not bool(actor.get("paused_social")))
	assert(not social._try_planned(actors, "miranda_house", doors)) # cooldown
	assert(social._start(actors, "miranda_house", lines, 2.4, "meal"))
	social.stop_for("rodrigo")
	for actor in actors: assert(not bool(actor.get("paused_social")))
	assert(social._start(actors, "miranda_house", lines, 2.4, "meal"))
	b.player_dialogue = true
	social.step(0.1, "miranda_house", ctx, true)
	for actor in actors: assert(not bool(actor.get("paused_social")))
	b.player_dialogue = false
	assert(social._start(actors, "miranda_house", lines, 2.4, "meal"))
	social.step(0.1, "village", ctx, true)
	for actor in actors: assert(not bool(actor.get("paused_social")))
	assert(social._start(actors, "miranda_house", lines, 2.4, "meal"))
	social.set_groups_enabled(false)
	assert(social.session_info("luiz").is_empty())
	for actor in actors: assert(not bool(actor.get("paused_social")))
	manager.free()
	print("V2.4.4: seleção, turnos, cooldown, rollback e interrupções OK")
	quit()
