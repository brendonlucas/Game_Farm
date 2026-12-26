extends SceneTree
const A = preload("res://scripts/animals/AnimalManager.gd")
const DB = preload("res://scripts/animals/AnimalDatabase.gd")

func _initialize() -> void:
	_run.call_deferred()

func _adult(species: String, name_value: String) -> String:
	var result := A.create_animal(species, name_value, true)
	assert(result["ok"])
	var id := str(result["id"])
	var animal: Dictionary = Saves.current[A.SAVE_KEY]["animals"][id]
	animal["happiness"] = 95
	return id

func _care_day() -> void:
	for home in ["coop", "barn"]:
		A.deposit(home, "food", 24)
		A.deposit(home, "water", 24)
	A.advance_day()

func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "breeding_test"}
	assert(A.build("coop")["ok"])
	assert(A.build("barn")["ok"])
	var first := _adult("chicken", "Lola")
	var second := _adult("chicken", "Pipoca")
	var cow := _adult("cow", "Mimosa")
	var other_cow := _adult("cow", "Estrela")
	# Save legado sem campos de reprodução.
	Saves.current[A.SAVE_KEY].erase("breeding")
	for animal in Saves.current[A.SAVE_KEY]["animals"].values():
		animal.erase("breeding_cooldown")
	assert(not A.snapshot().is_empty())
	assert(not A.start_breeding(first, first)["ok"])
	assert(not A.start_breeding(first, cow)["ok"])
	assert(A.start_breeding(first, second)["ok"])
	assert(not A.start_breeding(second, first)["ok"])
	assert(A.start_breeding(cow, other_cow)["ok"])
	assert(A.reserved_births(A.snapshot(), "coop") == 1)
	assert(A.create_animal("chicken", "Piu")["ok"])
	assert(not A.create_animal("chicken", "Excesso")["ok"])
	A.advance_day() # Sem cuidados: não avança.
	assert(A.snapshot()["breeding"][first]["remaining"] == 3)
	assert(A.snapshot()["breeding"][first]["paused"])
	_care_day()
	assert(A.snapshot()["breeding"][first]["remaining"] == 2)
	Saves.current[A.SAVE_KEY] = JSON.parse_string(JSON.stringify(A.snapshot()))
	assert(A.snapshot()["breeding"][first]["remaining"] == 2)
	_care_day()
	_care_day()
	var state := A.snapshot()
	assert(not state.is_empty())
	assert(A.occupancy("coop") == 4)
	assert(A.reserved_births(state, "coop") == 0)
	var baby_id := "animal_%d" % (int(state["next_id"]) - 1)
	var baby: Dictionary = state["animals"][baby_id]
	assert(baby["species"] == "chicken" and int(baby["age_days"]) == 0)
	assert(not DB.is_adult("chicken", baby))
	assert(baby["pending_quality"] == "")
	assert(int(state["animals"][first]["breeding_cooldown"]) == 5)
	assert(not A.start_breeding(first, second)["ok"])
	assert(int(state["breeding"][cow]["remaining"]) == 2)
	assert(A.cancel_breeding(other_cow)["ok"])
	assert(A.reserved_births(A.snapshot(), "barn") == 0)
	# Recomeça e conclui a reprodução bovina.
	assert(A.start_breeding(cow, other_cow)["ok"])
	for i in range(5):
		_care_day()
	assert(A.occupancy("barn") == 3)
	assert(A.reserved_births(A.snapshot(), "barn") == 0)
	assert(int(A.snapshot()["animals"][cow]["breeding_cooldown"]) == 7)
	# Remover um dos pais não deixa referências órfãs.
	for i in range(7):
		_care_day()
	assert(A.start_breeding(cow, other_cow)["ok"])
	assert(A.remove_animal(other_cow)["ok"])
	assert(not A.snapshot().is_empty())
	assert(A.reserved_births(A.snapshot(), "barn") == 0)
	Saves.current = before
	print("Reprodução V1.8: OK")
	quit()
