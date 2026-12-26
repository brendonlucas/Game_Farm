extends SceneTree
const A = preload("res://scripts/animals/AnimalManager.gd")
func _initialize() -> void:
	_run.call_deferred()
func _animal(id: String) -> Dictionary:
	return A.snapshot()["animals"][id]
func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "wellbeing_test"}
	assert(A.build("coop")["ok"])
	var id := str(A.create_animal("chicken", "Lola")["id"])
	# Compatibilidade com saves que não têm o novo campo.
	Saves.current[A.SAVE_KEY]["animals"][id].erase("petted_today")
	assert(not A.snapshot().is_empty())
	assert(A.pet_animal(id)["ok"])
	assert(_animal(id)["friendship"] == 5)
	assert(_animal(id)["happiness"] == 58)
	assert(not A.pet_animal(id)["ok"])
	assert(not A.pet_animal("invalid")["ok"])
	# Recarregar o snapshot preserva a trava diária.
	Saves.current[A.SAVE_KEY] = A.snapshot()
	assert(not A.pet_animal(id)["ok"])
	assert(A.deposit("coop", "food", 1) == 1)
	assert(A.deposit("coop", "water", 1) == 1)
	A.advance_day()
	assert(_animal(id)["happiness"] == 64)
	assert(not _animal(id)["petted_today"])
	assert(A.pet_animal(id)["ok"])
	# Falta de cuidados por três dias: saúde cai; nenhum animal é removido.
	for i in range(3): A.advance_day()
	assert(_animal(id)["health"] == 76)
	assert(_animal(id)["happiness"] == 20)
	assert(_animal(id)["friendship"] == 6)
	assert(A.health_status(76) == "Precisa de cuidados")
	assert(A.deposit("coop", "food", 1) == 1)
	assert(A.deposit("coop", "water", 1) == 1)
	A.advance_day()
	assert(_animal(id)["health"] == 81)
	assert(_animal(id)["happiness"] == 24)
	for i in range(20): A.advance_day()
	assert(_animal(id)["health"] == 0)
	assert(_animal(id)["happiness"] == 0)
	assert(_animal(id)["friendship"] == 0)
	assert(A.health_status(0) == "Debilitado")
	assert(A.occupancy("coop") == 1)
	Saves.current = before
	print("Cuidados V1.4: OK")
	quit()
