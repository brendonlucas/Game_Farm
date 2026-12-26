extends SceneTree
const Placeables = preload("res://scripts/world/PlaceableManager.gd")
const Core = preload("res://scripts/processing/ProcessorCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Storage = preload("res://scripts/storage/StorageCore.gd")
const Manager = preload("res://autoload/CursorManager.gd")

class FakeGround extends Node2D:
	var tile_set: TileSet = TileSet.new()
	func map_to_local(cell: Vector2i) -> Vector2:
		return Vector2(cell) * 16.0 + Vector2(8, 8)
	func local_to_map(point: Vector2) -> Vector2i:
		return Vector2i(floori(point.x / 16.0), floori(point.y / 16.0))

class FakeUI extends Node:
	var manager: Inventory = Inventory.new()
	var inventory: Array[Dictionary] = manager.inventory
	func hotbar_inventory_index() -> int:
		return 30

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for id in ["bancada_trabalho", "ferreiro_1", "ferreiro_2", "carpintaria", "estacao_culinaria"]:
		assert(Placeables.station_cursor_kind(id) == "craft")
	for id in ["fornalha_1", "fornalha_2"]:
		assert(Placeables.station_cursor_kind(id) == "fire")
	for id in Core.MACHINES:
		assert(Placeables.station_cursor_kind(id) == "machine")
	for id in ["bau_madeira", "bau_reforcado"]:
		assert(Placeables.station_cursor_kind(id) == "chest")
	assert(Placeables.station_cursor_kind("luminaria") == "")
	for cursor in ["craft", "fire", "machine", "chest", "insert", "remove", "blocked"]:
		assert(Manager.valid_cursor(cursor))
	assert(Placeables.station_shift_cursor("machine", true, true, true) == "insert")
	assert(Placeables.station_shift_cursor("machine", true, false, true) == "blocked")
	assert(Placeables.station_shift_cursor("machine", false, false, true) == "remove")
	assert(Placeables.station_shift_cursor("chest", false, false, false) == "blocked")
	var ground := FakeGround.new()
	ground.tile_set.tile_size = Vector2i(16, 16)
	root.add_child(ground)
	var player := CharacterBody2D.new()
	root.add_child(player)
	var ui := FakeUI.new()
	root.add_child(ui)
	ui.manager._load_database()
	for i in range(Inventory.SLOT_COUNT): ui.inventory.append({})
	var saves: Node = root.get_node("Saves")
	var world: String = str(saves.get("current").get("id", ""))
	ui.manager.world_id = world
	var m := Placeables.new()
	m.ground = ground
	m.player = player
	m.world_id = world
	m.map_id = "res://tests/test_station_cursor.gd"
	root.add_child(m)
	m.set_process(false)
	var obj := Node2D.new()
	m.add_child(obj)
	m.object_nodes["1"] = obj
	m.records["1"] = {"id": "1", "item_id": "maquina_maionese", "x": 0, "y": 1, "state": {}}
	m.occupied[Vector2i(0,1)] = "1"
	assert(m.object_at(Vector2(8,24)) == "1")
	ui.inventory[30] = {"id": "ovo", "quantity": 21}
	var before: Array = ui.inventory.duplicate(true)
	assert(m.station_cursor("1", ui, ui.inventory[30], false, false) == "machine")
	assert(m.station_cursor("1", ui, ui.inventory[30], true, false) == "insert")
	assert(m.station_cursor("1", ui, ui.inventory[30], true, true) == "blocked")
	assert(m.station_cursor("1", ui, {}, true, false) == "remove")
	assert(ui.inventory == before and m.records["1"]["state"].is_empty())
	var full: Dictionary = Core.enqueue({}, "maquina_maionese", ui.manager, "ovo", 20, 30)
	assert(full.get("ok", false))
	m.records["1"]["state"] = full["state"]
	assert(m.station_cursor("1", ui, ui.inventory[30], true, false) == "blocked")
	assert(m.station_cursor("1", ui, {}, true, false) == "blocked")
	player.position = Vector2(500, 0)
	assert(m.station_cursor("1", ui, {}, false, false) == "machine")
	assert(m.station_cursor("1", ui, ui.inventory[30], true, false) == "blocked")
	player.position = Vector2.ZERO
	m.records["1"]["item_id"] = "bau_madeira"
	var chest: Dictionary = Storage.make_state("bau_madeira")
	m.records["1"]["state"] = chest
	assert(m.station_cursor("1", ui, {}, true, false) == "remove")
	chest["slots"][0] = {"id": "pedra", "quantity": 1}
	assert(m.station_cursor("1", ui, {}, true, false) == "blocked")
	chest["slots"][0] = {}
	for i in range(Inventory.SLOT_COUNT): ui.inventory[i] = {"id": "pedra", "quantity": 999}
	var full_inventory: Array = ui.inventory.duplicate(true)
	assert(m.station_cursor("1", ui, {}, true, false) == "blocked")
	assert(ui.inventory == full_inventory and Storage.is_empty(chest))
	m.free()
	ui.free()
	player.free()
	ground.free()
	print("Cursor V1.3: contextos, Shift, alcance, fila e remoção OK")
	quit()
