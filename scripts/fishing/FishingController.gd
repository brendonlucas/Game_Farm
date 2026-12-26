extends Node
## V1.11 — sessão preservada no inventário e fora da janela.
const FishingCollection = preload("res://scripts/fishing/FishingCollection.gd")
const FishingGear = preload("res://scripts/fishing/FishingGear.gd")
const FishingProgress = preload("res://scripts/fishing/FishingProgress.gd")
const CastVisual = preload("res://scripts/fishing/FishingCastVisual.gd")
const WaterQuery = preload("res://scripts/fishing/FishingWater.gd")
const FishBehavior = preload("res://scripts/fishing/FishingBehavior.gd")
const FishSpecies = preload("res://scripts/fishing/FishingSpecies.gd")
const DropScene = preload("res://scenes/world/resources/ItemDrop.tscn")
const FishingGame = preload("res://scripts/fishing/FishingMinigame.gd")
const CatchShowcase = preload("res://scripts/fishing/FishingCatchShowcase.gd")
enum State { IDLE, CHARGING, CASTING, WAITING, BITE, MINIGAME, RESOLVING, SHOWCASE }
signal state_changed(previous: int, current: int)
signal session_ended(success: bool, reason: String)
signal fish_hooked(profile: Dictionary)
signal fish_rewarded(catch_data: Dictionary, delivery: String)
signal capture_completed(profile: Dictionary, rod: Dictionary, water_target: Dictionary)
@export_range(1.0, 512.0, 1.0) var max_cast_distance: float = 96.0
@export var debug_probe_enabled: bool = true
var state: int = State.IDLE
var target: Dictionary = {}
var session_rod: Dictionary = {}
var _player: CharacterBody2D
var _debug_label: Label
var _debug_timer: Timer
@export_range(0.2, 3.0, 0.05) var charge_seconds: float = 0.85
@export_range(0.1, 0.9, 0.05) var minimum_power: float = 0.4
@export_range(0.5, 30.0, 0.1) var bite_wait_min: float = 3.0
@export_range(0.5, 60.0, 0.1) var bite_wait_max: float = 8.0
@export_range(0.3, 5.0, 0.05) var bite_reaction_seconds: float = 1.6
var _wait_duration: float = 0.0
var _bite_elapsed: float = 0.0
@export_range(0.02, 0.5, 0.005) var capture_gain_per_second: float = 0.14
@export_range(0.02, 0.5, 0.005) var capture_loss_per_second: float = 0.085
var _minigame: Control
var _fish_profile: Dictionary = {}
var _visual: Node2D
var _charge_elapsed: float = 0.0
var _cast_elapsed: float = 0.0
var _cast_duration: float = 0.4
var _water_elapsed: float = 0.0
var _session_origin: Vector2
var _aim: Vector2 = Vector2.DOWN
var _check_elapsed: float = 0.0
var _ui: Node
var _notice: Label
var _notice_timer: Timer
var _gear: Dictionary = {}
var _skill_ranks: Dictionary = {}
var _perfect_zone := Vector2(-1.0, -1.0)
var _perfect_rank: int = 0
var _perfect_cast: bool = false
@export var fishing_sounds_enabled: bool = true
var _sound_manager: Node
var _catch_sprite: Sprite2D
var _catch_card: Control
var _pose_sprite: AnimatedSprite2D
var _original_frames: SpriteFrames
var _showcase_inventory: Node
var _showcase_elapsed: float = 0.0
var _showcase_start: Vector2
var _showcase_finish: Vector2
var _recast_guard: bool = false
var _quiet_elapsed: float = 0.0
var _suspended := false
var _needs_clean_input := false
var _charge_held := false
var _charge_audio: AudioStreamPlayer
const CHARGE_SOUND = preload("res://assets/audio/fishing/charge.wav")
const SHOWCASE_MIN := 0.8
const SHOWCASE_AUTO := 2.2
const RECAST_QUIET := 0.30
const LIFT_DURATION := 0.42
const FISH_SOUNDS := {"cast":"Lançamento", "splash":"Boia na água", "bite":"Mordida", "hook":"Fisgada", "perfect":"Lançamento perfeito", "catch":"Captura", "escape":"Peixe escapou"}

func _play_fishing_sound(event: String) -> void:
	if not fishing_sounds_enabled or not FISH_SOUNDS.has(event): return
	if not is_instance_valid(_sound_manager):
		_sound_manager = get_tree().get_first_node_in_group("world_sound_manager")
		if not is_instance_valid(_sound_manager) or not _sound_manager.has_method("register_sound") or not _sound_manager.has_method("play_sfx"):
			_sound_manager = null
			return
		for key in FISH_SOUNDS:
			var path := "res://assets/audio/fishing/%s.wav" % str(key)
			_sound_manager.call("register_sound", "fishing_" + str(key), [path], "SFX", "Pesca", str(FISH_SOUNDS[key]), -12.0, 0.02, 0.5)
	_sound_manager.call("play_sfx", "fishing_" + event)

# A recompensa já foi entregue. Este estado é exclusivamente visual.
func _start_showcase(data: Dictionary, record: Dictionary, award: Dictionary, treasure: Dictionary, delivery: String, water_target: Dictionary) -> void:
	_showcase_elapsed = 0.0
	_recast_guard = false
	_quiet_elapsed = 0.0
	_notice_timer.stop()
	_notice.hide()
	_player.velocity = Vector2.ZERO
	_player.set("last_direction", "down")
	_player.call("finish_tool_animation")
	# Pose do personagem-base, preservando SpriteFrames originais e avatares personalizados.
	_showcase_finish = _player.global_position + Vector2(0, -46)
	_showcase_inventory = get_tree().get_first_node_in_group("player_inventory_ui")
	_apply_catch_pose()
	_showcase_start = water_target.get("position", _foot())
	var path := str(data.get("icon", ""))
	if not path.is_empty() and ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		if tex != null:
			_catch_sprite = Sprite2D.new()
			_catch_sprite.texture = tex
			_catch_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_catch_sprite.z_index = 9
			_catch_sprite.scale = Vector2.ONE * 0.80
			add_child(_catch_sprite)
			_catch_sprite.top_level = true
			_catch_sprite.global_position = _showcase_start
	_catch_card.call("begin", data, record, award, treasure, delivery)
	_set_state(State.SHOWCASE)
	set_process(true)
	set_process_input(true)
	_update_showcase(0.0)

func _apply_catch_pose() -> void:
	var avatar := _player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if not is_instance_valid(avatar) or avatar.sprite_frames == null: return
	var frames := avatar.sprite_frames
	if frames.has_animation("catch_showcase_down") and frames.get_frame_count("catch_showcase_down") > 0:
		avatar.play("catch_showcase_down")
		return
	if not frames.has_animation("idle_down") or frames.get_frame_count("idle_down") < 1: return
	var front := frames.get_frame_texture("idle_down", 0) as AtlasTexture
	if front == null or front.atlas == null: return
	# A pose pintada corresponde exclusivamente a este atlas/frame de 80 × 64.
	if front.atlas.resource_path != "res://assets/sprites/player/Pixel Gnome DEMO - Idle - Still.png" or front.region != Rect2(0, 0, 80, 64): return
	if not ResourceLoader.exists("res://assets/sprites/player/fishing_catch_front.png"): return
	var pose := load("res://assets/sprites/player/fishing_catch_front.png") as Texture2D
	if pose == null: return
	var temporary := frames.duplicate() as SpriteFrames
	if temporary == null: return
	temporary.add_animation("catch_showcase_down")
	temporary.set_animation_loop("catch_showcase_down", false)
	temporary.add_frame("catch_showcase_down", pose)
	_original_frames = frames
	_pose_sprite = avatar
	avatar.sprite_frames = temporary
	avatar.play("catch_showcase_down")
	# A mão está em (48,30) no frame; offset e escala do avatar são respeitados.
	var hand := Vector2(48, 30) + avatar.offset
	if avatar.centered: hand -= Vector2(40, 32)
	if avatar.flip_h: hand.x = -hand.x
	if avatar.flip_v: hand.y = -hand.y
	_showcase_finish = avatar.to_global(hand) + Vector2(3, -13)

func _restore_catch_pose() -> void:
	if is_instance_valid(_pose_sprite) and _original_frames != null:
		_pose_sprite.sprite_frames = _original_frames
	_pose_sprite = null
	_original_frames = null

func _update_showcase(delta: float) -> void:
	_showcase_elapsed += delta
	if not is_instance_valid(_player):
		_close_showcase()
		return
	_player.velocity = Vector2.ZERO
	var t := clampf(_showcase_elapsed / LIFT_DURATION, 0.0, 1.0)
	var height := sin(t * PI) * 24.0
	var bob := 1.5 * sin((_showcase_elapsed - LIFT_DURATION) * 5.0) if t >= 1.0 else 0.0
	if is_instance_valid(_catch_sprite):
		_catch_sprite.global_position = (_showcase_start.lerp(_showcase_finish, t) + Vector2(0, -height + bob)).round()
		_catch_sprite.rotation = sin(t * PI) * 0.15
	var world_to_screen := _player.get_canvas_transform()
	_catch_card.call("follow_anchor", world_to_screen * (_showcase_finish + Vector2(0, -17)), world_to_screen * _player.global_position)
	if _showcase_elapsed >= SHOWCASE_AUTO:
		_close_showcase()

func _close_showcase() -> void:
	if state != State.SHOWCASE: return
	if is_instance_valid(_catch_sprite):
		_catch_sprite.hide()
		_catch_sprite.queue_free()
	_catch_sprite = null
	if is_instance_valid(_catch_card): _catch_card.call("close_card")
	_restore_catch_pose()
	_showcase_inventory = null
	if is_instance_valid(_player): _player.call("finish_tool_animation")
	# O movimento já é liberado; apenas os cliques são filtrados até uma nova ação limpa.
	_arm_recast_guard()
	_set_state(State.IDLE)

func _arm_recast_guard() -> void:
	_recast_guard = true
	_quiet_elapsed = 0.0
	set_process(true)
	set_process_input(true)

func _update_recast_guard(delta: float) -> void:
	if not get_window().has_focus() or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_quiet_elapsed = 0.0
		return
	_quiet_elapsed += delta
	if _quiet_elapsed >= RECAST_QUIET:
		_recast_guard = false
		set_process(false)
		set_process_input(false)


func _ready() -> void:
	_player = get_parent() as CharacterBody2D
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_visual = CastVisual.new()
	_visual.name = "FishingCastVisual"
	add_child(_visual)
	_visual.top_level = true
	_visual.global_position = Vector2.ZERO
	_visual.z_index = 3
	_visual.hide()
	var game_layer := CanvasLayer.new()
	game_layer.name = "FishingGameLayer"
	game_layer.layer = 80
	add_child(game_layer)
	_minigame = FishingGame.new()
	_minigame.name = "FishingMinigame"
	game_layer.add_child(_minigame)
	_catch_card = CatchShowcase.new()
	_catch_card.name = "FishingCatchShowcase"
	game_layer.add_child(_catch_card)
	_notice = Label.new()
	_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice.size = Vector2(300, 24)
	_notice.add_theme_font_size_override("font_size", 14)
	_notice.add_theme_color_override("font_outline_color", Color("#302015"))
	_notice.add_theme_constant_override("outline_size", 5)
	_notice.z_index = 10
	add_child(_notice)
	_notice.hide()
	_notice_timer = Timer.new()
	_notice_timer.one_shot = true
	_notice_timer.wait_time = 2.0
	add_child(_notice_timer)
	_notice_timer.timeout.connect(_notice.hide)
	set_process(false)
	set_process_input(false)
	if OS.is_debug_build() and debug_probe_enabled:
		var overlay := CanvasLayer.new()
		overlay.layer = 90
		add_child(overlay)
		_debug_label = Label.new()
		_debug_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_debug_label.position = Vector2(16.0, 96.0)
		_debug_label.add_theme_color_override("font_color", Color.WHITE)
		_debug_label.add_theme_color_override("font_outline_color", Color.BLACK)
		_debug_label.add_theme_constant_override("outline_size", 6)
		_debug_label.hide()
		overlay.add_child(_debug_label)
		_debug_timer = Timer.new()
		_debug_timer.one_shot = true
		_debug_timer.wait_time = 2.5
		add_child(_debug_timer)
		_debug_timer.timeout.connect(_debug_label.hide)
	else:
		set_process_unhandled_key_input(false)

func is_busy() -> bool:
	return state != State.IDLE

# A seleção permanece bloqueada também durante a apresentação da captura.
func locked_hotbar_slot() -> int:
	if not is_busy(): return -1
	if state == State.SHOWCASE:
		var ui := get_tree().get_first_node_in_group("player_inventory_ui")
		return int(ui.call("hotbar_inventory_index")) if is_instance_valid(ui) else -1
	return int(session_rod.get("slot", -1))

func _session_obscured() -> bool:
	if not get_window().has_focus() or not get_viewport().get_visible_rect().has_point(get_viewport().get_mouse_position()):
		return true
	var ui := get_tree().get_first_node_in_group("player_inventory_ui")
	return is_instance_valid(ui) and (bool(ui.get("inventory_visible")) or bool(ui.get("dragging")))

func _suspend_session() -> void:
	if _suspended: return
	_suspended = true
	_needs_clean_input = true
	_charge_held = false
	_stop_charge_audio()
	if is_instance_valid(_minigame):
		_minigame.call("set_pull", false)
		if state == State.MINIGAME: _minigame.hide()
	if state == State.SHOWCASE:
		if is_instance_valid(_catch_card): _catch_card.hide()
		if is_instance_valid(_catch_sprite): _catch_sprite.hide()

func _resume_session() -> void:
	_suspended = false
	if state == State.MINIGAME: _minigame.show()
	if state == State.SHOWCASE:
		if is_instance_valid(_catch_card): _catch_card.show()
		if is_instance_valid(_catch_sprite): _catch_sprite.show()

func _update_charge_audio() -> void:
	if not fishing_sounds_enabled or not _charge_held or _suspended or AudioServer.get_bus_index("SFX") < 0:
		_stop_charge_audio()
		return
	if not is_instance_valid(_charge_audio):
		_charge_audio = AudioStreamPlayer.new()
		_charge_audio.name = "FishingChargeAudio"
		_charge_audio.bus = &"SFX"
		_charge_audio.volume_db = -20.0
		var stream := CHARGE_SOUND.duplicate() as AudioStreamWAV
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = 9600 # 0,4 s × 24.000 Hz (WAV mono PCM)
		_charge_audio.stream = stream
		add_child(_charge_audio)
	_charge_audio.pitch_scale = lerpf(0.85, 1.55, clampf(_charge_elapsed / maxf(0.01, charge_seconds), 0.0, 1.0))
	if not _charge_audio.playing: _charge_audio.play()

func _stop_charge_audio() -> void:
	if is_instance_valid(_charge_audio): _charge_audio.stop()

# Consulta sob demanda, sem _process e sem modificar o inventário.
func selected_rod() -> Dictionary:
	var ui: Node = get_tree().get_first_node_in_group("player_inventory_ui")
	if not is_instance_valid(ui) or not ui.has_method("get_selected_item"):
		return {}
	var stack: Dictionary = ui.call("get_selected_item")
	var database: Dictionary = ui.get("item_db")
	var item_id := str(stack.get("id", ""))
	var data: Dictionary = database.get(item_id, {})
	if int(stack.get("quantity", 0)) <= 0 or str(data.get("category", "")) != "Ferramenta" or str(data.get("subcategory", "")) != "vara_pesca":
		return {}
	return {"id": item_id, "name": str(data.get("name", item_id)), "tier": int(data.get("tier", 1)), "range": float(data.get("fishing_range", max_cast_distance)), "range_tiles": int(data.get("fishing_range_tiles", 3)), "capture_multiplier": float(data.get("fishing_capture_multiplier", 1.0)), "energy_cost": int(data.get("fishing_energy_cost", 5)), "slot": int(ui.call("hotbar_inventory_index"))}

func target_at(point: Vector2) -> Dictionary:
	if not is_instance_valid(_player):
		return {"valid": false, "reason": "no_player", "position": point, "cell": Vector2i.ZERO, "habitat": ""}
	var foot := _player.get_node_or_null("CollisionShape2D") as Node2D
	var origin := foot.global_position if is_instance_valid(foot) else _player.global_position
	var rod: Dictionary = session_rod if is_busy() and not session_rod.is_empty() else selected_rod()
	return WaterQuery.target_at(_player.get_parent(), point, origin, float(rod.get("range", max_cast_distance)))

# Entrada inicial encaminhada pelo ToolController depois da GUI.
func handle_world_press(event: InputEventMouseButton) -> bool:
	if _recast_guard and event.button_index == MOUSE_BUTTON_LEFT: return true
	if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed or event.shift_pressed or is_busy():
		return false
	if selected_rod().is_empty() or _pointer_blocked():
		return false
	return begin_charge()

func _pointer_blocked() -> bool:
	if is_instance_valid(_player) and bool(_player.call("is_mounted")): return true
	if not get_window().has_focus() or not get_viewport().get_visible_rect().has_point(get_viewport().get_mouse_position()):
		return true
	var ui: Node = get_tree().get_first_node_in_group("player_inventory_ui")
	if not is_instance_valid(ui) or bool(ui.get("inventory_visible")) or bool(ui.get("dragging")) or get_tree().get_first_node_in_group("npc_interaction_active") != null:
		return true
	var cursor: Node = get_node_or_null("/root/CursorManager")
	if is_instance_valid(cursor):
		return bool(cursor.call("world_pointer_blocked", get_viewport(), ui))
	return false

func _foot() -> Vector2:
	var foot := _player.get_node_or_null("CollisionShape2D") as Node2D
	return foot.global_position if is_instance_valid(foot) else _player.global_position

func _face(point: Vector2) -> void:
	var direction := point - _foot()
	if direction.length_squared() > 1.0:
		if absf(direction.x) >= absf(direction.y):
			_player.set("last_direction", "right" if direction.x > 0.0 else "left")
		else:
			_player.set("last_direction", "down" if direction.y > 0.0 else "up")
	_aim = _player.call("get_facing_direction")
	_player.call("update_animation", Vector2.ZERO)

func _power() -> float:
	return lerpf(minimum_power, 1.0, clampf(_charge_elapsed / maxf(0.01, charge_seconds), 0.0, 1.0))

func _say(text: String, color: Color = Color.WHITE) -> void:
	_notice.global_position = _player.global_position + Vector2(-150.0, -83.0)
	_notice.add_theme_color_override("font_color", color)
	_notice.text = text
	_notice.show()
	_notice_timer.start()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED and is_busy():
		cancel("paused")
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_busy():
		_suspend_session()

func _input(event: InputEvent) -> void:
	if is_busy() and _session_obscured():
		_suspend_session()
		return # GUI e outros aplicativos recebem seus próprios eventos.
	if is_busy() and (_suspended or _needs_clean_input) and event is InputEventMouseButton:
		# A primeira interação após a volta só rearma o controle quando solta.
		return
	if state == State.SHOWCASE:
		if event is InputEventMouseButton and _pointer_blocked(): return
		if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			get_viewport().set_input_as_handled()
			if event.pressed and _showcase_elapsed >= SHOWCASE_MIN:
				_close_showcase()
		elif event is InputEventKey and event.keycode in [KEY_ENTER, KEY_SPACE, KEY_ESCAPE]:
			get_viewport().set_input_as_handled()
			if event.pressed and not event.echo and _showcase_elapsed >= SHOWCASE_MIN:
				_close_showcase()
		return
	if _recast_guard:
		if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			_quiet_elapsed = 0.0
			var inventory_ui := get_tree().get_first_node_in_group("player_inventory_ui")
			if not is_instance_valid(inventory_ui) or not bool(inventory_ui.get("inventory_visible")):
				get_viewport().set_input_as_handled()
		return
	if not is_busy(): return
	# Minigame modal: cliques são consumidos antes da hotbar ou do mundo.
	if state == State.MINIGAME and event is InputEventMouseButton:
		if _pointer_blocked():
			if event.button_index == MOUSE_BUTTON_LEFT: _minigame.call("set_pull", false)
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			_minigame.call("set_pull", event.pressed)
			get_viewport().set_input_as_handled()
			return
		if event.button_index == MOUSE_BUTTON_RIGHT:
			get_viewport().set_input_as_handled()
			if event.pressed:
				cancel("cancelled")
			return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and state == State.CHARGING:
			if _pointer_blocked():
				_charge_held = false
				_stop_charge_audio()
				return
			get_viewport().set_input_as_handled()
			if event.pressed:
				_charge_held = true
			elif _charge_held:
				_charge_held = false
				_stop_charge_audio()
				commit_cast(_player.get_global_mouse_position())
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed and not _pointer_blocked():
			get_viewport().set_input_as_handled()
			cancel("reeled_in")
		elif event.button_index == MOUSE_BUTTON_LEFT and event.pressed and not _pointer_blocked():
			get_viewport().set_input_as_handled()
			match state:
				State.WAITING:
					cancel("early_reel")
					_say("Ainda não mordeu!")
				State.BITE:
					_hook_fish()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if is_instance_valid(_ui) and not bool(_ui.get("inventory_visible")):
			get_viewport().set_input_as_handled()
			cancel("cancelled")

func _process(delta: float) -> void:
	if is_busy():
		if _session_obscured():
			_suspend_session()
			return
		if _suspended: _resume_session()
		if _needs_clean_input:
			if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT): return
			_needs_clean_input = false
			return
	if state == State.SHOWCASE:
		_update_showcase(delta)
		return
	if _recast_guard:
		_update_recast_guard(delta)
		return
	if not is_busy(): return
	# Apenas durante uma sessão: nenhuma consulta de tiles por frame.
	if not is_instance_valid(_ui) or _foot().distance_to(_session_origin) > 4.0:
		cancel("interrupted")
		return
	_check_elapsed += delta
	if _check_elapsed >= 0.08:
		_check_elapsed = 0.0
		var rod := selected_rod()
		if rod.get("id") != session_rod.get("id") or rod.get("slot") != session_rod.get("slot"):
			cancel("rod_changed")
			return
	match state:
		State.CHARGING:
			if not _charge_held or not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
				_charge_held = false
				_stop_charge_audio()
				return
			_charge_elapsed = minf(_charge_elapsed + delta, charge_seconds)
			_update_charge_audio()
			_face(_player.get_global_mouse_position())
			_visual.call("show_charge", _foot(), _aim, _power(), _charge_elapsed / maxf(0.01, charge_seconds), _perfect_zone)
		State.CASTING:
			_cast_elapsed += delta
			var t := clampf(_cast_elapsed / _cast_duration, 0.0, 1.0)
			_visual.call("show_cast", _foot(), _aim, target["position"], t, _perfect_cast)
			if t >= 1.0:
				_play_fishing_sound("splash")
				_water_elapsed = 0.0
				advance()
		State.WAITING:
			_water_elapsed += delta
			_visual.call("show_wait", _foot(), _aim, target["position"], _water_elapsed)
			if _water_elapsed >= _wait_duration:
				_begin_bite()
		State.BITE:
			_bite_elapsed += delta
			if _bite_elapsed >= bite_reaction_seconds:
				cancel("missed_bite")
				_say("O peixe escapou!")
				return
			_update_bite_visual()
		State.MINIGAME:
			if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or _pointer_blocked():
				_minigame.call("set_pull", false)
			var result: int = _minigame.call("tick", delta)
			if result != FishingGame.RUNNING:
				var success := result == FishingGame.WON
				advance()
				finish(success)
				if not success:
					_say("O peixe escapou!")

func _begin_bite() -> void:
	if state != State.WAITING:
		return
	_bite_elapsed = 0.0
	var context := _environment_context()
	context["rare_bonus"] = 0.10 * _rank("luck") + (0.05 * _perfect_rank if _perfect_cast else 0.0) + _gear_bonus("bait", "rare")
	context["epic_bonus"] = 0.15 * _rank("rare_fish")
	var species: Dictionary = FishSpecies.roll_species(context)
	if species.is_empty():
		cancel("no_species")
		_say("Nenhum peixe mordeu.")
		return
	_fish_profile = FishBehavior.profile_for(str(species["profile_id"]))
	_fish_profile["species"] = species
	advance()
	_play_fishing_sound("bite")
	_update_bite_visual()

func _update_bite_visual() -> void:
	var remaining := 1.0 - clampf(_bite_elapsed / maxf(0.01, bite_reaction_seconds), 0.0, 1.0)
	var tug := FishBehavior.bobber_tug(_fish_profile, _bite_elapsed)
	_visual.call("show_bite", _foot(), _aim, target["position"], _bite_elapsed, remaining, tug)

func _hook_fish() -> void:
	if state != State.BITE:
		return
	advance()
	_play_fishing_sound("hook")
	_visual.call("show_hooked", _foot(), _aim, target["position"])
	_notice.hide()
	var adjusted_rod := session_rod.duplicate(true)
	adjusted_rod["capture_multiplier"] = float(session_rod.get("capture_multiplier", 1.0)) * (1.0 + 0.08 * _rank("precision") + _gear_bonus("accessory", "zone"))
	adjusted_rod["initial_capture_bonus"] = 0.05 * _perfect_rank if _perfect_cast else 0.0
	_minigame.call("begin", _fish_profile, adjusted_rod, capture_gain_per_second * (1.0 + 0.08 * _rank("fast_capture")), capture_loss_per_second * (1.0 - 0.10 * _rank("steady_line")) * (1.0 - _gear_bonus("accessory", "loss")))
	_minigame.call("set_pull", Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
	fish_hooked.emit(_fish_profile.duplicate(true))

func get_hooked_profile() -> Dictionary:
	return _fish_profile.duplicate(true) if state == State.MINIGAME or state == State.RESOLVING else {}

func begin_charge() -> bool:
	if not is_instance_valid(_player) or is_busy() or _recast_guard or get_tree().paused or get_tree().get_first_node_in_group("npc_interaction_active") != null:
		return false
	if bool(_player.call("is_mounted")):
		return false
	var ui: Node = get_tree().get_first_node_in_group("player_inventory_ui")
	if not is_instance_valid(ui) or bool(ui.get("inventory_visible")) or bool(ui.get("dragging")):
		return false
	var rod := selected_rod()
	if rod.is_empty():
		return false
	var tools := _player.get_node_or_null("ToolController")
	if is_instance_valid(tools) and bool(tools.call("is_busy")):
		return false
	_ui = ui
	_suspended = false
	_needs_clean_input = false
	_charge_held = true
	target.clear()
	session_rod = rod
	var progress := FishingProgress.snapshot()
	_skill_ranks = progress["ranks"].duplicate(true)
	_gear.clear()
	_perfect_rank = _rank("perfect_cast")
	_perfect_cast = false
	_perfect_zone = Vector2(-1.0, -1.0)
	if _perfect_rank > 0:
		var width := 0.04 + 0.04 * _perfect_rank
		var low := maxf(minimum_power, 0.62)
		var start := randf_range(minf(low, 1.0 - width), 1.0 - width)
		_perfect_zone = Vector2(start, start + width)
	_session_origin = _foot()
	_charge_elapsed = 0.0
	_check_elapsed = 0.0
	_bite_elapsed = 0.0
	_fish_profile.clear()
	_notice_timer.stop()
	_notice.hide()
	_face(_player.get_global_mouse_position())
	_visual.show()
	_visual.call("show_charge", _foot(), _aim, _power(), 0.0, _perfect_zone)
	set_process(true)
	set_process_input(true)
	_set_state(State.CHARGING)
	_update_charge_audio()
	return true

func commit_cast(point: Vector2) -> bool:
	if state != State.CHARGING:
		return false
	var rod := selected_rod()
	if rod.is_empty() or rod.get("id") != session_rod.get("id") or rod.get("slot") != session_rod.get("slot"):
		cancel("rod_changed")
		return false
	var candidate := target_at(point)
	if not bool(candidate.get("valid", false)):
		var reason := str(candidate.get("reason", "invalid_target"))
		cancel(reason)
		_say("Água fora do alcance!" if reason == "out_of_range" else "Aponte para água livre!")
		return false
	var destination: Vector2 = candidate["position"]
	var distance := _foot().distance_to(destination)
	if distance > float(session_rod.get("range", max_cast_distance)) * _power() + 0.01:
		cancel("insufficient_power")
		_say("Segure mais tempo para lançar!")
		return false
	var placeables := _player.get_parent().get_node_or_null("PlacedObjects")
	if is_instance_valid(placeables) and not str(placeables.call("object_at", destination)).is_empty():
		cancel("placed_object")
		_say("Há um objeto no alvo!")
		return false
	if not PlayerManager.spend("energy", maxi(1, int(session_rod.get("energy_cost", 5)) - _rank("energy"))):
		cancel("no_energy")
		_say("Energia insuficiente!")
		return false
	# Consumo somente depois das validações do lançamento e do gasto de energia.
	_gear = FishingGear.active(_ui)
	var bait_id := str(_gear.get("bait_id", ""))
	if not bait_id.is_empty() and not bool(_ui.call("fishing_consume_bait", bait_id)):
		_gear["bait"] = {}
		_gear["bait_id"] = ""
	target = candidate
	_perfect_cast = _perfect_rank > 0 and _power() >= _perfect_zone.x and _power() <= _perfect_zone.y
	if _perfect_cast:
		_say("PERFEITO!", Color("#ffdc66"))
		_play_fishing_sound("perfect")
	else:
		_play_fishing_sound("cast")
	_face(destination)
	_cast_elapsed = 0.0
	_cast_duration = clampf(distance / 260.0, 0.28, 0.85)
	_visual.call("show_cast", _foot(), _aim, destination, 0.0, _perfect_cast)
	_set_state(State.CASTING)
	return true

func advance() -> bool:
	match state:
		State.CASTING:
			_water_elapsed = 0.0
			var reduction := 0.05 * _rank("quick_bite") + (0.05 + 0.05 * _perfect_rank if _perfect_cast else 0.0)
			_wait_duration = randf_range(bite_wait_min, maxf(bite_wait_min, bite_wait_max)) * (1.0 - reduction) * (1.0 - _gear_bonus("bait", "wait"))
			_set_state(State.WAITING)
		State.WAITING: _set_state(State.BITE)
		State.BITE: _set_state(State.MINIGAME)
		State.MINIGAME: _set_state(State.RESOLVING)
		_: return false
	return true

func finish(success: bool) -> bool:
	if state != State.RESOLVING:
		return false
	_end_session(success, "captured" if success else "escaped")
	return true

func cancel(reason: String = "cancelled") -> void:
	if state == State.SHOWCASE:
		_close_showcase()
		return
	if is_busy():
		_end_session(false, reason)

# Usa a API existente (retorna a quantidade não inserida). Sem alterar o inventário.
func _deliver_fish(species: Dictionary) -> String:
	if not is_instance_valid(_ui):
		return "failed"
	var id := str(species.get("item_id", ""))
	var database: Dictionary = _ui.get("item_db")
	if not database.has(id):
		return "failed"
	var remaining: int = _ui.call("add_item", id, 1)
	if remaining <= 0:
		return "inventory"
	# Preferir drop persistente do próprio inventário, com fallback padrão.
	if _ui.has_method("_register_manual_drop") and bool(_ui.call("_register_manual_drop", {"id": id, "quantity": 1})):
		return "persistent_drop"
	var world := _player.get_parent()
	var drop := DropScene.instantiate() as Node2D
	if not is_instance_valid(world) or drop == null:
		if drop != null: drop.free()
		return "failed"
	world.add_child(drop)
	drop.global_position = _foot()
	drop.call("setup", id, 1, database[id], _ui, _player)
	return "ground_drop"

func _end_session(success: bool, reason: String) -> void:
	# Falhas depois do lançamento também exigem uma nova ação deliberada.
	var was_cast := state in [State.CASTING, State.WAITING, State.BITE, State.MINIGAME, State.RESOLVING]
	var captured_profile := _fish_profile.duplicate(true) if success else {}
	var captured_rod := session_rod.duplicate(true) if success else {}
	var captured_target := target.duplicate(true) if success else {}
	var delivery := ""
	var catch_data: Dictionary = {}
	var treasure_data: Dictionary = {}
	if success:
		catch_data = captured_profile.get("species", {}).duplicate(true)
		if not catch_data.is_empty():
			catch_data["size_cm"] = FishSpecies.roll_size_cm(catch_data)
			if randf() < 0.15 * _rank("size"):
				catch_data["size_cm"] = maxf(float(catch_data["size_cm"]), FishSpecies.roll_size_cm(catch_data))
			captured_profile["species"] = catch_data.duplicate(true)
			delivery = _deliver_fish(catch_data)
		if delivery == "failed" or delivery.is_empty():
			success = false
			reason = "reward_failed"
	if success:
		var treasure_id := FishingGear.roll_treasure(_gear_bonus("accessory", "treasure"))
		if not treasure_id.is_empty() and is_instance_valid(_ui):
			var db: Dictionary = _ui.get("item_db")
			if db.has(treasure_id):
				var treasure_delivery := _deliver_fish({"item_id": treasure_id})
				if treasure_delivery != "failed":
					catch_data["treasure_id"] = treasure_id
					treasure_data = db[treasure_id].duplicate(true)
					treasure_data["on_ground"] = treasure_delivery != "inventory"
	set_process(false)
	set_process_input(false)
	if is_instance_valid(_minigame): _minigame.call("close_game")
	if is_instance_valid(_visual): _visual.hide()
	if is_instance_valid(_player): _player.call("finish_tool_animation")
	_ui = null
	target.clear()
	session_rod.clear()
	_fish_profile.clear()
	if success:
		_play_fishing_sound("catch")
		var xp := roundi(float(catch_data.get("base_xp", 0)) * (1.0 + (0.05 * _perfect_rank if _perfect_cast else 0.0)))
		var award := FishingProgress.add_xp(xp)
		var record := FishingCollection.record(catch_data, get_tree().get_first_node_in_group("world_time_system"))
		catch_data["fishing_xp"] = int(award["gained"])
		captured_profile["species"] = catch_data.duplicate(true)
		_start_showcase(catch_data, record, award, treasure_data, delivery, captured_target)
		capture_completed.emit(captured_profile, captured_rod, captured_target)
		fish_rewarded.emit(catch_data.duplicate(true), delivery)
	else:
		if was_cast:
			_arm_recast_guard()
		_set_state(State.IDLE)
		if reason == "reward_failed":
			_say("Não foi possível entregar a captura.")
		elif reason == "escaped" or reason == "missed_bite":
			_play_fishing_sound("escape")
	_skill_ranks.clear()
	_gear.clear()
	_perfect_cast = false
	_perfect_rank = 0
	_perfect_zone = Vector2(-1.0, -1.0)
	session_ended.emit(success, reason)


func _gear_bonus(kind: String, key: String) -> float:
	var data: Dictionary = _gear.get(kind, {})
	return float(data.get(key, 0.0))

func _rank(id: String) -> int:
	return int(_skill_ranks.get(id, 0))

func _environment_context() -> Dictionary:
	# O relógio real é criado pelo ToolController e registrado neste grupo.
	var clock: Node = get_tree().get_first_node_in_group("world_time_system")
	var hour: int = 12
	var season: String = "spring"
	var weather: String = "sunny"
	if is_instance_valid(clock):
		hour = floori(float(posmod(int(clock.get("minute_of_day")), 1440)) / 60.0)
		var seasons: Array[String] = ["spring", "summer", "autumn", "winter"]
		season = seasons[clampi(int(clock.get("season_index")), 0, 3)]
		weather = _normalize_weather(str(clock.get("weather")))
	return {"habitat": str(target.get("habitat", "lake")).to_lower(), "weather": weather, "season": season, "hour": hour, "period": _period_from_hour(hour)}

func _period_from_hour(hour: int) -> String:
	if hour < 6:
		return "night"
	if hour < 10:
		return "morning"
	if hour < 16:
		return "day"
	if hour < 19:
		return "afternoon"
	return "night"

func _normalize_weather(value: String) -> String:
	match value.strip_edges().to_lower():
		"ensolarado", "sun", "sunny", "limpo", "clear": return "sunny"
		"nublado", "cloudy", "clouds": return "cloudy"
		"chuva", "rain", "rainy": return "rain"
		"tempestade", "storm": return "storm"
		"neve", "snow": return "snow"
		_: return "sunny"

func _set_state(next: int) -> void:
	var previous := state
	if next != State.CHARGING:
		_charge_held = false
		_stop_charge_audio()
	if next == State.IDLE:
		_suspended = false
		_needs_clean_input = false
	state = next
	state_changed.emit(previous, state)

func _unhandled_key_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not debug_probe_enabled or not is_instance_valid(_player) or not is_instance_valid(_debug_label):
		return
	if not event is InputEventKey or not event.pressed or event.echo or event.keycode != KEY_F10 or get_tree().paused:
		return
	for ui in get_tree().get_nodes_in_group("player_inventory_ui"):
		if bool(ui.get("inventory_visible")) or bool(ui.get("dragging")):
			return
	var result := target_at(_player.get_global_mouse_position())
	var messages := {"ok": "Água pescável", "no_water_layer": "Mapa sem camada de água", "not_water": "Não é água", "covered_water": "Margem ou terreno", "blocked_tile": "Tile bloqueado", "out_of_range": "Água fora do alcance", "no_player": "Jogador indisponível"}
	var rod := selected_rod()
	var rod_label := "%s (%d tiles)" % [rod.get("name"), rod.get("range_tiles")] if not rod.is_empty() else "Teste sem vara (alcance básico)"
	var message := "[Pesca V1.10.2] " + str(messages.get(result.get("reason"), "Alvo inválido")) + "\n" + rod_label
	_debug_label.text = message
	_debug_label.show()
	_debug_timer.start()
	print(message, " | ", result)
	get_viewport().set_input_as_handled()
