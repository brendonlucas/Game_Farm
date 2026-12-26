extends "res://scripts/maps/FurnishedInterior.gd"
## Galinheiro nível 1. O mapa usa o mesmo contrato de transição da sala base.
## Ninhos exibem os ovos pendentes da produção diária.
const ANIMALS = preload("res://scripts/animals/AnimalManager.gd")
const EGG: Texture2D = preload("res://assets/items/animal_products/ovo.png")
const NEST: Texture2D = preload("res://assets/sprites/interiors/coop/nest.png")
const FEEDER: Texture2D = preload("res://assets/sprites/interiors/coop/feeder.png")
const WATER: Texture2D = preload("res://assets/sprites/interiors/coop/water.png")
const HAY: Texture2D = preload("res://assets/sprites/interiors/coop/hay.png")
const WINDOW: Texture2D = preload("res://assets/sprites/interiors/coop/window.png")
const LANTERN: Texture2D = preload("res://assets/sprites/interiors/coop/lantern.png")


func _ready() -> void:
	_build_shell()
	var dimensions := bounds().size
	_visual("WindowLeft", WINDOW, Vector2(64, -16))
	_visual("WindowRight", WINDOW, Vector2(dimensions.x - 96, -16))
	_visual("Lantern", LANTERN, Vector2(dimensions.x * 0.5 - 16, -16))
	var rows := clampi(building_level, 1, 3)
	var pitch := (dimensions.x - 80.0) / 3.0
	for row in range(rows):
		for col in range(4):
			var i := row * 4 + col + 1
			var origin := Vector2(roundf(24 + col * pitch), 40 + row * 88)
			_fixture("Nest%d" % i, NEST, origin, Rect2(1, 7, 30, 24))
			_marker("NestAccess%d" % i, origin + Vector2(16, 48), "coop_nest_access")
			_marker("AnimalSpawn%d" % i, origin + Vector2(16, 48), "coop_animal_spawn")
	var service_y := dimensions.y - 136.0
	_fixture("Hay", HAY, Vector2(dimensions.x * 0.5 - 16, service_y), Rect2(3, 6, 26, 23))
	_fixture("Feeder", FEEDER, Vector2(22, service_y), Rect2(3, 3, 26, 59))
	_marker("FeederAccess", Vector2(66, service_y + 32), "coop_feeder_access")
	_fixture("Water", WATER, Vector2(dimensions.x - 54, service_y + 12), Rect2(2, 4, 28, 26))
	_marker("WaterAccess", Vector2(dimensions.x - 68, service_y + 28), "coop_water_access")
	_exit_indicator()
	_setup_supply_visuals()
	_setup_nest_products()

func _setup_nest_products() -> void:
	for i in range(1, 13):
		var nest := get_node_or_null("Nest%d" % i) as Sprite2D
		if nest == null: continue
		var egg := Sprite2D.new()
		egg.name = "PendingEgg"
		egg.texture = EGG
		egg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		egg.position = Vector2(16, 18)
		egg.scale = Vector2.ONE * (14.0 / maxf(EGG.get_width(), EGG.get_height()))
		egg.visible = false
		nest.add_child(egg)
	var timer := Timer.new()
	timer.wait_time = 0.5
	timer.autostart = true
	timer.timeout.connect(refresh_nest_products)
	add_child(timer)
	refresh_nest_products()

func refresh_nest_products() -> void:
	var state := ANIMALS.snapshot()
	var ids := ANIMALS.coop_nest_ids(state)
	for i in range(1, 13):
		var egg := get_node_or_null("Nest%d/PendingEgg" % i) as Sprite2D
		if egg == null: continue
		egg.visible = i <= ids.size() and not str(state["animals"][ids[i - 1]].get("pending_quality", "")).is_empty()
