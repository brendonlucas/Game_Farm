extends SceneTree
## godot --headless --path . --script res://tests/test_npc_social_integration_v246.gd
const SOCIAL = preload("res://scripts/npcs/NPCSocialEncounters.gd")
const ACTOR = preload("res://scripts/npcs/NPCController.gd")

class FakeManager extends Node:
	var validations := 0
	func is_managed_actor(_actor: Node) -> bool:
		validations += 1
		return true
	func routine_info(_id: String) -> Dictionary:
		return {"map": "village", "point": "town_square", "activity": "leisure", "agenda": "base", "status": "no destino"}

class FakeActor extends Node2D:
	var npc_id := "cece"
	var map_id := "village"
	var paused_social := false
	var player_dialogue := false
	var reject_pause := false
	var line := ""
	func navigation_foot_position() -> Vector2: return global_position
	func is_interaction_suspended() -> bool: return player_dialogue
	func is_social_paused() -> bool: return paused_social
	func is_walking() -> bool: return false
	func social_line_clear(_other: Vector2) -> bool: return true
	func begin_social_pause(_other: Vector2) -> bool:
		if reject_pause or player_dialogue or paused_social: return false
		paused_social = true
		return true
	func end_social_pause() -> void:
		paused_social = false
		line = ""
	func show_social_line(message: String) -> void: line = message
	func hide_social_line() -> void: line = ""

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var manager := FakeManager.new()
	root.add_child(manager)
	var a := FakeActor.new()
	var b := FakeActor.new()
	b.npc_id = "julia"
	b.position = Vector2(55, 0)
	manager.add_child(a)
	manager.add_child(b)
	var members: Array[Node2D] = [a, b]
	var social := SOCIAL.new()
	social.setup(manager)
	var ctx := {"minute": 1050, "absolute_day": 1, "season": "Primavera", "weather": "Ensolarado"}
	var lines := ["Oi!", "Olá!"]
	assert(social._start(members, "village", lines, 1.0, ""))
	assert(is_equal_approx(float(social.session_info("cece")["remaining"]), 2.0))
	social.step(1.1, "village", ctx, true)
	assert(social.session_info("cece")["speaker"] == "julia" and b.line == "Olá!")
	social.step(1.0, "village", ctx, true)
	assert(not a.paused_social and not b.paused_social)
	assert(social.diagnostics("cece")["completed"] == 1)
	assert(social.diagnostics("cece")["last"] == "Concluída")
	assert(float(social.diagnostics("cece")["cooldown"]) > 0.0)
	assert(social._start(members, "village", lines, 1.0, ""))
	social.stop_for("julia", "Novo compromisso da rotina")
	assert(social.diagnostics("cece")["last"] == "Novo compromisso da rotina")
	assert(not a.paused_social and not b.paused_social and a.line.is_empty() and b.line.is_empty())
	assert(social._start(members, "village", lines, 1.0, ""))
	social.step(0.1, "tavern", ctx, true)
	assert(social.diagnostics("julia")["last"] == "Troca de mapa")
	assert(social._start(members, "village", lines, 1.0, ""))
	social.step(0.1, "village", ctx, false)
	assert(not social.contains("cece") and not b.paused_social)
	assert(social.diagnostics("cece")["interrupted"] == 3)
	# Falha parcial deve liberar o primeiro participante, sem registrar encontro.
	b.reject_pause = true
	assert(not social._start(members, "village", lines, 1.0, ""))
	assert(not a.paused_social and social.diagnostics("cece")["interrupted"] == 3)
	social.reset()
	assert(social.diagnostics("cece")["completed"] == 0 and social.diagnostics("cece")["interrupted"] == 0)
	assert(float(social.diagnostics("cece")["cooldown"]) == 0.0)
	# Teste do filtro: só um ator registrado; nenhum encontro pode ser iniciado.
	a.add_to_group("npc_walk_actors")
	social.step(0.7, "village", ctx, true)
	assert(not social.contains("cece"))
	a.remove_from_group("npc_walk_actors")
	# A direção de viagem não muda ao encarar temporariamente outro NPC.
	var actor := ACTOR.new()
	actor.preview_only = true
	actor.npc_id = "cece"
	actor.show_debug_marker = true
	manager.add_child(actor)
	await process_frame
	actor.set_facing("down")
	assert(actor.begin_social_pause(actor.navigation_foot_position() + Vector2(60, 0)))
	assert(actor.travel_facing() == "down")
	actor.end_social_pause()
	assert(actor.travel_facing() == "down")
	manager.free()
	print("V2.4.6: ciclo social, diagnósticos, cancelamento, prioridade e direção de viagem OK")
	quit()
