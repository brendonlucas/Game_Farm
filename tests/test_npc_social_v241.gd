extends SceneTree
## godot --headless --path . --script res://tests/test_npc_social_v241.gd
const SOCIAL = preload("res://scripts/npcs/NPCSocialEncounters.gd")
const ACTOR = preload("res://scripts/npcs/NPCController.gd")

class FakeManager extends Node:
	func is_managed_actor(_actor: Node) -> bool: return true

class FakeActor extends Node2D:
	var npc_id := "cece"
	var map_id := "village"
	var paused_social := false
	var player_dialogue := false
	var line := ""
	func navigation_foot_position() -> Vector2: return global_position
	func is_interaction_suspended() -> bool: return player_dialogue
	func is_social_paused() -> bool: return paused_social
	func begin_social_pause(_other: Vector2) -> bool:
		if player_dialogue or paused_social: return false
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
	assert(SOCIAL.pair_key("cece", "julia") == SOCIAL.pair_key("julia", "cece"))
	for activity in ["work", "commute_work", "sleep", "construction", "closing"]:
		assert(not SOCIAL.permits_activity(activity))
	assert(SOCIAL.permits_activity("leisure"))
	assert(not SOCIAL.permits_distance(0.0))
	assert(SOCIAL.permits_distance(55.0))
	assert(not SOCIAL.permits_distance(100.0))
	var manager := FakeManager.new()
	root.add_child(manager)
	var a := FakeActor.new()
	var b := FakeActor.new()
	b.npc_id = "julia"
	b.position = Vector2(55, 0)
	manager.add_child(a)
	manager.add_child(b)
	var social := SOCIAL.new()
	social.setup(manager)
	var ctx := {"minute": 1050, "absolute_day": 1, "season": "Primavera", "weather": "Ensolarado"}
	social._begin(a, b, "village")
	assert(a.paused_social and b.paused_social and not a.line.is_empty() and b.line.is_empty())
	assert(social.contains("cece") and social.contains("julia"))
	social.step(2.3, "village", ctx, true)
	# Cumprimento curto pode ter terminado; conversa longa deve estar no segundo turno.
	assert(a.line.is_empty())
	if social.contains("cece"): assert(not b.line.is_empty())
	social.step(5.0, "village", ctx, true)
	assert(not a.paused_social and not b.paused_social and b.line.is_empty())
	social._begin(a, b, "village")
	social.stop_for("cece")
	assert(not a.paused_social and not b.paused_social)
	social._begin(a, b, "village")
	social.step(0.1, "tavern", ctx, true)
	assert(not a.paused_social and not b.paused_social)
	social._begin(a, b, "village")
	b.player_dialogue = true
	social.step(0.1, "village", ctx, true)
	assert(not a.paused_social and not b.paused_social)
	b.player_dialogue = false
	social._begin(a, b, "village")
	ctx["weather"] = "Tempestade"
	social.step(0.1, "village", ctx, true)
	assert(not a.paused_social and not b.paused_social)
	# O controlador real preserva o caminho e separa a pausa social da interação.
	var actor := ACTOR.new()
	actor.preview_only = true
	actor.npc_id = "cece"
	actor.show_debug_marker = true
	manager.add_child(actor)
	await process_frame
	actor.set("_target_id", "test_point")
	actor.set("_path", PackedVector2Array([Vector2(32, 32), Vector2(48, 32)]))
	actor.navigation_status = "walking"
	assert(actor.begin_social_pause(actor.navigation_foot_position() + Vector2(60, 0)))
	assert(not actor.is_physics_processing() and not actor.is_interaction_suspended())
	assert(actor.pending_point() == "test_point" and actor.get("_path").size() == 2)
	actor.end_social_pause()
	assert(actor.is_physics_processing() and actor.pending_point() == "test_point")
	assert(actor.get("_path").size() == 2 and actor.navigation_status == "walking")
	actor.cancel_walk()
	manager.free()
	print("V2.4.1/2 — política, turnos, cancelamento e preservação de rota OK")
	quit()
