extends SceneTree
# godot --headless --path . --script res://tests/test_jam_and_station_hover.gd
# Usa o gerenciador real, os sprites e o banco de itens. Save somente em memória.
const Core = preload("res://scripts/processing/ProcessorCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Placeables = preload("res://scripts/world/PlaceableManager.gd")
const Visual = preload("res://scripts/world/StationVisual.gd")
const PanelScript = preload("res://scripts/processing/ProcessorPanel.gd")
const TEST_MAP := "res://tests/test_jam_and_station_hover.gd"
const TEST_WORLD := "jam_hover_test_memory_only"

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
	func get_selected_item() -> Dictionary:
		return {}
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
	# Todos os sabores devem resolver para itens e ícones distintos.
	assert(Core.recipes("maquina_geleia").size() == 7)
	for fruit in Core.FRUITS:
		var recipe: Dictionary = Core.recipe("maquina_geleia", fruit)
		assert(recipe["output"] == "geleia_" + fruit and recipe["seconds"] == 60)
		assert(recipe["cost"] == 1 and recipe["min"] == 1 and recipe["max"] == 1)
		assert(ui.item_db.has(fruit) and ui.item_db.has(recipe["output"]))
		assert(ResourceLoader.exists(str(ui.item_db[recipe["output"]]["icon"])))
	assert(Core.recipe("maquina_geleia", "ovo").is_empty())
	assert(Core.recipe("maquina_geleia", "tomate").is_empty())
	ui.inventory[30] = {"id": "maca", "quantity": 10}
	ui.inventory[31] = {"id": "manga", "quantity": 10}
	ui.inventory[32] = {"id": "coco", "quantity": 10}
	var m := _manager(ground, player)
	m.records = {"1": _record("1", "maquina_geleia", Vector2i(0, 1))}
	m.next_id = 2
	m._spawn(m.records["1"])
	_enqueue(m, ui, "1", "maca", 2, 30)
	m.advance_processors(25.0)
	_enqueue(m, ui, "1", "manga", 1, 31)
	_enqueue(m, ui, "1", "coco", 1, 32)
	var state: Dictionary = m.processor_status("1", ui)["state"]
	assert(state["elapsed"] == 25.0 and state["queue"].size() == 4)
	assert(Core.remaining_seconds(state, "maquina_geleia") == 215.0)
	m.advance_processors(95.0)
	state = m.processor_status("1", ui)["state"]
	assert(state["ready"] == {"geleia_maca": 2} and state["queue"][0]["input"] == "manga")
	m.advance_processors(60.0)
	var status: Dictionary = m.processor_status("1", ui)
	assert(status["ready"] == 3 and status["pending"] == 1)
	assert(status["state"]["ready"] == {"geleia_maca": 2, "geleia_manga": 1})
	var panel := PanelScript.new()
	ui.add_child(panel)
	panel.set_process(false)
	panel.setup(ui, m, "1", status)
	assert(panel.recipes.size() == 7 and panel.queue_time_label.text == "Fila: 1m 00s")
	assert(panel.ready_heading.text == "PRODUTOS PRONTOS • 2 sabor(es) • 3 un.")
	assert(panel.queue_icons[0].tooltip_text.contains("Geleia de coco"))
	assert(panel.active_label.text.contains("Geleia de coco"))
	panel.free()
	# Recarrega o snapshot sem escrever em disco.
	var snapshot: Dictionary = JSON.parse_string(JSON.stringify(saves.get("current")))
	m.free()
	saves.set("current", snapshot)
	m = _manager(ground, player)
	m._restore()
	assert(m.load_error.is_empty())
	m.advance_processors(60.0)
	status = m.processor_status("1", ui)
	assert(status["state"]["ready"] == {"geleia_maca": 2, "geleia_manga": 1, "geleia_coco": 1})
	m._furnace_tick_ms = -1
	assert(m.processor_collect("1", ui)["moved"] == 4)
	assert(ui._craft_count("geleia_maca") == 2 and ui._craft_count("geleia_manga") == 1 and ui._craft_count("geleia_coco") == 1)
	assert(m.records["1"]["state"].is_empty())
	# Todas as 12 estações/máquinas, longe do jogador. Não alteram a regra de alcance.
	var all_stations: Array = Visual.STATIONS + Visual.FURNACES + Visual.PROCESSORS
	assert(all_stations.size() == 12)
	m.ghost = Node2D.new()
	m.add_child(m.ghost)
	for i in range(all_stations.size()):
		var id := str(i + 2)
		var item_id := str(all_stations[i])
		var anchor := Vector2i(30 + i * 4, 10)
		m.records[id] = _record(id, item_id, anchor)
		m._spawn(m.records[id])
		var node := m.object_nodes[id] as Node2D
		var sprite := node.get_node("ObjectSprite") as Sprite2D
		var point := sprite.to_global(sprite.get_rect().get_center())
		assert(not m._in_reach(m._bounds(item_id, anchor)))
		assert(m.station_hover_at(point) == id)
		m.update_preview(ui, false, point, true)
		assert(m.chest_hover_id == id and m.chest_hover_label.visible and m.chest_hover_outline.visible)
		assert(m.chest_hover_label.text == str(ui.item_db[item_id]["name"]))
		assert(m.chest_hover_outline.get_parent() == sprite and not m.ghost.visible)
		assert(m.chest_hover_outline.texture.get_size() == sprite.texture.get_size() + Vector2(2, 2))
		if Core.supports(item_id): assert(not m.processor_status(id, ui)["ok"])
		else: assert(not m.station_context(id, ui)["ok"])
		# Quadros animados: máscara apenas do quadro, não da faixa do atlas.
		var effect := m.station_visuals[id] as Visual
		assert(effect.frame_textures.size() == Visual.FRAME_COUNT)
		sprite.texture = effect.frame_textures[3]
		assert(m._show_station_hover(id))
		assert(m.chest_hover_outline.texture.get_size() == sprite.texture.get_size() + Vector2(2, 2))
		m.update_preview(ui, true, point)
		assert(not m.chest_hover_label.visible and not m.chest_hover_outline.visible)
		m.update_preview(ui, false, point)
		assert(m.chest_hover_label.visible)
		m.update_preview(ui, false, Vector2(-900, -900))
		assert(not m.chest_hover_label.visible and not m.chest_hover_outline.visible)
	m.free()
	ui.free()
	player.free()
	ground.free()
	saves.set("current", old_save)
	print("JamAndStationHover: OK")
	quit()
