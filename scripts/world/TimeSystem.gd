extends Node
## Relógio da partida. Os minutos após meia-noite pertencem ao dia anterior.
signal time_changed
signal day_changed(absolute_day: int)
# Assets futuros podem escutar este sinal ou ler season_index na inicialização.
signal season_changed(season: int)
var _published_season: int = -1
var debug_ignore_seasons: bool = false
var debug_protect_crops: bool = false

const START_MINUTE: int = 360
const END_MINUTE: int = 1560
const STEP_MINUTES: int = 10
const DAYS_PER_SEASON: int = 28
const SEASONS: Array[String] = ["Primavera", "Verão", "Outono", "Inverno"]
const WEEKDAYS: Array[String] = ["Segunda-feira", "Terça-feira", "Quarta-feira", "Quinta-feira", "Sexta-feira", "Sábado", "Domingo"]

@export_range(0.1, 60.0, 0.1) var seconds_per_step: float = 7.0
@export var show_debug_clock: bool = true
var day: int = 1
var season_index: int = 0
var year: int = 1
var minute_of_day: int = START_MINUTE
var _elapsed: float = 0.0
var _world_id: String = ""
const CLOCK_HUD = preload("res://scripts/ui/ClockHUD.gd")
var _clock_hud: CanvasLayer
const WORLD_LIGHT = preload("res://scripts/world/WorldDayLight.gd")
var _world_light: CanvasModulate
const SOUND_MANAGER = preload("res://scripts/audio/SoundManager.gd")
const CONSTRUCTIONS = preload("res://scripts/buildings/BuildingManager.gd")
const ANIMALS = preload("res://scripts/animals/AnimalManager.gd")
const ANIMAL_FIELD = preload("res://scripts/animals/AnimalField.gd")
const DEV_MENU = preload("res://scripts/ui/DeveloperMenu.gd")
@export var developer_menu_enabled: bool = true
var debug_time_frozen: bool = false
const SLEEP_SCRIPT = preload("res://scripts/world/SleepSystem.gd")
var _sleep: CanvasLayer
const WEATHER_EFFECTS = preload("res://scripts/world/WeatherEffects.gd")
const WEATHER_NAMES: Array[String] = ["Ensolarado", "Chuva", "Tempestade", "Neve"]
var weather: String = "Ensolarado"
var _weather_effects: Node2D
var _weather_rng := RandomNumberGenerator.new()
var _interior := false

func _ready() -> void:
	add_to_group("world_time_system")
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_world_id = str(Saves.current.get("id", ""))
	if not _world_id.is_empty():
		var data: Dictionary = Saves.current
		day = clampi(int(data.get("day", 1)), 1, DAYS_PER_SEASON)
		season_index = maxi(0, SEASONS.find(str(data.get("season", "Primavera"))))
		year = maxi(1, int(data.get("year", 1)))
		minute_of_day = clampi(int(data.get("clock_minutes", START_MINUTE)), START_MINUTE, END_MINUTE - STEP_MINUTES)
		minute_of_day -= posmod(minute_of_day, STEP_MINUTES)
		_elapsed = clampf(float(data.get("clock_elapsed", 0.0)), 0.0, seconds_per_step - 0.001)
		var saved_weather: String = str(data.get("weather", "Ensolarado"))
		if saved_weather in WEATHER_NAMES:
			weather = saved_weather
	_weather_rng.randomize()
	_create_world_light()
	_weather_effects = WEATHER_EFFECTS.new()
	_weather_effects.name = "WeatherEffects"
	add_child(_weather_effects)
	_weather_effects.connect("lightning_flash", _on_lightning_flash)
	_weather_effects.call("set_weather", weather)
	if show_debug_clock:
		_create_debug_clock()
	_publish()
	_sleep = SLEEP_SCRIPT.new()
	_sleep.name = "SleepSystem"
	add_child(_sleep)
	var sound_manager: Node = SOUND_MANAGER.new()
	sound_manager.name = "SoundManager"
	add_child(sound_manager)
	if developer_menu_enabled and OS.is_debug_build():
		var menu: CanvasLayer = DEV_MENU.new()
		menu.name = "DeveloperMenu"
		add_child(menu)
	call_deferred("_setup_animal_field")

func _setup_animal_field() -> void:
	var owner_player := get_parent().get_parent() as Node2D
	if not is_instance_valid(owner_player): return
	var world := owner_player.get_parent() as Node2D
	if not is_instance_valid(world) or world.scene_file_path != "res://scenes/world/test_map.tscn": return
	if world.has_node("AnimalField"): return
	var field := ANIMAL_FIELD.new()
	field.name = "AnimalField"
	world.add_child(field)
	field.setup(world, self, owner_player)

# A mesma condição controla o relógio e seu indicador visual.
func is_clock_stopped() -> bool:
	if get_tree().paused or debug_time_frozen or get_tree().get_first_node_in_group("map_transition_active") != null or get_tree().get_first_node_in_group("npc_event_active") != null or get_tree().get_first_node_in_group("npc_interaction_active") != null: return true
	var ui: Node = get_tree().get_first_node_in_group("player_inventory_ui")
	if is_instance_valid(ui):
		var storage_open := ui.has_method("is_storage_open") and bool(ui.call("is_storage_open"))
		var buildings_open := ui.has_method("is_building_panel_open") and bool(ui.call("is_building_panel_open"))
		var animals_open := ui.has_method("is_animal_panel_open") and bool(ui.call("is_animal_panel_open"))
		var shipping_open := ui.has_method("is_shipping_panel_open") and bool(ui.call("is_shipping_panel_open"))
		return not storage_open and not buildings_open and not animals_open and not shipping_open and str(ui.get("craft_station")) == "manual" and (bool(ui.get("inventory_visible")) or bool(ui.get("dragging")))
	return false

func _process(delta: float) -> void:
	if is_clock_stopped(): return
	_elapsed += delta
	var step: float = maxf(0.1, seconds_per_step)
	while _elapsed >= step:
		_elapsed -= step
		minute_of_day += STEP_MINUTES
		if minute_of_day >= END_MINUTE:
			# 02:00: encerra o dia por desmaio, com transição e recuperação.
			_elapsed = 0.0
			_publish()
			if not bool(_sleep.call("begin_sleep", true)):
				_next_day(true)
			return
		else:
			_publish()
	_update_world_light()
	# Atualiza somente o snapshot em memória. O save manual/autosave grava o JSON.
	if _matches_world():
		Saves.current["clock_elapsed"] = _elapsed

func absolute_day() -> int:
	return (year - 1) * DAYS_PER_SEASON * SEASONS.size() + season_index * DAYS_PER_SEASON + day

func season_name() -> String:
	return SEASONS[season_index]

func weekday_name() -> String:
	return WEEKDAYS[posmod(absolute_day() - 1, WEEKDAYS.size())]

func formatted_time() -> String:
	var display: int = posmod(minute_of_day, 1440)
	return "%02d:%02d" % [floori(float(display) / 60.0), posmod(display, 60)]

func advance_day() -> int:
	return _next_day(true)

func _next_day(reset_elapsed: bool) -> int:
	var ended_day := absolute_day()
	var paid := 0
	minute_of_day = START_MINUTE
	if reset_elapsed:
		_elapsed = 0.0
	day += 1
	if day > DAYS_PER_SEASON:
		day = 1
		season_index += 1
		if season_index >= SEASONS.size():
			season_index = 0
			year += 1
	# Um único evento por virada: F7 e relógio usam este mesmo caminho.
	if _matches_world():
		ANIMALS.advance_day()
		CONSTRUCTIONS.advance_day()
		paid = Economy.settle_shipping(ended_day)
		Economy.restock_shops()
		Economy.advance_tool_upgrade()
	day_changed.emit(absolute_day())
	# Crescimento usa o solo do dia que terminou; depois entra o novo clima.
	_set_weather(_roll_weather())
	return paid

func _matches_world() -> bool:
	return not _world_id.is_empty() and str(Saves.current.get("id", "")) == _world_id

func _publish() -> void:
	if _matches_world():
		Saves.current["day"] = day
		Saves.current["season"] = season_name()
		Saves.current["year"] = year
		Saves.current["clock_minutes"] = minute_of_day
		Saves.current["clock_elapsed"] = _elapsed
		Saves.current["weather"] = weather
	if is_instance_valid(_clock_hud):
		_clock_hud.call("update_clock", season_index, season_name(), day, weekday_name(), year, formatted_time(), minute_of_day)
		_clock_hud.call("update_weather", weather)
	_update_world_light()
	if _published_season != season_index:
		_published_season = season_index
		season_changed.emit(season_index)
	time_changed.emit()

func _create_debug_clock() -> void:
	# Nome/propriedade mantidos para compatibilidade com ToolController V1.0.
	_clock_hud = CLOCK_HUD.new()
	_clock_hud.name = "ClockHUD"
	add_child(_clock_hud)


func _create_world_light() -> void:
	# O TimeSystem é filho do ToolController, fora das CanvasLayers da UI.
	# O CanvasModulate acompanha a vida do mapa e não sobrevive à sua saída.
	_world_light = WORLD_LIGHT.new()
	_world_light.name = "WorldDayLight"
	add_child(_world_light)

# Leitura visual contínua do relógio; não altera ticks nem o salvamento.
func get_visual_minute() -> float:
	var fraction: float = clampf(_elapsed / maxf(0.1, seconds_per_step), 0.0, 1.0)
	return float(minute_of_day) + fraction * STEP_MINUTES

func set_interior(value: bool) -> void:
	_interior = value
	if is_instance_valid(_weather_effects):
		# Somente a apresentação muda; o clima real continua regando a fazenda.
		_weather_effects.call("set_weather", weather, value)
	if is_instance_valid(_world_light):
		_world_light.call("set_interior", value)
	_update_world_light()

func _update_world_light() -> void:
	if not is_instance_valid(_world_light):
		return
	# Interpola também entre os ticks de dez minutos, sem alterar o relógio.
	_world_light.call("update_light", get_visual_minute(), weather, season_index)


# Comandos de teste: usam o mesmo estado, sinais, HUD e snapshot da partida.
func debug_advance_minutes(amount: int) -> void:
	var steps: int = clampi(floori(float(amount) / 10.0), 0, 1440)
	_elapsed = 0.0
	for i in range(steps):
		minute_of_day += STEP_MINUTES
		if minute_of_day >= END_MINUTE:
			_next_day(true)
	_publish()

func debug_set_time(hour: int, minute: int) -> void:
	var value: int = hour * 60 + minute
	if value < START_MINUTE:
		value += 1440
	minute_of_day = clampi(value - posmod(value, STEP_MINUTES), START_MINUTE, END_MINUTE - STEP_MINUTES)
	_elapsed = 0.0
	_publish()

func debug_set_date(new_day: int, new_season: int, new_year: int) -> void:
	day = clampi(new_day, 1, DAYS_PER_SEASON)
	season_index = clampi(new_season, 0, SEASONS.size() - 1)
	year = clampi(new_year, 1, 9999)
	# Editar a data não simula dias nem mata cultivos imediatamente.
	# A próxima virada real aplica as regras da nova estação.
	var controller: Node = get_parent()
	var farm: Node = controller.get("_farm") as Node
	if is_instance_valid(farm):
		farm.set("test_day", absolute_day())
	_publish()


func debug_sleep(forced: bool) -> bool:
	if not OS.is_debug_build() or not developer_menu_enabled or not is_instance_valid(_sleep):
		return false
	return bool(_sleep.call("begin_sleep", forced))


func is_raining() -> bool:
	return weather == "Chuva" or weather == "Tempestade"

func _roll_weather() -> String:
	var roll: float = _weather_rng.randf()
	if season_index == 3:
		return "Neve" if roll < 0.35 else "Ensolarado"
	if roll < (0.12 if season_index == 1 else 0.05):
		return "Tempestade"
	if roll < (0.32 if season_index == 0 else 0.25):
		return "Chuva"
	return "Ensolarado"

func _set_weather(value: String) -> void:
	if value not in WEATHER_NAMES:
		return
	weather = value
	if is_instance_valid(_weather_effects):
		_weather_effects.call("set_weather", weather, _interior)
	if is_raining():
		var farm: Node = get_parent().get("_farm") as Node
		if is_instance_valid(farm):
			farm.call("water_all_from_rain")
	_publish()

func debug_set_weather(value: String) -> void:
	if developer_menu_enabled and OS.is_debug_build():
		_set_weather(value)


func _on_lightning_flash(amount: float) -> void:
	if is_instance_valid(_world_light):
		_world_light.call("set_lightning_flash", amount)

func debug_trigger_lightning() -> bool:
	if not developer_menu_enabled or not OS.is_debug_build() or not is_instance_valid(_weather_effects):
		return false
	return bool(_weather_effects.call("trigger_lightning"))
