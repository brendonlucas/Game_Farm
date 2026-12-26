extends Node
## Fonte única de preços e movimentações monetárias. Não entrega nem remove itens:
## a caixa de vendas e as lojas validam estoques antes de transacionar.
const DATABASE := "res://data/items/items_database.json"
const SAVE_KEY := "economy"
const QUALITY_PERCENT := {"Normal": 100, "Superior": 125, "Excelente": 150}
const ProductQuality = preload("res://scripts/economy/ProductQuality.gd")
const QUALITY_ITEMS := ["ovo", "leite", "maionese", "queijo"]
const MAX_AMOUNT := 1000000000
var _prices: Dictionary = {}
var _busy := false

func _ready() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATABASE))
	if parsed is Dictionary:
		_prices = parsed
	else:
		push_error("Economia: banco de itens inválido.")

func item_ids() -> Array:
	return _prices.keys()

func item_name(id: String) -> String:
	var data: Dictionary = _prices.get(id, {})
	return str(data.get("name", id))

func quality(stack: Dictionary) -> String:
	return ProductQuality.grade(stack)

func sell_price(stack: Dictionary) -> int:
	var data: Dictionary = _prices.get(str(stack.get("id", "")), {})
	var base := maxi(0, int(data.get("sell_price", 0)))
	return roundi(float(base) * int(QUALITY_PERCENT[quality(stack)]) / 100.0)

func buy_price(id: String) -> int:
	var data: Dictionary = _prices.get(id, {})
	return maxi(0, int(data.get("buy_price", 0)))

func quote_sale(stack: Dictionary, quantity: int = 1) -> int:
	if quantity <= 0 or quantity > MAX_AMOUNT: return 0
	var unit := sell_price(stack)
	if unit <= 0 or quantity > MAX_AMOUNT / float(unit): return 0
	return unit * quantity

func quote_purchase(id: String, quantity: int = 1) -> int:
	if quantity <= 0 or quantity > MAX_AMOUNT: return 0
	var unit := buy_price(id)
	if unit <= 0 or quantity > MAX_AMOUNT / float(unit): return 0
	return unit * quantity

func balance() -> int:
	return int(PlayerManager.snapshot().get("gold", 0))

func snapshot() -> Dictionary:
	var raw: Variant = Saves.current.get(SAVE_KEY, {})
	var data: Dictionary = raw if raw is Dictionary else {}
	return {"earned": maxi(0, int(data.get("earned", 0))), "spent": maxi(0, int(data.get("spent", 0)))}

func can_pay(amount: int) -> bool:
	return not str(Saves.current.get("id", "")).is_empty() and amount > 0 and amount <= MAX_AMOUNT and balance() >= amount

# Gold and economic totals share the existing world snapshot. Persist via normal save.
# No new wallet, save file or day-change hook.
func credit(amount: int, category: String = "Outros", day: int = 0, breakdown: Dictionary = {}) -> bool:
	if _busy or str(Saves.current.get("id", "")).is_empty() or amount <= 0 or amount > MAX_AMOUNT or balance() > MAX_AMOUNT - amount: return false
	_busy = true
	var data := snapshot()
	data["earned"] = int(data["earned"]) + amount
	Saves.current[SAVE_KEY] = data
	_record_finance(amount, true, category, day, breakdown)
	PlayerManager.add_gold(amount)
	_busy = false
	return true

func debit(amount: int, category: String = "Outros") -> bool:
	if _busy or not can_pay(amount): return false
	_busy = true
	var previous := snapshot()
	var data := previous.duplicate(true)
	data["spent"] = int(data["spent"]) + amount
	Saves.current[SAVE_KEY] = data
	var old_history: Variant = Saves.current.get(FINANCE_KEY, null)
	_record_finance(amount, false, category)
	var ok := PlayerManager.spend_gold(amount)
	if not ok:
		Saves.current[SAVE_KEY] = previous
		_restore_live_key(FINANCE_KEY, old_history)
	_busy = false
	return ok

# Caixa de vendas: fila compartilhada pelas caixas do mundo, não pelo objeto.
const SHIPPING_KEY := "shipping_queue"
const LAST_SHIPPING_KEY := "shipping_last_sale"
const SHIPPING_LIMIT := 80
const InventoryCore = preload("res://scripts/inventory/InventoryManager.gd")

func can_ship(stack: Dictionary) -> bool:
	var id := str(stack.get("id", ""))
	var data: Dictionary = _prices.get(id, {})
	return not data.is_empty() and id != "caixa_vendas" and str(data.get("category", "")) not in ["Ferramenta", "Arma", "Equipamento"] and sell_price(stack) > 0

func shipping_snapshot() -> Dictionary:
	var raw: Variant = Saves.current.get(SHIPPING_KEY, [])
	if not raw is Array or raw.size() > SHIPPING_LIMIT:
		return {"ok": false, "items": [], "total": 0}
	var total := 0
	for entry in raw:
		if not entry is Dictionary or not can_ship(entry):
			return {"ok": false, "items": [], "total": 0}
		var amount: Variant = entry.get("quantity")
		var data: Dictionary = _prices[str(entry["id"])]
		if not (amount is int or amount is float) or not is_finite(float(amount)) or amount != floor(amount) or amount < 1 or amount > int(data.get("max_stack", 1)):
			return {"ok": false, "items": [], "total": 0}
		var value := quote_sale(entry, int(amount))
		if value <= 0 or total > MAX_AMOUNT - value:
			return {"ok": false, "items": [], "total": 0}
		total += value
	return {"ok": true, "items": raw.duplicate(true), "total": total}

func _shipping_inventory_valid(inv: InventoryCore) -> bool:
	return inv != null and not _busy and not inv.save_blocked and not inv.world_id.is_empty() and inv.world_id == str(Saves.current.get("id", "")) and inv.inventory.size() == InventoryCore.SLOT_COUNT and inv._validate_save(inv.inventory)

func _shipping_commit(inv: InventoryCore, slots: Array[Dictionary], items: Array) -> void:
	# Inventário é compartilhado com a UI: manter a mesma instância do Array.
	for i in range(slots.size()): inv.inventory[i] = slots[i]
	var update := {"inventory": slots.duplicate(true)}
	update[SHIPPING_KEY] = items.duplicate(true)
	Saves.current.merge(update, true)

func shipping_deposit(inv: InventoryCore, index: int, expected: Dictionary, amount: int) -> String:
	if not _shipping_inventory_valid(inv): return "Inventário indisponível."
	if index < 0 or index >= inv.inventory.size(): return "Seleção inválida."
	var current: Dictionary = inv.inventory[index]
	if current != expected or not can_ship(current): return "Item indisponível para venda."
	if amount <= 0 or amount > int(current.get("quantity", 0)): return "Quantidade inválida."
	var state := shipping_snapshot()
	if not state["ok"]: return "Dados de vendas inválidos; itens preservados."
	var value := quote_sale(current, amount)
	if value <= 0 or int(state["total"]) > MAX_AMOUNT - value: return "Limite de valor da caixa atingido."
	var items: Array = state["items"]
	var remaining := amount
	var limit := inv._max_stack(str(current["id"]))
	for entry in items:
		if not InventoryCore.stacks_compatible(entry, current): continue
		var moved := mini(remaining, maxi(0, limit - int(entry["quantity"])))
		entry["quantity"] = int(entry["quantity"]) + moved
		remaining -= moved
		if remaining == 0: break
	while remaining > 0:
		if items.size() >= SHIPPING_LIMIT: return "Caixa cheia. Retire alguns produtos."
		var copy := current.duplicate(true)
		copy["quantity"] = mini(limit, remaining)
		items.append(copy)
		remaining -= int(copy["quantity"])
	var slots: Array[Dictionary] = inv.inventory.duplicate(true)
	if amount == int(current["quantity"]): slots[index] = {}
	else: slots[index]["quantity"] = int(current["quantity"]) - amount
	_shipping_commit(inv, slots, items)
	return ""

func shipping_withdraw(inv: InventoryCore, index: int, expected: Dictionary, amount: int) -> String:
	if not _shipping_inventory_valid(inv): return "Inventário indisponível."
	var state := shipping_snapshot()
	if not state["ok"]: return "Dados de vendas inválidos; itens preservados."
	var items: Array = state["items"]
	if index < 0 or index >= items.size() or items[index] != expected: return "Seleção mudou. Escolha o produto novamente."
	var current: Dictionary = items[index]
	if amount <= 0 or amount > int(current["quantity"]): return "Quantidade inválida."
	var stack := current.duplicate(true)
	stack["quantity"] = amount
	var slots: Array[Dictionary] = inv.inventory.duplicate(true)
	if inv._insert_stack(slots, stack) != 0: return "Inventário cheio. Produto preservado."
	if amount == int(current["quantity"]): items.remove_at(index)
	else: items[index]["quantity"] = int(current["quantity"]) - amount
	_shipping_commit(inv, slots, items)
	return ""

# Chamado exclusivamente pela virada real do calendário; editar data não vende.
# Limpa antes de emitir stats_changed (via credit); falha mantém a fila intacta.
func settle_shipping(ended_day: int) -> int:
	if _busy or str(Saves.current.get("id", "")).is_empty(): return 0
	var state := shipping_snapshot()
	var total := int(state["total"])
	if not state["ok"] or total <= 0 or balance() > MAX_AMOUNT - total: return 0
	var old_receipt: Variant = Saves.current.get(LAST_SHIPPING_KEY, null)
	var lines: Array = []
	for entry in state["items"]:
		lines.append({"stack": entry.duplicate(true), "name": item_name(str(entry["id"])), "category": shipping_category(str(entry["id"])), "quality": quality(entry), "unit_price": sell_price(entry), "total": quote_sale(entry, int(entry["quantity"]))})
	Saves.current[SHIPPING_KEY] = []
	Saves.current[LAST_SHIPPING_KEY] = {"day": ended_day, "total": total, "lines": lines}
	var breakdown: Dictionary = {}
	for line in lines:
		var category := str(line["category"])
		breakdown[category] = int(breakdown.get(category, 0)) + int(line["total"])
	if not credit(total, "Outros", ended_day, breakdown):
		Saves.current[SHIPPING_KEY] = state["items"]
		if old_receipt == null: Saves.current.erase(LAST_SHIPPING_KEY)
		else: Saves.current[LAST_SHIPPING_KEY] = old_receipt
		return 0
	return total


const REPORT_CATEGORIES := ["Agricultura", "Pesca", "Criação de animais", "Mineração", "Produtos processados", "Outros"]

func shipping_category(id: String) -> String:
	var data: Dictionary = _prices.get(id, {})
	var category := str(data.get("category", ""))
	if category in ["Cultivo", "Fruta", "Semente"]: return "Agricultura"
	if category == "Pesca" and (id == "peixe" or id.begins_with("peixe_")): return "Pesca"
	if category == "Produto animal": return "Criação de animais"
	if category in ["Minério", "Barra", "Joia"] or id in ["pedra", "carvao"]: return "Mineração"
	if category == "Alimento" or id == "tabua_madeira": return "Produtos processados"
	return "Outros"

# Apenas leitura: nunca liquida a fila, nunca altera ouro nem o comprovante.
# Preço e qualidade são os registrados na venda, não os preços atuais.
func shipping_report(ended_day: int, paid: int) -> Dictionary:
	if paid <= 0: return {}
	var raw: Variant = Saves.current.get(LAST_SHIPPING_KEY, {})
	if not raw is Dictionary or int(raw.get("day", -1)) != ended_day or int(raw.get("total", -1)) != paid: return {}
	var lines: Variant = raw.get("lines", [])
	if not lines is Array or lines.is_empty() or lines.size() > SHIPPING_LIMIT: return {}
	var rows: Array[Dictionary] = []
	var groups: Dictionary = {}
	var total := 0
	var count := 0
	for entry in lines:
		if not entry is Dictionary: return {}
		var stack: Variant = entry.get("stack", {})
		if not stack is Dictionary: return {}
		var id := str(stack.get("id", ""))
		var amount := int(stack.get("quantity", 0))
		var unit := int(entry.get("unit_price", 0))
		var value := int(entry.get("total", 0))
		if id.is_empty() or amount <= 0 or unit <= 0 or value <= 0 or value > MAX_AMOUNT or unit > MAX_AMOUNT or amount > MAX_AMOUNT or amount * unit != value or total > paid - value: return {}
		var category := str(entry.get("category", shipping_category(id)))
		if category not in REPORT_CATEGORIES: category = "Outros"
		var grade := str(entry.get("quality", quality(stack)))
		var item := {"id": id, "name": str(entry.get("name", item_name(id))), "category": category, "quality": grade, "quantity": amount, "unit_price": unit, "total": value}
		rows.append(item)
		var group: Dictionary = groups.get(category, {"quantity": 0, "total": 0})
		group["quantity"] = int(group["quantity"]) + amount
		group["total"] = int(group["total"]) + value
		groups[category] = group
		total += value
		count += amount
	if total != paid: return {}
	return {"day": ended_day, "total": total, "quantity": count, "categories": groups, "rows": rows}

func report_icon(id: String) -> Texture2D:
	var data: Dictionary = _prices.get(id, {})
	var path := str(data.get("icon", ""))
	if not path.is_empty() and ResourceLoader.exists(path): return load(path) as Texture2D
	return null

# Lojas: preços comerciais e estoque diário; amizade por proprietário.
const ShopData = preload("res://scripts/economy/ShopDatabase.gd")
const SHOP_MAX_QUANTITY := 9999
const SHOP_STOCK_KEY := "shop_daily_purchases"
const SHOP_SEASONS: Array[String] = ["Primavera", "Verão", "Outono", "Inverno"]

func shop_season() -> String:
	var value := str(Saves.current.get("season", "Primavera"))
	return value if value in SHOP_SEASONS else "Primavera"

func shop_owner(shop_id: String) -> String:
	return str(ShopData.OWNERS.get(shop_id, ""))

func shop_owner_hearts(shop_id: String) -> int:
	var owner := shop_owner(shop_id)
	if owner.is_empty(): return 0
	var record: Dictionary = NPCManager.state(owner)
	if not bool(record.get("met", false)): return 0
	# Mesma unidade da amizade existente: 250 pontos por coração.
	return clampi(floori(float(record.get("friendship", 0)) / 250.0), 0, 10)

func shop_discount(shop_id: String) -> int:
	return ShopData.discount(shop_owner_hearts(shop_id))

func shop_required_hearts(shop_id: String, item_id: String) -> int:
	var rule := ShopData.special_rule(shop_id, item_id)
	return int(rule[0]) if not rule.is_empty() else 0

func shop_unlocked(shop_id: String, item_id: String) -> bool:
	var required := shop_required_hearts(shop_id, item_id)
	return required == 0 or shop_owner_hearts(shop_id) >= required

func shop_unit_price(shop_id: String, item_id: String) -> int:
	if not _shop_has_item(shop_id, item_id): return 0
	var base := buy_price(item_id)
	if base <= 0: return 0
	# Protege revenda direta e as duas rotas de processamento de insumos
	# comprados que ficariam lucrativas com 15% (maionese e queijo normais).
	var floor_price := maxi(1, sell_price({"id": item_id}))
	if item_id == "ovo": floor_price = maxi(floor_price, sell_price({"id": "maionese"}))
	if item_id == "leite": floor_price = maxi(floor_price, sell_price({"id": "queijo"}))
	return maxi(floor_price, roundi(float(base) * (100 - shop_discount(shop_id)) / 100.0))

func _shop_has_item(shop_id: String, item_id: String) -> bool:
	var shop: Dictionary = ShopData.SHOPS.get(shop_id, {})
	return item_id in shop.get("buy", []) or not ShopData.special_rule(shop_id, item_id).is_empty() or shop_is_daily_dish(shop_id, item_id)

func shop_stock_limit(shop_id: String, item_id: String) -> int:
	var data: Dictionary = _prices.get(item_id, {})
	if data.is_empty() or not _shop_has_item(shop_id, item_id): return 0
	if shop_is_daily_dish(shop_id, item_id): return ShopData.DAILY_DISH_LIMIT
	var rule := ShopData.special_rule(shop_id, item_id)
	return int(rule[1]) if not rule.is_empty() else ShopData.daily_limit(shop_id, item_id, data)

func shop_seasons(item_id: String) -> String:
	return ShopData.season_text(item_id)

func shop_in_season(item_id: String) -> bool:
	return ShopData.in_season(item_id, SHOP_SEASONS.find(shop_season()))

func shop_stock(shop_id: String, item_id: String) -> int:
	var limit := shop_stock_limit(shop_id, item_id)
	if limit <= 0 or not shop_unlocked(shop_id, item_id) or not shop_in_season(item_id) or str(Saves.current.get("id", "")).is_empty(): return 0
	var raw: Variant = Saves.current.get(SHOP_STOCK_KEY, {})
	if not raw is Dictionary: return 0
	var purchases: Variant = raw.get(shop_id, {})
	if not purchases is Dictionary: return 0
	var count: Variant = purchases.get(item_id, 0)
	# JSON carrega inteiros como float. Dados inválidos não concedem estoque grátis.
	if not (count is int or count is float) or not is_finite(float(count)) or count != floor(count) or count < 0: return 0
	return maxi(0, limit - int(minf(float(count), float(limit))))

func shop_stock_state(shop_id: String) -> Dictionary:
	var result := {"season": shop_season(), "owner_hearts": shop_owner_hearts(shop_id)}
	var shop := shop_catalog(shop_id)
	for item in shop.get("buy", []):
		result[str(item)] = shop_stock(shop_id, str(item))
	return result

# Somente a virada real do dia repõe estoque, nunca abrir loja ou editar data.
func restock_shops() -> void:
	if str(Saves.current.get("id", "")).is_empty() or _busy: return
	Saves.current[SHOP_STOCK_KEY] = {}


func shop_ids() -> Array:
	return ShopData.SHOPS.keys()

func shop_catalog(shop_id: String) -> Dictionary:
	var data: Dictionary = ShopData.SHOPS.get(shop_id, {})
	var result := data.duplicate(true)
	if result.is_empty(): return result
	var buy: Array = result.get("buy", [])
	var extra: Dictionary = ShopData.SPECIAL.get(shop_id, {})
	for id in extra:
		if id not in buy: buy.append(id)
	if shop_id == "tavern":
		var dish := tavern_daily_dish()
		if not dish.is_empty() and dish not in buy: buy.append(dish)
	return result

func shop_quote_buy(shop_id: String, item_id: String, amount: int = 1) -> int:
	var shop := shop_catalog(shop_id)
	if amount < 1 or amount > SHOP_MAX_QUANTITY or item_id not in shop.get("buy", []): return 0
	if amount > shop_stock(shop_id, item_id): return 0
	var unit := shop_unit_price(shop_id, item_id)
	if unit <= 0 or amount > MAX_AMOUNT / float(unit): return 0
	return unit * amount

# Limite executável da compra: simular a inserção com as mesmas regras da transação.
func shop_max_buy(inv: InventoryCore, shop_id: String, item_id: String) -> int:
	if not _shipping_inventory_valid(inv) or not inv.item_db.has(item_id): return 0
	var price := shop_unit_price(shop_id, item_id)
	if price <= 0: return 0
	var limit := mini(shop_stock(shop_id, item_id), SHOP_MAX_QUANTITY)
	limit = mini(limit, floori(float(maxi(0, balance())) / price))
	limit = mini(limit, floori(float(MAX_AMOUNT) / price))
	if limit <= 0: return 0
	var slots: Array[Dictionary] = inv.inventory.duplicate(true)
	return limit - inv.add_to_slots(slots, item_id, limit)

func shop_max_sell(shop_id: String, stack: Dictionary) -> int:
	var price := shop_quote_sell(shop_id, stack)
	if price <= 0 or str(Saves.current.get("id", "")).is_empty(): return 0
	var room := maxi(0, MAX_AMOUNT - balance())
	return mini(mini(int(stack.get("quantity", 0)), SHOP_MAX_QUANTITY), floori(float(room) / price))

func shop_quote_sell(shop_id: String, stack: Dictionary, amount: int = 1) -> int:
	var shop := shop_catalog(shop_id)
	if amount < 1 or amount > SHOP_MAX_QUANTITY or str(stack.get("id", "")) not in shop.get("sell", []): return 0
	if not can_ship(stack): return 0
	return quote_sale(stack, amount)

# Pré-validação em cópia: nenhum ouro ou item é alterado se a operação falhar.
func shop_buy(inv: InventoryCore, shop_id: String, item_id: String, amount: int, expected_total: int = -1) -> String:
	if not _shipping_inventory_valid(inv): return "Inventário indisponível."
	if shop_stock_limit(shop_id, item_id) <= 0 or amount <= 0 or amount > SHOP_MAX_QUANTITY or not inv.item_db.has(item_id): return "Produto ou quantidade indisponível nesta loja."
	if not shop_unlocked(shop_id, item_id): return "Requer %d corações com o proprietário." % shop_required_hearts(shop_id, item_id)
	if not shop_in_season(item_id): return "Fora de estação: " + shop_seasons(item_id)
	if amount > shop_stock(shop_id, item_id): return "Estoque insuficiente. Reposição amanhã."
	var value := shop_quote_buy(shop_id, item_id, amount)
	if value <= 0: return "Produto ou quantidade indisponível nesta loja."
	if expected_total >= 0 and value != expected_total: return "Preço alterado. Confira e confirme novamente."
	if not can_pay(value): return "Ouro insuficiente."
	var slots: Array[Dictionary] = inv.inventory.duplicate(true)
	if inv.add_to_slots(slots, item_id, amount) != 0: return "Inventário cheio. Compra cancelada."
	if not inv._validate_save(slots): return "Dados de item inválidos."
	# Registrar o consumo antes do sinal de mudança do saldo; desfazer na falha.
	var old_stock: Variant = Saves.current.get(SHOP_STOCK_KEY, null)
	var stock: Dictionary = Saves.current.get(SHOP_STOCK_KEY, {}).duplicate(true)
	var purchases: Dictionary = stock.get(shop_id, {})
	purchases[item_id] = int(purchases.get(item_id, 0)) + amount
	stock[shop_id] = purchases
	Saves.current[SHOP_STOCK_KEY] = stock
	var error := _shop_commit(inv, slots, value, false, "Compras: " + str(shop_catalog(shop_id).get("name", shop_id)))
	if not error.is_empty():
		if old_stock == null: Saves.current.erase(SHOP_STOCK_KEY)
		else: Saves.current[SHOP_STOCK_KEY] = old_stock
	return error

func shop_sell(inv: InventoryCore, shop_id: String, index: int, expected: Dictionary, amount: int, expected_total: int = -1) -> String:
	if not _shipping_inventory_valid(inv): return "Inventário indisponível."
	if index < 0 or index >= inv.inventory.size(): return "Seleção inválida."
	var current: Dictionary = inv.inventory[index]
	if current != expected or current.is_empty(): return "Seleção mudou. Escolha o produto novamente."
	if amount <= 0 or amount > int(current.get("quantity", 0)): return "Quantidade inválida."
	var value := shop_quote_sell(shop_id, current, amount)
	if value <= 0: return "Esta loja não compra este produto."
	if expected_total >= 0 and value != expected_total: return "Preço alterado. Confira e confirme novamente."
	if balance() > MAX_AMOUNT - value: return "Limite de ouro atingido."
	var slots: Array[Dictionary] = inv.inventory.duplicate(true)
	if amount == int(current["quantity"]): slots[index] = {}
	else: slots[index]["quantity"] = int(current["quantity"]) - amount
	return _shop_commit(inv, slots, value, true, shipping_category(str(current["id"])))

func _shop_commit(inv: InventoryCore, slots: Array[Dictionary], value: int, income: bool, category: String = "Outros") -> String:
	# Atualizar os slots e o snapshot antes de credit/debit emitir stats_changed.
	# Preservar a instância compartilhada com a UI e não alterar a fila de vendas.
	var previous: Array[Dictionary] = inv.inventory.duplicate(true)
	var saved: Variant = Saves.current.get("inventory", null)
	for i in range(slots.size()): inv.inventory[i] = slots[i]
	Saves.current["inventory"] = slots.duplicate(true)
	var ok := credit(value, category) if income else debit(value, category)
	if ok: return ""
	for i in range(previous.size()): inv.inventory[i] = previous[i]
	if saved == null: Saves.current.erase("inventory")
	else: Saves.current["inventory"] = saved
	return "Transação recusada. Nenhum item foi movimentado."

# V1.7 — animais vivos não são itens de inventário.
const AnimalFarm = preload("res://scripts/animals/AnimalManager.gd")
const AnimalData = preload("res://scripts/animals/AnimalDatabase.gd")
const Companions = preload("res://scripts/animals/CompanionProgress.gd")
const LIVE_STOCK_GROUP := "_live_animals"
const LIVE_CATALOG := {
	"chicken": {"name": "Pintinho", "price": 650, "limit": 4, "home": "coop"},
	"cow": {"name": "Bezerro", "price": 2200, "limit": 2, "home": "barn"},
	"dog": {"name": "Cachorro", "price": 0, "limit": 1},
	"horse": {"name": "Cavalo", "price": 3500, "limit": 1}
}

func live_animal_stock(kind: String) -> int:
	if str(Saves.current.get("id", "")).is_empty() or not LIVE_CATALOG.has(kind): return 0
	if kind in Companions.KINDS:
		var raw_companions: Variant = Saves.current.get(Companions.SAVE_KEY, {})
		return 1 if raw_companions is Dictionary and not raw_companions.has(kind) else 0
	var raw: Variant = Saves.current.get(SHOP_STOCK_KEY, {})
	if not raw is Dictionary: return 0
	var counts: Variant = raw.get(LIVE_STOCK_GROUP, {})
	if not counts is Dictionary: return 0
	var n: Variant = counts.get(kind, 0)
	if not (n is int or n is float) or not is_finite(float(n)) or n < 0 or n != floor(n): return 0
	return maxi(0, int(LIVE_CATALOG[kind]["limit"]) - int(minf(float(n), float(LIVE_CATALOG[kind]["limit"]))))

func live_animal_purchase_error(kind: String) -> String:
	if _busy or str(Saves.current.get("id", "")).is_empty(): return "Mundo indisponível."
	if not LIVE_CATALOG.has(kind): return "Animal inválido."
	if live_animal_stock(kind) <= 0: return "Companheiro já adquirido." if kind in Companions.KINDS else "Esgotado. Reposição amanhã."
	if kind not in Companions.KINDS:
		var state := AnimalFarm.snapshot()
		if state.is_empty(): return "Cadastro de animais indisponível."
		var home := str(LIVE_CATALOG[kind]["home"])
		var record: Dictionary = state["buildings"][home]
		var level := int(record["level"])
		var site: Dictionary = record.get("site", {})
		if level <= 0 or str(record.get("phase", "")) != "ready" or site.is_empty() or bool(site.get("provisional", true)): return "Posicione e conclua o %s primeiro." % AnimalData.BUILDINGS[home]
		if AnimalFarm.occupancy(home) + AnimalFarm.reserved_births(state, home) >= AnimalData.capacity(level): return "Instalação lotada (incluindo nascimentos reservados)."
	var price := int(LIVE_CATALOG[kind]["price"])
	if price > 0 and not can_pay(price): return "Ouro insuficiente."
	return ""

func _restore_live_key(key: String, previous: Variant) -> void:
	if previous == null: Saves.current.erase(key)
	else: Saves.current[key] = previous

func buy_live_animal(kind: String, custom_name: String = "") -> String:
	var error := live_animal_purchase_error(kind)
	if not error.is_empty(): return error
	var price := int(LIVE_CATALOG[kind]["price"])
	var companion := kind in Companions.KINDS
	var key := Companions.SAVE_KEY if companion else AnimalFarm.SAVE_KEY
	var old: Variant = Saves.current.get(key, null)
	var old_stock: Variant = Saves.current.get(SHOP_STOCK_KEY, null)
	if companion:
		if not Companions.adopt(kind): return "Não foi possível adquirir o companheiro."
	else:
		var result := AnimalFarm.create_animal(kind, custom_name, false)
		if not bool(result.get("ok", false)): return str(result.get("message", "Compra recusada."))
		var stock: Dictionary = Saves.current.get(SHOP_STOCK_KEY, {}).duplicate(true)
		var counts: Dictionary = stock.get(LIVE_STOCK_GROUP, {})
		counts[kind] = int(counts.get(kind, 0)) + 1
		stock[LIVE_STOCK_GROUP] = counts
		Saves.current[SHOP_STOCK_KEY] = stock
	if price > 0 and not debit(price, "Compra de animais"):
		_restore_live_key(key, old)
		_restore_live_key(SHOP_STOCK_KEY, old_stock)
		return "Pagamento recusado. Aquisição cancelada."
	return ""

func live_animal_sale_price(animal: Dictionary) -> int:
	var kind := str(animal.get("species", ""))
	if not AnimalData.SPECIES.has(kind): return 0
	# Filhotes 40%; adultos 65–80% conforme amizade. Saúde reduz o preço.
	var adult := AnimalData.is_adult(kind, animal)
	var percent := 65.0 + 15.0 * clampf(float(animal.get("friendship", 0)), 0.0, 100.0) / 100.0 if adult else 40.0
	var health := clampf(float(animal.get("health", 0)), 0.0, 100.0)
	return maxi(1, floori(float(LIVE_CATALOG[kind]["price"]) * percent / 100.0 * (0.5 + health / 200.0)))

func live_animal_sale_error(id: String, expected: Dictionary) -> String:
	if _busy or str(Saves.current.get("id", "")).is_empty(): return "Mundo indisponível."
	var state := AnimalFarm.snapshot()
	if state.is_empty(): return "Cadastro indisponível."
	var animal: Dictionary = state["animals"].get(id, {})
	if animal.is_empty() or animal != expected: return "Animal mudou. Selecione novamente."
	if not AnimalFarm._breeding_key(state, id).is_empty(): return "Conclua ou cancele a reprodução antes da venda."
	if not str(animal.get("pending_quality", "")).is_empty(): return "Recolha o produto pendente antes da venda."
	var price := live_animal_sale_price(animal)
	if price <= 0 or balance() > MAX_AMOUNT - price: return "Valor inválido ou limite de ouro atingido."
	return ""

func sell_live_animal(id: String, expected: Dictionary) -> String:
	var error := live_animal_sale_error(id, expected)
	if not error.is_empty(): return error
	var price := live_animal_sale_price(expected)
	var old: Variant = Saves.current.get(AnimalFarm.SAVE_KEY, null)
	var result := AnimalFarm.remove_animal(id)
	if not bool(result.get("ok", false)): return str(result.get("message", "Venda recusada."))
	if not credit(price, "Criação de animais"):
		_restore_live_key(AnimalFarm.SAVE_KEY, old)
		return "Pagamento recusado. Venda cancelada."
	return ""

# V2.6.5 — tratamento presencial, sem alterar alimentação, idade ou produção.
func animal_care_quote(id: String) -> Dictionary:
	var q := {"id": id, "animal": {}, "health": 0, "target": 0, "fee": 0, "error": ""}
	if _busy or str(Saves.current.get("id", "")).is_empty():
		q["error"] = "Mundo indisponível."
		return q
	var state := AnimalFarm.snapshot()
	var animal: Dictionary = state.get("animals", {}).get(id, {})
	if animal.is_empty() or not AnimalData.SPECIES.has(str(animal.get("species", ""))):
		q["error"] = "Animal indisponível."
		return q
	q["animal"] = animal.duplicate(true)
	var health := int(animal["health"])
	var target := mini(100, health + 30)
	q["health"] = health
	q["target"] = target
	if health >= 100:
		q["error"] = "O animal já está saudável."
		return q
	var restored := animal.duplicate(true)
	restored["health"] = target
	var resale_gain := maxi(0, live_animal_sale_price(restored) - live_animal_sale_price(animal))
	var base_fee := 60 if animal["species"] == "chicken" else 140
	var labor := maxi(1, roundi(float(base_fee) * (100 - shop_discount("animals")) / 100.0))
	q["fee"] = labor + resale_gain
	if not can_pay(int(q["fee"])): q["error"] = "Ouro insuficiente."
	return q

func treat_animal(id: String, expected: Dictionary, expected_fee: int) -> String:
	var q := animal_care_quote(id)
	var error := str(q["error"])
	if not error.is_empty(): return error
	if q["animal"] != expected or int(q["fee"]) != expected_fee: return "O orçamento mudou. Confira novamente."
	var state := AnimalFarm.snapshot()
	if state.is_empty() or state["animals"].get(id, {}) != expected: return "Animal indisponível."
	var previous: Variant = Saves.current.get(AnimalFarm.SAVE_KEY, null)
	state["animals"][id]["health"] = int(q["target"])
	AnimalFarm._store(state)
	if not debit(expected_fee, "Cuidados com animais"):
		_restore_live_key(AnimalFarm.SAVE_KEY, previous)
		return "Pagamento recusado. Tratamento cancelado."
	return ""

# V1.8 — contratos pagos; o serviço de obras continua responsável pelo registro,
# terreno, calendário e capacidade. Dev mantém os atalhos gratuitos de teste.
const ConstructionDB = preload("res://scripts/buildings/BuildingDatabase.gd")
const ConstructionService = preload("res://scripts/buildings/BuildingManager.gd")

func construction_quote(inv: InventoryCore, id: String, target: int, supply_missing: bool = false) -> Dictionary:
	var cost := ConstructionDB.contract_cost(id, target)
	if cost.is_empty(): return {"error": "Contrato desconhecido."}
	var quote := {"gold": cost["gold"], "base_gold": cost["gold"], "supply_cost": 0, "supplied": {}, "materials": cost["materials"], "owned": {}, "days": int(ConstructionDB.DEFINITIONS[id]["construction_days"]) if target == 1 else ConstructionDB.upgrade_days(id, target - 1), "error": ""}
	if not _shipping_inventory_valid(inv):
		quote["error"] = "Inventário indisponível."
		return quote
	var owned: Dictionary = quote["owned"]
	for material in cost["materials"]: owned[material] = 0
	for stack in inv.inventory:
		var material := str(stack.get("id", ""))
		if owned.has(material): owned[material] = int(owned[material]) + int(stack["quantity"])
	var state := ConstructionService.snapshot()
	if not state.has(id):
		quote["error"] = "Cadastro de construções indisponível."
		return quote
	var record: Dictionary = state[id]
	if target == 1:
		if record["status"] != "unowned": quote["error"] = "Instalação já contratada."
	elif record["status"] != "ready" or bool(record["site"].get("provisional", true)):
		quote["error"] = "Conclua e posicione a instalação antes de melhorar."
	elif bool(record["upgrading"]):
		quote["error"] = "Já existe uma melhoria em andamento."
	elif int(record["level"]) + 1 != target:
		quote["error"] = "A melhoria deve ser para o próximo nível."
	if not str(quote["error"]).is_empty(): return quote
	var missing: Dictionary = {}
	var supply_cost := 0
	for material in cost["materials"]:
		var shortage := maxi(0, int(cost["materials"][material]) - int(owned[material]))
		if shortage <= 0: continue
		missing[material] = shortage
		if supply_missing:
			var unit := buy_price(str(material))
			if unit <= 0 or shortage > MAX_AMOUNT / float(unit):
				quote["error"] = "Material sem orçamento de fornecimento."
				return quote
			supply_cost += shortage * unit
	if supply_missing and not missing.is_empty():
		if shop_owner_hearts("carpenter") < 4:
			quote["error"] = "Fornecimento requer 4 corações com Liza."
			return quote
		if supply_cost > MAX_AMOUNT - int(cost["gold"]):
			quote["error"] = "Orçamento acima do limite."
			return quote
		quote["supplied"] = missing
		quote["supply_cost"] = supply_cost
		quote["gold"] = int(cost["gold"]) + supply_cost
	if not can_pay(int(quote["gold"])):
		quote["error"] = "Ouro insuficiente."
	elif not supply_missing and not missing.is_empty():
		quote["error"] = "Materiais insuficientes."
	return quote

func buy_construction(inv: InventoryCore, id: String, target: int, supply_missing: bool = false, expected_gold: int = -1) -> String:
	var quote := construction_quote(inv, id, target, supply_missing)
	var error := str(quote.get("error", "Contrato inválido."))
	if not error.is_empty(): return error
	if expected_gold >= 0 and int(quote["gold"]) != expected_gold: return "O orçamento mudou. Confira novamente."
	var slots: Array[Dictionary] = inv.inventory.duplicate(true)
	for material in quote["materials"]:
		var remaining := int(quote["materials"][material]) - int(quote["supplied"].get(material, 0))
		for i in range(slots.size()):
			if remaining <= 0: break
			if slots[i].get("id", "") != material: continue
			var amount := mini(remaining, int(slots[i]["quantity"]))
			slots[i]["quantity"] = int(slots[i]["quantity"]) - amount
			if int(slots[i]["quantity"]) == 0: slots[i] = {}
			remaining -= amount
			if remaining == 0: break
		if remaining != 0: return "Materiais insuficientes."
	if not inv._validate_save(slots): return "Inventário inválido."
	# Registrar a obra antes da emissão de stats_changed; restaurar o registro
	# se o pagamento falhar. _shop_commit restaura os slots nesse caso.
	var previous: Variant = Saves.current.get(AnimalFarm.SAVE_KEY, null)
	var result := ConstructionService.register_contract(id) if target == 1 else ConstructionService.register_upgrade(id)
	if not bool(result.get("ok", false)): return str(result.get("message", "Contrato recusado."))
	error = _shop_commit(inv, slots, int(quote["gold"]), false, "Construções e melhorias")
	if not error.is_empty(): _restore_live_key(AnimalFarm.SAVE_KEY, previous)
	return error

# V1.9 — diário financeiro agregado, separado dos totais legados.
const FINANCE_KEY := "finance_history"
const FINANCE = preload("res://scripts/economy/FinanceHistory.gd")

func finance_day() -> int:
	return FINANCE.absolute_day(Saves.current)

func _record_finance(amount: int, income: bool, category: String, day: int = 0, breakdown: Dictionary = {}) -> void:
	Saves.current[FINANCE_KEY] = FINANCE.record(Saves.current.get(FINANCE_KEY, {}), day if day > 0 else finance_day(), balance(), amount, income, category, breakdown)

func finance_summary(period: int = 0) -> Dictionary:
	return FINANCE.summarize(Saves.current.get(FINANCE_KEY, {}), finance_day(), period)

# V2.6.3 — encomenda única, armazenada no próprio mundo.
const TOOL_UPGRADE = preload("res://scripts/economy/ToolUpgradeDatabase.gd")
const TOOL_UPGRADE_KEY := "blacksmith_upgrade"

func tool_upgrade_job() -> Dictionary:
	var raw: Variant = Saves.current.get(TOOL_UPGRADE_KEY, {})
	if not TOOL_UPGRADE.valid_job(raw): return {"error": "Registro de melhoria inválido. Nenhum item foi movimentado."}
	return raw.duplicate(true)

func tool_upgrade_quote(inv: InventoryCore, index: int) -> Dictionary:
	if not _shipping_inventory_valid(inv) or index < 0 or index >= inv.inventory.size(): return {"error": "Selecione uma ferramenta do inventário."}
	var stack: Dictionary = inv.inventory[index]
	var q := TOOL_UPGRADE.recipe(str(stack.get("id", "")))
	if q.is_empty() or int(stack.get("quantity", 0)) != 1: return {"error": "Esta ferramenta não possui próximo nível."}
	if not inv.item_db.has(q["target"]) or not inv.item_db.has(q["material"]): return {"error": "Receita indisponível."}
	q["index"] = index
	q["stack"] = stack.duplicate(true)
	q["gold"] = maxi(1, roundi(float(q["fee"]) * (100 - shop_discount("blacksmith")) / 100.0))
	var owned := 0
	for item in inv.inventory:
		if item.get("id", "") == q["material"]: owned += int(item.get("quantity", 0))
	q["owned"] = owned
	q["error"] = ""
	if not tool_upgrade_job().is_empty(): q["error"] = "Já existe uma encomenda ou registro pendente."
	elif shop_owner_hearts("blacksmith") < int(q["hearts"]): q["error"] = "Requer %d corações com Eduardo." % int(q["hearts"])
	elif owned < int(q["quantity"]): q["error"] = "Barras insuficientes."
	elif not can_pay(int(q["gold"])): q["error"] = "Ouro insuficiente."
	return q

func tool_upgrade_order(inv: InventoryCore, index: int, expected: Dictionary) -> String:
	var q := tool_upgrade_quote(inv, index)
	var error := str(q.get("error", "Receita inválida."))
	if not error.is_empty(): return error
	if q != expected: return "A oferta mudou. Confira e confirme novamente."
	var slots: Array[Dictionary] = inv.inventory.duplicate(true)
	slots[index] = {}
	var remaining := int(q["quantity"])
	for i in range(slots.size()):
		if slots[i].get("id", "") != q["material"]: continue
		var amount := mini(remaining, int(slots[i]["quantity"]))
		slots[i]["quantity"] = int(slots[i]["quantity"]) - amount
		if int(slots[i]["quantity"]) == 0: slots[i] = {}
		remaining -= amount
		if remaining == 0: break
	if remaining != 0 or not inv._validate_save(slots): return "Inventário inválido."
	var previous: Variant = Saves.current.get(TOOL_UPGRADE_KEY, null)
	Saves.current[TOOL_UPGRADE_KEY] = {"source": q["source"], "target": q["target"], "remaining": q["days"]}
	error = _shop_commit(inv, slots, int(q["gold"]), false, "Melhoria de ferramentas")
	if not error.is_empty(): _restore_live_key(TOOL_UPGRADE_KEY, previous)
	return error

# Chamado somente na virada real do dia, inclusive durante o sono.
func advance_tool_upgrade() -> void:
	if _busy or str(Saves.current.get("id", "")).is_empty(): return
	var job := tool_upgrade_job()
	if job.is_empty() or job.has("error") or int(job["remaining"]) <= 0: return
	job["remaining"] = int(job["remaining"]) - 1
	Saves.current[TOOL_UPGRADE_KEY] = job

func tool_upgrade_collect_error(inv: InventoryCore) -> String:
	if not _shipping_inventory_valid(inv): return "Inventário indisponível."
	var job := tool_upgrade_job()
	if job.has("error"): return str(job["error"])
	if job.is_empty(): return "Nenhuma encomenda."
	if int(job["remaining"]) > 0: return "A ferramenta ainda não está pronta."
	var slots: Array[Dictionary] = inv.inventory.duplicate(true)
	if inv.add_to_slots(slots, str(job["target"]), 1) != 0 or not inv._validate_save(slots): return "Libere espaço no inventário para retirar a ferramenta."
	return ""

func tool_upgrade_collect(inv: InventoryCore) -> String:
	var error := tool_upgrade_collect_error(inv)
	if not error.is_empty(): return error
	var job := tool_upgrade_job()
	var slots: Array[Dictionary] = inv.inventory.duplicate(true)
	if inv.add_to_slots(slots, str(job["target"]), 1) != 0 or not inv._validate_save(slots): return "Inventário indisponível."
	# Sem pagamento adicional; atualizar o inventário e remover a encomenda juntos.
	for i in range(slots.size()): inv.inventory[i] = slots[i]
	Saves.current["inventory"] = slots.duplicate(true)
	Saves.current.erase(TOOL_UPGRADE_KEY)
	return ""

# V2.6.4 — a mesma regra de catálogo é usada na cotação e no pagamento.
const COOKING_PROGRESS = preload("res://scripts/crafting/ProfessionProgress.gd")

func tavern_daily_dish() -> String:
	return ShopData.daily_dish(finance_day())

func shop_is_daily_dish(shop_id: String, item_id: String) -> bool:
	return shop_id == "tavern" and not item_id.is_empty() and item_id == tavern_daily_dish()

func tavern_recipe_quote(recipe_id: String) -> Dictionary:
	if not ShopData.RECIPE_LESSONS.has(recipe_id) or not _prices.has(recipe_id): return {"error": "Receita indisponível."}
	var rule: Array = ShopData.RECIPE_LESSONS[recipe_id]
	var fee := maxi(1, roundi(float(rule[1]) * (100 - shop_discount("tavern")) / 100.0))
	var learned := COOKING_PROGRESS.learned().has(recipe_id)
	var by_level := COOKING_PROGRESS.level_for("culinaria") >= int(rule[2])
	var error := ""
	if str(Saves.current.get("id", "")).is_empty(): error = "Mundo indisponível."
	elif learned or by_level: error = "Você já sabe preparar esta receita."
	elif shop_owner_hearts("tavern") < int(rule[0]): error = "Requer %d corações com Matilda." % int(rule[0])
	elif not can_pay(fee): error = "Ouro insuficiente."
	return {"id": recipe_id, "fee": fee, "base_fee": int(rule[1]), "hearts": int(rule[0]), "level": int(rule[2]), "known": learned or by_level, "error": error}

func tavern_learn_recipe(recipe_id: String, expected_fee: int) -> String:
	if _busy: return "Outra transação está em andamento."
	var quote := tavern_recipe_quote(recipe_id)
	var error := str(quote.get("error", "Receita indisponível."))
	if not error.is_empty(): return error
	if expected_fee != int(quote["fee"]): return "Preço alterado. Confira e confirme novamente."
	var previous: Variant = Saves.current.get("learned_recipes", null)
	if previous != null and not previous is Array: return "Registro de receitas inválido."
	var learned: Array = COOKING_PROGRESS.learned().duplicate(true)
	learned.append(recipe_id)
	Saves.current["learned_recipes"] = learned
	if not debit(expected_fee, "Aulas de culinária"):
		_restore_live_key("learned_recipes", previous)
		return "Pagamento recusado."
	return ""
