extends RefCounted
## Processamento V1.0 — operações simuladas; não escreve no save ou inventário.
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Storage = preload("res://scripts/storage/StorageCore.gd")
const Quality = preload("res://scripts/economy/ProductQuality.gd")
const CAPACITY := 20
const READY_LIMIT := 10000
const MACHINES := ["composteira", "maquina_maionese", "maquina_queijo", "maquina_geleia", "gerador_sementes"]
const FRUITS := ["maca", "laranja", "pera", "banana", "carambola", "manga", "coco"]
const CROPS := ["milho", "tomate", "abobora", "repolho", "alface", "batata", "cebola", "cenoura", "beterraba", "pimenta", "berinjela", "feijao", "alho", "trigo", "cana_de_acucar", "lirio_branco", "flores_campo", "uvas", "algodao", "morango", "grao_cafe", "folha_cha", "arroz"]

static func supports(machine: String) -> bool:
	return machine in MACHINES

static func recipe(machine: String, input_id: String) -> Dictionary:
	var output := ""
	var cost := 1
	var low := 1
	var high := 1
	var seconds := 0
	match machine:
		"composteira":
			if input_id == "fibra" or input_id in CROPS:
				output = "fertilizante_basico"
				cost = 5
				low = 1 if input_id == "fibra" else 2
				high = low
				seconds = 30 if input_id == "fibra" else 45
		"maquina_maionese":
			if input_id == "ovo":
				output = "maionese"
				seconds = 40
		"maquina_queijo":
			if input_id == "leite":
				output = "queijo"
				seconds = 60
		"maquina_geleia":
			if input_id in FRUITS:
				output = "geleia_" + input_id
				seconds = 60
		"gerador_sementes":
			if input_id in CROPS:
				output = "semente_" + input_id
				low = 2
				high = 3
				seconds = 25
	if output.is_empty(): return {}
	return {"input": input_id, "cost": cost, "output": output, "min": low, "max": high, "seconds": seconds}

static func recipes(machine: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for input_id in FRUITS + CROPS + ["fibra", "ovo", "leite"]:
		var row := recipe(machine, input_id)
		if not row.is_empty(): result.append(row)
	return result

static func _empty() -> Dictionary:
	return {"version": 1, "queue": [], "partial": {}, "ready": {}, "elapsed": 0.0}

static func _fail(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}

static func _integer(value: Variant, low: int, high: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= low and value <= high and float(value) == floor(float(value))

static func _reserved_count(stacks: Array) -> int:
	var total := 0
	for stack in stacks: total += int(stack["quantity"])
	return total

static func pending(state: Dictionary) -> int:
	var count := 0
	for job in state.get("queue", []): count += _reserved_count(job["inputs"])
	for stacks in state.get("partial", {}).values(): count += _reserved_count(stacks)
	return count

# Reservas de um ingrediente específico, sem contar lotes completos.
static func reserved_for(state: Dictionary, input_id: String) -> int:
	var partial: Dictionary = state.get("partial", {})
	return _reserved_count(partial.get(input_id, []))

# Interface: quantidade em lotes completos. Hotbar continua usando enqueue por material.
static func batch_capacity(state: Dictionary, machine: String, input_id: String, stock: int) -> int:
	var row := recipe(machine, input_id)
	if row.is_empty(): return 0
	var available := maxi(0, mini(stock, CAPACITY - pending(state)))
	return floori(float(available + reserved_for(state, input_id)) / float(row["cost"]))

static func batch_materials(state: Dictionary, machine: String, input_id: String, batches: int) -> int:
	var row := recipe(machine, input_id)
	if row.is_empty() or batches <= 0: return 0
	return maxi(0, batches * int(row["cost"]) - reserved_for(state, input_id))

static func ready_count(state: Dictionary) -> int:
	var count := 0
	for amount in state.get("ready", {}).values(): count += int(amount)
	return count

static func is_active(state: Dictionary) -> bool:
	return not state.get("queue", []).is_empty()

# Tempo de todas as receitas completas, descontando o progresso da atual.
# Reservas incompletas não têm previsão até receberem os ingredientes.
static func remaining_seconds(state: Dictionary, machine: String) -> float:
	var total: float = 0.0
	for job in state.get("queue", []):
		var row: Dictionary = recipe(machine, str(job["input"]))
		total += float(row.get("seconds", 0))
	return maxf(0.0, total - float(state.get("elapsed", 0.0)))

static func _valid_inputs(stacks: Variant, input_id: String, inv: Inventory) -> bool:
	if not stacks is Array or stacks.is_empty() or stacks.size() > CAPACITY: return false
	for stack in stacks:
		if not stack is Dictionary or stack.get("id") != input_id or not inv._validate_save([stack]): return false
	return true

static func valid(state: Variant, machine: String, inv: Inventory) -> bool:
	if not supports(machine) or inv == null or not state is Dictionary: return false
	if state.is_empty(): return true
	if state.size() != (6 if state.has("ready_quality") else 5) or state.get("version") != 1 or not state.get("queue") is Array or not state.get("partial") is Dictionary or not state.get("ready") is Dictionary: return false
	var queue: Array = state["queue"]
	var partial: Dictionary = state["partial"]
	var ready: Dictionary = state["ready"]
	if queue.size() > CAPACITY or partial.size() > CAPACITY: return false
	var output_ids: Array[String] = []
	if not ready.is_empty():
		for row in recipes(machine):
			if not output_ids.has(str(row["output"])): output_ids.append(str(row["output"]))
	for id in ready:
		if not id is String or not output_ids.has(id) or not inv.item_db.has(id) or not _integer(ready[id], 1, READY_LIMIT): return false
	# ready continua sendo o total por ID para os efeitos visuais existentes.
	# ready_quality guarda apenas as parcelas Superior/Excelente; o resto é Normal.
	var graded: Variant = state.get("ready_quality", {})
	if not graded is Dictionary: return false
	for id in graded:
		if not ready.has(id) or not Quality.supports(str(id)): return false
		var grades: Variant = graded[id]
		if not grades is Dictionary or grades.is_empty(): return false
		var subtotal := 0
		for grade in grades:
			if grade not in ["Superior", "Excelente"] or not _integer(grades[grade], 1, READY_LIMIT): return false
			subtotal += int(grades[grade])
		if subtotal > int(ready[id]): return false
	var reserved_output := 0
	for job in queue:
		if not job is Dictionary or job.size() != 3 or not job.get("input") is String: return false
		var row := recipe(machine, job["input"])
		if row.is_empty() or not inv.item_db.has(row["output"]) or not _valid_inputs(job.get("inputs"), job["input"], inv): return false
		if _reserved_count(job["inputs"]) != int(row["cost"]) or not _integer(job.get("output_quantity"), int(row["min"]), int(row["max"])): return false
		reserved_output += int(job["output_quantity"])
	for id in partial:
		if not id is String: return false
		var row := recipe(machine, id)
		if row.is_empty() or not inv.item_db.has(row["output"]) or not _valid_inputs(partial[id], id, inv): return false
		if _reserved_count(partial[id]) >= int(row["cost"]): return false
		reserved_output += int(row["max"])
	var elapsed: Variant = state.get("elapsed")
	if not (elapsed is int or elapsed is float) or not is_finite(float(elapsed)) or elapsed < 0: return false
	if queue.is_empty():
		if elapsed != 0: return false
	elif elapsed >= int(recipe(machine, queue[0]["input"])["seconds"]): return false
	return pending(state) <= CAPACITY and ready_count(state) + reserved_output <= READY_LIMIT

static func _compact(state: Dictionary) -> Dictionary:
	return {} if pending(state) == 0 and ready_count(state) == 0 else state

static func enqueue(state: Dictionary, machine: String, inv: Inventory, input_id: String, quantity: int, source_index: int = -1) -> Dictionary:
	if not valid(state, machine, inv) or not Storage.valid_slots(inv.inventory, Inventory.SLOT_COUNT, inv): return _fail("Máquina ou inventário inválido.")
	var row := recipe(machine, input_id)
	if row.is_empty(): return _fail("Material incompatível.")
	if not inv.item_db.has(row["output"]): return _fail("Produto ainda não cadastrado.")
	if quantity <= 0 or quantity > CAPACITY - pending(state): return _fail("Limite da fila: 20 materiais.")
	if source_index < -1 or source_index >= inv.inventory.size(): return _fail("Slot inválido.")
	var next := _empty() if state.is_empty() else state.duplicate(true)
	var slots: Array = inv.inventory.duplicate(true)
	var indices: Array = range(slots.size()) if source_index == -1 else [source_index]
	var reserved: Array = next["partial"].get(input_id, []).duplicate(true)
	# A reserva será recolocada somente se restarem ingredientes de um lote incompleto.
	next["partial"].erase(input_id)
	var remaining := quantity
	for index in indices:
		var stack: Dictionary = slots[index]
		if stack.get("id") != input_id: continue
		while remaining > 0 and int(stack["quantity"]) > 0:
			var amount := mini(mini(remaining, int(stack["quantity"])), int(row["cost"]) - _reserved_count(reserved))
			var part := stack.duplicate(true)
			part["quantity"] = amount
			reserved.append(part)
			stack["quantity"] = int(stack["quantity"]) - amount
			remaining -= amount
			if _reserved_count(reserved) == int(row["cost"]):
				# Sorteio persistido no pedido: salvar/recarregar não muda o resultado.
				var output_quantity := randi_range(int(row["min"]), int(row["max"]))
				next["queue"].append({"input": input_id, "inputs": reserved.duplicate(true), "output_quantity": output_quantity})
				reserved = []
		if int(stack["quantity"]) == 0: slots[index] = {}
		if remaining == 0: break
	if remaining != 0: return _fail("Materiais insuficientes.")
	if reserved.is_empty(): next["partial"].erase(input_id)
	else: next["partial"][input_id] = reserved
	if pending(next) != pending(state) + quantity: return _fail("Contagem de materiais inválida; nenhum item consumido.")
	if not valid(next, machine, inv): return _fail("Recolha os produtos antes de adicionar mais materiais.")
	if not Storage.valid_slots(slots, Inventory.SLOT_COUNT, inv): return _fail("Inventário inválido.")
	return {"ok": true, "state": next, "inventory": slots, "moved": quantity}

# Somente receitas de uma matéria-prima com qualidade comercial a herdam.
# Adubo e sementes não carregam qualidade.
static func output_grade(machine: String, job: Dictionary) -> String:
	if machine not in ["maquina_maionese", "maquina_queijo", "maquina_geleia"]: return "Normal"
	var inputs: Array = job.get("inputs", [])
	if inputs.is_empty(): return "Normal"
	return Quality.grade(inputs[0])

static func ready_stacks(state: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var graded: Dictionary = state.get("ready_quality", {})
	for id in state.get("ready", {}):
		var grades: Dictionary = graded.get(id, {})
		var normal := int(state["ready"][id]) - int(grades.get("Superior", 0)) - int(grades.get("Excelente", 0))
		if normal > 0: result.append(Quality.stack(str(id), normal, "Normal"))
		for grade in ["Superior", "Excelente"]:
			var amount := int(grades.get(grade, 0))
			if amount > 0: result.append(Quality.stack(str(id), amount, grade))
	return result

static func _add_ready(state: Dictionary, id: String, amount: int, grade: String) -> void:
	state["ready"][id] = int(state["ready"].get(id, 0)) + amount
	if grade == "Normal": return
	if not state.has("ready_quality"): state["ready_quality"] = {}
	var graded: Dictionary = state["ready_quality"]
	var grades: Dictionary = graded.get(id, {})
	grades[grade] = int(grades.get(grade, 0)) + amount
	graded[id] = grades

static func advance(state: Dictionary, machine: String, inv: Inventory, seconds: float) -> Dictionary:
	if not is_finite(seconds) or seconds <= 0 or not valid(state, machine, inv) or not is_active(state): return state
	var next := state.duplicate(true)
	var queue: Array = next["queue"]
	var elapsed := float(next["elapsed"]) + seconds
	while not queue.is_empty():
		var job: Dictionary = queue[0]
		var row := recipe(machine, str(job["input"]))
		var duration := float(row["seconds"])
		if elapsed < duration: break
		elapsed -= duration
		var id := str(row["output"])
		_add_ready(next, id, int(job["output_quantity"]), output_grade(machine, job))
		queue.pop_front()
	next["elapsed"] = 0.0 if queue.is_empty() else elapsed
	return next

static func collect(state: Dictionary, machine: String, inv: Inventory) -> Dictionary:
	if not valid(state, machine, inv) or not Storage.valid_slots(inv.inventory, Inventory.SLOT_COUNT, inv): return _fail("Máquina ou inventário inválido.")
	if ready_count(state) == 0: return _fail("Nenhum produto pronto.")
	var next := state.duplicate(true)
	var slots: Array = inv.inventory.duplicate(true)
	var moved := 0
	# Reconstrói o estoque apenas com as parcelas que não couberam.
	next["ready"] = {}
	next.erase("ready_quality")
	for stack in ready_stacks(state):
		var amount := int(stack["quantity"])
		var remaining := Storage._insert_bulk(slots, stack, inv, inv.empty_slot_order())
		moved += amount - remaining
		if remaining > 0:
			_add_ready(next, str(stack["id"]), remaining, Quality.grade(stack))
	if moved == 0: return _fail("Inventário cheio.")
	if not valid(next, machine, inv) or not Storage.valid_slots(slots, Inventory.SLOT_COUNT, inv): return _fail("Coleta inválida.")
	return {"ok": true, "state": _compact(next), "inventory": slots, "moved": moved}

static func cancel(state: Dictionary, machine: String, inv: Inventory) -> Dictionary:
	if not valid(state, machine, inv) or not Storage.valid_slots(inv.inventory, Inventory.SLOT_COUNT, inv): return _fail("Máquina ou inventário inválido.")
	if state.is_empty(): return _fail("Fila vazia.")
	var next := state.duplicate(true)
	var slots: Array = inv.inventory.duplicate(true)
	var returns: Array = []
	# O trabalho em curso termina; reservas seguintes e incompletas retornam.
	for i in range(1, next["queue"].size()): returns.append_array(next["queue"][i]["inputs"])
	for stacks in next["partial"].values(): returns.append_array(stacks)
	if returns.is_empty(): return _fail("Não há materiais pendentes para devolver.")
	for stack in returns:
		if Storage._insert_bulk(slots, stack, inv, inv.empty_slot_order()) != 0: return _fail("Libere espaço para devolver os materiais.")
	if next["queue"].size() > 1: next["queue"].resize(1)
	next["partial"].clear()
	if not valid(next, machine, inv) or not Storage.valid_slots(slots, Inventory.SLOT_COUNT, inv): return _fail("Cancelamento inválido.")
	return {"ok": true, "state": _compact(next), "inventory": slots, "moved": _reserved_count(returns)}
