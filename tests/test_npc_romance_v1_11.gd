extends SceneTree
const ROMANCE = preload("res://scripts/npcs/NPCRomance.gd")
const FRIENDSHIP = preload("res://scripts/npcs/NPCFriendship.gd")
const DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const GIFTS = preload("res://scripts/npcs/NPCGifts.gd")
const PANEL = preload("res://scripts/npcs/NPCDialoguePanel.gd")
const M := "test_merchant"
const R := "test_resident"

func _initialize() -> void:
	_run.call_deferred()

func ctx(day: int) -> Dictionary:
	return {"minute": 600, "absolute_day": day, "season": "Primavera", "weather": "Ensolarado"}

func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_romance_test"}
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(false)
	assert(not ROMANCE.dating(NPCManager.state(R)))
	assert(not NPCManager.romance_offer(R, ctx(1))["visible"])
	assert(NPCManager.debug_adjust_friendship(M, 10000))
	assert(not NPCManager.romance_offer(M, ctx(1))["ok"])
	assert(NPCManager.debug_adjust_friendship(R, 2499))
	assert(not NPCManager.romance_offer(R, ctx(1))["ok"])
	assert(not NPCManager.change_romance(R, ctx(1), "declare")["ok"])
	assert(NPCManager.debug_adjust_friendship(R, 1))
	assert(NPCManager.state(R)["friendship"] == 2500)
	assert(NPCManager.romance_offer(R, ctx(1))["ok"])
	assert(not ROMANCE.refusal(NPCManager.state(R), NPCManager.definition(R), 1, true, "declare").is_empty())
	var panel := PANEL.new()
	root.add_child(panel)
	assert(panel.open_dialogue(R, ctx(1)))
	panel._romance_pressed() # ainda não confirmou
	panel.close(false)
	assert(not ROMANCE.dating(NPCManager.state(R)))
	assert(not paused)
	await process_frame
	panel = PANEL.new()
	root.add_child(panel)
	assert(panel.open_dialogue(R, ctx(1)))
	panel._romance_pressed()
	panel._romance_pressed()
	assert(ROMANCE.dating(NPCManager.state(R)))
	panel.close(true)
	await process_frame
	assert(not paused)
	assert(NPCManager.state(R)["friendship"] == 2500)
	assert(not NPCManager.state(R).has("friendship_dialogue_day"))
	assert(FRIENDSHIP.max_points(NPCManager.state(R)) == 3500)
	assert(not NPCManager.change_romance(R, ctx(1), "declare")["ok"])
	var entry := DIALOGUES.select(R, NPCManager.state(R), ctx(2))
	assert(entry["id"] == "dating_" + R)
	assert(NPCManager.complete_dialogue(R, entry["id"], 2, ctx(2)))
	assert(NPCManager.state(R)["friendship"] == 2515)
	var updated := GIFTS.apply(NPCManager.state(R), NPCManager.definition(R), 2, "mel", {"category": "Alimento"})
	assert(updated["friendship"] == 2595)
	assert(NPCManager.debug_adjust_friendship(R, 9999))
	assert(NPCManager.state(R)["friendship"] == 3500)
	var row: Dictionary = NPCManager.relationship_entries()[0]
	assert(row["id"] == R and row["max_hearts"] == 14 and row["hearts"] == 14 and row["dating"])
	var saved: Dictionary = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.current = {"id": "another_world"}
	Saves.world_changed.emit()
	assert(not ROMANCE.dating(NPCManager.state(R)))
	Saves.current = saved
	Saves.world_changed.emit()
	assert(ROMANCE.dating(NPCManager.state(R)))
	assert(NPCManager.change_romance(R, ctx(3), "break_up")["ok"])
	assert(NPCManager.state(R)["friendship"] == 2500)
	assert(not ROMANCE.dating(NPCManager.state(R)))
	assert(not NPCManager.romance_offer(R, ctx(3))["ok"])
	assert(NPCManager.romance_offer(R, ctx(4))["ok"])
	assert(NPCManager.reset_test(R))
	assert(not ROMANCE.dating(NPCManager.state(R)))
	Saves.current = before
	Saves.world_changed.emit()
	print("NPCs V1.11: OK")
	quit()
