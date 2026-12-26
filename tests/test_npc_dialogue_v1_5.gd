extends SceneTree
const DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const PANEL = preload("res://scripts/npcs/NPCDialoguePanel.gd")
const INTERACTION = preload("res://scripts/npcs/NPCDialogueInteraction.gd")
const DEMO = preload("res://scenes/tests/npc_dialogue_demo.tscn")

func _initialize() -> void:
	_run.call_deferred()

func _ctx(minute: int = 600, day: int = 1, season: String = "Primavera", weather: String = "Ensolarado") -> Dictionary:
	return {"minute": minute, "absolute_day": day, "season": season, "weather": weather}

func _run() -> void:
	assert(DIALOGUES.validate().is_empty())
	var id := "test_merchant"
	var record := DB.initial_state(id)
	assert(DIALOGUES.select(id, record, _ctx())["id"] == "merchant_intro")
	record["met"] = true
	assert(DIALOGUES.select(id, record, _ctx())["id"] == "merchant_default")
	assert(DIALOGUES.select(id, record, _ctx(600, 7))["id"] == "merchant_sunday")
	assert(DIALOGUES.select(id, record, _ctx(1080))["id"] == "merchant_evening")
	assert(DIALOGUES.select(id, record, _ctx(600, 85, "Inverno", "Tempestade"))["id"] == "merchant_storm")
	assert(DIALOGUES.select(id, record, _ctx(600, 85, "Inverno"))["id"] == "merchant_winter")
	record["activity"] = "work"
	assert(DIALOGUES.select(id, record, _ctx())["id"] == "merchant_work")
	record["friendship"] = 250
	assert(DIALOGUES.select(id, record, _ctx())["id"] == "merchant_friend")
	record["friendship"] = 0
	record["activity"] = "home"
	record["last_dialogue_day"] = 1
	assert(DIALOGUES.select(id, record, _ctx())["id"] == "merchant_repeat")
	assert(DIALOGUES.select(id, record, _ctx(600, 2))["id"] == "merchant_default")
	assert(DIALOGUES.select(id, record, {})["id"] == "merchant_default")
	assert(DIALOGUES.select("unknown", record, _ctx()).is_empty())
	var resident := DB.initial_state("test_resident")
	resident["met"] = true
	assert(DIALOGUES.select("test_resident", resident, _ctx(600, 85, "Inverno", "Neve"))["id"] == "resident_snow")
	assert(INTERACTION.logical_map("village_general_store") == "general_store")
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_dialogue_test"}
	Saves.world_changed.emit()
	var demo := DEMO.instantiate()
	demo.set("manual_test", true)
	root.add_child(demo)
	await process_frame
	await physics_frame
	var player := demo.get_node("Player") as CharacterBody2D
	var actor := demo.get_node("Actors/Merchant") as Node2D
	assert(INTERACTION.nearest(player, player.global_position, "village") == null)
	player.global_position = actor.global_position + Vector2(25, 0)
	await physics_frame
	assert(INTERACTION.nearest(player, player.global_position, "village") == actor)
	assert(INTERACTION.nearest(player, player.global_position, "farm") == null)
	var original_position := actor.global_position
	actor.global_position = Vector2(512, 219)
	player.global_position = Vector2(460, 219)
	await physics_frame
	await process_frame
	assert(INTERACTION.nearest(player, player.global_position, "village") == null)
	actor.global_position = original_position
	var panel := PANEL.new()
	root.add_child(panel)
	assert(panel.open_dialogue(id, _ctx()))
	assert(paused)
	panel.advance() # revelar primeira fala
	panel.close(false)
	assert(not paused and not NPCManager.state(id)["met"])
	await process_frame
	panel = PANEL.new()
	root.add_child(panel)
	assert(panel.open_dialogue(id, _ctx()))
	for i in range(4): panel.advance()
	assert(not paused)
	var result := NPCManager.state(id)
	assert(result["met"] and result["friendship"] == 0)
	assert(result["last_dialogue_id"] == "merchant_intro" and result["last_dialogue_day"] == 1)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.current = saved
	Saves.world_changed.emit()
	assert(NPCManager.state(id)["last_dialogue_id"] == "merchant_intro")
	panel = PANEL.new()
	root.add_child(panel)
	assert(panel.open_dialogue(id, _ctx()))
	panel.free()
	assert(not paused)
	demo.free()
	Saves.current = before
	Saves.world_changed.emit()
	print("NPCs V1.5: OK")
	quit()
