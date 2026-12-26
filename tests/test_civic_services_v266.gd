extends SceneTree
# godot --headless --path . --script res://tests/test_civic_services_v266.gd
const CIVIC = preload("res://scripts/economy/VillageCivicService.gd")
const WARDROBE = preload("res://scripts/player/AtelierWardrobe.gd")
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var old: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "civic_test", "name": "Teste", "farm": "Fazenda teste", "day": 1, "year": 1, "season": "Primavera", "player_stats": {"gold": 1000}}
	Saves.world_changed.emit()
	var ctx := {"minute": 600, "absolute_day": 1, "season": "Primavera", "weather": "Ensolarado"}
	var available := func() -> bool: return true
	var unavailable := func() -> bool: return false
	for pair in [["atelier", "patricia"], ["atelier", "astrid"], ["town_hall", "antonio"]]:
		var service := str(pair[0])
		var definition := DB.info(str(pair[1]))
		var goal := SCHEDULE.goal(definition, ctx)
		assert(CIVIC.evaluate(service, definition, ctx, goal, true) == "open")
		assert(CIVIC.evaluate(service, definition, ctx, goal, false) == "waiting")
		var lunch := ctx.duplicate(true)
		lunch["minute"] = 750
		assert(CIVIC.evaluate(service, definition, lunch, goal, true) == "closed")
		var storm := ctx.duplicate(true)
		storm["weather"] = "Tempestade"
		assert(CIVIC.evaluate(service, definition, storm, goal, true) == "closed")
	assert(CIVIC.register("civic_test", ctx, unavailable) != "")
	assert(CIVIC.registry().is_empty())
	assert(CIVIC.register("other_world", ctx, available) != "")
	assert(CIVIC.register("civic_test", ctx, available) == "")
	assert(CIVIC.registry()["farm"] == "Fazenda teste")
	assert(CIVIC.date_text(113) == "1 de Primavera, ano 2")
	assert(CIVIC.directory_text(ctx).contains("Prefeitura"))
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = load("res://scenes/player/female_movement.tres") as SpriteFrames
	assert(WARDROBE.supports(sprite))
	assert(WARDROBE.quote("plum", true)["error"] != "")
	assert(WARDROBE.quote("terracotta", false)["error"] != "")
	var gold := Economy.balance()
	assert(WARDROBE.equip("terracotta", 89, "civic_test", sprite, available) != "")
	assert(WARDROBE.equip("terracotta", 90, "civic_test", sprite, unavailable) != "")
	assert(Economy.balance() == gold)
	assert(WARDROBE.equip("terracotta", 90, "civic_test", sprite, available) == "")
	assert(Economy.balance() == gold - 90)
	assert(WARDROBE.equip("terracotta", 90, "civic_test", sprite, available) != "")
	assert(WARDROBE.equip("original", 0, "civic_test", sprite, available) == "")
	assert(WARDROBE.equip("terracotta", 0, "civic_test", sprite, available) == "")
	assert(Economy.balance() == gold - 90)
	WARDROBE.apply(sprite)
	assert(sprite.material is ShaderMaterial)
	assert(WARDROBE.equip("original", 0, "civic_test", sprite, available) == "")
	WARDROBE.apply(sprite)
	assert(sprite.material == null)
	sprite.free()
	Saves.current = old
	Saves.world_changed.emit()
	print("V2.6.6: testes de cadastro, expediente e tingimento concluídos.")
	quit()
