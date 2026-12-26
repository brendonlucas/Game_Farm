extends SceneTree
const MAPS = preload("res://scripts/maps/MapManager.gd")
const LIGHT = preload("res://scripts/world/WorldDayLight.gd")
const WEATHER = preload("res://scripts/world/WeatherEffects.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for id in ["coop", "barn"]:
		var packed := load(MAPS.ROOMS[id]) as PackedScene
		var room := packed.instantiate() as Node2D
		root.add_child(room)
		var room_bounds: Rect2 = room.call("bounds")
		for viewport_size in [Vector2(640, 360), Vector2(1280, 720), Vector2(1920, 1080)]:
			var zoom: float = MAPS.interior_zoom(viewport_size, room_bounds.size)
			assert((room_bounds.size.x + MAPS.INTERIOR_MARGIN * 2.0) * zoom <= viewport_size.x + 0.01)
			assert((room_bounds.size.y + MAPS.INTERIOR_MARGIN * 2.0) * zoom <= viewport_size.y + 0.01)
		assert(room.get_node("LanternLight") is PointLight2D)
		assert(room.call("valid_foot", room.call("spawn_foot")))
		room.queue_free()
		await process_frame
	for season in range(4):
		assert(LIGHT.interior_color_at(720, season, "Ensolarado").r > LIGHT.interior_color_at(1440, season, "Ensolarado").r)
		assert(LIGHT.interior_color_at(720, season, "Ensolarado").r > LIGHT.interior_color_at(720, season, "Tempestade").r)
	var effects := WEATHER.new()
	root.add_child(effects)
	effects.set_weather("Tempestade", true)
	assert(not effects.is_processing())
	assert(not effects.trigger_lightning())
	assert(effects.get_node("RainAudio").stream == effects.get("_inside_rain"))
	effects.set_weather("Tempestade", false)
	assert(effects.is_processing())
	assert(effects.get_node("RainAudio").stream == effects.get("_outside_rain"))
	effects.set_weather("Ensolarado", false)
	assert(not effects.get_node("RainAudio").playing)
	effects.queue_free()
	print("Interior polish: OK")
	quit()
