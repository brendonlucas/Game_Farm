extends SceneTree
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const PERSONALITY = preload("res://scripts/npcs/NPCPersonality.gd")
const DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const PANEL = preload("res://scripts/npcs/NPCDialoguePanel.gd")
const MERCHANT := "test_merchant"
const RESIDENT := "test_resident"
const CTX := {"minute": 600, "absolute_day": 1, "season": "Primavera", "weather": "Ensolarado"}

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	assert(DB.validate().is_empty())
	assert(DIALOGUES.validate().is_empty())
	var merchant := DB.initial_state(MERCHANT)
	var resident := DB.initial_state(RESIDENT)
	assert(DIALOGUES.topics(MERCHANT, merchant).is_empty())
	assert(DIALOGUES.select_topic(MERCHANT, merchant, CTX, "farm").is_empty())
	merchant["met"] = true
	resident["met"] = true
	assert(DIALOGUES.topics(MERCHANT, merchant).size() == 5)
	assert(DIALOGUES.topics(RESIDENT, resident).size() == 5)
	assert(DIALOGUES.select_topic(MERCHANT, merchant, CTX, "farm")["affinity"] == 2)
	assert(DIALOGUES.select_topic(RESIDENT, resident, CTX, "farm")["affinity"] == 1)
	assert(DIALOGUES.select_topic(RESIDENT, resident, CTX, "nature")["reaction"] == "positive")
	assert(DIALOGUES.select_topic(RESIDENT, resident, CTX, "trade")["reaction"] == "neutral")
	assert(DIALOGUES.select_topic(RESIDENT, resident, CTX, "gossip")["reaction"] == "negative")
	assert(DIALOGUES.select_topic(RESIDENT, resident, CTX, "personal")["reaction"] == "reserved")
	assert(DIALOGUES.select_topic(MERCHANT, merchant, CTX, "personal")["reaction"] == "positive")
	resident["friendship"] = 250
	assert(DIALOGUES.select_topic(RESIDENT, resident, CTX, "personal")["reaction"] == "close")
	resident["last_dialogue_day"] = 1
	assert(DIALOGUES.select_topic(RESIDENT, resident, CTX, "nature")["reaction"] == "brief")
	assert(DIALOGUES.select_topic(MERCHANT, merchant, CTX, "nature")["reaction"] == "positive")
	merchant["activity"] = "work"
	merchant["last_dialogue_day"] = 1
	assert(DIALOGUES.select_topic(MERCHANT, merchant, CTX, "nature")["reaction"] == "busy")
	assert(DIALOGUES.select_topic(MERCHANT, merchant, CTX, "trade")["reaction"] == "positive")
	assert(DIALOGUES.select_topic(MERCHANT, merchant, CTX, "gossip")["reaction"] == "negative")
	assert(DIALOGUES.select_topic(MERCHANT, merchant, CTX, "unknown").is_empty())
	assert(DIALOGUES.select_topic("unknown", merchant, CTX, "farm").is_empty())
	assert(PERSONALITY.validate({}).is_empty())
	var broken := DB.info(MERCHANT)
	broken["personality_profile"]["traits"]["patience"] = 101
	assert(not PERSONALITY.validate(broken).is_empty())
	var copy := DIALOGUES.select_topic(MERCHANT, merchant, CTX, "trade")
	copy["lines"].clear()
	assert(not DIALOGUES.select_topic(MERCHANT, merchant, CTX, "trade")["lines"].is_empty())
	# Conversa padrão V1.5 continua intacta.
	assert(DIALOGUES.select(MERCHANT, DB.initial_state(MERCHANT), CTX)["id"] == "merchant_intro")
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_personality_test"}
	Saves.world_changed.emit()
	var panel := PANEL.new()
	root.add_child(panel)
	assert(panel.open_dialogue(MERCHANT, CTX))
	panel.cycle_topic()
	assert(panel.get("_entry")["id"] == "merchant_intro")
	panel.close(false)
	assert(not paused and not NPCManager.state(MERCHANT)["met"])
	await process_frame
	assert(NPCManager.mark_met(MERCHANT))
	panel = PANEL.new()
	root.add_child(panel)
	assert(panel.open_dialogue(MERCHANT, CTX))
	panel.cycle_topic()
	assert(panel.get("_entry")["topic"] == "farm")
	panel.close(false)
	assert(not paused and not NPCManager.state(MERCHANT).has("last_dialogue_id"))
	await process_frame
	panel = PANEL.new()
	root.add_child(panel)
	assert(panel.open_dialogue(MERCHANT, CTX))
	panel.cycle_topic()
	panel.advance()
	panel.cycle_topic() # bloqueado após o primeiro avanço
	assert(panel.get("_entry")["topic"] == "farm")
	for i in range(3): panel.advance()
	assert(not paused)
	var saved := NPCManager.state(MERCHANT)
	assert(saved["last_dialogue_id"] == "personality_topic_farm")
	assert(saved["friendship"] == 30 and saved["last_dialogue_day"] == 1)
	Saves.current = before
	Saves.world_changed.emit()
	print("NPCs V1.7: OK")
	quit()
