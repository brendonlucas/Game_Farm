extends SceneTree
## Complemento de regressão (A+B; C é opcional):
## godot --headless --path . --script res://tests/test_npc_event_integration_v281d.gd
const EVENTS = preload("res://scripts/npcs/NPCRelationshipEvents.gd")
const SESSION = preload("res://scripts/npcs/events/NPCEventSession.gd")
const DIRECTOR = preload("res://scripts/npcs/events/NPCEventDirector.gd")

class MockActor extends Node2D:
	var npc_id := "cece"
	var controlled := false
	var facing := "down"
	func begin_event_control() -> bool:
		if controlled: return false
		controlled = true
		return true
	func end_event_control() -> void:
		controlled = false
	func set_facing(direction: String) -> void:
		facing = direction
	func navigation_foot_position() -> Vector2:
		return global_position
	func event_walk_to_point(_point: String) -> bool:
		return false

class MockMaps extends Node:
	func current_map_id() -> String:
		return "lake"
	func npc_scene_map_id(_actor: Node2D) -> String:
		return "lake"

func _initialize() -> void:
	_run.call_deferred()

func _ctx(day: int = 4) -> Dictionary:
	return {"absolute_day": day, "minute": 660, "season": "Primavera", "weather": "Ensolarado", "player_map": "lake"}

func _run() -> void:
	var regular := {"id": "v281d_regular", "title": "Controle", "hearts": 2, "lines": ["Olá"], "choices": [{"id": "agree", "text": "Tudo bem", "lines": ["Obrigado"], "delta": 10}]}
	var sequel := {"id": "v281d_followup", "title": "Sequência", "hearts": 4, "requires": ["v281d_regular"], "lines": ["Oi"], "choices": [{"id": "agree", "text": "Sim", "lines": ["Certo"], "delta": 0}]}
	var secret := {"id": "v281d_story", "title": "História", "hearts": 4, "trigger": "story", "requires_story_flags": ["chapter_1"], "lines": ["Mistério"], "choices": [{"id": "agree", "text": "Sim", "lines": ["Certo"], "delta": 0}]}
	var romantic := {"id": "v281d_romance", "title": "Romance", "hearts": 12, "romance": "engaged", "lines": ["Olá"], "choices": [{"id": "agree", "text": "Oi", "lines": ["Olá"], "delta": 0}]}
	var definition := {"events": [regular, sequel, secret, romantic]}
	assert(EVENTS.validate(definition).is_empty())
	var record := {"met": true, "friendship": 2000, "map": "lake", "point": "lake_lilies", "romance_status": "single", "relationship_events": {}}
	assert(EVENTS.eligible(definition, record, _ctx()).size() == 1)
	assert(EVENTS.event_by_id(definition, record, _ctx(), "v281d_followup").is_empty())
	assert(EVENTS.event_by_id(definition, record, _ctx(), "v281d_story", "story").is_empty())
	var flags_ctx := _ctx()
	flags_ctx["story_flags"] = {"chapter_1": true}
	assert(EVENTS.event_by_id(definition, record, flags_ctx, "v281d_story", "story")["id"] == "v281d_story")
	assert(EVENTS.event_by_id(definition, record, _ctx(), "v281d_romance").is_empty())
	var updated: Dictionary = EVENTS.apply(definition, record, _ctx(), "v281d_regular", "agree")
	assert(updated["friendship"] == 2010)
	assert(updated["relationship_events"]["v281d_regular"] == {"choice": "agree", "day": 4})
	assert(EVENTS.event_by_id(definition, updated, _ctx(), "v281d_followup")["id"] == "v281d_followup")
	assert(EVENTS.apply(definition, updated, _ctx(), "v281d_regular", "agree").is_empty())
	assert(record["relationship_events"].is_empty())
	var engaged := record.duplicate(true)
	engaged["friendship"] = 3250
	engaged["romance_status"] = "engaged"
	assert(EVENTS.event_by_id(definition, engaged, _ctx(), "v281d_romance")["id"] == "v281d_romance")
	var session := SESSION.new()
	assert(session.begin("w1", "cece", "v281d_regular", _ctx()))
	assert(not session.begin("w1", "cece", "v281d_followup", _ctx()))
	assert(not session.matches("w1", "cece", "v281d_regular", _ctx(5)))
	assert(session.matches("w1", "cece", "v281d_regular", _ctx()))
	assert(session.cancel("w1", "cece", "v281d_regular"))
	assert(not session.active())
	var old := Saves.current.duplicate(true)
	Saves.current = {"id": "v281d_test_world"}
	Saves.world_changed.emit()
	var maps := MockMaps.new()
	get_root().add_child(maps)
	var player := CharacterBody2D.new()
	maps.add_child(player)
	var camera := Camera2D.new()
	player.add_child(camera)
	var actor := MockActor.new()
	maps.add_child(actor)
	actor.add_to_group("npc_walk_actors")
	var director := DIRECTOR.new()
	maps.add_child(director)
	director.setup(maps, player, camera)
	assert(director.begin("cece", "v281d_regular", actor))
	assert(not director.begin("cece", "v281d_regular", actor))
	assert(actor.controlled)
	assert(Saves.save_current() == ERR_BUSY)
	assert(await director.play_steps([{"type": "face", "direction": "left"}, {"type": "camera_focus", "zoom": 1.2, "duration": 0.0}, {"type": "camera_reset", "duration": 0.0}]))
	assert(actor.facing == "left")
	assert(camera.offset == Vector2.ZERO and camera.zoom == Vector2.ONE)
	director.end_scene(true, "completed")
	assert(not director.active() and not actor.controlled)
	assert(director.begin("cece", "v281d_regular", actor))
	Saves.current = {"id": "v281d_second_world"}
	Saves.world_changed.emit()
	assert(not director.active() and not actor.controlled)
	maps.queue_free()
	await process_frame
	Saves.current = old
	Saves.world_changed.emit()
	print("NPC V2.8.1D: testes de regressão OK")
	quit()
