extends SceneTree
# godot --headless --path . --script res://tests/test_shop_detail_v1_10_4.gd
const INV = preload("res://scripts/inventory/InventoryManager.gd")
const SHOP = preload("res://scripts/economy/ShopPanel.gd")

class FakeUI extends Control:
	var manager: INV
	var item_db: Dictionary
	var dragging := false
	var game_bold_font: Font

func _initialize() -> void:
	_run.call_deferred()

func _find(panel, id: String) -> int:
	for i in range(panel._list.item_count):
		if panel._list.get_item_metadata(i)["id"] == id:
			return i
	return -1

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "shop_detail_test", "season": "Primavera", "player_stats": {"gold": 10000}, "shop_daily_purchases": {"agriculture": {"semente_cenoura": 30}}}
	Saves.world_changed.emit()
	var ui := FakeUI.new()
	ui.manager = INV.new()
	ui.manager.initialize("res://data/items/items_database.json", false)
	ui.item_db = ui.manager.item_db
	root.add_child(ui)
	ui.size = Vector2(1280, 720)
	var panel := SHOP.new()
	ui.add_child(panel)
	panel.setup(ui, "agriculture")
	assert(panel._detail_fields.size() == 4)
	assert(panel._description.scroll_active)
	assert(panel._trade_button.disabled)
	var tomato := _find(panel, "semente_tomate")
	assert(tomato >= 0)
	panel._select(tomato)
	assert(panel._status_label.text == "Fora de estação")
	assert(panel._season_label.text.contains("Verão"))
	assert(panel._total.text == "Fora de estação")
	assert(panel._trade_button.disabled)
	var carrot := _find(panel, "semente_cenoura")
	assert(carrot >= 0)
	panel._select(carrot)
	assert(panel._status_label.text == "Esgotado")
	assert(panel._trade_button.disabled)
	Saves.current["season"] = "Verão"
	Economy.restock_shops()
	panel._refresh()
	panel._select(_find(panel, "semente_tomate"))
	assert(panel._status_label.text == "Disponível para compra")
	assert(panel._detail_fields["price"].text == "%d G" % Economy.buy_price("semente_tomate"))
	assert(panel._description.text == ui.item_db["semente_tomate"]["description"])
	panel._quantity.value = 2
	assert(panel._total.text == "%d G" % Economy.shop_quote_buy("agriculture", "semente_tomate", 2))
	assert(not panel._trade_button.disabled)
	assert(Economy.debit(Economy.balance()))
	panel._update_quote()
	assert(panel._total.text == "Ouro insuficiente")
	assert(panel._trade_button.disabled)
	panel.close()
	ui.queue_free()
	Saves.current = original
	Saves.world_changed.emit()
	print("Ficha de produtos V1.10.4: OK")
	quit()
