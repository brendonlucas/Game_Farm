extends SceneTree
## Executar com Godot 4: godot --headless --path . --script res://tests/test_npc_dialogue_integration_v257.gd
const PANEL = preload("res://scripts/npcs/NPCDialoguePanel.gd")
const DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const CTX := {"absolute_day": 1, "minute": 600, "season": "Primavera", "weather": "Ensolarado"}

class TestActor extends Node2D:
	func interaction_map_id() -> String:
		return "village_blacksmith"

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	assert(DIALOGUES.validate().is_empty())
	var original: Dictionary = Saves.current.duplicate(true)
	var prior_schedules: bool = NPCManager.schedules_enabled
	Saves.current = {"id": "npc_dialogue_v257_test"}
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(false)
	assert(NPCManager.mark_met("luna"))
	var initial := NPCManager.state("luna")
	var entry := DIALOGUES.select("luna", initial, CTX)
	assert(not NPCManager.complete_dialogue("luna", str(entry["id"]), 1))
	assert(not NPCManager.complete_dialogue("luna", "fake_id", 1, CTX))
	assert(NPCManager.state("luna") == initial)
	var actor := TestActor.new()
	root.add_child(actor)
	var panel := PANEL.new()
	root.add_child(panel)
	assert(not panel.open_dialogue("luna", {}))
	assert(panel.open_dialogue("luna", CTX, null, Callable(), actor))
	assert(panel.get("_context")["dialogue_map"] == "blacksmith")
	panel._topic_pressed()
	assert(panel.get("_topic_picker_open"))
	panel.advance()
	assert(panel.get("_topic_picker_open"))
	panel.close(true) # fechar antes de ler não pode registrar fala
	await create_timer(0.25).timeout
	assert(NPCManager.state("luna") == initial)
	panel = PANEL.new()
	root.add_child(panel)
	assert(panel.open_dialogue("luna", CTX, null, Callable(), actor))
	panel._topic_pressed()
	panel._choose_topic(1) # Passatempos
	var selected: Dictionary = panel.get("_entry")
	var text_label: RichTextLabel = panel.get("_line")
	text_label.visible_characters = text_label.text.length()
	panel.advance()
	await create_timer(0.25).timeout
	var after := NPCManager.state("luna")
	assert(after.get("last_dialogue_id", "") == selected["id"])
	assert(after.get("friendship_dialogue_day", -1) == 1)
	actor.free()
	Saves.current = original
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(prior_schedules)
	print("OK: contexto, submenu, conclusão e histórico")
	quit()
