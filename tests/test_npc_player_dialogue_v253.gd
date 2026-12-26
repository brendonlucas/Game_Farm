extends SceneTree
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const SELECTOR = preload("res://scripts/npcs/NPCPlayerDialogueSelector.gd")
const CALENDAR = preload("res://scripts/npcs/NPCSocialCalendar.gd")

func _initialize() -> void:
	_run.call_deferred()

func _ctx(day: int, minute: int, weather: String) -> Dictionary:
	return {"absolute_day": day, "season": CALENDAR.date_from_day(day)["season"], "minute": minute, "weather": weather}

func _run() -> void:
	assert(DIALOGUES.validate().is_empty())
	for id in ["julia", "luna", "astrid"]:
		var record := DB.initial_state(id)
		assert(DIALOGUES.select(id, record, _ctx(1, 600, "Ensolarado"))["id"] == id + "_intro")
		record["met"] = true
		for status in SELECTOR.STATUSES:
			record["romance_status"] = status
			for points in [0, 500, 1500, 2500, 3000, 3500]:
				record["friendship"] = points
				for weather in ["Ensolarado", "Chuva", "Tempestade", "Neve"]:
					for minute in [360, 600, 1080, 1320]:
						var entry := DIALOGUES.select(id, record, _ctx(1, minute, weather))
						assert(entry["statuses"] == [status])
						assert(points >= int(entry.get("min_friendship", 0)))
			if id == "julia":
				record["last_dialogue_day"] = 105
				assert(bool(DIALOGUES.select(id, record, _ctx(106, 600, "Ensolarado")).get("birthday", false)))
				record["last_dialogue_day"] = 106
				assert(not bool(DIALOGUES.select(id, record, _ctx(106, 600, "Ensolarado")).get("birthday", false)))
			record["last_dialogue_day"] = 12
			record["dialogue_history"] = []
			record.erase("last_dialogue_id")
			for i in range(24):
				var entry := DIALOGUES.select(id, record, _ctx(12, 600, "Ensolarado"))
				assert(entry["id"] != record.get("last_dialogue_id", ""))
				record["dialogue_history"] = SELECTOR.remember(record, entry["id"])
				record["last_dialogue_id"] = entry["id"]
				assert(record["dialogue_history"].size() <= SELECTOR.HISTORY_LIMIT)
	print("NPCs V2.5.3: OK")
	quit()
