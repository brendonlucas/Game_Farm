extends SceneTree
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const SELECTOR = preload("res://scripts/npcs/NPCPlayerDialogueSelector.gd")
const BANK = preload("res://scripts/npcs/dialogues/CeceDialogues.gd")
const CALENDAR = preload("res://scripts/npcs/NPCSocialCalendar.gd")

func _initialize() -> void:
	_run.call_deferred()

func ctx(day: int = 1, minute: int = 600, weather: String = "Ensolarado") -> Dictionary:
	return {"minute": minute, "absolute_day": day, "season": CALENDAR.date_from_day(day)["season"], "weather": weather}

func _run() -> void:
	assert(DIALOGUES.validate().is_empty())
	var r := DB.initial_state("cece")
	assert(DIALOGUES.select("cece", r, ctx())["id"] == "cece_intro")
	r["met"] = true
	for status in SELECTOR.STATUSES:
		r["romance_status"] = status
		for points in [0, 500, 1000, 1500, 2000, 2500, 3000, 3500]:
			r["friendship"] = points
			for weather in ["Ensolarado", "Chuva", "Tempestade", "Neve"]:
				for map_id in ["cece_house", "general_store", "lake", "village", "farm"]:
					r["map"] = map_id
					for minute in [360, 600, 1080, 1320]:
						var entry := DIALOGUES.select("cece", r, ctx(1, minute, weather))
						assert(entry["statuses"] == [status])
						assert(entry == DIALOGUES.select("cece", r, ctx(1, minute, weather)))
		r["last_dialogue_day"] = 41
		assert(bool(DIALOGUES.select("cece", r, ctx(42)).get("birthday", false)))
		r["last_dialogue_day"] = 42
		assert(not bool(DIALOGUES.select("cece", r, ctx(42)).get("birthday", false)))
		r.erase("last_dialogue_day")
	r["romance_status"] = "single"
	r["friendship"] = 2500
	r["map"] = "cece_house"
	r["last_dialogue_day"] = 1
	assert(int(DIALOGUES.select("cece", r, ctx(17)).get("min_absence", 0)) == 15)
	r.erase("last_dialogue_day")
	assert(not DIALOGUES.select("cece", r, ctx(17)).has("min_absence"))
	for i in range(16):
		var previous := str(r.get("last_dialogue_id", ""))
		var entry := DIALOGUES.select("cece", r, ctx())
		assert(entry["id"] != previous)
		r["dialogue_history"] = SELECTOR.remember(r, entry["id"])
		r["last_dialogue_id"] = entry["id"]
		assert(r["dialogue_history"].size() <= SELECTOR.HISTORY_LIMIT)
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "player_dialogue_v251_test"}
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(false)
	assert(NPCManager.complete_dialogue("cece", "cece_intro", 1, ctx()))
	assert(NPCManager.state("cece")["dialogue_history"] == ["cece_intro"])
	assert(NPCManager.state("cece")["friendship"] == 0)
	var live := NPCManager.state("cece")
	var entry := DIALOGUES.select("cece", live, ctx())
	assert(NPCManager.complete_dialogue("cece", entry["id"], 1, ctx()))
	assert(NPCManager.state("cece")["friendship"] == 15)
	var next := DIALOGUES.select("cece", NPCManager.state("cece"), ctx())
	assert(next["id"] != entry["id"])
	assert(NPCManager.complete_dialogue("cece", next["id"], 1, ctx()))
	assert(NPCManager.state("cece")["friendship"] == 15)
	assert(not NPCManager.complete_dialogue("cece", "cece_dating_01", 1, ctx()))
	var saved: Dictionary = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.current = saved
	Saves.world_changed.emit()
	assert(NPCManager.state("cece")["dialogue_history"].size() == 3)
	Saves.current = before
	Saves.world_changed.emit()
	print("NPCs V2.5.1/2: OK")
	quit()
