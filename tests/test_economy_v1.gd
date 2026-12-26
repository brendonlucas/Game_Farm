extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "economy_test", "name": "Teste", "farm": "Teste", "player_stats": {"gold": 100}}
	Saves.world_changed.emit()
	assert(Economy.item_ids().size() == 245)
	for id in Economy.item_ids():
		var price := Economy.sell_price({"id": id})
		assert(price > 0)
		var buy := Economy.buy_price(str(id))
		assert(buy == 0 or buy >= price)
	assert(Economy.sell_price({"id": "ovo"}) == 60)
	assert(Economy.sell_price({"id": "ovo", "animal_quality": "Superior"}) == 75)
	assert(Economy.sell_price({"id": "leite", "animal_quality": "Excelente"}) == 150)
	assert(Economy.sell_price({"id": "madeira", "animal_quality": "Excelente"}) == 5)
	assert(Economy.quote_sale({"id": "ovo", "animal_quality": "Superior"}, 4) == 300)
	assert(Economy.quote_purchase("trigo", 2) == 70)
	assert(Economy.quote_purchase("maionese", 1) == 0)
	assert(Economy.quote_sale({"id": "inexistente"}, 1) == 0)
	assert(Economy.quote_sale({"id": "ovo"}, -1) == 0)
	assert(not Economy.debit(101))
	assert(not Economy.credit(-1))
	assert(Economy.credit(75))
	assert(Economy.debit(60))
	assert(Economy.balance() == 115)
	assert(Economy.snapshot() == {"earned": 75, "spent": 60})
	Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.world_changed.emit()
	assert(Economy.balance() == 115)
	assert(Economy.snapshot() == {"earned": 75, "spent": 60})
	Saves.current = {"id": "economy_other", "name": "Outro", "farm": "Teste"}
	Saves.world_changed.emit()
	assert(Economy.balance() == 0)
	assert(Economy.snapshot() == {"earned": 0, "spent": 0})
	Saves.current = before
	Saves.world_changed.emit()
	print("Economia V1.0: OK")
	quit()
