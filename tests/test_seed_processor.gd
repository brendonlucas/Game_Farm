extends SceneTree
# godot --headless --path . --script res://tests/test_seed_processor.gd
# Usa o gerenciador real, os sprites e o banco de itens. Save somente em memória.
const Core = preload("res://scripts/processing/ProcessorCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Placeables = preload("res://scripts/world/PlaceableManager.gd")
const Farm = preload("res://scripts/world/FarmSoil.gd")
const PanelScript = preload("res://scripts/processing/ProcessorPanel.gd")
const TEST_MAP := "res://tests/test_seed_processor.gd"
const TEST_WORLD := "seed_processor_test_memory_only"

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
	assert(Core.recipes("gerador_sementes").size() == 23)
	for crop in Core.CROPS:
		var recipe: Dictionary = Core.recipe("gerador_sementes", crop)
		var seed := str(recipe["output"])
		assert(seed == "semente_" + crop and Farm.CROPS[seed]["id"] == crop)
		assert(recipe["cost"] == 1 and recipe["min"] == 2 and recipe["max"] == 3 and recipe["seconds"] == 25)
		assert(ui.item_db.has(crop) and ui.item_db.has(seed))
		assert(ResourceLoader.exists(str(ui.item_db[seed]["icon"])))
	for wrong in ["ovo", "maca", "semente_tomate", "madeira"]:
		assert(Core.recipe("gerador_sementes", wrong).is_empty())
	ui.inventory[30] = {"id": "tomate", "quantity": 21}
	ui.inventory[31] = {"id": "cenoura", "quantity": 5}
	var m := _manager(ground, player)
	m.records = {"1": _record("1", "gerador_sementes", Vector2i(0, 1))}
	m.next_id = 2
	m._spawn(m.records["1"])
	_enqueue(m, ui, "1", "tomate", 2, 30)
	m.advance_processors(10.0)
	_enqueue(m, ui, "1", "cenoura", 3, 31)
	var status: Dictionary = m.processor_status("1", ui)
	var state: Dictionary = status["state"]
	assert(state["elapsed"] == 10.0 and status["pending"] == 5)
	assert(Core.remaining_seconds(state, "gerador_sementes") == 115.0)
	var expected: Dictionary = {}
	for job in state["queue"]:
		var id := "semente_" + str(job["input"])
		var amount := int(job["output_quantity"])
		assert(amount in [2, 3])
		expected[id] = int(expected.get(id, 0)) + amount
	var panel := PanelScript.new()
	ui.add_child(panel)
	panel.set_process(false)
	panel.setup(ui, m, "1", status)
	assert(panel.recipes.size() == 23 and panel.queue_icons.size() == 20)
	assert(panel.seed_summary_label.text.contains("5 colheita(s)"))
	assert(panel.active_label.text.contains(str(state["queue"][0]["output_quantity"]) + " ×"))
	assert(panel.queue_icons[2].tooltip_text.contains(ui.item_db["semente_cenoura"]["name"]))
	panel._adjust(2)
	assert(panel.plan_label.text.contains("6–9 sementes"))
	panel.free()
	# Recarregar não muda o sorteio, nem a ordem, nem o progresso.
	var snapshot: Dictionary = JSON.parse_string(JSON.stringify(saves.get("current")))
	m.free()
	saves.set("current", snapshot)
	m = _manager(ground, player)
	m._restore()
	assert(m.load_error.is_empty())
	status = m.processor_status("1", ui)
	assert(status["state"]["elapsed"] == 10.0 and status["pending"] == 5)
	m.advance_processors(115.0)
	status = m.processor_status("1", ui)
	assert(status["state"]["ready"] == expected and status["pending"] == 0)
	m._furnace_tick_ms = -1
	assert(m.processor_collect("1", ui)["moved"] == int(expected["semente_tomate"]) + int(expected["semente_cenoura"]))
	assert(ui._craft_count("semente_tomate") == expected["semente_tomate"])
	assert(ui._craft_count("semente_cenoura") == expected["semente_cenoura"])
	assert(m.records["1"]["state"].is_empty())
	# Enche a fila e verifica que cliques extras não consomem material.
	_enqueue(m, ui, "1", "tomate", 18, 30)
	_enqueue(m, ui, "1", "cenoura", 2, 31)
	var before: Array = ui.inventory.duplicate(true)
	m._furnace_tick_ms = -1
	assert(not m.processor_enqueue("1", ui, "tomate", 1)["ok"] and ui.inventory == before)
	m.advance_processors(25.0)
	assert(m.processor_status("1", ui)["pending"] == 19)
	m._furnace_tick_ms = -1
	assert(m.processor_cancel("1", ui)["moved"] == 18)
	assert(m.processor_status("1", ui)["pending"] == 1)
	m.free()
	ui.free()
	player.free()
	ground.free()
	saves.set("current", old_save)
	print("SeedProcessor: OK")
	quit()
