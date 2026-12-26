extends SceneTree
# godot --headless --path . --script res://tests/test_processor_hotbar.gd
# Usa o gerenciador real, os sprites e o banco de itens. Save somente em memória.
const Core = preload("res://scripts/processing/ProcessorCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Placeables = preload("res://scripts/world/PlaceableManager.gd")
const Farm = preload("res://scripts/world/FarmSoil.gd")
const FX = preload("res://scripts/processing/ProcessorInsertFX.gd")
const Visual = preload("res://scripts/world/StationVisual.gd")
const TEST_MAP := "res://tests/test_processor_hotbar.gd"
const TEST_WORLD := "processor_hotbar_test_memory_only"

class FakeGround extends Node2D:
	var tile_set: TileSet = TileSet.new()
	func map_to_local(cell: Vector2i) -> Vector2:
		return Vector2(cell) * 16.0 + Vector2(8, 8)
	func local_to_map(point: Vector2) -> Vector2i:
		return Vector2i(floori(point.x / 16.0), floori(point.y / 16.0))

class TestUI extends Control:
	var manager: Inventory = Inventory.new()
	var inventory: Array[Dictionary] = manager.inventory
	var item_db: Dictionary = {}
	var game_bold_font: Font = ThemeDB.fallback_font
	var refreshes := 0
	var inventory_visible := false
	var dragging := false
	var slot := 30
	var sounds := 0
	func get_selected_item() -> Dictionary:
		return inventory[slot].duplicate(true)
	func hotbar_inventory_index() -> int:
		return slot
	func _refresh_all() -> void:
		refreshes += 1
	func _craft_count(id: String) -> int:
		var count: int = 0
		for stack in inventory:
			if stack.get("id") == id: count += int(stack["quantity"])
		return count
	func _item_texture(_id: String, data: Dictionary) -> Texture2D:
		return load(str(data["icon"])) as Texture2D
	func _craft_control(value: String, p: Vector2, dims: Vector2, parent: Control) -> Button:
		var b := Button.new()
		b.text = value
		parent.add_child(b)
		b.position = p
		b.size = dims
		return b
	func _ui_sound(_id: String) -> void:
		sounds += 1

func _initialize() -> void:
	_run.call_deferred()

func _manager(ground: FakeGround, player: CharacterBody2D) -> Placeables:
	var m := Placeables.new()
	m.ground = ground
	m.player = player
	m.world_id = TEST_WORLD
	m.map_id = TEST_MAP
	m.storage_inventory._load_database()
	root.add_child(m)
	m.set_process(false)
	return m

func _enqueue(m: Placeables, ui: TestUI, id: String, material: String, amount: int, slot: int) -> void:
	m._furnace_tick_ms = -1 # sem variações de relógio durante os asserts
	var result: Dictionary = m.processor_enqueue(id, ui, material, amount, slot)
	assert(result.get("ok", false), str(result))

func _record(id: String, item_id: String, cell: Vector2i) -> Dictionary:
	return {"id": id, "item_id": item_id, "x": cell.x, "y": cell.y, "state": {}}

func _effects(m: Placeables) -> Array[Node]:
	var result: Array[Node] = []
	for child in m.get_children():
		if child is FX: result.append(child)
	return result

func _insert(m: Placeables, ui: TestUI, id: String) -> Dictionary:
	m._furnace_tick_ms = -1
	return m.processor_insert_hotbar(id, ui)

func _run() -> void:
	var saves := root.get_node("Saves")
	var old_save: Dictionary = saves.get("current")
	saves.set("current", {"id": TEST_WORLD})
	var ground := FakeGround.new()
	ground.tile_set.tile_size = Vector2i(16, 16)
	root.add_child(ground)
	var player := CharacterBody2D.new()
	root.add_child(player)
	var ui := TestUI.new()
	root.add_child(ui)
	ui.manager.world_id = TEST_WORLD
	ui.manager._load_database()
	ui.item_db = ui.manager.item_db
	for i in range(Inventory.SLOT_COUNT): ui.inventory.append({})
	ui.inventory[0] = {"id": "ovo", "quantity": 5}
	ui.inventory[30] = {"id": "ovo", "quantity": 21}
	ui.inventory[31] = {"id": "abobora", "quantity": 10}
	var m := _manager(ground, player)
	m.records = {"1": _record("1", "maquina_maionese", Vector2i(0, 1)), "2": _record("2", "composteira", Vector2i(1, 1))}
	m.next_id = 3
	for record in m.records.values(): m._spawn(record)
	for i in range(20):
		var result := _insert(m, ui, "1")
		assert(result["ok"] and result["handled"] and result["moved"] == 1)
		assert(Core.pending(m.records["1"]["state"]) == i + 1)
		if i == 0: m.advance_processors(10.0)
		assert(is_equal_approx(float(m.records["1"]["state"]["elapsed"]), 10.0))
	assert(ui.inventory[30]["quantity"] == 1 and ui.inventory[0]["quantity"] == 5)
	assert(_effects(m).size() == 20)
	var before: Array = ui.inventory.duplicate(true)
	assert(not _insert(m, ui, "1")["ok"] and ui.inventory == before and _effects(m).size() == 20)
	ui.slot = 31
	assert(not _insert(m, ui, "1")["handled"]) # material incompatível: abrir UI
	player.position = Vector2(500, 500)
	assert(not _insert(m, ui, "2")["ok"] and ui.inventory == before)
	player.position = Vector2.ZERO
	for i in range(5):
		assert(_insert(m, ui, "2")["ok"])
		var state: Dictionary = m.records["2"]["state"]
		assert(Core.pending(state) == i + 1)
		assert(Core.is_active(state) == (i == 4))
	assert(ui.inventory[31]["quantity"] == 5)
	assert(Core.reserved_for(m.records["2"]["state"], "abobora") == 0)
	m.advance_processors(45.0)
	assert(Core.ready_count(m.records["2"]["state"]) == 2)
	assert(FX.arc_point(Vector2.ZERO, Vector2(40, 0), 0.0, 12.0) == Vector2.ZERO)
	assert(FX.arc_point(Vector2.ZERO, Vector2(40, 0), 0.5, 12.0) == Vector2(20, -12))
	assert(FX.arc_point(Vector2.ZERO, Vector2(40, 0), 1.0, 12.0) == Vector2(40, 0))
	var fx := _effects(m)[0] as FX
	fx._process(FX.FLIGHT_SECONDS)
	assert(ui.sounds == 1 and fx.emitted)
	var visual := m.station_visuals["1"] as Visual
	assert(visual.receive_start == m.station_visual_clock)
	var base_position := visual.target.position
	visual.update_visual(m.station_visual_clock + Visual.RECEIVE_SECONDS * 0.5)
	assert(visual.target.position.y < base_position.y)
	visual.update_visual(m.station_visual_clock + Visual.RECEIVE_SECONDS + 0.01)
	assert(visual.target.position == base_position)
	ui.slot = 32 # mão vazia
	assert(not _insert(m, ui, "1")["handled"])
	m.free()
	ui.free()
	player.free()
	ground.free()
	saves.set("current", old_save)
	print("Processor hotbar: OK")
	quit()
