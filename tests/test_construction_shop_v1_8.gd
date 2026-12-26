extends SceneTree
# godot --headless --path . --script res://tests/test_construction_shop_v1_8.gd
const INV = preload("res://scripts/inventory/InventoryManager.gd")
const BUILD = preload("res://scripts/buildings/BuildingManager.gd")
const DB = preload("res://scripts/buildings/BuildingDatabase.gd")
const FARM = preload("res://scripts/animals/AnimalManager.gd")
const PANEL = preload("res://scripts/economy/ConstructionShopPanel.gd")

func _initialize() -> void:
	_run.call_deferred()

func _supply(inv: INV, id: String, target: int) -> void:
	for i in range(INV.SLOT_COUNT): inv.inventory[i] = {}
	var cost := DB.contract_cost(id, target)
	var index := 0
	for material in cost["materials"]:
		var amount := int(cost["materials"][material])
		inv.inventory[index] = {"id": material, "quantity": amount - 1}
		inv.inventory[index + INV.BACKPACK_COUNT] = {"id": material, "quantity": 2}
		index += 1
	inv._save_inventory()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "construction_test", "name": "Teste", "farm": "Teste", "player_stats": {"gold": 100000}}
	Saves.world_changed.emit()
	var inv := INV.new()
	inv.initialize("res://data/items/items_database.json", false)
	for i in range(INV.SLOT_COUNT): inv.inventory[i] = {}
	inv._save_inventory()
	var gold := Economy.balance()
	var before := Saves.current.duplicate(true)
	assert(not Economy.buy_construction(inv, "coop", 1).is_empty())
	assert(not Economy.buy_construction(inv, "coop", 2).is_empty())
	assert(not Economy.buy_construction(inv, "invalid", 1).is_empty())
	assert(Saves.current == before)
	var total := 0
	for id in ["coop", "barn"]:
		for target in [1, 2, 3]:
			_supply(inv, id, target)
			var cost := DB.contract_cost(id, target)
			assert(Economy.construction_quote(inv, id, target)["error"].is_empty())
			assert(Economy.buy_construction(inv, id, target).is_empty())
			total += int(cost["gold"])
			assert(Economy.balance() == gold - total and Economy.snapshot()["spent"] == total)
			var i := 0
			for material in cost["materials"]:
				assert(inv.inventory[i].is_empty())
				assert(inv.inventory[i + INV.BACKPACK_COUNT]["quantity"] == 1)
				i += 1
			before = Saves.current.duplicate(true)
			assert(not Economy.buy_construction(inv, id, target).is_empty())
			assert(Saves.current == before)
			if target == 1:
				assert(BUILD.snapshot()[id]["status"] == "purchased")
				BUILD.advance_day()
				assert(BUILD.snapshot()[id]["status"] == "purchased")
				assert(BUILD.commit_site(id, Vector2i(10 if id == "coop" else 30, 10))["ok"])
			else:
				assert(BUILD.snapshot()[id]["upgrading"])
				assert(BUILD.snapshot()[id]["level"] == target - 1)
			var days := int(DB.DEFINITIONS[id]["construction_days"]) if target == 1 else DB.upgrade_days(id, target - 1)
			Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
			Saves.world_changed.emit()
			inv.initialize("res://data/items/items_database.json", false)
			for day in range(days): BUILD.advance_day()
			assert(BUILD.snapshot()[id]["level"] == target)
			assert(Economy.balance() == gold - total)
			if target == 1: assert(FARM.create_animal("chicken" if id == "coop" else "cow", "Teste")["ok"])
			assert(FARM.occupancy(id) == 1)
	# Novo mundo, materiais suficientes, saldo insuficiente.
	Saves.current = {"id": "poor_construction_test", "player_stats": {"gold": 1}}
	Saves.world_changed.emit()
	inv.initialize("res://data/items/items_database.json", false)
	_supply(inv, "coop", 1)
	before = Saves.current.duplicate(true)
	assert(not Economy.buy_construction(inv, "coop", 1).is_empty())
	assert(Saves.current == before)
	Saves.current = original
	Saves.world_changed.emit()
	print("Contratos V1.8: OK")
	quit()
