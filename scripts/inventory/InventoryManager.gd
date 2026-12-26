extends RefCounted

const BACKPACK_COUNT := 30
const SLOT_COUNT := 40
const WATER_CAPACITIES: Array[int] = [40, 55, 70, 85, 100]
var world_id: String = ""
var item_db: Dictionary = {}
var inventory: Array[Dictionary] = []
var save_blocked := false
var database_path := "res://data/items/items_database.json"
var message := ""

func _load_database() -> void:
	if not FileAccess.file_exists(database_path):
		push_warning("Banco de itens não encontrado: " + database_path)
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(database_path))
	if parsed is Dictionary:
		for id in parsed:
			var data: Variant = parsed[id]
			if not data is Dictionary:
				push_warning("Entrada inválida no banco: " + str(id))
				return
			var limit: Variant = data.get("max_stack")
			if not (limit is int or limit is float) or limit < 1 or limit > 2147483647 or limit != floor(limit):
				push_warning("Limite de pilha inválido: " + str(id))
				return
		item_db = parsed
		for id in item_db:
			var data: Dictionary = item_db[id]
			if str(data.get("subcategory", "")) == "regador":
				data["water_capacity"] = WATER_CAPACITIES[clampi(int(data.get("tier", 1)) - 1, 0, 4)]
				data["max_stack"] = 1
	else:
		push_warning("Banco de itens JSON inválido.")


# Pilhas de mesmo item podem ter propriedades distintas (qualidade, água etc.).
static func stacks_compatible(a: Dictionary, b: Dictionary) -> bool:
	if a.is_empty() or b.is_empty(): return false
	var left := a.duplicate(true)
	var right := b.duplicate(true)
	left.erase("quantity")
	right.erase("quantity")
	return left == right

func _move_or_stack(from_index: int, to_index: int) -> void:
	if from_index == to_index or from_index < 0 or to_index < 0 or from_index >= inventory.size() or to_index >= inventory.size(): return
	var source: Dictionary = inventory[from_index]
	var target: Dictionary = inventory[to_index]
	if source.is_empty(): return
	if target.is_empty():
		inventory[to_index] = source
		inventory[from_index] = {}
	elif stacks_compatible(source, target):
		var max_stack := _max_stack(source.get("id", ""))
		var room: int = maxi(0, max_stack - int(target.get("quantity", 0)))
		var moved: int = mini(room, int(source.get("quantity", 0)))
		if moved > 0:
			target["quantity"] = int(target["quantity"]) + moved
			source["quantity"] = int(source["quantity"]) - moved
			inventory[to_index] = target
			inventory[from_index] = {} if int(source["quantity"]) <= 0 else source
		else:
			inventory[from_index] = target
			inventory[to_index] = source
	else:
		inventory[from_index] = target
		inventory[to_index] = source


func _split_stack(index: int) -> void:
	if save_blocked or str(Saves.current.get("id", "")) != world_id or inventory.size() != SLOT_COUNT or index < 0 or index >= inventory.size(): return
	var stack: Dictionary = inventory[index]
	if stack.is_empty() or int(stack.get("quantity", 0)) < 2: return
	var empty_slot := -1
	var start := 0 if index < BACKPACK_COUNT else BACKPACK_COUNT
	var end := BACKPACK_COUNT if index < BACKPACK_COUNT else SLOT_COUNT
	var candidates := range(start, end) + range(0, start) + range(end, SLOT_COUNT)
	for i in candidates:
		if inventory[i].is_empty():
			empty_slot = i
			break
	if empty_slot == -1:
		message = "Não há espaço livre para dividir a pilha."
		return
	var half := int(floor(float(stack["quantity"]) / 2.0))
	stack["quantity"] = int(stack["quantity"]) - half
	inventory[index] = stack
	var split := stack.duplicate(true)
	split["quantity"] = half
	inventory[empty_slot] = split
	message = "Pilha dividida."

	_save_inventory()


func _organize_inventory() -> void:
	var stacks: Array[Dictionary] = []
	for i in range(BACKPACK_COUNT):
		var item := inventory[i]
		if not item.is_empty(): stacks.append(item.duplicate(true))
	stacks.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var an := str(item_db.get(a.get("id", ""), {}).get("name", a.get("id", "")))
		var bn := str(item_db.get(b.get("id", ""), {}).get("name", b.get("id", "")))
		return an.naturalcasecmp_to(bn) < 0
	)
	var merged: Array[Dictionary] = []
	for item in stacks:
		if water_capacity(str(item.get("id", ""))) > 0:
			merged.append(item.duplicate(true))
			continue
		var remaining := int(item.get("quantity", 1))
		for existing in merged:
			if stacks_compatible(existing, item):
				var room := maxi(0, _max_stack(item.get("id", "")) - int(existing.get("quantity", 0)))
				var moved := mini(room, remaining)
				existing["quantity"] = int(existing["quantity"]) + moved
				remaining -= moved
				if remaining <= 0: break
		while remaining > 0:
			var amount := mini(_max_stack(item.get("id", "")), remaining)
			var copy := item.duplicate(true)
			copy["quantity"] = amount
			merged.append(copy)
			remaining -= amount
	if merged.size() > BACKPACK_COUNT:
		push_warning("Organização cancelada: capacidade insuficiente.")
		return

	for i in range(BACKPACK_COUNT):
		inventory[i] = merged[i] if i < merged.size() else {}

	_save_inventory()
	message = "Inventário organizado por nome; pilhas iguais agrupadas."


func _load_inventory() -> void:
	inventory.clear()
	for i in range(SLOT_COUNT): inventory.append({})
	if item_db.is_empty():
		save_blocked = true
		message = "Banco de itens indisponível."
		return
	if world_id.is_empty() or not Saves.current.has("inventory"):
		return
	var parsed: Variant = Saves.current["inventory"]
	if not _validate_save(parsed):
		save_blocked = true
		message = "Inventário inválido; dados originais preservados."
		return
	for i in range(parsed.size()):
		# Legacy saves stored the ten hotbar slots at indices 20–29.
		var destination: int = i + 10 if parsed.size() <= 30 and i >= 20 else i
		var item: Dictionary = parsed[i]
		if not item.is_empty():
			inventory[destination] = item.duplicate(true)
			inventory[destination]["quantity"] = int(item["quantity"])
			var capacity: int = water_capacity(str(item["id"]))
			if capacity > 0:
				inventory[destination]["water"] = water_amount(item)


func _validate_save(parsed: Variant) -> bool:
	if not parsed is Array or parsed.size() > SLOT_COUNT: return false
	for item in parsed:
		if not item is Dictionary: return false
		if item.is_empty(): continue
		var id: Variant = item.get("id")
		var amount: Variant = item.get("quantity")
		if not id is String or not item_db.has(id): return false
		if not (amount is int or amount is float): return false
		if not is_finite(float(amount)) or amount < 1 or amount > _max_stack(id) or amount != floor(amount): return false
		if water_capacity(id) > 0 and item.has("water"):
			var water: Variant = item["water"]
			if not (water is int or water is float): return false
			if not is_finite(float(water)) or water < 0 or water > water_capacity(id) or water != floor(water): return false
	return true


func _save_inventory() -> void:
	if save_blocked or not _validate_save(inventory): return
	# The world save manager persists this snapshot on manual save or autosave.
	if not world_id.is_empty() and str(Saves.current.get("id", "")) == world_id:
		Saves.current["inventory"] = inventory.duplicate(true)


func _is_inventory_empty() -> bool:
	for item in inventory:
		if not item.is_empty(): return false
	return true


func _add_demo_items() -> void:
	_add_item("madeira", 68, false)
	_add_item("pedra", 99, false)
	_add_item("minerio_ferro", 24, false)
	_add_item("barra_cobre", 12, false)
	_add_item("maca", 8, false)
	_add_item("semente_tomate", 15, false)
	_add_item("rubi", 4, false)
	inventory[BACKPACK_COUNT + 0] = {"id": "machado_cobre", "quantity": 1}
	inventory[BACKPACK_COUNT + 1] = {"id": "picareta_ferro", "quantity": 1}
	inventory[BACKPACK_COUNT + 2] = {"id": "espada_mithril", "quantity": 1}


# Always fill existing stacks first; only new stacks prefer the hotbar.
func empty_slot_order(prefer_hotbar: bool = true) -> Array:
	if prefer_hotbar:
		return range(BACKPACK_COUNT, SLOT_COUNT) + range(BACKPACK_COUNT)
	return range(SLOT_COUNT)

func _add_item(item_id: String, amount: int, prefer_hotbar: bool = true) -> int:
	return add_to_slots(inventory, item_id, amount, prefer_hotbar)

# Shared by normal pickups and the transactional crafting simulation.
func add_to_slots(slots: Array[Dictionary], item_id: String, amount: int, prefer_hotbar: bool = true) -> int:
	if amount <= 0: return 0
	if slots.size() != SLOT_COUNT or not item_db.has(item_id): return amount
	var stack := {"id": item_id, "quantity": amount}
	var capacity := water_capacity(item_id)
	if capacity > 0: stack["water"] = capacity
	return _insert_stack(slots, stack, prefer_hotbar)

# Inserção compartilhada por itens novos e drops com propriedades próprias.
func _insert_stack(slots: Array[Dictionary], stack: Dictionary, prefer_hotbar: bool = true) -> int:
	var remaining := int(stack["quantity"])
	var stack_limit := _max_stack(str(stack["id"]))
	for i in range(SLOT_COUNT):
		if not stacks_compatible(slots[i], stack): continue
		var room := maxi(0, stack_limit - int(slots[i]["quantity"]))
		var moved := mini(room, remaining)
		slots[i]["quantity"] = int(slots[i]["quantity"]) + moved
		remaining -= moved
		if remaining <= 0: return 0
	for i in empty_slot_order(prefer_hotbar):
		if not slots[i].is_empty(): continue
		var amount_here := mini(stack_limit, remaining)
		var copy := stack.duplicate(true)
		copy["quantity"] = amount_here
		slots[i] = copy
		remaining -= amount_here
		if remaining <= 0: return 0
	return remaining


func water_capacity(item_id: String) -> int:
	var data: Dictionary = item_db.get(item_id, {})
	if str(data.get("subcategory", "")) != "regador": return 0
	return WATER_CAPACITIES[clampi(int(data.get("tier", 1)) - 1, 0, 4)]

func water_amount(item: Dictionary) -> int:
	var capacity: int = water_capacity(str(item.get("id", "")))
	return clampi(int(item.get("water", capacity)), 0, capacity)

func can_change_water(index: int, item_id: String) -> bool:
	# Testar uma cena diretamente (F6 no editor) não cria um ID de mundo.
	# Se ambos os IDs estão vazios, as alterações são locais à sessão;
	# _save_inventory continua impedindo escrita sem um mundo válido.
	return water_change_error(index, item_id).is_empty()

func water_change_error(index: int, item_id: String) -> String:
	if save_blocked:
		return "Inventário bloqueado para alterações!"
	if str(Saves.current.get("id", "")) != world_id:
		return "Inventário de outro mundo!"
	if index < 0 or index >= inventory.size():
		return "Slot do regador indisponível!"
	if str(inventory[index].get("id", "")) != item_id:
		return "Regador mudou de slot!"
	if water_capacity(item_id) <= 0 or int(inventory[index].get("quantity", 0)) != 1:
		return "Regador inválido no inventário!"
	return ""

func set_water(index: int, item_id: String, amount: int) -> bool:
	if not can_change_water(index, item_id): return false
	inventory[index]["water"] = clampi(amount, 0, water_capacity(item_id))
	_save_inventory()
	return true

func _max_stack(item_id: String) -> int:
	return maxi(1, int(item_db.get(item_id, {}).get("max_stack", 99)))


func initialize(path: String, demo: bool) -> void:
	database_path = path
	_load_database()
	world_id = str(Saves.current.get("id", ""))
	var first_run := world_id.is_empty() or not Saves.current.has("inventory")
	_load_inventory()
	if first_run and not save_blocked and not item_db.is_empty():
		if demo: _add_demo_items()
	_save_inventory()

func add_item(item_id: String, amount: int) -> int:
	if save_blocked or inventory.size() != SLOT_COUNT: return maxi(0, amount)
	var remaining := _add_item(item_id, amount)
	if remaining < amount: _save_inventory()
	return remaining


# Drops manuais preservam todas as propriedades da pilha, não apenas a água.
func add_ground_stack(stack: Dictionary) -> int:
	var amount := int(stack.get("quantity", 0))
	if save_blocked or inventory.size() != SLOT_COUNT or str(Saves.current.get("id", "")) != world_id or stack.is_empty() or not _validate_save([stack]): return maxi(0, amount)
	var copy := stack.duplicate(true)
	copy["quantity"] = amount
	if water_capacity(str(copy["id"])) > 0: copy["water"] = water_amount(copy)
	var remaining := _insert_stack(inventory, copy)
	if remaining < amount: _save_inventory()
	return remaining
