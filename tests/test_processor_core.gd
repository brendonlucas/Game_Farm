extends SceneTree
# godot --headless --path . --script res://tests/test_processor_core.gd
const Core = preload("res://scripts/processing/ProcessorCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Placeables = preload("res://scripts/world/PlaceableManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _inventory() -> Inventory:
	var inv := Inventory.new()
	inv._load_database()
	assert(not inv.item_db.is_empty())
	# Todos os produtos precisam estar registrados no banco real.
	for machine in Core.MACHINES:
		for row in Core.recipes(machine):
			assert(inv.item_db.has(row["input"]))
			assert(inv.item_db.has(row["output"]))
			assert(ResourceLoader.exists(str(inv.item_db[row["output"]]["icon"])))
	for i in range(Inventory.SLOT_COUNT): inv.inventory.append({})
	return inv

func _apply(inv: Inventory, result: Dictionary) -> Dictionary:
	assert(result.get("ok", false), str(result))
	for i in range(inv.inventory.size()): inv.inventory[i] = result["inventory"][i]
	return result["state"]

func _run() -> void:
	var inv := _inventory()
	inv.inventory[30] = {"id": "ovo", "quantity": 22}
	var before := inv.inventory.duplicate(true)
	var result := Core.enqueue({}, "maquina_maionese", inv, "ovo", 1, 30)
	assert(inv.inventory == before)
	var state := _apply(inv, result)
	state = Core.advance(state, "maquina_maionese", inv, 12.5)
	state = _apply(inv, Core.enqueue(state, "maquina_maionese", inv, "ovo", 19, 30))
	assert(Core.pending(state) == 20 and state["elapsed"] == 12.5)
	assert(not Core.enqueue(state, "maquina_maionese", inv, "ovo", 1, 30)["ok"])
	assert(not Core.enqueue(state, "maquina_maionese", inv, "leite", 1)["ok"])
	assert(Core.pending({}) == 0)
	assert(Placeables._state_blocks_removal("maquina_maionese", state))
	var reloaded: Dictionary = JSON.parse_string(JSON.stringify(state))
	assert(Core.valid(reloaded, "maquina_maionese", inv))
	state = Core.advance(reloaded, "maquina_maionese", inv, 28.0)
	assert(Core.ready_count(state) == 1 and Core.pending(state) == 19 and is_equal_approx(float(state["elapsed"]), 0.5))
	state = _apply(inv, Core.cancel(state, "maquina_maionese", inv))
	assert(Core.pending(state) == 1 and Core.ready_count(state) == 1 and inv.inventory[30]["quantity"] == 20)
	state = Core.advance(state, "maquina_maionese", inv, 40.0)
	assert(Core.ready_count(state) == 2 and not Core.is_active(state))
	state = _apply(inv, Core.collect(state, "maquina_maionese", inv))
	assert(state.is_empty() and inv.inventory[31]["id"] == "maionese" and inv.inventory[31]["quantity"] == 2)
	assert(not Placeables._state_blocks_removal("maquina_maionese", state))
	# Composteira: quatro cliques não iniciam o timer; quinto forma lote.
	inv = _inventory()
	inv.inventory[30] = {"id": "fibra", "quantity": 10, "quality": 2}
	state = {}
	for i in range(4): state = _apply(inv, Core.enqueue(state, "composteira", inv, "fibra", 1, 30))
	assert(Core.pending(state) == 4 and not Core.is_active(state))
	assert(Core.advance(state, "composteira", inv, 999.0) == state)
	state = _apply(inv, Core.enqueue(state, "composteira", inv, "fibra", 1, 30))
	assert(Core.is_active(state))
	state = _apply(inv, Core.enqueue(state, "composteira", inv, "fibra", 2, 30))
	state = _apply(inv, Core.cancel(state, "composteira", inv))
	assert(inv.inventory[30]["quantity"] == 5 and inv.inventory[30]["quality"] == 2)
	state = Core.advance(state, "composteira", inv, 30.0)
	assert(state["ready"]["fertilizante_basico"] == 1)
	# Fila mista FIFO, sem reiniciar o primeiro produto.
	inv = _inventory()
	inv.inventory[0] = {"id": "maca", "quantity": 1}
	inv.inventory[1] = {"id": "manga", "quantity": 2}
	state = _apply(inv, Core.enqueue({}, "maquina_geleia", inv, "maca", 1))
	state = Core.advance(state, "maquina_geleia", inv, 30.0)
	state = _apply(inv, Core.enqueue(state, "maquina_geleia", inv, "manga", 2))
	state = Core.advance(state, "maquina_geleia", inv, 90.0)
	assert(state["ready"]["geleia_maca"] == 1 and state["ready"]["geleia_manga"] == 1 and Core.pending(state) == 1)
	# Inventário cheio: nenhuma perda; coleta parcial preserva o restante.
	var limit := inv._max_stack("madeira")
	for i in range(Inventory.SLOT_COUNT): inv.inventory[i] = {"id": "madeira", "quantity": limit}
	before = inv.inventory.duplicate(true)
	assert(not Core.collect(state, "maquina_geleia", inv)["ok"] and inv.inventory == before)
	inv.inventory[30] = {}
	state = _apply(inv, Core.collect(state, "maquina_geleia", inv))
	assert(Core.ready_count(state) == 1)
	# Cancelamento sem espaço não modifica o estado original.
	inv = _inventory()
	inv.inventory[0] = {"id": "tomate", "quantity": 4}
	state = _apply(inv, Core.enqueue({}, "composteira", inv, "tomate", 4))
	for i in range(Inventory.SLOT_COUNT): inv.inventory[i] = {"id": "madeira", "quantity": limit}
	var copy := state.duplicate(true)
	assert(not Core.cancel(state, "composteira", inv)["ok"] and state == copy)
	# Sementes: resultado sorteado uma vez, persistente.
	inv = _inventory()
	inv.inventory[30] = {"id": "tomate", "quantity": 1}
	state = _apply(inv, Core.enqueue({}, "gerador_sementes", inv, "tomate", 1, 30))
	var output := int(state["queue"][0]["output_quantity"])
	assert(output in [2, 3])
	reloaded = JSON.parse_string(JSON.stringify(state))
	state = Core.advance(reloaded, "gerador_sementes", inv, 25.0)
	assert(int(state["ready"]["semente_tomate"]) == output)
	assert(not Core.valid({"version": 1, "queue": [], "partial": {}, "ready": {"madeira": 1}, "elapsed": 0}, "gerador_sementes", inv))
	# Sem cadastro de produto, não consome matéria-prima.
	inv.item_db.erase("queijo")
	inv.inventory[0] = {"id": "leite", "quantity": 1}
	assert(not Core.enqueue({}, "maquina_queijo", inv, "leite", 1)["ok"])
	assert(inv.inventory[0]["quantity"] == 1)
	print("ProcessorCore: OK")
	quit()
