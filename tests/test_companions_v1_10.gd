extends SceneTree
const DATA = preload("res://scripts/animals/CompanionProgress.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var previous: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "companion_test"}
	assert(DATA.adopt("dog"))
	assert(not DATA.adopt("dog"))
	assert(DATA.adopt("horse"))
	assert(not DATA.adopt("cow"))
	assert(DATA.pet("dog", 1))
	assert(not DATA.pet("dog", 1))
	assert(DATA.pet("dog", 2))
	assert(int(DATA.record("dog")["friendship"]) == 10)
	DATA.store_position("horse", Vector2(40, 80))
	assert(DATA.position_for("horse") == Vector2(40, 80))
	Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
	assert(DATA.position_for("horse") == Vector2(40, 80))
	assert(not DATA.pet("dog", 2))
	assert(not Saves.current.has("animal_farm"))
	assert(DATA.RIDE_MULTIPLIER > 1.0)
	Saves.current = previous
	print("Companions: OK")
	quit()
