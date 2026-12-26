extends SceneTree
# godot --headless --path . --script res://tests/test_village_trade_v1_9.gd
const MAP = preload("res://scripts/maps/MapManager.gd")
const INV = preload("res://scripts/inventory/InventoryManager.gd")

class FakeUI extends Control:
	var manager: INV
	var item_db: Dictionary
	var dragging := false
	var inventory_visible := false
	var game_bold_font: Font
	func _refresh_all() -> void:
		pass

class FakeController extends Node:
	func is_busy() -> bool:
		return false

class FakePlayer extends CharacterBody2D:
	func update_animation(_direction: Vector2) -> void:
		pass

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "village_trade_test", "season": "Primavera", "player_stats": {"gold": 10000}}
	Saves.world_changed.emit()
	var ui := FakeUI.new()
	ui.manager = INV.new()
	ui.manager.initialize("res://data/items/items_database.json", false)
	ui.item_db = ui.manager.item_db
	ui.add_to_group("player_inventory_ui")
	root.add_child(ui)
	var maps := MAP.new()
	maps.add_to_group("map_manager")
	root.add_child(maps)
	maps._build_entry_prompt()
	var player := FakePlayer.new()
	root.add_child(player)
	var camera := Camera2D.new()
	player.add_child(camera)
	var controller := FakeController.new()
	root.add_child(controller)
	maps._player = player
	maps._camera = camera
	maps._controller = controller
	var ids := {"general_store": "agriculture", "carpentry": "carpenter", "blacksmith": "blacksmith", "animal_shop": "animals", "tavern": "tavern"}
	assert(MAP.catalog_for_building("fishing").is_empty())
	for id in ids:
		var catalog: String = ids[id]
		assert(MAP.catalog_for_building(id) == catalog)
		assert(not Economy.shop_catalog(catalog).is_empty())
		var scene := load("res://scenes/world/village/interiors/%s.tscn" % id) as PackedScene
		var room := scene.instantiate() as Node2D
		root.add_child(room)
		maps._shop_room = room
		maps._shop_id = id
		var customer: Vector2 = room.call("customer_point")
		assert(room.call("valid_foot", customer))
		player.global_position = room.to_global(customer + Vector2(0, 31)) - MAP.FOOT
		assert(maps._near_shop_counter().is_empty())
		maps._open_counter_shop(catalog)
		assert(not is_instance_valid(maps._trade_panel) and not paused)
		player.global_position = room.to_global(customer) - MAP.FOOT
		assert(maps._near_shop_counter() == catalog)
		ui.inventory_visible = true
		assert(maps._near_shop_counter().is_empty())
		ui.inventory_visible = false
		maps._open_counter_shop("fishing")
		assert(not paused)
		maps._open_counter_shop(catalog)
		assert(paused and is_instance_valid(maps._trade_panel))
		var panel = maps._trade_panel
		assert(panel.shop_id == catalog and panel.can_process())
		assert(maps._near_shop_counter().is_empty())
		if id == "general_store":
			var carrot := -1
			for i in range(panel._list.item_count):
				if panel._list.get_item_metadata(i)["id"] == "semente_cenoura": carrot = i
			assert(carrot >= 0)
			panel._select(carrot)
			var gold := Economy.balance()
			var stock := Economy.shop_stock(catalog, "semente_cenoura")
			assert(not panel._trade_button.disabled)
			panel._trade()
			assert(Economy.balance() == gold - Economy.buy_price("semente_cenoura"))
			assert(Economy.shop_stock(catalog, "semente_cenoura") == stock - 1)
		elif id == "animal_shop":
			panel._open_animal_shop()
			assert(is_instance_valid(panel._animal_shop))
			panel._animal_shop.close()
			assert(paused and panel._animal_shop == null)
		elif id == "carpentry":
			panel._open_construction_shop()
			assert(is_instance_valid(panel._construction_shop))
			panel._construction_shop.close()
			assert(paused and panel._construction_shop == null)
		panel.close()
		assert(not paused and maps._trade_panel == null)
		maps._shop_room = null
		room.free()
	assert(not MAP.counter_in_range(Vector2(INF, INF), Vector2.ZERO))
	maps.free()
	player.free()
	controller.free()
	ui.free()
	Saves.current = original
	Saves.world_changed.emit()
	print("Comércio da vila V1.9: OK")
	quit()
