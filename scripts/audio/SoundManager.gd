extends Node
## Serviço central de efeitos da partida. O TimeSystem cria uma instância por mapa.
## Os canais pertencem ao SettingsManager; não se altera o volume deles aqui.
const DYNAMIC_MUSIC = preload("res://scripts/audio/DynamicMusic.gd")
const AMBIENT = preload("res://scripts/audio/AmbientController.gd")
const FOOTSTEPS = preload("res://scripts/audio/FootstepController.gd")
const GROUP: StringName = &"world_sound_manager"
const CATALOG = {
	"animal_chicken": {"label": "Galinha", "category": "Animais", "bus": "SFX", "paths": ["res://assets/audio/animals/animal_chicken_01.wav", "res://assets/audio/animals/animal_chicken_02.wav"], "volume_db": -18.0, "pitch_range": 0.05, "volume_range": 1.0},
	"animal_chick": {"label": "Pintinho", "category": "Animais", "bus": "SFX", "paths": ["res://assets/audio/animals/animal_chick_01.wav", "res://assets/audio/animals/animal_chick_02.wav"], "volume_db": -21.0, "pitch_range": 0.05, "volume_range": 1.0},
	"animal_cow": {"label": "Vaca", "category": "Animais", "bus": "SFX", "paths": ["res://assets/audio/animals/animal_cow_01.wav", "res://assets/audio/animals/animal_cow_02.wav"], "volume_db": -19.0, "pitch_range": 0.05, "volume_range": 1.0},
	"animal_calf": {"label": "Bezerro", "category": "Animais", "bus": "SFX", "paths": ["res://assets/audio/animals/animal_calf_01.wav", "res://assets/audio/animals/animal_calf_02.wav"], "volume_db": -20.0, "pitch_range": 0.05, "volume_range": 1.0},
	"animal_dog": {"label": "Cachorro", "category": "Animais", "bus": "SFX", "paths": ["res://assets/audio/animals/animal_dog_01.wav", "res://assets/audio/animals/animal_dog_02.wav"], "volume_db": -19.0, "pitch_range": 0.05, "volume_range": 1.0},
	"animal_horse": {"label": "Cavalo", "category": "Animais", "bus": "SFX", "paths": ["res://assets/audio/animals/animal_horse_01.wav", "res://assets/audio/animals/animal_horse_02.wav"], "volume_db": -20.0, "pitch_range": 0.05, "volume_range": 1.0},
	"animal_hoof": {"label": "Cascos da montaria", "category": "Animais", "bus": "SFX", "paths": ["res://assets/audio/animals/animal_hoof_01.wav", "res://assets/audio/animals/animal_hoof_02.wav"], "volume_db": -19.0, "pitch_range": 0.05, "volume_range": 1.0},
	"animal_pet": {"label": "Carinho", "category": "Animais", "bus": "SFX", "paths": ["res://assets/audio/animals/animal_pet_01.wav", "res://assets/audio/animals/animal_pet_02.wav"], "volume_db": -20.0, "pitch_range": 0.05, "volume_range": 1.0},
	"animal_feed": {"label": "Alimentar", "category": "Animais", "bus": "SFX", "paths": ["res://assets/audio/animals/animal_feed_01.wav", "res://assets/audio/animals/animal_feed_02.wav"], "volume_db": -19.0, "pitch_range": 0.05, "volume_range": 1.0},
	"animal_water": {"label": "Abastecer água", "category": "Animais", "bus": "SFX", "paths": ["res://assets/audio/animals/animal_water_01.wav", "res://assets/audio/animals/animal_water_02.wav"], "volume_db": -20.0, "pitch_range": 0.05, "volume_range": 1.0},
	"animal_collect": {"label": "Coleta de produto", "category": "Animais", "bus": "SFX", "paths": ["res://assets/audio/animals/animal_collect_01.wav", "res://assets/audio/animals/animal_collect_02.wav"], "volume_db": -18.0, "pitch_range": 0.05, "volume_range": 1.0},
	"animal_mount": {"label": "Montar e desmontar", "category": "Animais", "bus": "SFX", "paths": ["res://assets/audio/animals/animal_mount_01.wav", "res://assets/audio/animals/animal_mount_02.wav"], "volume_db": -21.0, "pitch_range": 0.05, "volume_range": 1.0},
	"fishing_charge": {"label": "Carregamento da vara", "category": "Pesca", "bus": "SFX", "paths": ["res://assets/audio/fishing/charge.wav"], "volume_db": -20.0, "pitch_range": 0.0, "volume_range": 0.0},
	"ambient_wind": {"label": "Vento suave", "category": "Ambiente", "bus": "Ambience", "paths": ["res://assets/audio/ambient/wind_01.wav", "res://assets/audio/ambient/wind_02.wav", "res://assets/audio/ambient/wind_03.wav"], "volume_db": -25, "pitch_range": 0.04, "volume_range": 1.5},
	"ambient_birds": {"label": "Pássaros naturais", "category": "Ambiente", "bus": "Ambience", "paths": ["res://assets/audio/ambient/birds_nature.mp3"], "volume_db": -18, "pitch_range": 0.0, "volume_range": 0.0},
	"ambient_cicadas": {"label": "Cigarras", "category": "Ambiente", "bus": "Ambience", "paths": ["res://assets/audio/ambient/cicadas_01.wav", "res://assets/audio/ambient/cicadas_02.wav", "res://assets/audio/ambient/cicadas_03.wav"], "volume_db": -24, "pitch_range": 0.04, "volume_range": 1.5},
	"ambient_crickets": {"label": "Grilos naturais", "category": "Ambiente", "bus": "Ambience", "paths": ["res://assets/audio/ambient/crickets_nature.mp3"], "volume_db": -6, "pitch_range": 0.0, "volume_range": 0.0},
	"ambient_winter_wind": {"label": "Vento de inverno", "category": "Ambiente", "bus": "Ambience", "paths": ["res://assets/audio/ambient/winter_wind_01.wav", "res://assets/audio/ambient/winter_wind_02.wav", "res://assets/audio/ambient/winter_wind_03.wav"], "volume_db": -25, "pitch_range": 0.04, "volume_range": 1.5},
	"ui_click": {"label": "Clique de interface", "category": "Interface", "bus": "UI", "paths": ["res://assets/audio/click.wav"], "volume_db": 0.0, "pitch_range": 0.0, "volume_range": 0.0},
	"rain": {"label": "Chuva", "category": "Clima", "bus": "SFX", "paths": ["res://assets/audio/weather/rain_loop.wav"], "volume_db": -21.0, "pitch_range": 0.0, "volume_range": 0.0},
	"thunder": {"label": "Trovão", "category": "Clima", "bus": "SFX", "paths": ["res://assets/audio/weather/thunder_01.wav", "res://assets/audio/weather/thunder_02.wav", "res://assets/audio/weather/thunder_03.wav"], "volume_db": -13.0, "pitch_range": 0.04, "volume_range": 1.0},
	"tool_swing": {"label": "Golpe no ar", "category": "Ferramentas", "bus": "SFX", "paths": ["res://assets/audio/tools/tool_swing_01.wav", "res://assets/audio/tools/tool_swing_02.wav", "res://assets/audio/tools/tool_swing_03.wav"], "volume_db": -16.0, "pitch_range": 0.08, "volume_range": 1.4},
	"tool_axe": {"label": "Machado — madeira", "category": "Ferramentas", "bus": "SFX", "paths": ["res://assets/audio/tools/tool_axe_01.wav", "res://assets/audio/tools/tool_axe_02.wav", "res://assets/audio/tools/tool_axe_03.wav", "res://assets/audio/tools/tool_axe_04.wav"], "volume_db": -9.0, "pitch_range": 0.06, "volume_range": 1.5},
	"tool_pickaxe": {"label": "Picareta — pedra", "category": "Ferramentas", "bus": "SFX", "paths": ["res://assets/audio/tools/tool_pickaxe_01.wav", "res://assets/audio/tools/tool_pickaxe_02.wav", "res://assets/audio/tools/tool_pickaxe_03.wav", "res://assets/audio/tools/tool_pickaxe_04.wav"], "volume_db": -4.0, "pitch_range": 0.07, "volume_range": 0.8},
	"tool_hoe": {"label": "Enxada — terra", "category": "Ferramentas", "bus": "SFX", "paths": ["res://assets/audio/tools/tool_hoe_01.wav", "res://assets/audio/tools/tool_hoe_02.wav", "res://assets/audio/tools/tool_hoe_03.wav"], "volume_db": -11.0, "pitch_range": 0.07, "volume_range": 1.3},
	"tool_water": {"label": "Regador — irrigação", "category": "Ferramentas", "bus": "SFX", "paths": ["res://assets/audio/tools/tool_water_01.wav", "res://assets/audio/tools/tool_water_02.wav", "res://assets/audio/tools/tool_water_03.wav"], "volume_db": -15.0, "pitch_range": 0.04, "volume_range": 1.2},
	"tool_scythe": {"label": "Foice — vegetação", "category": "Ferramentas", "bus": "SFX", "paths": ["res://assets/audio/tools/tool_scythe_01.wav", "res://assets/audio/tools/tool_scythe_02.wav", "res://assets/audio/tools/tool_scythe_03.wav"], "volume_db": -13.0, "pitch_range": 0.08, "volume_range": 1.5},
	"tool_sword": {"label": "Espada — corte no ar", "category": "Ferramentas", "bus": "SFX", "paths": ["res://assets/audio/tools/tool_sword_01.wav", "res://assets/audio/tools/tool_sword_02.wav", "res://assets/audio/tools/tool_sword_03.wav"], "volume_db": -12.0, "pitch_range": 0.07, "volume_range": 1.4},
	"tool_charge": {"label": "Carregamento — avanço de nível", "category": "Ferramentas", "bus": "SFX", "paths": ["res://assets/audio/tools/tool_charge_01.wav", "res://assets/audio/tools/tool_charge_02.wav", "res://assets/audio/tools/tool_charge_03.wav"], "volume_db": -19.0, "pitch_range": 0.04, "volume_range": 0.8},
	"tool_refill": {"label": "Regador — reabastecer", "category": "Ferramentas", "bus": "SFX", "paths": ["res://assets/audio/tools/tool_refill_01.wav", "res://assets/audio/tools/tool_refill_02.wav", "res://assets/audio/tools/tool_refill_03.wav"], "volume_db": -13.0, "pitch_range": 0.04, "volume_range": 1.2},
	"tree_crack": {"label": "Árvore — madeira cedendo", "category": "Recursos naturais", "bus": "SFX", "paths": ["res://assets/audio/resources/tree_crack_01.wav", "res://assets/audio/resources/tree_crack_02.wav", "res://assets/audio/resources/tree_crack_03.wav"], "volume_db": -12, "pitch_range": 0.06, "volume_range": 1.2},
	"tree_land": {"label": "Árvore — queda", "category": "Recursos naturais", "bus": "SFX", "paths": ["res://assets/audio/resources/tree_land_01.wav", "res://assets/audio/resources/tree_land_02.wav", "res://assets/audio/resources/tree_land_03.wav"], "volume_db": -10, "pitch_range": 0.06, "volume_range": 1.2},
	"stump_break": {"label": "Toco — quebra", "category": "Recursos naturais", "bus": "SFX", "paths": ["res://assets/audio/resources/stump_break_01.wav", "res://assets/audio/resources/stump_break_02.wav", "res://assets/audio/resources/stump_break_03.wav"], "volume_db": -11, "pitch_range": 0.06, "volume_range": 1.2},
	"ore_break": {"label": "Minério — fragmentação", "category": "Recursos naturais", "bus": "SFX", "paths": ["res://assets/audio/resources/ore_break_01.wav", "res://assets/audio/resources/ore_break_02.wav", "res://assets/audio/resources/ore_break_03.wav", "res://assets/audio/resources/ore_break_04.wav"], "volume_db": -11, "pitch_range": 0.06, "volume_range": 1.2},
	"bush_break": {"label": "Arbusto — galhos e folhas", "category": "Recursos naturais", "bus": "SFX", "paths": ["res://assets/audio/resources/bush_break_01.wav", "res://assets/audio/resources/bush_break_02.wav", "res://assets/audio/resources/bush_break_03.wav"], "volume_db": -14, "pitch_range": 0.06, "volume_range": 1.2},
	"grass_cut": {"label": "Grama — corte", "category": "Recursos naturais", "bus": "SFX", "paths": ["res://assets/audio/resources/grass_cut_01.wav", "res://assets/audio/resources/grass_cut_02.wav", "res://assets/audio/resources/grass_cut_03.wav"], "volume_db": -19, "pitch_range": 0.06, "volume_range": 1.2},
	"palm_shake": {"label": "Coqueiro — folhas balançando", "category": "Recursos naturais", "bus": "SFX", "paths": ["res://assets/audio/resources/palm_shake_01.wav", "res://assets/audio/resources/palm_shake_02.wav", "res://assets/audio/resources/palm_shake_03.wav"], "volume_db": -16, "pitch_range": 0.06, "volume_range": 1.2},
	"coconut_fall": {"label": "Coco — queda", "category": "Recursos naturais", "bus": "SFX", "paths": ["res://assets/audio/resources/coconut_fall_01.wav", "res://assets/audio/resources/coconut_fall_02.wav", "res://assets/audio/resources/coconut_fall_03.wav"], "volume_db": -16, "pitch_range": 0.06, "volume_range": 1.2},
	"crop_plant": {"label": "Plantio — semente", "category": "Agricultura e coleta", "bus": "SFX", "paths": ["res://assets/audio/farming/crop_plant_01.wav", "res://assets/audio/farming/crop_plant_02.wav", "res://assets/audio/farming/crop_plant_03.wav"], "volume_db": -14.0, "pitch_range": 0.05, "volume_range": 1.0},
	"crop_harvest": {"label": "Colheita — planta", "category": "Agricultura e coleta", "bus": "SFX", "paths": ["res://assets/audio/farming/crop_harvest_01.wav", "res://assets/audio/farming/crop_harvest_02.wav", "res://assets/audio/farming/crop_harvest_03.wav", "res://assets/audio/farming/crop_harvest_04.wav"], "volume_db": -13.0, "pitch_range": 0.05, "volume_range": 1.0},
	"crop_dead": {"label": "Planta seca — remoção", "category": "Agricultura e coleta", "bus": "SFX", "paths": ["res://assets/audio/farming/crop_dead_01.wav", "res://assets/audio/farming/crop_dead_02.wav", "res://assets/audio/farming/crop_dead_03.wav"], "volume_db": -17.0, "pitch_range": 0.05, "volume_range": 1.0},
	"tree_plant": {"label": "Plantio — muda de árvore", "category": "Agricultura e coleta", "bus": "SFX", "paths": ["res://assets/audio/farming/tree_plant_01.wav", "res://assets/audio/farming/tree_plant_02.wav", "res://assets/audio/farming/tree_plant_03.wav"], "volume_db": -14.0, "pitch_range": 0.05, "volume_range": 1.0},
	"item_collect": {"label": "Coleta de item", "category": "Agricultura e coleta", "bus": "SFX", "paths": ["res://assets/audio/farming/item_collect_01.wav", "res://assets/audio/farming/item_collect_02.wav", "res://assets/audio/farming/item_collect_03.wav", "res://assets/audio/farming/item_collect_04.wav"], "volume_db": -17.0, "pitch_range": 0.05, "volume_range": 1.0},
	"step_grass": {"label": "Passos — Grama", "category": "Passos", "bus": "SFX", "paths": ["res://assets/audio/footsteps/grass/step_grass_01.wav", "res://assets/audio/footsteps/grass/step_grass_02.wav", "res://assets/audio/footsteps/grass/step_grass_03.wav", "res://assets/audio/footsteps/grass/step_grass_04.wav"], "volume_db": -19.0, "pitch_range": 0.08, "volume_range": 1.5},
	"step_dirt": {"label": "Passos — Terra", "category": "Passos", "bus": "SFX", "paths": ["res://assets/audio/footsteps/dirt/step_dirt_01.wav", "res://assets/audio/footsteps/dirt/step_dirt_02.wav", "res://assets/audio/footsteps/dirt/step_dirt_03.wav", "res://assets/audio/footsteps/dirt/step_dirt_04.wav"], "volume_db": -18.0, "pitch_range": 0.08, "volume_range": 1.5},
	"step_sand": {"label": "Passos — Areia", "category": "Passos", "bus": "SFX", "paths": ["res://assets/audio/footsteps/sand/step_sand_01.wav", "res://assets/audio/footsteps/sand/step_sand_02.wav", "res://assets/audio/footsteps/sand/step_sand_03.wav", "res://assets/audio/footsteps/sand/step_sand_04.wav"], "volume_db": -19.0, "pitch_range": 0.08, "volume_range": 1.5},
	"step_stone": {"label": "Passos — Pedra", "category": "Passos", "bus": "SFX", "paths": ["res://assets/audio/footsteps/stone/step_stone_01.wav", "res://assets/audio/footsteps/stone/step_stone_02.wav", "res://assets/audio/footsteps/stone/step_stone_03.wav", "res://assets/audio/footsteps/stone/step_stone_04.wav"], "volume_db": -20.0, "pitch_range": 0.08, "volume_range": 1.5},
	"step_wood": {"label": "Passos — Madeira", "category": "Passos", "bus": "SFX", "paths": ["res://assets/audio/footsteps/wood/step_wood_01.wav", "res://assets/audio/footsteps/wood/step_wood_02.wav", "res://assets/audio/footsteps/wood/step_wood_03.wav", "res://assets/audio/footsteps/wood/step_wood_04.wav"], "volume_db": -19.0, "pitch_range": 0.08, "volume_range": 1.5},
	"step_snow": {"label": "Passos — Neve", "category": "Passos", "bus": "SFX", "paths": ["res://assets/audio/footsteps/snow/step_snow_01.wav", "res://assets/audio/footsteps/snow/step_snow_02.wav", "res://assets/audio/footsteps/snow/step_snow_03.wav", "res://assets/audio/footsteps/snow/step_snow_04.wav"], "volume_db": -19.0, "pitch_range": 0.08, "volume_range": 1.5},
	"step_tilled": {"label": "Passos — Solo arado", "category": "Passos", "bus": "SFX", "paths": ["res://assets/audio/footsteps/tilled/step_tilled_01.wav", "res://assets/audio/footsteps/tilled/step_tilled_02.wav", "res://assets/audio/footsteps/tilled/step_tilled_03.wav", "res://assets/audio/footsteps/tilled/step_tilled_04.wav"], "volume_db": -19.0, "pitch_range": 0.08, "volume_range": 1.5},
	"step_wet": {"label": "Passos — Solo molhado", "category": "Passos", "bus": "SFX", "paths": ["res://assets/audio/footsteps/wet/step_wet_01.wav", "res://assets/audio/footsteps/wet/step_wet_02.wav", "res://assets/audio/footsteps/wet/step_wet_03.wav", "res://assets/audio/footsteps/wet/step_wet_04.wav"], "volume_db": -20.0, "pitch_range": 0.08, "volume_range": 1.5},
	"ui_open": {"label": "Abrir inventário", "category": "Interface", "bus": "UI", "paths": ["res://assets/audio/interface/ui_open_01.wav", "res://assets/audio/interface/ui_open_02.wav"], "volume_db": -17.0, "pitch_range": 0.035, "volume_range": 0.8},
	"ui_close": {"label": "Fechar inventário", "category": "Interface", "bus": "UI", "paths": ["res://assets/audio/interface/ui_close_01.wav", "res://assets/audio/interface/ui_close_02.wav"], "volume_db": -17.0, "pitch_range": 0.035, "volume_range": 0.8},
	"ui_slot": {"label": "Selecionar slot", "category": "Interface", "bus": "UI", "paths": ["res://assets/audio/interface/ui_slot_01.wav", "res://assets/audio/interface/ui_slot_02.wav", "res://assets/audio/interface/ui_slot_03.wav"], "volume_db": -17.0, "pitch_range": 0.035, "volume_range": 0.8},
	"ui_move": {"label": "Mover item", "category": "Interface", "bus": "UI", "paths": ["res://assets/audio/interface/ui_move_01.wav", "res://assets/audio/interface/ui_move_02.wav", "res://assets/audio/interface/ui_move_03.wav"], "volume_db": -17.0, "pitch_range": 0.035, "volume_range": 0.8},
	"ui_pick": {"label": "Pegar item no inventário", "category": "Interface", "bus": "UI", "paths": ["res://assets/audio/interface/ui_pick_01.wav", "res://assets/audio/interface/ui_pick_02.wav"], "volume_db": -17.0, "pitch_range": 0.035, "volume_range": 0.8},
	"ui_confirm": {"label": "Confirmar", "category": "Interface", "bus": "UI", "paths": ["res://assets/audio/interface/ui_confirm_01.wav", "res://assets/audio/interface/ui_confirm_02.wav"], "volume_db": -17.0, "pitch_range": 0.035, "volume_range": 0.8},
	"ui_cancel": {"label": "Cancelar", "category": "Interface", "bus": "UI", "paths": ["res://assets/audio/interface/ui_cancel_01.wav", "res://assets/audio/interface/ui_cancel_02.wav"], "volume_db": -17.0, "pitch_range": 0.035, "volume_range": 0.8},
	"ui_invalid": {"label": "Ação inválida", "category": "Interface", "bus": "UI", "paths": ["res://assets/audio/interface/ui_invalid_01.wav", "res://assets/audio/interface/ui_invalid_02.wav"], "volume_db": -17.0, "pitch_range": 0.035, "volume_range": 0.8},
	"ui_coin": {"label": "Receber ouro", "category": "Interface", "bus": "SFX", "paths": ["res://assets/audio/interface/ui_coin_01.wav", "res://assets/audio/interface/ui_coin_02.wav", "res://assets/audio/interface/ui_coin_03.wav"], "volume_db": -14.0, "pitch_range": 0.035, "volume_range": 0.8},
	"ui_level": {"label": "Subir de nível", "category": "Interface", "bus": "SFX", "paths": ["res://assets/audio/interface/ui_level_01.wav", "res://assets/audio/interface/ui_level_02.wav"], "volume_db": -14.0, "pitch_range": 0.035, "volume_range": 0.8}
}
const BUSES: Array[String] = ["SFX", "Ambience", "UI", "Music"]
@export_range(1, 64, 1) var max_voices: int = 16
var _catalog: Dictionary = {}
var _cache: Dictionary = {}
var _voices: Array[AudioStreamPlayer] = []
@export_range(32.0, 2048.0, 1.0) var positional_range: float = 320.0
@export_range(0.1, 4.0, 0.1) var positional_attenuation: float = 1.0
var _spatial_voices: Array[AudioStreamPlayer2D] = []
var _listener: AudioListener2D
var _preview: AudioStreamPlayer
var _rng := RandomNumberGenerator.new()
var _last_gold: int = 0
var _stats_world: String = ""
var _last_level_sound: int = -1000

func _ready() -> void:
	add_to_group(GROUP)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_catalog = CATALOG.duplicate(true)
	_rng.randomize()
	_preview = AudioStreamPlayer.new()
	_preview.name = "DebugPreview"
	_preview.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_preview)
	# Listener at the player's feet, independent of camera smoothing.
	var ancestor: Node = get_parent()
	while is_instance_valid(ancestor):
		if ancestor is CharacterBody2D:
			_listener = AudioListener2D.new()
			_listener.name = "WorldSoundListener"
			ancestor.call_deferred("add_child", _listener)
			_listener.position = Vector2(0, 24.76)
			_listener.call_deferred("make_current")
			break
		ancestor = ancestor.get_parent()
	var footsteps: Node = FOOTSTEPS.new()
	footsteps.name = "FootstepController"
	add_child(footsteps)
	var ambient: Node = AMBIENT.new()
	ambient.name = "AmbientController"
	add_child(ambient)
	var music: Node = DYNAMIC_MUSIC.new()
	music.name = "DynamicMusic"
	add_child(music)
	var pm := get_node_or_null("/root/PlayerManager")
	if pm != null:
		_last_gold = int(pm.snapshot().get("gold", 0))
		_stats_world = str(Saves.current.get("id", ""))
		pm.stats_changed.connect(_on_stats_audio)
		pm.level_up.connect(_on_level_audio)

## Cadastro de efeitos futuros; paths são recursos importados (WAV/OGG/MP3).
## Não modifica os volumes configurados pelo usuário.
func register_sound(id: String, paths: Array, bus: String = "SFX", category: String = "Outros", label: String = "", volume_db: float = -8.0, pitch_range: float = 0.06, volume_range: float = 1.5) -> bool:
	if id.is_empty() or paths.is_empty() or not BUSES.has(bus):
		return false
	var valid_paths: Array[String] = []
	for value in paths:
		if not value is String or not ResourceLoader.exists(str(value), "AudioStream"):
			return false
		valid_paths.append(str(value))
	_catalog[id] = {"paths": valid_paths, "bus": bus, "category": category, "label": id if label.is_empty() else label, "volume_db": clampf(volume_db, -80.0, 0.0), "pitch_range": clampf(pitch_range, 0.0, 0.5), "volume_range": clampf(volume_range, 0.0, 12.0)}
	return true

func catalog() -> Dictionary:
	return _catalog.duplicate(true)

func _stream(path: String) -> AudioStream:
	if _cache.has(path):
		return _cache[path] as AudioStream
	if not ResourceLoader.exists(path, "AudioStream"):
		return null
	var audio := ResourceLoader.load(path, "AudioStream") as AudioStream
	if audio != null:
		_cache[path] = audio
	return audio

func _prepare(player, id: String, variant: int, variation: bool) -> bool:
	if not _catalog.has(id):
		return false
	var entry: Dictionary = _catalog[id]
	var paths: Array = entry.get("paths", [])
	if paths.is_empty() or variant >= paths.size() or variant < -1:
		return false
	var bus: String = str(entry.get("bus", "SFX"))
	# Nunca cair no Master silenciosamente: isso ignoraria o controle da categoria.
	if AudioServer.get_bus_index(bus) < 0:
		return false
	var index: int = _rng.randi_range(0, paths.size() - 1) if variant == -1 else variant
	var audio: AudioStream = _stream(str(paths[index]))
	if audio == null:
		return false
	player.stream = audio
	player.bus = StringName(bus)
	var pitch_range: float = float(entry.get("pitch_range", 0.0)) if variation else 0.0
	var volume_range: float = float(entry.get("volume_range", 0.0)) if variation else 0.0
	player.pitch_scale = 1.0 + _rng.randf_range(-pitch_range, pitch_range)
	player.volume_db = clampf(float(entry.get("volume_db", -8.0)) + _rng.randf_range(-volume_range, volume_range), -80.0, 0.0)
	return true

## Efeito curto; retorna false se ID ausente, áudio inválido, pausado ou pool cheio.
## variant=-1 escolhe uma gravação aleatória. Não usar para loops ambientais contínuos.
func play_sfx(id: String, variant: int = -1) -> bool:
	if get_tree().paused:
		return false
	var active: int = active_voice_count()
	if active >= max_voices:
		return false
	var voice: AudioStreamPlayer = null
	for player in _voices:
		if not player.playing:
			voice = player
			break
	if voice == null:
		voice = AudioStreamPlayer.new()
		voice.process_mode = Node.PROCESS_MODE_PAUSABLE
		voice.name = "Voice%d" % _voices.size()
		add_child(voice)
		_voices.append(voice)
	if not _prepare(voice, id, variant, true):
		return false
	voice.play()
	return true

## World-space one-shot. The source can be destroyed while the sound plays.
func play_at(id: String, world_position: Vector2, variant: int = -1) -> bool:
	if get_tree().paused or active_voice_count() >= max_voices:
		return false
	if is_instance_valid(_listener) and _listener.is_inside_tree():
		if _listener.global_position.distance_to(world_position) >= positional_range:
			return false
	var voice: AudioStreamPlayer2D = null
	for player in _spatial_voices:
		if not player.playing:
			voice = player
			break
	if voice == null:
		voice = AudioStreamPlayer2D.new()
		voice.name = "SpatialVoice%d" % _spatial_voices.size()
		voice.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(voice)
		voice.top_level = true
		_spatial_voices.append(voice)
	if not _prepare(voice, id, variant, true):
		return false
	voice.max_distance = positional_range
	voice.attenuation = positional_attenuation
	voice.global_position = world_position
	voice.play()
	return true

func _exit_tree() -> void:
	if is_instance_valid(_listener) and not _listener.is_queued_for_deletion():
		_listener.queue_free()

func active_voice_count() -> int:
	var count: int = 0
	for voice in _voices:
		if voice.playing:
			count += 1
	for voice in _spatial_voices:
		if voice.playing:
			count += 1
	return count

## Canal de teste separado: funciona com o F9 pausado, apenas builds debug.
func preview_sound(id: String, variant: int = -1, variation: bool = false) -> bool:
	if not OS.is_debug_build() or not is_instance_valid(_preview):
		return false
	_preview.stop()
	if not _prepare(_preview, id, variant, variation):
		return false
	_preview.play()
	return true

func stop_preview() -> void:
	if is_instance_valid(_preview):
		_preview.stop()

func stop_all() -> void:
	stop_preview()
	for voice in _voices:
		voice.stop()
	for voice in _spatial_voices:
		voice.stop()

func _on_stats_audio() -> void:
	var pm := get_node_or_null("/root/PlayerManager")
	if pm == null: return
	var gold: int = int(pm.snapshot().get("gold", 0))
	var world_id: String = str(Saves.current.get("id", ""))
	if world_id == _stats_world and gold > _last_gold:
		play_sfx("ui_coin")
	_last_gold = gold
	_stats_world = world_id

func _on_level_audio(_new_level: int) -> void:
	var now: int = Time.get_ticks_msec()
	if now - _last_level_sound < 250: return
	_last_level_sound = now
	play_sfx("ui_level")
