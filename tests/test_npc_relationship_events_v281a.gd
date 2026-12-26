extends SceneTree
## Executar após instalar patch: godot --headless --path . --script res://tests/test_npc_relationship_events_v281a.gd
const EVENTS = preload("res://scripts/npcs/NPCRelationshipEvents.gd")
const SESSION = preload("res://scripts/npcs/events/NPCEventSession.gd")
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const R := "test_resident"

func _initialize() -> void:
	_run.call_deferred()

func ctx(day: int = 2) -> Dictionary:
	return {"absolute_day": day, "minute": 600, "season": "Primavera", "weather": "Ensolarado"}

func _run() -> void:
	var before := Saves.current.duplicate(true)
	var record := {"met": true, "friendship": 2000, "map": "village", "point": "town_square", "romance_status": "single", "relationship_events": {}}
	var events := [
		{"id": "first", "title": "Primeiro", "hearts": 2, "lines": ["Oi"], "choices": [{"id": "ok", "text": "Sim", "delta": 10, "lines": ["Tudo bem"]}, {"id": "no", "text": "Não", "delta": 0, "lines": ["Entendi"]}]},
		{"id": "second", "title": "Segundo", "hearts": 4, "lines": ["Olá"], "choices": [{"id": "ok", "text": "Sim", "delta": 15, "lines": ["Tudo bem"]}, {"id": "no", "text": "Não", "delta": 0, "lines": ["Entendi"]}]},
		{"id": "story", "title": "História", "hearts": 4, "trigger": "story", "requires_story_flags": ["chapter_one"], "lines": ["Uma pista"], "choices": [{"id": "ok", "text": "Sim", "delta": 10, "lines": ["Certo"]}, {"id": "no", "text": "Não", "delta": 0, "lines": ["Entendi"]}]},
		{"id": "location", "title": "Local", "hearts": 2, "trigger": "location", "maps": ["lake"], "lines": ["Lago"], "choices": [{"id": "ok", "text": "Sim", "delta": 10, "lines": ["Certo"]}, {"id": "no", "text": "Não", "delta": 0, "lines": ["Entendi"]}]}
	]
	var definition := {"events": events}
	assert(EVENTS.validate(definition).is_empty())
	assert(EVENTS.eligible(definition, record, ctx()).size() == 2)
	assert(EVENTS.offer(definition, record, ctx())["id"] == "first")
	assert(EVENTS.event_by_id(definition, record, ctx(), "second")["id"] == "second")
	# O segundo pode ser concluído mesmo que o primeiro esteja disponível.
	var updated: Dictionary = EVENTS.apply(definition, record, ctx(), "second", "ok")
	assert(updated["friendship"] == 2015)
	assert(updated["relationship_events"]["second"] == {"choice": "ok", "day": 2})
	assert(record["relationship_events"].is_empty())
	assert(EVENTS.apply(definition, updated, ctx(), "second", "ok").is_empty())
	assert(EVENTS.event_by_id(definition, record, ctx(), "story", "story").is_empty())
	var story_ctx := ctx()
	story_ctx["story_flags"] = {"chapter_one": true}
	assert(EVENTS.event_by_id(definition, record, story_ctx, "story", "story")["id"] == "story")
	assert(EVENTS.event_by_id(definition, record, story_ctx, "story").is_empty())
	assert(EVENTS.event_by_id(definition, record, ctx(), "location", "location").is_empty())
	var lake_ctx := ctx()
	lake_ctx["player_map"] = "lake"
	assert(EVENTS.event_by_id(definition, record, lake_ctx, "location", "location")["id"] == "location")
	var session := SESSION.new()
	assert(session.begin("world_1", R, "second", ctx()))
	assert(not session.begin("world_1", R, "first", ctx()))
	assert(not session.matches("world_1", R, "first", ctx()))
	assert(session.matches("world_1", R, "second", ctx()))
	assert(not session.cancel("world_2", R, "second"))
	assert(session.active())
	assert(session.cancel("world_1", R, "second"))
	assert(not session.active())
	assert(DB.validate().is_empty())
	# Integração com o gerenciador e com o mesmo formato de save legado.
	Saves.current = {"id": "npc_event_v281a"}
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(false)
	assert(NPCManager.debug_adjust_friendship(R, 2000))
	assert(NPCManager.relationship_event_offer(R, ctx())["id"] == "resident_quiet")
	var started := NPCManager.begin_relationship_event(R, ctx(), "resident_quiet")
	assert(started["id"] == "resident_quiet")
	assert(NPCManager.begin_relationship_event(R, ctx(), "resident_quiet").is_empty())
	assert(not NPCManager.finish_relationship_event(R, ctx(), "resident_quiet", "invalid"))
	assert(NPCManager.relationship_event_session().is_empty())
	assert(not NPCManager.state(R).get("relationship_events", {}).has("resident_quiet"))
	started = NPCManager.begin_relationship_event(R, ctx(), "resident_quiet")
	assert(not started.is_empty())
	assert(NPCManager.finish_relationship_event(R, ctx(), "resident_quiet", "listen"))
	assert(NPCManager.state(R)["relationship_events"]["resident_quiet"]["day"] == 2)
	assert(not NPCManager.complete_relationship_event(R, ctx(), "resident_quiet", "listen"))
	assert(NPCManager.relationship_event_session().is_empty())
	assert(NPCManager.begin_relationship_event(R, ctx(), "resident_quiet").is_empty())
	# Evento não pode atravessar mundos nem gravar sua reserva dentro de Saves.current.
	assert(NPCManager.debug_adjust_friendship(R, 0))
	assert(NPCManager.begin_relationship_event(R, ctx(), "resident_future").is_empty())
	# Um evento elegível não concluído deixa apenas reserva transitória.
	assert(NPCManager.reset_test(R))
	assert(NPCManager.debug_adjust_friendship(R, 2000))
	assert(not NPCManager.begin_relationship_event(R, ctx(), "resident_quiet").is_empty())
	assert(not Saves.current.has("npc_event_session"))
	Saves.current = {"id": "other_world"}
	Saves.world_changed.emit()
	assert(NPCManager.relationship_event_session().is_empty())
	assert(not NPCManager.cancel_relationship_event(R, "resident_quiet", "npc_event_v281a"))
	Saves.current = before
	Saves.world_changed.emit()
	print("NPCs V2.8.1A: OK")
	quit()
