extends SceneTree
## Executar com Godot 4.8: godot --headless --path . --script res://tests/test_npc_event_director_v281b.gd
const DIRECTOR = preload("res://scripts/npcs/events/NPCEventDirector.gd")
const EVENTS = preload("res://scripts/npcs/NPCRelationshipEvents.gd")

class MockActor extends Node2D:
	var npc_id := "cece"
	var controlled := false
	var direction := "down"
	func begin_event_control() -> bool:
		if controlled: return false
		controlled = true
		return true
	func end_event_control() -> void:
		controlled = false
	func set_facing(value: String) -> void:
		direction = value
	func navigation_foot_position() -> Vector2:
		return global_position
	func event_walk_to_point(_point: String) -> bool:
		return false

class MockMaps extends Node:
	func current_map_id() -> String:
		return "village"
	func npc_scene_map_id(_actor: Node2D) -> String:
		return "village"

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original := Saves.current.duplicate(true)
	Saves.current = {"id": "test_scene_v281b", "name": "teste", "farm": "dummy"}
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
	actor.position = Vector2(100, 20)
	var director := DIRECTOR.new()
	maps.add_child(director)
	director.setup(maps, player, camera)
	var event := {"id": "test_scene", "title": "Cena de teste", "hearts": 2, "lines": ["Olá!"], "intro_steps": [{"type": "face", "direction": "right"}, {"type": "camera_focus", "zoom": 1.1, "duration": 0.0}, {"type": "camera_reset", "duration": 0.0}], "outro_steps": [{"type": "wait", "seconds": 0.01}], "choices": [{"id": "a", "text": "Tudo bem", "lines": ["Obrigado"], "delta": 0}]}
	assert(EVENTS.validate({"events": [event]}).is_empty())
	assert(director.begin("cece", "test_scene", actor))
	assert(actor.controlled)
	assert(not director.begin("cece", "test_scene", actor))
	assert(get_first_node_in_group("npc_event_active") == director)
	assert(Saves.save_current() == ERR_BUSY)
	assert(await director.play_intro(event))
	assert(actor.direction == "right")
	assert(camera.offset == Vector2.ZERO)
	assert(await director.play_outro(event, event["choices"][0]))
	director.end_scene(true, "completed")
	assert(not actor.controlled)
	assert(get_first_node_in_group("npc_event_active") == null)
	assert(not director.active())
	assert(director.begin("cece", "test_scene", actor))
	Saves.current = {"id": "other_scene_test"}
	Saves.world_changed.emit()
	assert(not director.active())
	assert(not actor.controlled)
	maps.queue_free()
	await process_frame
	Saves.current = original
	Saves.world_changed.emit()
	print("NPC V2.8.1B: OK")
	quit()
