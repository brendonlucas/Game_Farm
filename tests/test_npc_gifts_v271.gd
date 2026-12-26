extends SceneTree
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const GIFTS = preload("res://scripts/npcs/NPCGifts.gd")
const INV = preload("res://scripts/inventory/InventoryManager.gd")
func _initialize() -> void:
	_run.call_deferred()
func ctx(day: int) -> Dictionary:
	return {"minute": 600, "absolute_day": day, "season": "Verão", "weather": "Ensolarado"}
func _run() -> void:
	var previous: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_gifts_v271"}
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(false)
	var inv = INV.new()
	inv.world_id = "npc_gifts_v271"
	inv._load_database()
	inv._load_inventory()
	var cece := DB.info("cece")
	assert(GIFTS.taste(cece, "lirio_branco", "Presente") == "love")
	assert(GIFTS.taste(cece, "minerio_cobre", "Minério") == "hate")
	assert(GIFTS.taste(cece, "minerio_diamante", "Minério") == "neutral")
	assert(GIFTS.reaction(cece, "love", {"romance_status": "dating"}) != GIFTS.reaction(cece, "love", {"romance_status": "single"}))
	assert(GIFTS.reaction(cece, "hate", {"romance_status": "dating"}) == GIFTS.reaction(cece, "hate", {"romance_status": "single"}))
	assert(NPCManager.mark_met("cece"))
	inv.inventory[30] = {"id": "lirio_branco", "quantity": 4}
	inv._save_inventory()
	var offer := NPCManager.gift_offer("cece", ctx(39), inv, 30)
	assert(offer["ok"] and not offer.has("taste"))
	assert(NPCManager.give_gift("cece", ctx(39), inv, 30, offer["item"])["delta"] == 80)
	assert(NPCManager.give_gift("cece", ctx(40), inv, 30, inv.inventory[30].duplicate(true))["delta"] == 80)
	assert(not NPCManager.gift_offer("cece", ctx(41), inv, 30)["ok"])
	var birthday := NPCManager.gift_offer("cece", ctx(42), inv, 30)
	assert(birthday["ok"] and birthday["birthday"])
	assert(NPCManager.give_gift("cece", ctx(42), inv, 30, birthday["item"])["delta"] == 240)
	assert(inv.inventory[30]["quantity"] == 1)
	assert(not NPCManager.gift_offer("cece", ctx(42), inv, 30)["ok"])
	assert(GIFTS.discovered(NPCManager.state("cece"), "love") == ["lirio_branco"])
	assert(NPCManager.state("cece")["friendship"] == 400)
	Saves.current = previous
	Saves.world_changed.emit()
	print("Presentes V2.7.1: OK")
	quit()
