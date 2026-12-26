extends SceneTree
const A = preload("res://scripts/animals/AnimalManager.gd")
const PANEL = preload("res://scripts/animals/AnimalManagementPanel.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "animal_panel_test"}
	assert(PANEL.view_data(A.snapshot()).is_empty())
	assert(A.build("coop")["ok"])
	assert(A.build("barn")["ok"])
	var chick := str(A.create_animal("chicken", "Piu")["id"])
	var cow := str(A.create_animal("cow", "Mimosa", true)["id"])
	var original := A.snapshot()
	var rows := PANEL.view_data(original)
	assert(rows.size() == 2)
	assert(rows[0]["id"] == chick and rows[1]["id"] == cow)
	assert(rows[0]["growth"]["stage"] == "Filhote")
	assert(rows[1]["growth"]["stage"] == "Adulto")
	assert(PANEL.view_data(original, "coop").size() == 1)
	assert(PANEL.view_data(original, "barn")[0]["id"] == cow)
	assert(PANEL.view_data(original, "invalid").is_empty())
	rows[0]["name"] = "Não gravar"
	assert(A.snapshot() == original)
	assert(original["animals"][chick]["name"] == "Piu")
	assert(A.pet_animal(cow)["ok"])
	assert(PANEL.view_data(A.snapshot(), "barn")[0]["friendship"] == 5)
	assert(A.remove_animal(chick)["ok"])
	assert(PANEL.view_data(A.snapshot(), "coop").is_empty())
	Saves.current = before
	print("V1.7: consulta, filtros, ordenação e preservação dos dados OK")
	quit()
