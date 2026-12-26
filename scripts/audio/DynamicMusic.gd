extends Node
## Música da partida. Usa dois players próprios, fora do pool de SFX.
const ROOT := "res://assets/audio/music/"
const SEASONS := ["spring", "summer", "autumn", "winter"]
const PERIODS := ["morning", "day", "evening", "night"]
const WEATHER := ["rain", "storm", "snow"]
@export_range(0.1, 10.0, 0.1) var fade_seconds: float = 2.5
@export_range(0.0, 300.0, 0.5) var silence_min: float = 122.568
@export_range(0.0, 300.0, 0.5) var silence_max: float = 122.568
@export_range(-40.0, 0.0, 0.5) var track_volume_db: float = -9.0
var _clock: Node
var _players: Array[AudioStreamPlayer] = []
var _paths: Array[String] = []
var _library: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _last_path: String = ""
var _active: int = -1
var _wait: float = 122.568
var _profile: String = ""
var _fades: Array[Tween] = []
var _track_cache: Dictionary = {}
var _has_candidates: bool = false
var _night_silence: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_rng.randomize()
	_clock = get_tree().get_first_node_in_group("world_time_system")
	for i in range(2):
		var p := AudioStreamPlayer.new()
		p.name = "MusicVoice%d" % i
		p.process_mode = Node.PROCESS_MODE_PAUSABLE
		p.bus = &"Music"
		p.volume_db = -80.0
		add_child(p)
		_players.append(p)
		_paths.append("")
		_fades.append(null)
	_scan_library()

func _scan_folder(folder: String) -> Array[String]:
	var result: Array[String] = []
	var dir := DirAccess.open(ROOT + folder)
	if dir == null:
		return result
	for file in dir.get_files():
		var filename: String = file
		if filename.ends_with(".import") or filename.ends_with(".remap"):
			filename = filename.get_basename()
		if filename.get_extension().to_lower() not in ["ogg", "mp3", "wav"]:
			continue
		var path: String = ROOT + folder + "/" + filename
		if not result.has(path) and ResourceLoader.exists(path, "AudioStream"):
			result.append(path)
	result.sort()
	return result

func _scan_library() -> void:
	var folders: Array[String] = ["common", "demo/common"]
	for season in SEASONS:
		folders.append(str(season))
		folders.append("demo/" + str(season))
		for period in PERIODS:
			folders.append(str(season) + "/" + str(period))
	for period in PERIODS:
		folders.append(str(period))
		folders.append("demo/" + str(period))
	for weather in WEATHER:
		folders.append("weather/" + str(weather))
		folders.append("demo/weather/" + str(weather))
	for folder in folders:
		var paths := _scan_folder(folder)
		_library[folder] = paths
		# Catalogado automaticamente no F9; a prévia usa o bus Music.
		for path in paths:
			var id: String = "music_" + path.trim_prefix(ROOT).get_basename()
			get_parent().call("register_sound", id, [path], "Music", "Música", path.trim_prefix(ROOT), track_volume_db, 0.0, 0.0)

func _period(minute: int, season: int) -> String:
	var dawn: int = 420 if season == 3 else 360
	var dusk: int = 1080 if season == 1 else (960 if season == 3 else 1020)
	var night: int = 1200 if season == 1 else (1110 if season == 2 else (1080 if season == 3 else 1140))
	if minute < dawn or minute >= night:
		return "night"
	if minute >= dusk:
		return "evening"
	if minute < dawn + 120:
		return "morning"
	return "day"

func _candidates(season: String, period: String, weather: String) -> Array[String]:
	var keys: Array[String] = []
	if not weather.is_empty():
		keys.append("weather/" + weather)
	keys.append(season + "/" + period)
	keys.append(period)
	keys.append(season)
	keys.append("common")
	if not weather.is_empty():
		keys.append("demo/weather/" + weather)
	if period == "night" or period == "evening":
		keys.append("demo/" + period)
	keys.append("demo/" + season)
	keys.append("demo/" + period)
	keys.append("demo/common")
	for key in keys:
		var found: Array[String] = []
		found.assign(_library.get(key, []))
		if not found.is_empty():
			return found
	return []

func _process(delta: float) -> void:
	if not is_instance_valid(_clock):
		_clock = get_tree().get_first_node_in_group("world_time_system")
		if not is_instance_valid(_clock):
			return
	if AudioServer.get_bus_index("Music") < 0:
		return
	var season_index: int = clampi(int(_clock.get("season_index")), 0, 3)
	var season: String = SEASONS[season_index]
	var minute: int = posmod(int(_clock.get("minute_of_day")), 1440)
	var period: String = _period(minute, season_index)
	# A noite tem somente ambiente, inclusive em chuva ou tempestade.
	if period == "night":
		_has_candidates = false
		if not _night_silence:
			_night_silence = true
			for i in range(_players.size()):
				if _players[i].playing:
					_fade_out(i)
			_active = -1
			_profile = ""
		return
	if _night_silence:
		_night_silence = false
		_wait = _rng.randf_range(minf(silence_min, silence_max), maxf(silence_min, silence_max))
	var weather: String = ""
	match str(_clock.get("weather")):
		"Chuva": weather = "rain"
		"Tempestade": weather = "storm"
		"Neve": weather = "snow"
	var candidates := _candidates(season, period, weather)
	_has_candidates = not candidates.is_empty()
	var profile: String = "%s/%s/%s" % [season, period, weather]
	if profile != _profile:
		_profile = profile
		if _active >= 0 and _players[_active].playing and not candidates.has(_paths[_active]):
			if candidates.is_empty():
				_fade_out(_active)
				_active = -1
			else:
				_start_track(candidates)
			return
	if candidates.is_empty():
		return
	if _active >= 0:
		if _players[_active].playing:
			return
		_active = -1
		_wait = _rng.randf_range(minf(silence_min, silence_max), maxf(silence_min, silence_max))
	_wait -= delta
	if _wait <= 0.0:
		if not _start_track(candidates):
			_wait = 10.0

func _cancel_fade(index: int) -> void:
	if _fades[index] != null and _fades[index].is_valid():
		_fades[index].kill()
	_fades[index] = null

func _fade_out(index: int) -> void:
	_cancel_fade(index)
	var player := _players[index]
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_BOUND)
	_fades[index] = tween
	tween.tween_method(_set_gain.bind(index), db_to_linear(player.volume_db), 0.0, fade_seconds)
	tween.tween_callback(player.stop)

func _set_gain(gain: float, index: int) -> void:
	_players[index].volume_db = linear_to_db(maxf(gain, 0.0001))

func _start_track(candidates: Array[String]) -> bool:
	if candidates.is_empty():
		return false
	var choices: Array[String] = candidates.duplicate()
	if choices.size() > 1:
		choices.erase(_last_path)
	var path: String = choices[_rng.randi_range(0, choices.size() - 1)]
	var audio: AudioStream = _track_cache.get(path) as AudioStream
	if audio == null:
		var source := ResourceLoader.load(path) as AudioStream
		if source == null:
			return false
		audio = source.duplicate() as AudioStream
		if audio is AudioStreamWAV:
			audio.loop_mode = AudioStreamWAV.LOOP_DISABLED
		elif audio is AudioStreamOggVorbis or audio is AudioStreamMP3:
			audio.set("loop", false)
		_track_cache[path] = audio
	var next: int = 0 if _active != 0 else 1
	_cancel_fade(next)
	var player := _players[next]
	player.stop()
	player.stream = audio
	player.bus = &"Music"
	player.volume_db = -80.0
	player.play()
	if _active >= 0:
		_fade_out(_active)
	_active = next
	_paths[next] = path
	_last_path = path
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_BOUND)
	_fades[next] = tween
	tween.tween_method(_set_gain.bind(next), 0.0, db_to_linear(track_volume_db), fade_seconds)
	return true

# A faixa ambiental é atenuada também durante o crossfade musical.
func is_music_playing() -> bool:
	for player in _players:
		if player.playing:
			return true
	return false

func is_music_imminent() -> bool:
	return not _night_silence and _has_candidates and _active < 0 and _wait <= 3.0 and AudioServer.get_bus_index("Music") >= 0
