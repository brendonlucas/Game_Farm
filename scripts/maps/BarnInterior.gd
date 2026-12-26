extends "res://scripts/maps/FurnishedInterior.gd"
## Estábulo nível 1: quatro baias, alimentação e hidratação (visuais).
const STALL: Texture2D = preload("res://assets/sprites/interiors/barn/stall.png")
const FEEDER: Texture2D = preload("res://assets/sprites/interiors/barn/feeder.png")
const WATER: Texture2D = preload("res://assets/sprites/interiors/barn/water.png")
const HAY: Texture2D = preload("res://assets/sprites/interiors/coop/hay.png")
const WINDOW: Texture2D = preload("res://assets/sprites/interiors/coop/window.png")
const LANTERN: Texture2D = preload("res://assets/sprites/interiors/coop/lantern.png")

func _ready() -> void:
	_build_shell()
	var dimensions := bounds().size
	_visual("WindowLeft", WINDOW, Vector2(72, -16))
	_visual("WindowRight", WINDOW, Vector2(dimensions.x - 104, -16))
	_visual("Lantern", LANTERN, Vector2(dimensions.x * 0.5 - 16, -16))
	var rows := clampi(building_level, 1, 3)
	var pitch := (dimensions.x - 120.0) / 3.0
	for row in range(rows):
		for col in range(4):
			var i := row * 4 + col + 1
			var origin := Vector2(roundf(24 + col * pitch), 40 + row * 112)
			_visual("Stall%d" % i, STALL, origin)
			for local_rect in [Rect2(3, 4, 58, 6), Rect2(3, 10, 6, 50), Rect2(56, 10, 5, 50)]:
				var occupied: Rect2 = Rect2(origin + local_rect.position, local_rect.size)
				_fixture_bounds.append(occupied)
				_wall(occupied)
			_marker("AnimalSpawn%d" % i, origin + Vector2(32, 42), "barn_animal_spawn")
			_marker("StallAccess%d" % i, origin + Vector2(32, 76), "barn_stall_access")
	var service_y := dimensions.y - 142.0
	_fixture("Feeder", FEEDER, Vector2(24, service_y), Rect2(3, 4, 90, 25))
	_marker("FeederAccess", Vector2(72, service_y + 42), "barn_feeder_access")
	_fixture("Water", WATER, Vector2(dimensions.x - 88, service_y), Rect2(3, 4, 58, 25))
	_marker("WaterAccess", Vector2(dimensions.x - 56, service_y + 42), "barn_water_access")
	_fixture("Hay", HAY, Vector2(24, dimensions.y - 64), Rect2(3, 6, 26, 23))
	_exit_indicator()
	_setup_supply_visuals()

