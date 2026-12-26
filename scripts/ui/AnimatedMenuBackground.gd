extends Control
## One independent background scene per game launch. No timed weather changes.
const NATIVE := Vector2i(836, 470)
const WEATHER_SCENES := [
	preload("res://scenes/menus/backgrounds/MenuDay.tscn"),
	preload("res://scenes/menus/backgrounds/MenuRain.tscn"),
	preload("res://scenes/menus/backgrounds/MenuSnow.tscn"),
	preload("res://scenes/menus/backgrounds/MenuStorm.tscn")
]
const SESSION_KEY := &"farm_menu_weather_session_v11"
const HISTORY_PATH := "user://menu_weather.cfg"
@export_enum("Automático", "Dia", "Chuva", "Neve", "Tempestade") var weather_mode: int = 0
var current_index: int = 0
var current_view: TextureRect

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	current_index = _choose_weather() if weather_mode == 0 else clampi(weather_mode - 1, 0, 3)
	var viewport := SubViewport.new()
	viewport.size = NATIVE
	viewport.disable_3d = true
	viewport.transparent_bg = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	var scene: Node = WEATHER_SCENES[current_index].instantiate()
	viewport.add_child(scene)
	current_view = TextureRect.new()
	current_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	current_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	current_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	current_view.stretch_mode = TextureRect.STRETCH_SCALE
	current_view.texture = viewport.get_texture()
	add_child(current_view)
	resized.connect(_fit_view)
	_fit_view()

func _choose_weather() -> int:
	# Engine metadata lasts for this execution only, including scene changes.
	if Engine.has_meta(SESSION_KEY):
		return clampi(int(Engine.get_meta(SESSION_KEY)), 0, 3)
	var config := ConfigFile.new()
	var bag: Array[int] = []
	var last := -1
	if config.load(HISTORY_PATH) == OK:
		last = int(config.get_value("rotation", "last", -1))
		var stored: Variant = config.get_value("rotation", "remaining", [])
		if stored is Array:
			for value in stored:
				if value is int and value >= 0 and value < WEATHER_SCENES.size() and value != last and not bag.has(value):
					bag.append(value)
	if bag.is_empty():
		bag = [0, 1, 2, 3]
		bag.shuffle()
		# At a cycle boundary, don't repeat the previous launch either.
		if bag[0] == last:
			var swap_index := randi_range(1, bag.size() - 1)
			var first: int = bag[0]
			bag[0] = bag[swap_index]
			bag[swap_index] = first
	var chosen: int = bag.pop_front()
	Engine.set_meta(SESSION_KEY, chosen)
	config.set_value("rotation", "last", chosen)
	config.set_value("rotation", "remaining", bag)
	var result := config.save(HISTORY_PATH)
	if result != OK:
		push_warning("Não foi possível salvar a rotação do clima do menu: %s" % error_string(result))
	return chosen

func _fit_view() -> void:
	if not is_instance_valid(current_view) or size.x <= 0 or size.y <= 0:
		return
	var source_size := Vector2(NATIVE)
	var factor := maxf(size.x / source_size.x, size.y / source_size.y)
	var dims := (source_size * factor).ceil()
	current_view.size = dims
	current_view.position = ((size - dims) * 0.5).floor()
