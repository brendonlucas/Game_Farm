extends SceneTree
const SHOP = preload("res://scripts/npcs/NPCShopService.gd")
const SETUP = preload("res://scripts/npcs/NPCShopSetup.gd")
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const ROOM = preload("res://scenes/world/village/interiors/general_store.tscn")

func _initialize() -> void:
	_run.call_deferred()

func _ctx(minute: int, day: int = 1, weather: String = "Ensolarado") -> Dictionary:
	return {"minute": minute, "absolute_day": day, "season": "Primavera", "weather": weather}

func _run() -> void:
	var info := DB.info("test_merchant")
	var at_work := {"map": "general_store", "point": "merchant_counter", "activity": "work"}
	assert(SHOP.owners("agriculture") == ["test_merchant"])
	assert(SHOP.owners("fishing").is_empty())
	assert(SHOP.hours(info, _ctx(480)) == "Expediente: 08:00–18:00")
	assert(SHOP.evaluate(info, _ctx(479), at_work, true)["code"] == "closed")
	assert(SHOP.evaluate(info, _ctx(480), at_work, true)["can_trade"])
	assert(SHOP.evaluate(info, _ctx(1079), at_work, true)["can_trade"])
	assert(not SHOP.evaluate(info, _ctx(1080), at_work, true)["can_trade"])
	assert(not SHOP.evaluate(info, _ctx(1500), at_work, true)["can_trade"])
	assert(SHOP.evaluate(info, _ctx(600, 7), at_work, true)["code"] == "closed")
	assert(SHOP.evaluate(info, _ctx(600, 1, "Tempestade"), at_work, true)["code"] == "closed")
	assert(SHOP.evaluate(info, _ctx(600, 1, "Chuva"), at_work, true)["can_trade"])
	assert(SHOP.evaluate(info, _ctx(600), at_work, false)["code"] == "waiting")
	assert(SHOP.evaluate(info, _ctx(600), {"map": "village"}, true)["code"] == "waiting")
	assert(not SHOP.evaluate(info, {}, at_work, true)["can_trade"])
	assert(SHOP.status("carpenter", _ctx(600))["code"] == "provisional")
	var previous: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_shop_test"}
	Saves.world_changed.emit()
	# Simulação sem mapa: registro no balcão, mas atendimento físico não existe.
	NPCManager.tick_schedules(_ctx(600))
	assert(SHOP.status("agriculture", _ctx(600))["code"] == "waiting")
	NPCManager.tick_schedules(_ctx(360))
	var room := ROOM.instantiate() as Node2D
	root.add_child(room)
	SETUP.attach(room, "general_store", "agriculture")
	SETUP.attach(room, "general_store", "agriculture")
	assert(room.get_node_or_null("ShopAttendant") != null)
	assert(room.get_node_or_null("ShopAttendant2") == null)
	var actor := room.get_node("ShopAttendant") as CharacterBody2D
	actor.set("walk_speed", 180.0)
	await process_frame
	await physics_frame
	assert(SHOP.status("agriculture", _ctx(480), room)["code"] == "waiting")
	var arrived := false
	for i in range(1800):
		await physics_frame
		if i % 10 == 0: NPCManager.tick_schedules(_ctx(480))
		if SHOP.status("agriculture", _ctx(480), room)["can_trade"]:
			arrived = true
			break
	assert(arrived, "Comerciante deve chegar ao balcão")
	assert(not SHOP.status("agriculture", _ctx(1080), room)["can_trade"])
	assert(not SHOP.status("agriculture", _ctx(480, 7), room)["can_trade"])
	# Mesmo registro de trabalho, mas posição física incorreta: não abre.
	var actual := actor.global_position
	actor.global_position += Vector2(20, 0)
	assert(SHOP.status("agriculture", _ctx(480), room)["code"] == "waiting")
	actor.global_position = actual
	room.hide()
	assert(not SHOP.status("agriculture", _ctx(480), room)["can_trade"])
	room.free()
	Saves.current = previous
	Saves.world_changed.emit()
	print("NPCs V1.6: OK")
	quit()
