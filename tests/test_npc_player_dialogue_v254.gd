extends SceneTree
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const SELECTOR = preload("res://scripts/npcs/NPCPlayerDialogueSelector.gd")
const CALENDAR = preload("res://scripts/npcs/NPCSocialCalendar.gd")
const BIRTHDAYS := {"cece": 42, "julia": 106, "luna": 8, "astrid": 75, "eduardo": 74, "patricia": 12, "luiz": 34, "elizabeth": 25, "matilda": 55, "antonio": 93, "rodrigo": 44, "matheus": 67, "liza": 91}

func _initialize() -> void:
	_run.call_deferred()

func _ctx(day: int, minute: int = 600, weather: String = "Ensolarado") -> Dictionary:
	return {"absolute_day": day, "season": CALENDAR.date_from_day(day)["season"], "minute": minute, "weather": weather}

func _run() -> void:
	assert(DIALOGUES.validate().is_empty())
	assert(DB.validate().is_empty())
	for id in BIRTHDAYS:
		var info := DB.info(id)
		var record := DB.initial_state(id)
		var day: int = BIRTHDAYS[id]
		assert(CALENDAR.is_birthday(info, _ctx(day)))
		assert(CALENDAR.is_birthday(info, _ctx(day + 112)))
		assert(not CALENDAR.is_birthday(info, _ctx(day - 1)))
		assert(DIALOGUES.select(id, record, _ctx(day))["id"] == id + "_intro")
		record["met"] = true
		var statuses: Array = SELECTOR.STATUSES if bool(info.get("romanceable", false)) else ["single"]
		for status in statuses:
			record["romance_status"] = status
			for points in [0, 500, 1500, 2500]:
				record["friendship"] = points
				record["last_dialogue_day"] = day - 1
				var e := DIALOGUES.select(id, record, _ctx(day))
				assert(bool(e.get("birthday", false)))
				assert(e["statuses"] == [status])
				record["last_dialogue_day"] = day
				assert(not bool(DIALOGUES.select(id, record, _ctx(day)).get("birthday", false)))
				record["dialogue_history"] = []
				record.erase("last_dialogue_id")
				for i in range(12):
					var picked := DIALOGUES.select(id, record, _ctx(day))
					assert(picked["id"] != record.get("last_dialogue_id", ""))
					record["dialogue_history"] = SELECTOR.remember(record, picked["id"])
					record["last_dialogue_id"] = picked["id"]
		if not bool(info.get("romanceable", false)):
			record["romance_status"] = "dating"
			assert(DIALOGUES.select(id, record, _ctx(day))["statuses"] == ["single"])
	print("NPCs V2.5.4: OK")
	quit()
