extends SceneTree
const A = preload("res://scripts/animals/AnimalManager.gd")
const DB = preload("res://scripts/animals/AnimalDatabase.gd")
func _initialize() -> void:
	_run.call_deferred()
func _animal(id: String) -> Dictionary:
	return A.snapshot()["animals"][id]
func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "growth_test"}
	assert(A.build("coop")["ok"])
	assert(A.build("barn")["ok"])
	var chick := str(A.create_animal("chicken", "Lola")["id"])
	var calf := str(A.create_animal("cow", "Mimosa")["id"])
	assert(DB.life_stage("chicken", _animal(chick)) == "Filhote")
	# Dois dias sem água: idade aumenta, desenvolvimento não.
	for i in range(2):
		assert(A.deposit("coop", "food", 1) == 1)
		A.advance_day()
	assert(_animal(chick)["age_days"] == 2)
	assert(_animal(chick)["growth_days"] == 0)
	for i in range(10):
		# Alimentação manual/pastagem e comedouro contam igualmente.
		assert(A.feed_animal(chick))
		assert(A.deposit("coop", "water", 1) == 1)
		assert(A.deposit("barn", "food", 1) == 1)
		assert(A.deposit("barn", "water", 1) == 1)
		A.advance_day()
		assert(DB.is_adult("chicken", _animal(chick)) == (i >= 4))
		assert(DB.is_adult("cow", _animal(calf)) == (i >= 9))
	assert(_animal(chick)["growth_days"] == 5)
	assert(_animal(calf)["growth_days"] == 10)
	A.advance_day()
	assert(DB.is_adult("chicken", _animal(chick)))
	# Migração: registros antigos já adultos não perdem a maturidade.
	Saves.current[A.SAVE_KEY]["animals"][chick].erase("growth_days")
	assert(DB.is_adult("chicken", _animal(chick)))
	assert(_animal(chick)["growth_days"] == 5)
	# O teste de fase não mexe no calendário, amizade ou saúde.
	var old_day := int(A.snapshot()["days_elapsed"])
	var health := int(_animal(chick)["health"])
	assert(A.advance_life_stage_for_test(chick)["ok"])
	assert(DB.life_stage("chicken", _animal(chick)) == "Idoso")
	assert(A.snapshot()["days_elapsed"] == old_day)
	assert(_animal(chick)["health"] == health)
	assert(not A.advance_life_stage_for_test(chick)["ok"])
	Saves.current[A.SAVE_KEY] = A.snapshot()
	assert(DB.life_stage("chicken", _animal(chick)) == "Idoso")
	A.advance_day()
	assert(A.occupancy("coop") == 1)
	assert(DB.is_adult("chicken", _animal(chick)))
	Saves.current = before
	print("Crescimento V1.5: OK")
	quit()
