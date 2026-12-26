extends Node
const PATH = "user://settings.cfg"
const FPS_COUNTER = preload("res://scripts/ui/FPSCounter.gd")
var _fps_counter: CanvasLayer
const DEFAULTS = {"resolution": 0, "mode": 0, "vsync": true, "fps": 60, "show_fps": false, "Master": 100, "Music": 70, "SFX": 80, "Ambience": 80, "UI": 70, "scale": 100, "clock_style": 0, "npc_interaction_style": 0, "dialogue_speed": 1, "dialogue_volume": 35, "dialogue_auto": false, "hints": true, "damage": true, "status": true, "notifications": true, "hotbar": true, "language": 0, "autosave": true, "tutorials": true, "confirm_delete": true, "move_up": KEY_W, "move_down": KEY_S, "move_left": KEY_A, "move_right": KEY_D, "interact": KEY_F, "inventory": KEY_I, "status_menu": KEY_C, "skills": KEY_K}
const RESOLUTIONS = [Vector2i(1280,720), Vector2i(1600,900), Vector2i(1920,1080), Vector2i(2560,1440)]
var values: Dictionary = DEFAULTS.duplicate(true)
func _ready() -> void:
	for bus in ["Music", "SFX", "Ambience", "UI"]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1, bus)
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		for key in DEFAULTS:
			values[key] = cfg.get_value("settings", key, DEFAULTS[key])
		# A interação antiga era exibida como E, mas as camas já usavam F.
		if not bool(cfg.get_value("settings", "interaction_key_v2", false)) and int(values["interact"]) == KEY_E:
			values["interact"] = KEY_F
	apply()
func apply() -> void:
	var window := get_window()
	var mode := clampi(int(values.mode),0,2)
	window.mode = Window.MODE_FULLSCREEN if mode == 1 else Window.MODE_WINDOWED
	window.borderless = mode == 2
	if mode != 1:
		window.size = RESOLUTIONS[clampi(int(values.resolution),0,3)]
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if values.vsync else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = int(values.fps)
	if not is_instance_valid(_fps_counter):
		_fps_counter = FPS_COUNTER.new()
		add_child(_fps_counter)
	_fps_counter.call("set_enabled", bool(values.get("show_fps", false)))
	for bus in ["Master", "Music", "SFX", "Ambience", "UI"]:
		var index := AudioServer.get_bus_index(bus)
		var volume := clampf(float(values[bus])/100.0,0,1)
		AudioServer.set_bus_mute(index, volume == 0)
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume,0.001)))
	for action in ["move_up","move_down","move_left","move_right","interact","inventory","status_menu","skills"]:
		if not InputMap.has_action(action): InputMap.add_action(action)
		InputMap.action_erase_events(action)
		var event := InputEventKey.new()
		event.physical_keycode = int(values[action])
		InputMap.action_add_event(action,event)
func persist() -> Error:
	var cfg := ConfigFile.new()
	for key in values: cfg.set_value("settings",key,values[key])
	cfg.set_value("settings", "interaction_key_v2", true)
	return cfg.save(PATH)
