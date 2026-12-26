extends SceneTree
const A = preload("res://scripts/animals/AnimalManager.gd")
const P = preload("res://scripts/crafting/ProfessionProgress.gd")
const MAP = preload("res://scripts/maps/MapManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var backup: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "animals_v19_test"}
	assert(MAP.within_entrance(Vector2(0, 0), Vector2(0, 12)))
	assert(not MAP.within_entrance(Vector2(25, 0), Vector2(0, 12)))
	assert(not MAP.within_entrance(Vector2(0, 40), Vector2(0, 12)))
	assert(P.total_for(A.PROFESSION_ID) == 0)
	assert(A.build("coop")["ok"])
	var id := str(A.create_animal("chicken", "Lola", true)["id"])
	assert(A.pet_animal(id)["ok"])
	assert(not A.pet_animal(id)["ok"])
	assert(A.feed_animal(id))
	assert(not A.feed_animal(id))
	assert(P.total_for(A.PROFESSION_ID) == 8)
	A.deposit("coop", "water", 8)
	A.advance_day()
	assert(not A.collect_product(id, func(_stack: Dictionary) -> int: return 1)["ok"])
	assert(P.total_for(A.PROFESSION_ID) == 8)
	assert(A.collect_product(id, func(_stack: Dictionary) -> int: return 0)["ok"])
	assert(not A.collect_product(id, func(_stack: Dictionary) -> int: return 0)["ok"])
	assert(P.total_for(A.PROFESSION_ID) == 18)
	assert(P.total_for("fabricacao") == 0)
	Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
	assert(P.total_for(A.PROFESSION_ID) == 18)
	Saves.current = backup
	print("Animais V1.9: OK")
	quit()
