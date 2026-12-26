extends SceneTree
# godot --headless --path . --script res://tests/test_finance_v1_9.gd
const INV = preload("res://scripts/inventory/InventoryManager.gd")
const HISTORY = preload("res://scripts/economy/FinanceHistory.gd")
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "finance_test", "day": 28, "season": "Primavera", "year": 1, "player_stats": {"gold": 1000}, "economy": {"earned": 500, "spent": 200}}
	Saves.world_changed.emit()
	assert(Economy.finance_summary()["days"].is_empty())
	assert(Economy.finance_day() == 28)
	assert(Economy.credit(100, "Agricultura"))
	assert(Economy.debit(30, "Compras: Loja de agricultura"))
	var before := Saves.current.duplicate(true)
	assert(not Economy.debit(999999))
	assert(not Economy.credit(0))
	assert(Saves.current == before)
	Saves.current["shipping_queue"] = [{"id": "ovo", "quantity": 2}, {"id": "madeira", "quantity": 3}]
	var paid := Economy.settle_shipping(28)
	assert(paid == 135)
	assert(Economy.settle_shipping(28) == 0)
	var summary := Economy.finance_summary()
	assert(summary["earned"] == 235 and summary["spent"] == 30 and summary["net"] == 205)
	assert(summary["income"]["Criação de animais"] == 120 and summary["income"]["Outros"] == 15)
	assert(summary["days"][0]["opening"] == 1000 and summary["days"][0]["closing"] == 1205)
	assert(Economy.snapshot() == {"earned": 735, "spent": 230})
	Saves.current["season"] = "Verão"
	Saves.current["day"] = 1
	assert(Economy.finance_day() == 29)
	assert(Economy.debit(50, "Construções e melhorias"))
	assert(Economy.finance_summary(1)["net"] == -50)
	assert(Economy.finance_summary(7)["net"] == 155)
	assert(Economy.finance_summary()["days"][0]["day"] == 29)
	assert(HISTORY.date_text(113) == "01 Primavera / Ano 2")
	Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.world_changed.emit()
	assert(Economy.finance_summary()["net"] == 155)
	assert(Economy.balance() == 1155)
	Saves.current = {"id": "finance_other", "player_stats": {"gold": 0}}
	Saves.world_changed.emit()
	assert(Economy.finance_summary()["days"].is_empty())
	Saves.current = {"id": "finance_shop", "season": "Verão", "player_stats": {"gold": 1000}}
	Saves.world_changed.emit()
	var inv := INV.new()
	inv.initialize("res://data/items/items_database.json", false)
	assert(Economy.shop_buy(inv, "agriculture", "semente_tomate", 2).is_empty())
	inv.inventory[0] = {"id": "ovo", "quantity": 2, "animal_quality": "Excelente"}
	inv._save_inventory()
	assert(Economy.shop_sell(inv, "animals", 0, inv.inventory[0].duplicate(true), 2).is_empty())
	assert(Economy.finance_summary()["expenses"]["Compras: Loja de agricultura"] == 60)
	assert(Economy.finance_summary()["income"]["Criação de animais"] == 180)
	assert(Economy.finance_summary()["net"] == 120)
	Saves.current = original
	Saves.world_changed.emit()
	print("Histórico financeiro V1.9: OK")
	quit()
