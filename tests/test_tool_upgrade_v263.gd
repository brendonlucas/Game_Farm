extends SceneTree
const INV = preload("res://scripts/inventory/InventoryManager.gd")
const DB = preload("res://scripts/economy/ToolUpgradeDatabase.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "tool_upgrade_test", "season": "Primavera", "player_stats": {"gold": 10000}}
	Saves.world_changed.emit()
	var inv := INV.new()
	inv.initialize("res://data/items/items_database.json", false)
	for i in range(inv.inventory.size()): inv.inventory[i] = {}
	inv.inventory[30] = {"id": "machado_cobre", "quantity": 1}
	inv.inventory[0] = {"id": "barra_ferro", "quantity": 2}
	var q := Economy.tool_upgrade_quote(inv, 30)
	assert(not str(q["error"]).is_empty())
	var before := Saves.current.duplicate(true)
	assert(not Economy.tool_upgrade_order(inv, 30, q).is_empty())
	assert(Saves.current == before)
	inv.inventory[1] = {"id": "barra_ferro", "quantity": 2}
	q = Economy.tool_upgrade_quote(inv, 30)
	assert(str(q["error"]).is_empty())
	var gold := Economy.balance()
	var stale := q.duplicate(true)
	stale["gold"] = 1
	assert(not Economy.tool_upgrade_order(inv, 30, stale).is_empty())
	assert(Economy.balance() == gold)
	assert(Economy.tool_upgrade_order(inv, 30, q).is_empty())
	assert(Economy.balance() == gold - int(q["gold"]))
	assert(inv.inventory[30].is_empty() and inv.inventory[0].is_empty())
	assert(int(inv.inventory[1]["quantity"]) == 1)
	assert(not Economy.tool_upgrade_collect(inv).is_empty())
	Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
	assert(int(Economy.tool_upgrade_job()["remaining"]) == 1)
	Economy.advance_tool_upgrade()
	assert(int(Economy.tool_upgrade_job()["remaining"]) == 0)
	# Mochila cheia conserva a encomenda pronta.
	for i in range(inv.inventory.size()): inv.inventory[i] = {"id": "machado_cobre", "quantity": 1}
	assert(not Economy.tool_upgrade_collect(inv).is_empty())
	assert(not Economy.tool_upgrade_job().is_empty())
	inv.inventory[30] = {}
	assert(Economy.tool_upgrade_collect(inv).is_empty())
	assert(inv.inventory[30]["id"] == "machado_ferro")
	assert(Economy.tool_upgrade_job().is_empty())
	assert(not Economy.tool_upgrade_collect(inv).is_empty())
	for kind in DB.TYPES:
		assert(DB.recipe(kind + "_diamante").is_empty())
		for i in range(4):
			var r := DB.recipe(kind + "_" + DB.METALS[i])
			assert(inv.item_db.has(r["target"]) and inv.item_db.has(r["material"]))
	Saves.current = original
	Saves.world_changed.emit()
	print("Melhoria de ferramentas V2.6.3: OK")
	quit()
