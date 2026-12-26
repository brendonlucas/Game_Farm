extends SceneTree
# godot --headless --path . --script res://tests/test_farm_services_v265.gd
const INV = preload("res://scripts/inventory/InventoryManager.gd")
const FARM = preload("res://scripts/animals/AnimalManager.gd")
const BUILD = preload("res://scripts/buildings/BuildingManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _hearts(id: String, hearts: int) -> void:
	var record := NPCManager.state(id)
	record["met"] = true
	record["friendship"] = hearts * 250
	assert(NPCManager._commit(id, record))

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "farm_services_test", "day": 1, "year": 1, "season": "Primavera", "player_stats": {"gold": 30000}}
	Saves.world_changed.emit()
	var inv := INV.new()
	inv.initialize("res://data/items/items_database.json", false)
	for i in range(INV.SLOT_COUNT): inv.inventory[i] = {}
	inv.inventory[0] = {"id": "madeira", "quantity": 40}
	inv._save_inventory()
	var before := Saves.current.duplicate(true)
	assert(not Economy.buy_construction(inv, "coop", 1, true).is_empty())
	assert(Saves.current == before)
	_hearts("liza", 4)
	assert(not Economy.construction_quote(inv, "coop", 1)["error"].is_empty())
	var q := Economy.construction_quote(inv, "coop", 1, true)
	assert(q["error"].is_empty())
	assert(q["supplied"] == {"madeira": 60, "pedra": 50})
	assert(q["supply_cost"] == 1000 and q["gold"] == 2800)
	var gold := Economy.balance()
	before = Saves.current.duplicate(true)
	assert(not Economy.buy_construction(inv, "coop", 1, true, 2801).is_empty())
	assert(Saves.current == before)
	assert(Economy.buy_construction(inv, "coop", 1, true, 2800).is_empty())
	assert(Economy.balance() == gold - 2800 and inv.inventory[0].is_empty())
	assert(BUILD.snapshot()["coop"]["status"] == "purchased")
	assert(not Economy.buy_construction(inv, "coop", 1, true, 2800).is_empty())
	assert(Economy.balance() == gold - 2800)
	assert(BUILD.commit_site("coop", Vector2i(10, 10))["ok"])
	for i in range(3): BUILD.advance_day()
	assert(BUILD.snapshot()["coop"]["level"] == 1)
	var animal := FARM.create_animal("chicken", "Teste", true)
	assert(animal["ok"])
	var id := str(animal["id"])
	var farm := FARM.snapshot()
	farm["animals"][id]["health"] = 65
	farm["animals"][id]["satiety"] = 20
	FARM._store(farm)
	_hearts("elizabeth", 10)
	q = Economy.animal_care_quote(id)
	assert(q["error"].is_empty() and q["target"] == 95)
	var fee := int(q["fee"])
	var expected: Dictionary = q["animal"]
	gold = Economy.balance()
	before = Saves.current.duplicate(true)
	assert(not Economy.treat_animal(id, expected, fee + 1).is_empty())
	assert(Saves.current == before)
	assert(Economy.treat_animal(id, expected, fee).is_empty())
	assert(Economy.balance() == gold - fee)
	var treated: Dictionary = FARM.snapshot()["animals"][id]
	assert(treated["health"] == 95 and treated["satiety"] == 20)
	expected["health"] = 95
	assert(expected == treated)
	q = Economy.animal_care_quote(id)
	assert(q["target"] == 100)
	assert(Economy.treat_animal(id, q["animal"], int(q["fee"])).is_empty())
	assert(not Economy.animal_care_quote(id)["error"].is_empty())
	assert(not Economy.treat_animal(id, q["animal"], int(q["fee"])).is_empty())
	Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
	assert(FARM.snapshot()["animals"][id]["health"] == 100)
	Saves.current = original
	Saves.world_changed.emit()
	print("V2.6.5: OK")
	quit()
