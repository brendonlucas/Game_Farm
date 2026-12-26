extends SceneTree
# godot --headless --path . --script res://tests/test_shop_panel_v1_4.gd
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const ShopPanel = preload("res://scripts/economy/ShopPanel.gd")

class FakeUI extends Control:
	var manager: Inventory
	var item_db: Dictionary
	var dragging := false
	var game_bold_font: Font
	var refreshed := 0
	func _refresh_all() -> void:
		refreshed += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "shop_panel_test", "name": "Teste", "farm": "Teste", "player_stats": {"gold": 1000}}
	Saves.world_changed.emit()
	var ui := FakeUI.new()
	ui.manager = Inventory.new()
	ui.manager.initialize("res://data/items/items_database.json", false)
	ui.item_db = ui.manager.item_db
	root.add_child(ui)
	ui.size = Vector2(1280, 720)
	ui.manager.inventory[0] = {"id": "ovo", "quantity": 3, "animal_quality": "Excelente"}
	ui.manager._save_inventory()
	var panel := ShopPanel.new()
	ui.add_child(panel)
	panel.setup(ui, "animals")
	assert(panel._list.item_count == 4)
	panel._search.text = "trigo"
	panel._refresh()
	assert(panel._list.item_count == 1)
	panel._select(0)
	panel._quantity.value = 2
	var before := Economy.balance()
	panel._trade()
	assert(Economy.balance() == before - Economy.shop_quote_buy("animals", "trigo", 2))
	assert(ui.refreshed == 1)
	assert(Economy.shop_stock("animals", "trigo") == 28)
	assert(panel._selection["stock"] == 28)
	panel._search.text = ""
	panel._switch(true)
	var egg_row := -1
	for i in range(panel._list.item_count):
		if panel._list.get_item_metadata(i)["id"] == "ovo": egg_row = i
	assert(egg_row >= 0)
	panel._select(egg_row)
	assert(panel._quantity.max_value == 3)
	panel._quantity.value = 2
	before = Economy.balance()
	panel._trade()
	assert(Economy.balance() == before + 180)
	assert(ui.manager.inventory[0]["quantity"] == 1)
	assert(ui.manager.inventory[0]["animal_quality"] == "Excelente")
	panel._search.text = "sem resultado 123"
	panel._refresh()
	assert(panel._list.item_count == 0 and panel._trade_button.disabled)
	panel._switch(false)
	panel._search.text = "ovo"
	panel._refresh()
	panel._select(0)
	assert(Economy.debit(Economy.balance()))
	panel._update_quote()
	assert(panel._trade_button.disabled)
	panel.close()
	assert(not panel.visible)
	ui.queue_free()
	Saves.current = original
	Saves.world_changed.emit()
	print("Interface de lojas V1.4: OK")
	quit()
