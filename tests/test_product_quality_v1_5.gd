extends SceneTree
const Core = preload("res://scripts/processing/ProcessorCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Quality = preload("res://scripts/economy/ProductQuality.gd")

func _initialize() -> void:
	_run.call_deferred()

func _inventory() -> Inventory:
	var inv := Inventory.new()
	inv._load_database()
	for i in range(Inventory.SLOT_COUNT): inv.inventory.append({})
	return inv

func _apply(inv: Inventory, result: Dictionary) -> Dictionary:
	assert(result.get("ok", false), str(result))
	for i in range(inv.inventory.size()): inv.inventory[i] = result["inventory"][i]
	return result["state"]

func _run() -> void:
	var inv := _inventory()
	inv.inventory[0] = Quality.stack("ovo", 1, "Normal")
	inv.inventory[1] = Quality.stack("ovo", 2, "Superior")
	inv.inventory[2] = Quality.stack("ovo", 3, "Excelente")
	var state := _apply(inv, Core.enqueue({}, "maquina_maionese", inv, "ovo", 6))
	state = Core.advance(state, "maquina_maionese", inv, 240.0)
	assert(Core.ready_count(state) == 6)
	state = JSON.parse_string(JSON.stringify(state))
	assert(Core.valid(state, "maquina_maionese", inv))
	assert(Core.ready_stacks(state) == [Quality.stack("maionese", 1, "Normal"), Quality.stack("maionese", 2, "Superior"), Quality.stack("maionese", 3, "Excelente")])
	var invalid := state.duplicate(true)
	invalid["ready_quality"]["maionese"]["Excelente"] = 10
	assert(not Core.valid(invalid, "maquina_maionese", inv))
	# Inventário cheio: nenhuma alteração. Uma vaga: somente a primeira qualidade cabe.
	for i in range(Inventory.SLOT_COUNT): inv.inventory[i] = {"id": "madeira", "quantity": inv._max_stack("madeira")}
	var before := state.duplicate(true)
	assert(not Core.collect(state, "maquina_maionese", inv)["ok"])
	assert(state == before)
	inv.inventory[30] = {}
	state = _apply(inv, Core.collect(state, "maquina_maionese", inv))
	assert(inv.inventory[30] == Quality.stack("maionese", 1, "Normal"))
	assert(Core.ready_count(state) == 5)
	assert(Core.ready_stacks(state) == [Quality.stack("maionese", 2, "Superior"), Quality.stack("maionese", 3, "Excelente")])
	inv.inventory[31] = {}
	inv.inventory[32] = {}
	state = _apply(inv, Core.collect(state, "maquina_maionese", inv))
	assert(state.is_empty())
	assert(inv.inventory[31] == Quality.stack("maionese", 2, "Superior"))
	assert(inv.inventory[32] == Quality.stack("maionese", 3, "Excelente"))
	# Produtos de saves antigos continuam normais.
	var legacy := {"version": 1, "queue": [], "partial": {}, "ready": {"queijo": 2}, "elapsed": 0.0}
	assert(Core.valid(legacy, "maquina_queijo", inv))
	assert(Core.ready_stacks(legacy) == [Quality.stack("queijo", 2, "Normal")])
	# Fila antiga e cancelamento preservam propriedades dos ingredientes.
	inv = _inventory()
	inv.inventory[0] = Quality.stack("leite", 2, "Excelente")
	state = _apply(inv, Core.enqueue({}, "maquina_queijo", inv, "leite", 2))
	state = _apply(inv, Core.cancel(state, "maquina_queijo", inv))
	assert(Core.pending(state) == 1)
	assert(inv.inventory[30] == Quality.stack("leite", 1, "Excelente"))
	state = Core.advance(state, "maquina_queijo", inv, 60.0)
	assert(Core.ready_stacks(state) == [Quality.stack("queijo", 1, "Excelente")])
	inv = _inventory()
	inv.inventory[0] = Quality.stack("maca", 1, "Superior")
	state = _apply(inv, Core.enqueue({}, "maquina_geleia", inv, "maca", 1))
	state = Core.advance(state, "maquina_geleia", inv, 60.0)
	assert(Core.ready_stacks(state) == [Quality.stack("geleia_maca", 1, "Superior")])
	assert(Economy.sell_price(Quality.stack("maionese", 1, "Superior")) == 188)
	assert(Economy.sell_price(Quality.stack("queijo", 1, "Excelente")) == 360)
	assert(Economy.sell_price(Quality.stack("geleia_maca", 1, "Superior")) == 41)
	assert(Economy.sell_price({"id": "madeira", "animal_quality": "Excelente"}) == 5)
	assert(Core.output_grade("composteira", {"inputs": [Quality.stack("maca", 1, "Excelente")]}) == "Normal")
	assert(Core.output_grade("gerador_sementes", {"inputs": [Quality.stack("maca", 1, "Excelente")]}) == "Normal")
	print("Economia V1.5 — qualidade: OK")
	quit()
