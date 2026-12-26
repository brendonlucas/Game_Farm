extends SceneTree
# godot --headless --path . --script res://tests/test_shop_stock_v1_6.gd
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Clock = preload("res://scripts/world/TimeSystem.gd")

class TestController extends Node:
	var _farm: Node

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "stock_test", "name": "Teste", "farm": "Teste", "player_stats": {"gold": 10000}}
	Saves.world_changed.emit()
	var inv := Inventory.new()
	inv.initialize("res://data/items/items_database.json", false)
	var controller := TestController.new()
	var clock := Clock.new()
	controller.add_child(clock)
	clock._world_id = "stock_test"
	clock.debug_set_date(28, 0, 1)
	assert(Economy.shop_stock("agriculture", "semente_tomate") == 0)
	assert(Economy.shop_stock("agriculture", "semente_cenoura") == 30)
	assert(Economy.shop_quote_buy("agriculture", "semente_tomate") == 0)
	assert(not Economy.shop_buy(inv, "agriculture", "semente_tomate", 1).is_empty())
	assert(Economy.shop_buy(inv, "animals", "trigo", 30).is_empty())
	assert(Economy.shop_stock("animals", "trigo") == 0)
	var before := inv.inventory.duplicate(true)
	var gold := Economy.balance()
	assert(not Economy.shop_buy(inv, "animals", "trigo", 1).is_empty())
	assert(inv.inventory == before and Economy.balance() == gold)
	# Alterar a data não repõe o estoque; somente a virada do calendário.
	clock.debug_set_date(1, 1, 1)
	assert(Economy.shop_stock("animals", "trigo") == 0)
	assert(Economy.shop_stock("agriculture", "semente_tomate") == 30)
	assert(Economy.shop_stock("agriculture", "semente_cenoura") == 0)
	# Persistência com números convertidos pelo JSON.
	Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.world_changed.emit()
	inv.initialize("res://data/items/items_database.json", false)
	assert(Economy.shop_stock("animals", "trigo") == 0)
	assert(Economy.shop_stock("carpenter", "madeira") == 50)
	# Inventário cheio não consome estoque nem ouro.
	for i in range(Inventory.SLOT_COUNT): inv.inventory[i] = {"id": "madeira", "quantity": 999}
	inv._save_inventory()
	assert(not Economy.shop_buy(inv, "agriculture", "semente_tomate", 1).is_empty())
	assert(Economy.shop_stock("agriculture", "semente_tomate") == 30 and Economy.balance() == gold)
	# Virada real: estação e estoque passam a refletir o novo dia.
	clock.debug_set_date(28, 0, 1)
	clock.advance_day()
	assert(Economy.shop_season() == "Verão")
	assert(Economy.shop_stock("animals", "trigo") == 30)
	assert(Economy.shop_stock("agriculture", "semente_tomate") == 30)
	assert(Economy.shop_stock("agriculture", "semente_cenoura") == 0)
	# Estoque por mundo; venda não repõe automaticamente o catálogo.
	Saves.current = {"id": "other_stock_world", "name": "Outro", "farm": "Teste", "season": "Inverno"}
	Saves.world_changed.emit()
	assert(Economy.shop_stock("animals", "trigo") == 30)
	assert(Economy.shop_stock("agriculture", "semente_tomate") == 0)
	controller.free()
	Saves.current = original
	Saves.world_changed.emit()
	print("Estoques V1.6: OK")
	quit()
