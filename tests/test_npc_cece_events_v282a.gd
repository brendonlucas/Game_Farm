extends SceneTree
## Executar na raiz do projeto com a infraestrutura A/B instalada:
## godot --headless --path . --script res://tests/test_npc_cece_events_v282a.gd
const EVENTS = preload("res://scripts/npcs/NPCRelationshipEvents.gd")
const CATALOG = preload("res://scripts/npcs/events/NPCEventCatalog.gd")

func _initialize() -> void:
	_run.call_deferred()

func _dialogue_ctx(map_id: String = "general_store", day: int = 2) -> Dictionary:
	return {"absolute_day": day, "minute": 660, "season": "Primavera", "weather": "Ensolarado", "player_map": map_id, "npc_point": "cece_work"}

func _location_ctx(day: int = 5) -> Dictionary:
	return {"absolute_day": day, "minute": 900, "season": "Primavera", "weather": "Ensolarado", "player_map": "lake", "npc_point": "cece_flowers"}

func _run() -> void:
	var definition := {"events": CATALOG.events_for("cece", [])}
	assert(definition["events"].size() == 4)
	assert(EVENTS.validate(definition).is_empty())
	var record := {"met": true, "friendship": 500, "map": "general_store", "point": "cece_work", "romance_status": "single", "relationship_events": {}}
	assert(EVENTS.event_by_id(definition, record, _dialogue_ctx(), "cece_flowers_store_2")["id"] == "cece_flowers_store_2")
	assert(EVENTS.event_by_id(definition, record, _dialogue_ctx(), "cece_small_dream_4").is_empty())
	assert(EVENTS.event_by_id(definition, record, _dialogue_ctx("village"), "cece_flowers_store_2").is_empty())
	var updated: Dictionary = EVENTS.apply(definition, record, _dialogue_ctx(), "cece_flowers_store_2", "encourage_beauty")
	assert(updated["friendship"] == 525)
	assert(updated["relationship_events"]["cece_flowers_store_2"] == {"choice": "encourage_beauty", "day": 2})
	var four_hearts := updated.duplicate(true)
	four_hearts["friendship"] = 1000
	assert(EVENTS.event_by_id(definition, four_hearts, _dialogue_ctx("village"), "cece_small_dream_4")["id"] == "cece_small_dream_4")
	assert(EVENTS.event_by_id(definition, four_hearts, _location_ctx(), "cece_small_dream_4").is_empty())
	assert(EVENTS.apply(definition, four_hearts, _dialogue_ctx("village"), "cece_small_dream_4", "start_her_way")["friendship"] == 1035)
	assert(EVENTS.apply(definition, four_hearts, _dialogue_ctx("village"), "cece_flowers_store_2", "focus_work").is_empty())
	print("NPC Cece V2.8.2A: eventos de 2 e 4 corações OK")
	quit()
