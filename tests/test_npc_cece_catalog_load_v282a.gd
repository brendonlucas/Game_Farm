extends SceneTree
## Teste independente do catálogo; não exige os autoloads da infraestrutura.
## Executar: godot --headless --path . --script res://tests/test_npc_cece_catalog_load_v282a.gd
const CATALOG = preload("res://scripts/npcs/events/NPCEventCatalog.gd")

func _initialize() -> void:
	var events: Array = CATALOG.events_for("cece", [])
	assert(events.size() == 4)
	assert(events[0]["id"] == "cece_flowers_store_2")
	assert(events[1]["id"] == "cece_small_dream_4")
	assert(events[1]["requires"] == ["cece_flowers_store_2"])
	assert(CATALOG.events_for("julia", []).is_empty())
	print("NPC Cece V2.8.2A: catálogo carregado corretamente")
	quit()
