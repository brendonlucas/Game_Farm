extends Node2D
## Efeitos somente cosméticos; o relógio e as colisões continuam no mapa original.
const ROOT := "res://assets/tilesets/village/"
const LIGHT_TEXTURE = preload("res://assets/tilesets/village/effects/lamp_glow.png")
const FOUNTAIN_SOUND = preload("res://assets/audio/ambient/village_fountain.wav")
const RIVER_SOUND = preload("res://assets/audio/ambient/village_river.wav")
const SEASONS := ["spring", "summer", "autumn", "winter"]
const LIGHT_PERIODS = preload("res://scripts/world/SeasonRules.gd")
const CHIMNEYS := {
	"blacksmith": Vector2(132, 25), "tavern": Vector2(133, 15),
	"general_store": Vector2(160, 31), "house_a": Vector2(118, 26),
	"house_b": Vector2(122, 26), "house_c": Vector2(120, 11)
}
const STEP := 0.1
var _village: Node2D
var _clock: Node
var _preview := false
var _preview_night := false
var _preview_audio := false
var _preview_tint: CanvasModulate
var _lamps: Array[Dictionary] = []
var _chimneys: Array[Dictionary] = []
var _fountain: Sprite2D
var _fountain_overlay: Sprite2D
var _fountain_frames: Array[Texture2D] = []
var _sounds: Array[AudioStreamPlayer2D] = []
var _textures: Dictionary = {}
var _season := -1
var _last_lit := false
var _strength := 0.0
var _elapsed := 0.0
var _poll := 0.0
var _outside := true
var _weather := "Ensolarado"
var _minute := 720.0

func setup(village: Node2D, preview: bool) -> void:
	_village = village
	_preview = preview
	z_index = 2
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_clock = get_tree().get_first_node_in_group("world_time_system")
	if _preview:
		_preview_tint = CanvasModulate.new()
		_preview_tint.name = "PreviewDayLight"
		add_child(_preview_tint)
	for object in village.get_node("Objects").get_children():
		var sprite := object.get_node_or_null("Sprite") as Sprite2D
		if sprite == null or sprite.texture == null: continue
		var path := sprite.texture.resource_path
		if path.ends_with("/lamp_off.png"):
			var light := PointLight2D.new()
			light.name = "VillageLampLight"
			light.texture = LIGHT_TEXTURE
			light.texture_scale = 1.1
			light.color = Color(1.0, 0.77, 0.38)
			light.position = sprite.position + Vector2(16, 55)
			light.energy = 0.0
			light.enabled = false
			light.shadow_enabled = false
			light.range_z_min = -7
			light.range_z_max = 3
			object.add_child(light)
			_lamps.append({"sprite": sprite, "light": light})
		elif path.ends_with("/fountain.png"):
			_fountain = sprite
			_fountain_overlay = Sprite2D.new()
			_fountain_overlay.name = "WaterHighlights"
			_fountain_overlay.centered = sprite.centered
			_fountain_overlay.position = sprite.position
			_fountain_overlay.offset = sprite.offset
			_fountain_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			object.add_child(_fountain_overlay)
			for i in range(4):
				_fountain_frames.append(load(ROOT + "effects/fountain_flow_%d.png" % i) as Texture2D)
			_add_water_sound(village.to_local(object.global_position), FOUNTAIN_SOUND, -23.0, 250.0)
		var id := str(object.get_meta("building_id", ""))
		if CHIMNEYS.has(id):
			var origin := to_local(sprite.to_global(CHIMNEYS[id]))
			_chimneys.append({"origin": origin, "id": id})
	# Dois pontos de som ao longo do curso d'água, fora das travessias.
	_add_water_sound(Vector2(1456, 400), RIVER_SOUND, -29.0, 320.0)
	_add_water_sound(Vector2(1312, 1030), RIVER_SOUND, -29.0, 320.0)
	_sync(true)

func _add_water_sound(at: Vector2, stream: AudioStreamWAV, volume: float, reach: float) -> void:
	if AudioServer.get_bus_index("Ambience") < 0: return
	var player := AudioStreamPlayer2D.new()
	player.name = "LocalWater%d" % _sounds.size()
	var audio := stream.duplicate() as AudioStreamWAV
	audio.loop_begin = 0
	audio.loop_end = roundi(audio.get_length() * audio.mix_rate)
	audio.loop_mode = AudioStreamWAV.LOOP_FORWARD
	player.stream = audio
	player.bus = &"Ambience"
	player.volume_db = volume
	player.max_distance = reach
	player.attenuation = 1.0
	player.position = at
	add_child(player)
	_sounds.append(player)

static func lamp_strength(minute: float, season: int) -> float:
	var periods: Array = LIGHT_PERIODS.light_periods(season)
	var m := fposmod(minute, 1440.0)
	var dawn := float(periods[0])
	var dusk := float(periods[2])
	var night := float(periods[3])
	if m < dawn: return 1.0
	if m < dawn + 60.0: return 1.0 - smoothstep(dawn, dawn + 60.0, m)
	return smoothstep(lerpf(dusk, night, 0.4), night, m)

func _lamp_texture(season: int, lit: bool) -> Texture2D:
	var relative := "decor/lamp_on.png" if lit else "decor/lamp_off.png"
	var path := ROOT + relative
	if season > 0:
		var candidate := ROOT + "seasons/" + str(SEASONS[season]) + "/" + relative
		if ResourceLoader.exists(candidate, "Texture2D"): path = candidate
	if not _textures.has(path): _textures[path] = load(path)
	return _textures[path] as Texture2D

func toggle_preview_night() -> void:
	if not _preview: return
	_preview_night = not _preview_night
	_sync(true)

func toggle_preview_audio() -> void:
	if not _preview: return
	_preview_audio = not _preview_audio
	_sync(true)

func season_updated() -> void:
	if is_instance_valid(_village): _sync(true)

func _sync(force: bool = false) -> void:
	var season := clampi(int(_village.call("village_season")), 0, 3)
	if _preview:
		_minute = 1320.0 if _preview_night else 720.0
		_preview_tint.color = Color(0.43, 0.50, 0.72) if _preview_night else Color.WHITE
	else:
		if not is_instance_valid(_clock): _clock = get_tree().get_first_node_in_group("world_time_system")
		if is_instance_valid(_clock):
			if _clock.has_method("get_visual_minute"):
				_minute = float(_clock.call("get_visual_minute"))
			else:
				var raw: Variant = _clock.get("minute_of_day")
				if raw is int or raw is float: _minute = float(raw)
			var raw_weather: Variant = _clock.get("weather")
			if raw_weather is String: _weather = raw_weather
	_outside = _preview or not get_tree().has_group("village_shop_active")
	_strength = lamp_strength(_minute, season)
	var lit := _strength > 0.01
	for entry in _lamps:
		var light: PointLight2D = entry["light"]
		var sprite: Sprite2D = entry["sprite"]
		if force or season != _season or lit != _last_lit:
			sprite.texture = _lamp_texture(season, lit)
		light.enabled = _outside and lit
		light.energy = _strength * 0.78
	_season = season
	_last_lit = lit
	if is_instance_valid(_fountain_overlay):
		_fountain_overlay.visible = _outside and season != 3
		_fountain_overlay.texture = _fountain_frames[posmod(floori(_elapsed * 7.0), 4)]
	for i in range(_sounds.size()):
		var player := _sounds[i]
		var audible := _outside and (not _preview or _preview_audio) and (i != 0 or season != 3)
		if audible and not player.playing: player.play()
		elif not audible and player.playing: player.stop()
	queue_redraw()

func _process(delta: float) -> void:
	_elapsed = fposmod(_elapsed + delta, 3600.0)
	_poll += delta
	if _poll < STEP: return
	_poll = fposmod(_poll, STEP)
	_sync()

func _draw() -> void:
	if not _outside: return
	# Fumaça em pequenos grupos de pixels, sem emissão contínua de Nodes.
	for i in range(_chimneys.size()):
		var chimney := _chimneys[i]
		var id: String = chimney["id"]
		var home := id.begins_with("house_")
		if home and _season != 3 and _strength < 0.35: continue
		if id == "general_store" and _strength > 0.65: continue
		for j in range(3):
			var age := fposmod(_elapsed * 0.34 + float(j)/3.0 + i * 0.21, 1.0)
			var drift := sin(age * 3.4 + i) * age * 12.0
			var origin: Vector2 = chimney["origin"]
			var pos := (origin + Vector2(drift, -5.0 - age * 46.0)).snapped(Vector2(2, 2))
			var radius := 2.0 + floorf(age * 3.0) * 2.0
			var alpha := (1.0 - age) * 0.52
			if _weather == "Chuva" or _weather == "Tempestade": alpha *= 0.55
			var tint := Color(0.81, 0.83, 0.85, alpha)
			draw_rect(Rect2(pos - Vector2(radius, 2), Vector2(radius * 2, 4)), tint)
			draw_rect(Rect2(pos - Vector2(2, radius), Vector2(4, radius * 2)), tint)
	# Vagalumes locais perto dos jardins e do rio; não criam luzes reais.
	if _strength < 0.5 or _season == 3 or _weather != "Ensolarado": return
	for i in range(12):
		var base := Vector2(1330 + (i % 3) * 160, 580 + i * 64)
		var phase := _elapsed * (0.7 + (i % 4) * 0.12) + i * 1.83
		var blink := maxf(0.0, sin(phase * 2.1))
		if blink < 0.28: continue
		var pos := (base + Vector2(sin(phase) * 25.0, cos(phase * 0.7) * 16.0)).snapped(Vector2(2, 2))
		draw_rect(Rect2(pos - Vector2(2, 2), Vector2(4, 4)), Color(0.87, 1.0, 0.53, blink * 0.85))
