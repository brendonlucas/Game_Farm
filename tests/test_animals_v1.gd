extends SceneTree
# godot --headless --path . --script res://tests/test_animals_v1.gd
const Animals = preload("res://scripts/animals/AnimalManager.gd")
const DB = preload("res://scripts/animals/AnimalDatabase.gd")
const SaveScript = preload("res://autoload/SaveManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "animal_test", "name": "Teste", "farm": "Teste"}
	assert(Animals.snapshot()["animals"].is_empty())
	assert(not Saves.current.has(Animals.SAVE_KEY))
	assert(not Animals.create_animal("chicken", "Sem casa")["ok"])
	assert(not Animals.build("unknown")["ok"])
	assert(Animals.build("coop")["ok"])
	assert(not Animals.build("coop")["ok"])
	assert(Animals.build("barn")["ok"])
	assert(not Animals.build("barn")["ok"])
	assert(not Animals.create_animal("unknown", "X")["ok"])
	var ids: Array[String] = []
	for i in range(4):
		var result := Animals.create_animal("chicken", "Lola %d" % i)
		assert(result["ok"])
		ids.append(str(result["id"]))
	assert(Animals.occupancy("coop") == 4)
	assert(not Animals.create_animal("chicken", "Lotado")["ok"])
	assert(not Animals.remove_building("coop")["ok"])
	assert(Animals.upgrade("coop")["ok"])
	assert(DB.capacity(2) == 8)
	assert(Animals.create_animal("chicken", "Extra")["ok"])
	assert(Animals.upgrade("coop")["ok"])
	assert(not Animals.upgrade("coop")["ok"])
	var cow := Animals.create_animal("cow", "Mimosa", true)
	assert(cow["ok"])
	var cow_id := str(cow["id"])
	assert(Animals.snapshot()["animals"][cow_id]["age_days"] == 10)
	Animals.advance_day()
	assert(Animals.snapshot()["animals"][cow_id]["age_days"] == 11)
	assert(Animals.snapshot()["animals"][ids[0]]["age_days"] == 1)
	assert(Animals.snapshot()["days_elapsed"] == 1)
	assert(Animals.remove_animal(ids[0])["ok"])
	var next := Animals.create_animal("chicken", "Outra")
	assert(next["ok"] and not ids.has(str(next["id"])))
	var detached := Animals.snapshot()
	detached["animals"].clear()
	assert(Animals.occupancy("coop") == 5)
	# Persistência real via SaveManager, em diretório isolado.
	var disk := SaveScript.new()
	disk.storage_dir = "user://animals_test_%d_%d" % [Time.get_ticks_usec(), randi()]
	disk.current = Saves.current.duplicate(true)
	assert(disk.save_current() == OK)
	assert(disk.load_world("animal_test"))
	Saves.current = disk.current.duplicate(true)
	assert(Animals.snapshot()["animals"][cow_id]["age_days"] == 11)
	assert(Animals.occupancy("coop") == 5)
	assert(not Animals.build("coop")["ok"])
	assert(disk.delete_world("animal_test") == OK)
	assert(DirAccess.remove_absolute(disk.storage_dir) == OK)
	disk.free()
	# Mundo diferente começa sem os registros anteriores.
	Saves.current = {"id": "other", "name": "Outro", "farm": "Outra"}
	assert(Animals.occupancy("coop") == 0)
	assert(Animals.build("coop")["ok"])
	assert(Animals.remove_building("coop")["ok"])
	# Não perder dados de um save incompatível.
	Saves.current[Animals.SAVE_KEY] = {"version": 99}
	assert(Animals.snapshot().is_empty())
	assert(not Animals.build("barn")["ok"])
	assert(Saves.current[Animals.SAVE_KEY]["version"] == 99)
	Saves.current = original
	print("Animais V1.0: testes concluídos.")
	quit()
