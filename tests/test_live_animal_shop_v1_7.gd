extends SceneTree
# godot --headless --path . --script res://tests/test_live_animal_shop_v1_7.gd
const FARM = preload("res://scripts/animals/AnimalManager.gd")
const COMP = preload("res://scripts/animals/CompanionProgress.gd")
const BUILD = preload("res://scripts/buildings/BuildingDatabase.gd")
const PANEL = preload("res://scripts/economy/AnimalShopPanel.gd")

func _initialize() -> void:
	_run.call_deferred()

func _ready_home(home: String, level: int, x: int) -> void:
	var state := FARM.snapshot()
	var days := int(BUILD.DEFINITIONS[home]["construction_days"])
	state["buildings"][home] = {"level": level, "phase": "ready", "elapsed_days": days, "total_days": days, "site": {"map": BUILD.FARM_MAP, "x": x, "y": 5, "provisional": false}}
	FARM._store(state)

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "animal_shop_test", "name": "Teste", "farm": "Teste", "player_stats": {"gold": 25000}}
	Saves.world_changed.emit()
	var gold := Economy.balance()
	assert(not Economy.buy_live_animal("chicken").is_empty())
	assert(not Economy.buy_live_animal("invalid").is_empty())
	assert(Economy.balance() == gold and Economy.live_animal_stock("chicken") == 4)
	assert(bool(FARM.build("coop").get("ok")))
	assert(not Economy.buy_live_animal("chicken").is_empty()) # sem construção física
	_ready_home("coop", 2, 4)
	_ready_home("barn", 1, 20)
	assert(Economy.buy_live_animal("chicken", "Pipoca").is_empty())
	assert(Economy.balance() == gold - 650 and Economy.live_animal_stock("chicken") == 3)
	var state := FARM.snapshot()
	var id := str(state["animals"].keys()[0])
	var expected: Dictionary = state["animals"][id].duplicate(true)
	assert(expected["name"] == "Pipoca" and int(expected["growth_days"]) == 0)
	assert(Economy.live_animal_sale_price(expected) == 260)
	assert(not Economy.sell_live_animal(id, {}).is_empty())
	assert(Economy.sell_live_animal(id, expected).is_empty())
	assert(Economy.balance() == gold - 390 and FARM.occupancy("coop") == 0)
	assert(not Economy.sell_live_animal(id, expected).is_empty())
	assert(Economy.live_animal_stock("chicken") == 3) # revenda não repõe estoque
	for i in range(3): assert(Economy.buy_live_animal("chicken").is_empty())
	assert(Economy.live_animal_stock("chicken") == 0)
	assert(not Economy.buy_live_animal("chicken").is_empty())
	Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.world_changed.emit()
	assert(Economy.live_animal_stock("chicken") == 0)
	Economy.restock_shops()
	assert(Economy.live_animal_stock("chicken") == 4)
	# Lotação inclui uma vaga de reprodução.
	_ready_home("coop", 1, 4)
	state = FARM.snapshot()
	var ids: Array = state["animals"].keys()
	for i in range(2):
		state["animals"][ids[i]]["age_days"] = 5
		state["animals"][ids[i]]["growth_days"] = 5
		state["animals"][ids[i]]["happiness"] = 80
	FARM._store(state)
	assert(bool(FARM.start_breeding(str(ids[0]), str(ids[1])).get("ok")))
	assert(not Economy.buy_live_animal("chicken").is_empty())
	state = FARM.snapshot()
	assert(not Economy.sell_live_animal(str(ids[0]), state["animals"][ids[0]]).is_empty())
	assert(bool(FARM.cancel_breeding(str(ids[0])).get("ok")))
	state = FARM.snapshot()
	state["animals"][ids[0]]["pending_quality"] = "Normal"
	FARM._store(state)
	assert(not Economy.sell_live_animal(str(ids[0]), FARM.snapshot()["animals"][ids[0]]).is_empty())
	assert(Economy.buy_live_animal("cow").is_empty())
	gold = Economy.balance()
	assert(Economy.buy_live_animal("dog").is_empty() and Economy.balance() == gold)
	assert(not Economy.buy_live_animal("dog").is_empty() and not COMP.record("dog").is_empty())
	assert(Economy.buy_live_animal("horse").is_empty() and Economy.balance() == gold - 3500)
	assert(not Economy.buy_live_animal("horse").is_empty())
	Economy.restock_shops()
	assert(Economy.live_animal_stock("horse") == 0 and Economy.live_animal_stock("dog") == 0)
	assert(Economy.debit(Economy.balance()))
	var before := FARM.snapshot()
	assert(not Economy.buy_live_animal("cow").is_empty())
	assert(FARM.snapshot() == before and Economy.live_animal_stock("cow") == 2)
	var panel := PANEL.new()
	root.add_child(panel)
	panel.setup()
	assert(panel._list.item_count == 4)
	panel._switch(true)
	assert(panel._list.item_count == 4)
	panel._select(0)
	assert(panel._trade_button.disabled)
	panel.close()
	Saves.current = original
	Saves.world_changed.emit()
	print("Comércio de animais V1.7: OK")
	quit()
