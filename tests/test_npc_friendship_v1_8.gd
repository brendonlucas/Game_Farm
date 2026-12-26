extends SceneTree
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const FRIENDSHIP = preload("res://scripts/npcs/NPCFriendship.gd")
const PANEL = preload("res://scripts/npcs/NPCDialoguePanel.gd")
const M := "test_merchant"
const R := "test_resident"
var _changes: Array = []

func _initialize() -> void:
	_run.call_deferred()

func _ctx(day: int) -> Dictionary:
	return {"minute": 600, "absolute_day": day, "season": "Primavera", "weather": "Ensolarado"}

func _talk(id: String, day: int, topic: String = "") -> bool:
	var record := NPCManager.state(id)
	var entry := DIALOGUES.select(id, record, _ctx(day)) if topic.is_empty() else DIALOGUES.select_topic(id, record, _ctx(day), topic)
	return not entry.is_empty() and NPCManager.complete_dialogue(id, str(entry["id"]), day, _ctx(day))

func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_friendship_test"}
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(false)
	NPCManager.friendship_changed.connect(_on_change)
	assert(NPCManager.relationship_entries().is_empty())
	assert(_talk(M, 1))
	assert(NPCManager.state(M)["met"] and NPCManager.state(M)["friendship"] == 0)
	assert(not NPCManager.state(M).has("friendship_dialogue_day"))
	assert(NPCManager.relationship_entries().size() == 1)
	assert(_talk(M, 1, "farm"))
	assert(NPCManager.state(M)["friendship"] == 30)
	assert(_talk(M, 1, "gossip"))
	assert(NPCManager.state(M)["friendship"] == 30)
	assert(_talk(M, 2, "gossip"))
	assert(NPCManager.state(M)["friendship"] == 20)
	assert(_talk(M, 2, "farm"))
	assert(NPCManager.state(M)["friendship"] == 20)
	assert(_talk(M, 1, "farm")) # voltar data não reabre limite
	assert(NPCManager.state(M)["friendship"] == 20)
	assert(_talk(R, 2))
	assert(_talk(R, 3, "personal")) # reservada: zero, consome limite
	assert(NPCManager.state(R)["friendship"] == 0)
	assert(_talk(R, 3, "nature"))
	assert(NPCManager.state(R)["friendship"] == 0)
	assert(_talk(R, 4, "gossip")) # limite inferior
	assert(NPCManager.state(R)["friendship"] == 0)
	assert(_talk(R, 5, "nature"))
	assert(NPCManager.state(R)["friendship"] == 30)
	assert(NPCManager.relationship_entries()[0]["id"] == R)
	assert(NPCManager.debug_adjust_friendship(M, 225))
	assert(FRIENDSHIP.hearts(int(NPCManager.state(M)["friendship"])) == 0)
	assert(_talk(M, 6, "farm"))
	assert(FRIENDSHIP.hearts(int(NPCManager.state(M)["friendship"])) == 1)
	assert(NPCManager.debug_adjust_friendship(M, 10000))
	assert(_talk(M, 7, "farm"))
	assert(NPCManager.state(M)["friendship"] == 2500)
	assert(_talk(M, 8, "gossip"))
	assert(NPCManager.state(M)["friendship"] == 2490)
	assert(FRIENDSHIP.hearts(2490) == 9)
	assert(not NPCManager.complete_dialogue(M, "fake_id", 9, _ctx(9)))
	var panel := PANEL.new()
	root.add_child(panel)
	assert(panel.open_dialogue(M, _ctx(9)))
	panel.cycle_topic()
	panel.close(false)
	assert(NPCManager.state(M)["friendship_dialogue_day"] == 8)
	assert(not paused)
	await process_frame
	var saved: Dictionary = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.current = {"id": "npc_friendship_other_world"}
	Saves.world_changed.emit()
	assert(NPCManager.state(M)["friendship"] == 0)
	Saves.current = saved
	Saves.world_changed.emit()
	assert(NPCManager.state(M)["friendship"] == 2490)
	assert(NPCManager.state(M)["friendship_dialogue_day"] == 8)
	assert(_talk(M, 8, "farm"))
	assert(NPCManager.state(M)["friendship"] == 2490)
	assert(_changes.size() == 5)
	assert(NPCManager.reset_test(M))
	assert(NPCManager.relationship_entries().size() == 1)
	NPCManager.friendship_changed.disconnect(_on_change)
	Saves.current = before
	Saves.world_changed.emit()
	print("NPCs V1.8: OK")
	quit()

func _on_change(id: String, delta: int, old_points: int, new_points: int) -> void:
	assert(delta == new_points - old_points)
	_changes.append([id, delta])
