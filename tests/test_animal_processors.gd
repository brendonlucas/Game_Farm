extends SceneTree
# godot --headless --path . --script res://tests/test_animal_processors.gd
# Usa o gerenciador real, os sprites e o banco de itens. Save somente em memória.
const Core = preload("res://scripts/processing/ProcessorCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Placeables = preload("res://scripts/world/PlaceableManager.gd")
const Visual = preload("res://scripts/world/StationVisual.gd")
const PanelScript = preload("res://scripts/processing/ProcessorPanel.gd")
const TEST_MAP := "res://tests/test_animal_processors.gd"
const TEST_WORLD := "processor_test_memory_only"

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
		pass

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
	ui.inventory[30] = {"id": "ovo", "quantity": 25}
	ui.inventory[31] = {"id": "leite", "quantity": 3}
	var m := _manager(ground, player)
	m.records = {"1": _record("1", "maquina_maionese", Vector2i(0, 1)), "2": _record("2", "maquina_queijo", Vector2i(1, 1)), "3": _record("3", "maquina_maionese", Vector2i(2, 1))}
	m.next_id = 4
	for record in m.records.values(): m._spawn(record)
	assert(m.processor_at(Vector2(8, 24)) == "1")
	assert(m.processor_at(Vector2(24, 24)) == "2")
	assert(Core.recipes("maquina_maionese").size() == 1)
	assert(Core.recipes("maquina_queijo").size() == 1)
	assert(Core.recipe("maquina_maionese", "ovo")["seconds"] == 40)
	assert(Core.recipe("maquina_queijo", "leite")["seconds"] == 60)
	assert(Core.recipe("maquina_maionese", "leite").is_empty())
	assert(Core.recipe("maquina_queijo", "ovo").is_empty())
	for id in ["1", "2", "3"]:
		var effect := m.station_visuals[id] as Visual
		assert(effect.frame_textures.size() == Visual.FRAME_COUNT)
	_enqueue(m, ui, "1", "ovo", 20, 30)
	m._furnace_tick_ms = -1
	assert(not m.processor_enqueue("1", ui, "ovo", 1, 30)["ok"])
	assert(ui.inventory[30]["quantity"] == 5)
	_enqueue(m, ui, "2", "leite", 2, 31)
	m.advance_processors(10.0)
	_enqueue(m, ui, "3", "ovo", 1, 30)
	m.advance_processors(30.0)
	var a: Dictionary = m.processor_status("1", ui)
	var b: Dictionary = m.processor_status("2", ui)
	var c: Dictionary = m.processor_status("3", ui)
	assert(a["ready"] == 1 and a["pending"] == 19)
	assert(b["ready"] == 0 and b["state"]["elapsed"] == 40.0)
	assert(c["ready"] == 0 and c["state"]["elapsed"] == 30.0)
	assert(Core.remaining_seconds(a["state"], "maquina_maionese") == 760.0)
	var panel := PanelScript.new()
	ui.add_child(panel)
	panel.set_process(false)
	panel.setup(ui, m, "2", b)
	assert(panel.recipes.size() == 1 and panel.animal_stock_label.text == "0 produto(s) pronto(s)")
	assert(panel.queue_time_label.text == "Fila: 1m 20s")
	assert(panel.progress.value > 66.0 and panel.progress.value < 67.0)
	panel.free()
	m._tick_station_visuals(0.1)
	var visual := m.station_visuals["1"] as Visual
	assert(visual.processor_active and visual.processor_ready and visual.product_badge.visible)
	m._furnace_tick_ms = -1
	assert(m.processor_cancel("1", ui)["moved"] == 18)
	assert(ui.inventory[30]["quantity"] == 22)
	assert(m.processor_status("1", ui)["pending"] == 1)
	assert(Placeables._state_blocks_removal("maquina_maionese", m.records["1"]["state"]))
	# Reload do snapshot real; não toca nos arquivos de save.
	var snapshot: Dictionary = JSON.parse_string(JSON.stringify(saves.get("current")))
	m.free()
	saves.set("current", snapshot)
	m = _manager(ground, player)
	m._restore()
	assert(m.load_error.is_empty() and m.records.size() == 3)
	assert(m.processor_status("2", ui)["state"]["elapsed"] == 40.0)
	m.advance_processors(20.0)
	assert(m.processor_status("2", ui)["ready"] == 1)
	assert(m.processor_status("3", ui)["ready"] == 1)
	m.advance_processors(20.0)
	assert(m.processor_status("1", ui)["ready"] == 2)
	m._tick_station_visuals(0.1)
	visual = m.station_visuals["1"] as Visual
	assert(not visual.processor_active and visual.processor_ready and visual.product_badge.visible)
	assert(visual.target.texture == visual.idle)
	# Coleta parcial: apenas uma unidade cabe, a outra continua na máquina.
	for i in range(Inventory.SLOT_COUNT):
		ui.inventory[i] = {"id": "madeira", "quantity": ui.manager._max_stack("madeira")}
	ui.inventory[30] = {"id": "maionese", "quantity": ui.manager._max_stack("maionese") - 1}
	m._furnace_tick_ms = -1
	var collected := m.processor_collect("1", ui)
	assert(collected["ok"] and collected["moved"] == 1 and Core.ready_count(collected["state"]) == 1)
	assert(visual.product_badge.visible and visual.product_badge.amount.text == "1")
	m._furnace_tick_ms = -1
	assert(not m.processor_collect("1", ui)["ok"])
	ui.inventory[31] = {}
	m._furnace_tick_ms = -1
	assert(m.processor_collect("1", ui)["moved"] == 1)
	assert(ui.inventory[31]["id"] == "maionese")
	assert(not Placeables._state_blocks_removal("maquina_maionese", m.records["1"]["state"]))
	m._tick_station_visuals(0.1)
	assert(not visual.product_badge.visible)
	# Queijo: conclusão independente e coleta.
	m.advance_processors(40.0)
	ui.inventory[32] = {}
	m._furnace_tick_ms = -1
	assert(m.processor_collect("2", ui)["moved"] == 2)
	assert(ui.inventory[32]["id"] == "queijo" and ui.inventory[32]["quantity"] == 2)
	assert(m.records["2"]["state"].is_empty())
	m.free()
	ui.free()
	player.free()
	ground.free()
	saves.set("current", old_save)
	print("AnimalProcessors: OK")
	quit()
