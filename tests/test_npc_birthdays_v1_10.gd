extends SceneTree
const CALENDAR = preload("res://scripts/npcs/NPCSocialCalendar.gd")
const DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const GIFTS = preload("res://scripts/npcs/NPCGifts.gd")
const INV = preload("res://scripts/inventory/InventoryManager.gd")
const M := "test_merchant"
const R := "test_resident"

func _initialize() -> void:
	_run.call_deferred()

func ctx(day: int) -> Dictionary:
	return {"minute": 600, "absolute_day": day, "season": CALENDAR.date_from_day(day)["season"], "weather": "Ensolarado"}

func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_birthday_test"}
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(false)
	assert(CALENDAR.date_from_day(28) == {"year": 1, "season": "Primavera", "day": 28})
	assert(CALENDAR.date_from_day(29) == {"year": 1, "season": "Verão", "day": 1})
	assert(CALENDAR.date_from_day(112)["season"] == "Inverno")
	assert(CALENDAR.date_from_day(113) == {"year": 2, "season": "Primavera", "day": 1})
	assert(CALENDAR.is_birthday(NPCManager.definition(M), ctx(12)))
	assert(CALENDAR.is_birthday(NPCManager.definition(M), ctx(124)))
	assert(CALENDAR.is_birthday(NPCManager.definition(R), ctx(36)))
	assert(not CALENDAR.is_birthday(NPCManager.definition(M), ctx(11)))
	var invalid := ctx(12)
	invalid["season"] = "Verão"
	assert(not CALENDAR.is_birthday(NPCManager.definition(M), invalid))
	assert(NPCManager.social_calendar("Primavera").is_empty())
	assert(DIALOGUES.select(M, NPCManager.state(M), ctx(12))["id"] == "merchant_intro")
	assert(NPCManager.mark_met(M) and NPCManager.mark_met(R))
	assert(NPCManager.social_calendar("Primavera")[0]["day"] == 12)
	assert(NPCManager.social_calendar("Verão")[0]["day"] == 8)
	assert(NPCManager.social_calendar("Inverno").is_empty())
	assert(DIALOGUES.select(M, NPCManager.state(M), ctx(12))["id"] == "birthday_" + M)
	assert(NPCManager.complete_dialogue(M, "birthday_" + M, 12, ctx(12)))
	assert(DIALOGUES.select(M, NPCManager.state(M), ctx(12))["id"] != "birthday_" + M)
	var inv = INV.new()
	inv.world_id = "npc_birthday_test"
	inv._load_database()
	inv._load_inventory()
	inv.inventory[30] = {"id": "maca", "quantity": 8}
	inv.inventory[31] = {"id": "carvao", "quantity": 2}
	inv._save_inventory()
	# Segunda e terça da segunda semana; aniversário na sexta.
	assert(NPCManager.give_gift(M, ctx(8), inv, 30, inv.inventory[30].duplicate(true))["delta"] == 80)
	assert(NPCManager.give_gift(M, ctx(9), inv, 30, inv.inventory[30].duplicate(true))["delta"] == 80)
	assert(not NPCManager.gift_offer(M, ctx(10), inv, 30)["ok"])
	var offer := NPCManager.gift_offer(M, ctx(12), inv, 30)
	assert(offer["ok"] and offer["birthday"] and offer["multiplier"] == 3 and not offer.has("taste"))
	var result := NPCManager.give_gift(M, ctx(12), inv, 30, offer["item"])
	assert(result["delta"] == 240 and result["count"] == 3)
	assert(inv.inventory[30]["quantity"] == 5)
	assert(not NPCManager.gift_offer(M, ctx(12), inv, 30)["ok"])
	assert(not NPCManager.gift_offer(M, ctx(13), inv, 30)["ok"])
	assert(NPCManager.gift_offer(M, ctx(15), inv, 30)["ok"])
	var saved: Dictionary = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.current = saved
	Saves.world_changed.emit()
	inv._load_inventory()
	assert(NPCManager.state(M)["gift_count"] == 3)
	assert(not NPCManager.gift_offer(M, ctx(12), inv, 30)["ok"])
	assert(NPCManager.gift_offer(M, ctx(124), inv, 30)["ok"])
	assert(NPCManager.debug_adjust_friendship(R, 500))
	assert(NPCManager.give_gift(R, ctx(36), inv, 31, inv.inventory[31].duplicate(true))["delta"] == -120)
	assert(GIFTS.valid_record(NPCManager.state(R)))
	Saves.current = before
	Saves.world_changed.emit()
	print("NPCs V1.10: OK")
	quit()
