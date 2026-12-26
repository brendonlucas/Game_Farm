extends RefCounted
## Armazenamento V1.0: estado por instância e transferências simuladas.
## Não modifica o inventário nem o save diretamente.
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const CAPACITIES := {"bau_madeira": 24, "bau_reforcado": 48}
const NAMES := {"bau_madeira": "Baú de madeira", "bau_reforcado": "Baú reforçado"}
const COLORS := ["original", "#b84e45", "#6297cc", "#659250", "#9366ae", "#d3af43", "#d9d6c9", "#4b4140"]
const MAX_NAME_LENGTH := 40

static func capacity(item_id: String) -> int:
	return int(CAPACITIES.get(item_id, 0))

static func make_state(item_id: String) -> Dictionary:
	if capacity(item_id) == 0: return {}
	var slots: Array = []
	for i in range(capacity(item_id)): slots.append({})
	return {"version": 1, "name": NAMES[item_id], "color": "original", "slots": slots}

static func valid_slots(slots: Variant, count: int, inv: Inventory) -> bool:
	if inv == null or inv.item_db.is_empty() or not slots is Array or slots.size() != count: return false
	for stack in slots:
		if not inv._validate_save([stack]): return false
	return true

static func valid(state: Variant, item_id: String, inv: Inventory) -> bool:
	if capacity(item_id) == 0 or not state is Dictionary: return false
	if state.get("version") != 1: return false
	var name: Variant = state.get("name")
	if not name is String or name.strip_edges().is_empty() or name.length() > MAX_NAME_LENGTH: return false
	if "\n" in name or "\r" in name: return false
	if not state.get("color") is String or not COLORS.has(state["color"]): return false
	return valid_slots(state.get("slots"), capacity(item_id), inv)

# Os baús posicionados antes da V1.0 tinham apenas state = {}.
static func normalize(state: Dictionary, item_id: String, inv: Inventory) -> Dictionary:
	var result := make_state(item_id) if state.is_empty() else state.duplicate(true)
	if not valid(result, item_id, inv): return {}
	# JSON decodifica números como float. Validar antes de converter para não
	# transformar silenciosamente dados fracionários ou inválidos em itens válidos.
	for stack in result["slots"]:
		if stack.is_empty(): continue
		stack["quantity"] = int(stack["quantity"])
		if stack.has("water") and inv.water_capacity(str(stack["id"])) > 0:
			stack["water"] = int(stack["water"])
	result["version"] = 1
	return result

# Personalização não altera os slots nem a versão do estado.
static func customize(state: Dictionary, item_id: String, inv: Inventory, new_name: String, color: String) -> Dictionary:
	if not valid(state, item_id, inv): return _fail("Baú inválido; dados preservados.")
	var cleaned := new_name.strip_edges()
	if cleaned.is_empty(): cleaned = str(NAMES[item_id])
	if cleaned.length() > MAX_NAME_LENGTH or "\n" in cleaned or "\r" in cleaned:
		return _fail("Nome inválido (máximo de 40 caracteres).")
	if not COLORS.has(color): return _fail("Cor inválida.")
	var next := state.duplicate(true)
	next["name"] = cleaned
	next["color"] = color
	if not valid(next, item_id, inv): return _fail("Personalização inválida.")
	return {"ok": true, "state": next}

static func is_empty(state: Dictionary) -> bool:
	if not state.get("slots") is Array: return false
	for stack in state["slots"]:
		if not stack is Dictionary or not stack.is_empty(): return false
	return true

# Verifica a conservação de quantidades por identidade e propriedades da pilha.
# Comparação estrutural, sem depender da ordem das chaves JSON.
static func _totals(slots: Array) -> Array[Dictionary]:
	var totals: Array[Dictionary] = []
	for stack in slots:
		if stack.is_empty(): continue
		var found := false
		for total in totals:
			if _compatible(total, stack):
				total["quantity"] = int(total["quantity"]) + int(stack["quantity"])
				found = true
				break
		if not found:
			var copy: Dictionary = stack.duplicate(true)
			copy["quantity"] = int(copy["quantity"])
			totals.append(copy)
	return totals

static func conserves_items(before: Array, after: Array) -> bool:
	var left := _totals(before)
	var right := _totals(after)
	if left.size() != right.size(): return false
	for stack in left:
		var matched := false
		for candidate in right:
			if _compatible(stack, candidate) and int(stack["quantity"]) == int(candidate["quantity"]):
				matched = true
				break
		if not matched: return false
	return true

static func _fail(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason, "moved": 0}

# Só combina pilhas com as mesmas propriedades individuais.
static func _compatible(a: Dictionary, b: Dictionary) -> bool:
	return Inventory.stacks_compatible(a, b)

# source e destination são cópias independentes; nada é consumido em caso de erro.
# target_index = -1: pilhas existentes primeiro, depois slots vazios.
# No destino jogador, slots vazios da hotbar têm prioridade.
static func transfer(state: Dictionary, item_id: String, inv: Inventory, from_player: bool, source_index: int, quantity: int, target_index: int = -1) -> Dictionary:
	if not valid(state, item_id, inv) or not valid_slots(inv.inventory, Inventory.SLOT_COUNT, inv):
		return _fail("Armazenamento ou inventário inválido.")
	var chest := state.duplicate(true)
	var player_slots: Array = inv.inventory.duplicate(true)
	var chest_slots: Array = chest["slots"]
	var source: Array = player_slots if from_player else chest_slots
	var destination: Array = chest_slots if from_player else player_slots
	if source_index < 0 or source_index >= source.size() or quantity <= 0 or target_index < -1 or target_index >= destination.size():
		return _fail("Slot ou quantidade inválida.")
	var stack: Dictionary = source[source_index]
	if stack.is_empty() or quantity > int(stack["quantity"]): return _fail("Quantidade indisponível.")
	var remaining := quantity
	var limit := inv._max_stack(str(stack["id"]))
	var candidates: Array = range(destination.size()) if target_index == -1 else [target_index]
	for i in candidates:
		var existing: Dictionary = destination[i]
		if not _compatible(existing, stack): continue
		var moved := mini(remaining, maxi(0, limit - int(existing["quantity"])))
		existing["quantity"] = int(existing["quantity"]) + moved
		remaining -= moved
		if remaining == 0: break
	if remaining > 0:
		var order: Array = candidates
		if target_index == -1 and not from_player: order = inv.empty_slot_order()
		for i in order:
			if not destination[i].is_empty(): continue
			var moved := mini(limit, remaining)
			var copy := stack.duplicate(true)
			copy["quantity"] = moved
			destination[i] = copy
			remaining -= moved
			if remaining == 0: break
	var total := quantity - remaining
	if total == 0: return _fail("Sem espaço ou pilha incompatível.")
	stack["quantity"] = int(stack["quantity"]) - total
	if int(stack["quantity"]) == 0: source[source_index] = {}
	if not valid(chest, item_id, inv) or not valid_slots(player_slots, Inventory.SLOT_COUNT, inv):
		return _fail("Transferência inválida.")
	return {"ok": true, "moved": total, "remaining": remaining, "state": chest, "inventory": player_slots}

# Move to a specific slot, including same-container moves and whole-stack swaps.
static func move_slot(state: Dictionary, item_id: String, inv: Inventory, from_player: bool, source_index: int, to_player: bool, target_index: int, quantity: int) -> Dictionary:
	if not valid(state, item_id, inv) or not valid_slots(inv.inventory, Inventory.SLOT_COUNT, inv):
		return _fail("Armazenamento ou inventário inválido.")
	var chest := state.duplicate(true)
	var player_slots: Array = inv.inventory.duplicate(true)
	var chest_slots: Array = chest["slots"]
	var source: Array = player_slots if from_player else chest_slots
	var destination: Array = player_slots if to_player else chest_slots
	if source_index < 0 or source_index >= source.size() or target_index < 0 or target_index >= destination.size() or (from_player == to_player and source_index == target_index):
		return _fail("Slot inválido.")
	var stack: Dictionary = source[source_index]
	var target: Dictionary = destination[target_index]
	if stack.is_empty() or quantity <= 0 or quantity > int(stack["quantity"]): return _fail("Quantidade indisponível.")
	var moved := quantity
	if target.is_empty():
		var copy := stack.duplicate(true)
		copy["quantity"] = quantity
		destination[target_index] = copy
	elif _compatible(stack, target):
		moved = mini(quantity, inv._max_stack(str(stack["id"])) - int(target["quantity"]))
		if moved <= 0: return _fail("Pilha cheia.")
		target["quantity"] = int(target["quantity"]) + moved
	else:
		if quantity != int(stack["quantity"]): return _fail("Uma pilha parcial não pode trocar de lugar com outro item.")
		source[source_index] = target
		destination[target_index] = stack
		if not valid(chest, item_id, inv) or not valid_slots(player_slots, Inventory.SLOT_COUNT, inv): return _fail("Movimentação inválida.")
		return {"ok": true, "moved": moved, "remaining": 0, "state": chest, "inventory": player_slots}
	stack["quantity"] = int(stack["quantity"]) - moved
	if int(stack["quantity"]) == 0: source[source_index] = {}
	if not valid(chest, item_id, inv) or not valid_slots(player_slots, Inventory.SLOT_COUNT, inv): return _fail("Movimentação inválida.")
	return {"ok": true, "moved": moved, "remaining": quantity - moved, "state": chest, "inventory": player_slots}

# V1.4: operate on snapshots and commit the entire batch once.
static func manage(state: Dictionary, item_id: String, inv: Inventory, action: String) -> Dictionary:
	if not valid(state, item_id, inv) or not valid_slots(inv.inventory, Inventory.SLOT_COUNT, inv):
		return _fail("Armazenamento ou inventário inválido.")
	var chest := state.duplicate(true)
	var player_slots: Array = inv.inventory.duplicate(true)
	var chest_slots: Array = chest["slots"]
	if action == "sort":
		var ordered := _organized_slots(chest_slots, inv)
		chest["slots"] = ordered
		if not valid(chest, item_id, inv): return _fail("Organização inválida.")
		return {"ok": true, "moved": 0, "remaining": 0, "state": chest, "inventory": player_slots, "message": "Baú organizado." if ordered != chest_slots else "Baú já organizado."}
	if action not in ["deposit", "similar", "collect"]: return _fail("Operação inválida.")
	var from_player := action != "collect"
	var source: Array = player_slots if from_player else chest_slots
	var destination: Array = chest_slots if from_player else player_slots
	var order: Array = range(chest_slots.size()) if from_player else inv.empty_slot_order()
	var known_ids: Dictionary = {}
	if action == "similar":
		for stack in chest_slots:
			if not stack.is_empty(): known_ids[str(stack["id"])] = true
	var total := 0
	var left := 0
	# Never touch the hotbar on automatic deposits.
	for i in range(Inventory.BACKPACK_COUNT if from_player else source.size()):
		var stack: Dictionary = source[i]
		if stack.is_empty(): continue
		if action == "similar" and not known_ids.has(str(stack["id"])): continue
		var quantity := int(stack["quantity"])
		var remaining := _insert_bulk(destination, stack, inv, order)
		total += quantity - remaining
		left += remaining
		if remaining == 0:
			source[i] = {}
		else:
			stack["quantity"] = remaining
	if total == 0:
		if left > 0: return _fail("Sem espaço disponível.")
		return _fail("Nenhum item semelhante." if action == "similar" else "Nenhum item para transferir.")
	if not valid(chest, item_id, inv) or not valid_slots(player_slots, Inventory.SLOT_COUNT, inv):
		return _fail("Transferência inválida.")
	var message := "%d item(ns) transferido(s)" % total
	if left > 0: message += " • %d sem espaço" % left
	return {"ok": true, "moved": total, "remaining": left, "state": chest, "inventory": player_slots, "message": message}

static func _insert_bulk(destination: Array, stack: Dictionary, inv: Inventory, empty_order: Array) -> int:
	var remaining := int(stack["quantity"])
	var limit := inv._max_stack(str(stack["id"]))
	for existing in destination:
		if not _compatible(existing, stack): continue
		var moved := mini(remaining, maxi(0, limit - int(existing["quantity"])))
		existing["quantity"] = int(existing["quantity"]) + moved
		remaining -= moved
		if remaining == 0: return 0
	for i in empty_order:
		if not destination[i].is_empty(): continue
		var moved := mini(remaining, limit)
		var copy := stack.duplicate(true)
		copy["quantity"] = moved
		destination[i] = copy
		remaining -= moved
		if remaining == 0: break
	return remaining

static func _organized_slots(slots: Array, inv: Inventory) -> Array:
	var stacks: Array[Dictionary] = []
	for stack in slots:
		if not stack.is_empty(): stacks.append(stack.duplicate(true))
	stacks.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ad: Dictionary = inv.item_db.get(a["id"], {})
		var bd: Dictionary = inv.item_db.get(b["id"], {})
		var category_order := str(ad.get("category", "")).naturalcasecmp_to(str(bd.get("category", "")))
		if category_order != 0: return category_order < 0
		var name_order := str(ad.get("name", a["id"])).naturalcasecmp_to(str(bd.get("name", b["id"])))
		if name_order != 0: return name_order < 0
		return str(a["id"]).naturalcasecmp_to(str(b["id"])) < 0
	)
	var packed: Array = []
	for i in range(slots.size()): packed.append({})
	for stack in stacks:
		# Input stacks are validated and merging never increases slot usage.
		if _insert_bulk(packed, stack, inv, range(packed.size())) != 0:
			return slots.duplicate(true)
	return packed
