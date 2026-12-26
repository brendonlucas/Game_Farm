extends SceneTree
const INV = preload("res://scripts/inventory/InventoryManager.gd")
const GIFTS = preload("res://scripts/npcs/NPCGifts.gd")
const M := "test_merchant"
const R := "test_resident"

func _initialize() -> void:
	_run.call_deferred()

func ctx(day: int) -> Dictionary:
	return {"minute": 600, "absolute_day": day, "season": "Primavera", "weather": "Ensolarado"}

func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_gift_test"}
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(false)
	var inv = INV.new()
	inv.world_id = "npc_gift_test"
	inv._load_database()
	inv._load_inventory()
	inv.inventory[30] = {"id": "maca", "quantity": 5}
	inv.inventory[31] = {"id": "carvao", "quantity": 3}
	inv.inventory[32] = {"id": "machado_cobre", "quantity": 1}
	inv._save_inventory()
	assert(not NPCManager.gift_offer(M, ctx(1), inv, 30)["ok"])
	assert(NPCManager.mark_met(M) and NPCManager.mark_met(R))
	var offer := NPCManager.gift_offer(M, ctx(1), inv, 30)
	assert(offer["ok"] and not offer.has("taste"))
	assert(not NPCManager.give_gift(M, ctx(1), inv, 30, {"id":"maca", "quantity":4})["ok"])
	assert(inv.inventory[30]["quantity"] == 5)
	assert(not NPCManager.gift_offer(M, ctx(1), inv, 32)["ok"])
	assert(NPCManager.give_gift(M, ctx(1), inv, 30, offer["item"])["delta"] == 80)
	assert(inv.inventory[30]["quantity"] == 4)
	assert(not NPCManager.gift_offer(M, ctx(1), inv, 31)["ok"])
	assert(NPCManager.give_gift(R, ctx(1), inv, 30, inv.inventory[30].duplicate(true))["delta"] == 45)
	assert(NPCManager.give_gift(M, ctx(2), inv, 31, inv.inventory[31].duplicate(true))["delta"] == -40)
	assert(not NPCManager.gift_offer(M, ctx(7), inv, 30)["ok"])
	assert(NPCManager.gift_offer(M, ctx(8), inv, 30)["ok"])
	assert(not NPCManager.gift_offer(M, ctx(1), inv, 30)["ok"])
	assert(NPCManager.state(M)["friendship"] == 40)
	assert(not NPCManager.state(M).has("friendship_dialogue_day"))
	assert(GIFTS.discovered(NPCManager.state(M), "love") == ["maca"])
	assert(GIFTS.discovered(NPCManager.state(M), "hate") == ["carvao"])
	var saved: Dictionary = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.current = {"id": "other_world"}
	Saves.world_changed.emit()
	assert(not NPCManager.gift_offer(M, ctx(8), inv, 30)["ok"])
	assert(GIFTS.discovered(NPCManager.state(M), "love").is_empty())
	Saves.current = saved
	Saves.world_changed.emit()
	inv._load_inventory()
	assert(inv.inventory[30]["quantity"] == 3)
	assert(inv.inventory[31]["quantity"] == 2)
	assert(not NPCManager.gift_offer(M, ctx(7), inv, 30)["ok"])
	assert(NPCManager.gift_offer(M, ctx(8), inv, 30)["ok"])
	assert(NPCManager.state(M)["gift_discovered"]["maca"] == "love")
	assert(NPCManager.reset_test(M))
	assert(GIFTS.discovered(NPCManager.state(M), "love").is_empty())
	Saves.current = before
	Saves.world_changed.emit()
	print("NPCs V1.9: OK")
	quit()
