extends SceneTree
const A = preload("res://scripts/animals/AnimalManager.gd")
const AUDIO = preload("res://scripts/audio/AnimalAudio.gd")
const SOUND = preload("res://scripts/audio/SoundManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "animal_polish_test"}
	assert(A.build("coop")["ok"])
	var first := str(A.create_animal("chicken", "A", true)["id"])
	var second := str(A.create_animal("chicken", "B", true)["id"])
	A.deposit("coop", "food", 1)
	A.deposit("coop", "water", 1)
	A.advance_day()
	var state := A.snapshot()
	assert(int(state["animals"][first]["satiety"]) == 100)
	assert(int(state["animals"][second]["satiety"]) == 70)
	Saves.current[A.SAVE_KEY] = JSON.parse_string(JSON.stringify(state))
	A.deposit("coop", "food", 1)
	A.deposit("coop", "water", 1)
	A.advance_day()
	state = A.snapshot()
	assert(int(state["animals"][first]["satiety"]) == 70)
	assert(int(state["animals"][second]["satiety"]) == 100)
	assert(int(state["animals"][second]["hydration"]) == 100)
	assert(AUDIO.voice_id("chicken", false) == "animal_chick")
	assert(AUDIO.voice_id("cow", true) == "animal_cow")
	assert(AUDIO.voice_id("unknown", false).is_empty())
	var count := 0
	for id in SOUND.CATALOG:
		if not str(id).begins_with("animal_"): continue
		count += 1
		var entry: Dictionary = SOUND.CATALOG[id]
		assert(entry["bus"] == "SFX")
		for path in entry["paths"]: assert(ResourceLoader.exists(path, "AudioStream"))
	assert(count == 12)
	Saves.current = before
	print("Polimento dos animais V1.11: OK")
	quit()
