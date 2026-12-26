extends Node
## Ambiente independente, sem vento, alternado com música.
const FADE_SECONDS: float = 3.0
# Atenuação local do ambiente, sem alterar o bus ou o volume das configurações.
const ACTIVE_DB: float = -9.0
const DUCK_ATTACK: float = 0.35
const DUCK_RELEASE: float = 1.5
const ACTIVITY_HOLD: float = 0.9
var _actor: CharacterBody2D
var _tool: Node
var _last_actor_position: Vector2
var _activity_left: float = 0.0
var _duck_db: float = 0.0
var _clock: Node
var _rng := RandomNumberGenerator.new()
var _timer: float = 0.0
var _profile: String = ""
var _playing_profile: String = ""
var _player: AudioStreamPlayer
var _gain: float = 0.0
var _target_gain: float = 0.0
var _cache: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_rng.randomize()
	_clock = get_tree().get_first_node_in_group("world_time_system")
	_player = AudioStreamPlayer.new()
	_player.name = "NatureVoice"
	_player.bus = &"Ambience"
	_player.volume_db = -80.0
	add_child(_player)
	var ancestor: Node = get_parent()
	while is_instance_valid(ancestor):
		if ancestor is CharacterBody2D:
			_actor = ancestor as CharacterBody2D
			_tool = _actor.get_node_or_null("ToolController")
			_last_actor_position = _actor.global_position
			break
		ancestor = ancestor.get_parent()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(_actor):
		return
	var position_now: Vector2 = _actor.global_position
	var distance: float = position_now.distance_to(_last_actor_position)
	_last_actor_position = position_now
	var moving: bool = distance > 0.01 and distance <= maxf(12.0, _actor.velocity.length() * delta * 3.0)
	var using_tool: bool = is_instance_valid(_tool) and _tool.has_method("is_busy") and bool(_tool.call("is_busy"))
	if moving or using_tool:
		_activity_left = ACTIVITY_HOLD
	else:
		_activity_left = maxf(0.0, _activity_left - delta)
	var desired_db: float = ACTIVE_DB if _activity_left > 0.0 else 0.0
	var transition: float = DUCK_ATTACK if desired_db < _duck_db else DUCK_RELEASE
	_duck_db = move_toward(_duck_db, desired_db, absf(ACTIVE_DB) * delta / transition)

func _process(delta: float) -> void:
	if not is_instance_valid(_clock):
		_clock = get_tree().get_first_node_in_group("world_time_system")
		if not is_instance_valid(_clock):
			return
	if AudioServer.get_bus_index("Ambience") < 0:
		return
	var music := get_parent().get_node_or_null("DynamicMusic")
	var music_on: bool = music != null and (bool(music.call("is_music_playing")) or bool(music.call("is_music_imminent")))
	var minute: int = posmod(int(_clock.get("minute_of_day")), 1440)
	var profile: String = _choose_profile(minute, int(_clock.get("season_index")), str(_clock.get("weather")))
	var inside := get_tree().get_first_node_in_group("interior_active") != null
	if music_on or inside:
		profile = ""
	if profile != _profile:
		_profile = profile
		_timer = 0.0
	if _player.playing:
		_timer = maxf(0.0, _timer - delta)
		var desired: float = _target_gain if profile == _playing_profile else 0.0
		if _playing_profile == "ambient_crickets" and desired > 0.0:
			var remaining: float = _player.stream.get_length() - _player.get_playback_position()
			desired *= clampf(remaining / FADE_SECONDS, 0.0, 1.0)
		var fade_time := 0.4 if inside else FADE_SECONDS
		_gain = move_toward(_gain, desired, delta * maxf(_target_gain, 0.0001) / fade_time)
		_player.volume_db = maxf(-80.0, linear_to_db(maxf(_gain, 0.0001)) + _duck_db)
		if profile != _playing_profile and _gain <= 0.0001:
			_player.stop()
		return
	if profile.is_empty():
		return
	_timer -= delta
	if _timer > 0.0:
		return
	if _start_nature(profile):
		if profile == "ambient_crickets":
			_timer = 0.0
		elif profile == "ambient_birds":
			_timer = _player.stream.get_length() + 3.0
		else:
			_timer = _player.stream.get_length() + _rng.randf_range(5.0, 12.0)
	else:
		_timer = 10.0

func _start_nature(profile: String) -> bool:
	var catalog: Dictionary = get_parent().call("catalog")
	var entry: Dictionary = catalog.get(profile, {})
	var paths: Array = entry.get("paths", [])
	if paths.is_empty():
		return false
	var path: String = str(paths[_rng.randi_range(0, paths.size() - 1)])
	var audio: AudioStream = _cache.get(path) as AudioStream
	if audio == null:
		if not ResourceLoader.exists(path, "AudioStream"):
			return false
		var source := ResourceLoader.load(path) as AudioStream
		if source == null:
			return false
		audio = source.duplicate() as AudioStream
		if audio is AudioStreamWAV:
			audio.loop_mode = AudioStreamWAV.LOOP_DISABLED
		elif audio is AudioStreamMP3 or audio is AudioStreamOggVorbis:
			audio.set("loop", false)
		_cache[path] = audio
	_playing_profile = profile
	_player.stream = audio
	_player.pitch_scale = 1.0
	_target_gain = db_to_linear(float(entry.get("volume_db", -18.0)))
	_gain = 0.0
	_player.volume_db = -80.0
	_player.play()
	return true

func _choose_profile(minute: int, season: int, weather: String) -> String:
	if weather == "Tempestade" or weather == "Chuva":
		return ""
	if season == 3 or weather == "Neve":
		return ""
	var dawn: int = 360
	var dusk: int = 1080 if season == 1 else 1020
	var night: int = 1200 if season == 1 else (1110 if season == 2 else 1140)
	if minute < dawn or minute >= night:
		return "ambient_crickets"
	if minute >= dusk:
		return "ambient_cicadas" if season == 1 else "ambient_crickets"
	if minute < 720:
		return "ambient_birds"
	return "ambient_birds"
