extends SceneTree
const A = preload("res://scripts/animals/AnimalManager.gd")
const INV = preload("res://scripts/inventory/InventoryManager.gd")
var _received: Dictionary = {}

func _initialize() -> void:
	_run.call_deferred()

func _animal(id: String) -> Dictionary:
	return A.snapshot()["animals"][id]

func _receive(stack: Dictionary) -> int:
	_received = stack.duplicate(true)
	return 0

func _refuse(_stack: Dictionary) -> int:
	return 1

func _supply() -> void:
	for home in ["coop", "barn"]:
		A.deposit(home, "food", 8)
		A.deposit(home, "water", 8)

func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "production_test"}
	assert(A.build("coop")["ok"])
	assert(A.build("barn")["ok"])
	var chick := str(A.create_animal("chicken", "Piu")["id"])
	var hen := str(A.create_animal("chicken", "Lola", true)["id"])
	var cow := str(A.create_animal("cow", "Mimosa", true)["id"])
	assert(_animal(hen)["pending_quality"] == "")
	A.advance_day()
	assert(_animal(hen)["pending_quality"] == "")
	_supply()
	A.advance_day()
	assert(_animal(chick)["pending_quality"] == "")
	assert(_animal(hen)["pending_quality"] == "Normal")
	assert(_animal(cow)["pending_quality"] == "Normal")
	assert(A.coop_nest_ids(A.snapshot()) == [chick, hen])
	assert(not A.collect_product(hen, _refuse)["ok"])
	assert(_animal(hen)["pending_quality"] == "Normal")
	_supply()
	A.advance_day()
	assert(A.collect_product(hen, _receive)["ok"])
	assert(_received == {"id": "ovo", "quantity": 1})
	assert(not A.collect_product(hen, _receive)["ok"])
	assert(A.collect_product(cow, _receive)["ok"])
	assert(_received["id"] == "leite")
	var animal: Dictionary = Saves.current[A.SAVE_KEY]["animals"][hen]
	animal["friendship"] = 100
	animal["happiness"] = 100
	animal["health"] = 100
	_supply()
	A.advance_day()
	assert(_animal(hen)["pending_quality"] == "Excelente")
	# Simula persistência por serialização JSON, como no salvamento do mundo.
	Saves.current[A.SAVE_KEY] = JSON.parse_string(JSON.stringify(A.snapshot()))
	assert(_animal(hen)["pending_quality"] == "Excelente")
	var inv = INV.new()
	inv.initialize("res://data/items/items_database.json", false)
	assert(inv.add_item("ovo", 1) == 0)
	assert(A.collect_product(hen, Callable(inv, "add_ground_stack"))["ok"])
	var normal := 0
	var excellent := 0
	for slot in inv.inventory:
		if str(slot.get("id", "")) != "ovo": continue
		if str(slot.get("animal_quality", "Normal")) == "Excelente": excellent += int(slot["quantity"])
		else: normal += int(slot["quantity"])
	assert(normal == 1 and excellent == 1)
	# Inventário cheio real: não perde o leite pendente.
	for i in range(inv.inventory.size()):
		inv.inventory[i] = {"id": "ovo", "quantity": 99}
	assert(not A.collect_product(cow, Callable(inv, "add_ground_stack"))["ok"])
	assert(not str(_animal(cow)["pending_quality"]).is_empty())
	Saves.current = before
	print("Produção V1.6: OK")
	quit()
