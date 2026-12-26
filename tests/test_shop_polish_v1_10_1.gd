extends SceneTree
# godot --headless --path . --script res://tests/test_shop_polish_v1_10_1.gd
const INV = preload("res://scripts/inventory/InventoryManager.gd")
const SHOP = preload("res://scripts/economy/ShopPanel.gd")

class FakeUI extends Control:
	var manager: INV
	var item_db: Dictionary
	var dragging := false
	var game_bold_font: Font

func _initialize() -> void:
	_run.call_deferred()

func _check_order(panel) -> void:
	var reached_unavailable := false
	for i in range(panel._list.item_count):
		var entry: Dictionary = panel._list.get_item_metadata(i)
		var unavailable: bool = panel._buy_unavailable(entry)
		if unavailable:
			reached_unavailable = true
			assert(panel._list.get_item_custom_fg_color(i) == SHOP.UNAVAILABLE_INK)
			assert(panel._list.get_item_icon_modulate(i) == SHOP.UNAVAILABLE_ICON)
		else:
			assert(not reached_unavailable, "Produto disponível abaixo de indisponível")
			assert(panel._list.get_item_icon_modulate(i) == Color.WHITE)

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "shop_polish_test", "season": "Primavera", "player_stats": {"gold": 10000}, "shop_daily_purchases": {"agriculture": {"semente_cenoura": 30}}}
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
	assert(panel._list.item_count > 0)
	assert(panel._category.get_popup().theme.has_stylebox("panel", "PopupMenu"))
	assert(panel._list.has_theme_stylebox_override("hovered"))
	_check_order(panel)
	var sold_out := -1
	var out_of_season := -1
	for i in range(panel._list.item_count):
		var entry: Dictionary = panel._list.get_item_metadata(i)
		if entry["id"] == "semente_cenoura": sold_out = i
		if entry["id"] == "semente_tomate": out_of_season = i
	assert(sold_out >= 0 and out_of_season >= 0)
	assert(panel._list.get_item_text(sold_out).contains("Esgotado"))
	assert(panel._list.get_item_text(out_of_season).contains("Fora de estação"))
	panel._select(out_of_season)
	assert(panel._trade_button.disabled)
	panel._search.text = "semente"
	panel._refresh()
	_check_order(panel)
	assert(panel._selection.get("id") == "semente_tomate")
	Saves.current["season"] = "Verão"
	Economy.restock_shops()
	panel._refresh()
	_check_order(panel)
	assert(panel._selection.get("id") == "semente_tomate")
	assert(not panel._trade_button.disabled)
	panel.close()
	ui.queue_free()
	Saves.current = original
	Saves.world_changed.emit()
	print("Polimento das lojas V1.10.1: OK")
	quit()
