extends SceneTree
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const TOPICS = preload("res://scripts/npcs/NPCPlayerTopics.gd")
const DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const SELECTOR = preload("res://scripts/npcs/NPCPlayerDialogueSelector.gd")
const FRIENDSHIP = preload("res://scripts/npcs/NPCFriendship.gd")
const PANEL = preload("res://scripts/npcs/NPCDialoguePanel.gd")
const CTX := {"absolute_day": 1, "minute": 600, "season": "Primavera", "weather": "Ensolarado"}

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	assert(TOPICS.validate().is_empty())
	assert(DIALOGUES.validate().is_empty())
	for id in TOPICS.PROFILES:
		var r := DB.initial_state(id)
		assert(DIALOGUES.topics(id, r).is_empty())
		r["met"] = true
		for points in [0, 499, 500, 999, 1000, 1499, 1500, 2500]:
			r["friendship"] = points
			var available := DIALOGUES.topics(id, r)
			assert(available.size() == 4 + int(points >= 500) + int(points >= 1000) + int(points >= 1500))
			assert(("family" in available) == (points >= 500))
			assert(("dreams" in available) == (points >= 1000))
			assert(("personal" in available) == (points >= 1500))
			assert(DIALOGUES.select_topic(id, r, CTX, "relationship").is_empty())
			for topic in available:
				r.erase("last_dialogue_id")
				r.erase("dialogue_history")
				var first := DIALOGUES.select_topic(id, r, CTX, topic)
				assert(not first.is_empty() and first["lines"].size() == first["expressions"].size())
				r["dialogue_history"] = SELECTOR.remember(r, first["id"])
				var second := DIALOGUES.select_topic(id, r, CTX, topic)
				assert(first["id"] != second["id"] and first["lines"] != second["lines"])
		for status in ["dating", "engaged", "married"]:
			r["romance_status"] = status
			var entry := DIALOGUES.select_topic(id, r, CTX, "relationship")
			if bool(DB.info(id).get("romanceable", false)):
				assert(str(entry["id"]).contains("relationship_" + status + "_"))
			else: assert(entry.is_empty())
			r["romance_status"] = "single"
		r["activity"] = "work"
		var busy := DIALOGUES.select_topic(id, r, CTX, "personal")
		assert(busy["reaction"] == "busy" and FRIENDSHIP.dialogue_points(busy) == 0)
	# Commit real com save temporário: rejeita falsificação e preserva limite diário.
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_topics_v255_test"}
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(false)
	assert(NPCManager.mark_met("cece"))
	var record := NPCManager.state("cece")
	var selected := DIALOGUES.select_topic("cece", record, CTX, "hobby")
	assert(not NPCManager.complete_dialogue("cece", "player_topic_relationship:cece_relationship_dating_0", 1, CTX))
	assert(not NPCManager.complete_dialogue("cece", selected["id"], 1))
	assert(NPCManager.complete_dialogue("cece", selected["id"], 1, CTX))
	assert(NPCManager.state("cece")["friendship"] == 30)
	var next := DIALOGUES.select_topic("cece", NPCManager.state("cece"), CTX, "hobby")
	assert(next["id"] != selected["id"])
	assert(NPCManager.complete_dialogue("cece", next["id"], 1, CTX))
	assert(NPCManager.state("cece")["friendship"] == 30)
	# Testa o submenu real e o retorno, sem modificar a interface legada de teste.
	var panel := PANEL.new()
	root.add_child(panel)
	assert(panel.open_dialogue("cece", CTX))
	panel.call("_topic_pressed")
	assert(panel.get("_topic_picker_open"))
	assert(not panel.get("_conversation_button").visible)
	assert(panel.get("_topic_choices")[0].visible)
	assert(not panel.get("_topic_choices")[4].visible)
	panel.call("_close_topic_picker")
	assert(panel.get("_conversation_button").visible)
	panel.call("_topic_pressed")
	panel.call("_choose_topic", 1)
	assert(not panel.get("_menu_open"))
	assert(panel.get("_entry")["topic"] == "hobby")
	panel.close(false)
	await create_timer(0.25).timeout
	assert(NPCManager.state("cece")["last_dialogue_id"] == next["id"])
	# Testa o menu flutuante com ator mínimo (sem movimentação).
	var prior_style: Variant = Settings.values.get("npc_interaction_style", 0)
	Settings.values["npc_interaction_style"] = 0
	var actor := Node2D.new()
	root.add_child(actor)
	panel = PANEL.new()
	root.add_child(panel)
	assert(panel.open_dialogue("cece", CTX, null, Callable(), actor))
	assert(panel.get("_floating_mode"))
	panel.call("_topic_pressed")
	var first_button: Button = panel.get("_topic_choices")[0]
	var mirror: Button = panel.get("_floating_buttons")[first_button]
	assert(mirror.visible)
	mirror.pressed.emit()
	assert(panel.get("_entry")["topic"] == "farm")
	assert(not panel.get("_menu_open"))
	panel.close(false)
	await create_timer(0.25).timeout
	actor.queue_free()
	Settings.values["npc_interaction_style"] = prior_style
	Saves.current = before
	Saves.world_changed.emit()
	print("NPC V2.5.5: OK")
	quit()
