extends Node
## Sincroniza os passos sonoros com os frames da caminhada e exige deslocamento real.
## Não altera movimento, animações ou colisões.
## Distância de fallback para sprites sem ciclo de caminhada válido.
@export_range(4.0, 80.0, 1.0) var step_distance: float = 23.0
@export var foot_offset: Vector2 = Vector2(0, 24.76)
@export var default_surface: String = "grass"
@export var enabled: bool = true
# Ambientação V1.2: controles independentes do áudio.
@export var dust_enabled: bool = true
@export_range(0.0, 2.0, 0.05) var dust_intensity: float = 1.0
@export_range(8.0, 48.0, 1.0) var dust_step_distance: float = 23.0
const DUST = preload("res://scripts/world/FootstepDust.gd")
const SURFACES = ["grass", "dirt", "sand", "stone", "wood", "snow", "tilled", "wet"]
const ALIASES = {"grama":"grass", "terra":"dirt", "areia":"sand", "pedra":"stone", "madeira":"wood", "neve":"snow", "arado":"tilled", "molhado":"wet"}
var _player: CharacterBody2D
var _world: Node
var _last_position: Vector2
var _distance: float = 0.0
var _was_moving: bool = false
var _last_walk_animation: StringName = &""
var _last_walk_frame: int = -1
var _step_cooldown: float = 0.0
var _hoof_distance: float = 0.0
const HOOF_SPACING := 25.0
var _last_variant: Dictionary = {}
var _dust: DUST
var _dust_distance: float = 0.0
var _dust_was_moving: bool = false
var _dust_side: float = 1.0
var _time_system: Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	# SoundManager -> TimeSystem -> ToolController -> Player.
	var ancestor: Node = get_parent()
	while is_instance_valid(ancestor):
		if ancestor is CharacterBody2D:
			_player = ancestor as CharacterBody2D
			break
		ancestor = ancestor.get_parent()
	if not is_instance_valid(_player):
		set_physics_process(false)
		return
	_world = _player.get_parent()
	_last_position = _player.global_position
	_time_system = get_tree().get_first_node_in_group("world_time_system")
	_dust = DUST.new()
	_dust.name = "FootstepDust"
	add_child(_dust)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(_player):
		return
	_step_cooldown = maxf(0.0, _step_cooldown - delta)
	var position_now: Vector2 = _player.global_position
	var displacement: Vector2 = position_now - _last_position
	var traveled: float = displacement.length()
	_last_position = position_now
	var ui: Node = get_tree().get_first_node_in_group("player_inventory_ui")
	var tool: Node = _player.get_node_or_null("ToolController")
	var sprite: AnimatedSprite2D = _player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	var blocked: bool = get_tree().paused
	if is_instance_valid(ui):
		blocked = blocked or bool(ui.get("inventory_visible")) or bool(ui.get("dragging"))
	if is_instance_valid(tool) and tool.has_method("is_busy"):
		blocked = blocked or bool(tool.call("is_busy"))
	var mounted := _player.is_in_group("mounted_player")
	if is_instance_valid(sprite) and not mounted:
		blocked = blocked or not str(sprite.animation).begins_with("walk_")
	# Evita sons por teleporte, retorno da cama e movimento contra uma parede.
	if blocked or traveled < 0.01 or traveled > maxf(12.0, _player.velocity.length() * delta * 3.0):
		_reset_sound_phase()
		_hoof_distance = 0.0
		_dust_distance = 0.0
		_dust_was_moving = false
		return
	_update_dust_step(displacement, traveled, delta)
	if not enabled:
		_hoof_distance = 0.0
		_reset_sound_phase()
		return
	if mounted:
		_reset_sound_phase()
		_hoof_distance += traveled
		if _hoof_distance >= HOOF_SPACING:
			_hoof_distance = fmod(_hoof_distance, HOOF_SPACING)
			get_parent().call("play_sfx", "animal_hoof")
		return
	_hoof_distance = 0.0
	_update_step_sound(sprite, traveled)

func _reset_sound_phase() -> void:
	_distance = 0.0
	_was_moving = false
	_last_walk_animation = &""
	_last_walk_frame = -1

func _update_step_sound(sprite: AnimatedSprite2D, traveled: float) -> void:
	# O ciclo atual tem quatro frames a 10 FPS. Dois contatos por volta.
	# A fase vem do sprite, portanto acompanha qualquer mudança de FPS da animação.
	if is_instance_valid(sprite) and sprite.sprite_frames != null:
		var animation: StringName = sprite.animation
		var frames: SpriteFrames = sprite.sprite_frames
		if frames.has_animation(animation) and frames.get_frame_count(animation) >= 2:
			var frame_count: int = frames.get_frame_count(animation)
			var frame: int = sprite.frame
			var starting: bool = not _was_moving
			var same_animation: bool = animation == _last_walk_animation
			var entered_frame: bool = starting or (same_animation and frame != _last_walk_frame)
			_last_walk_animation = animation
			_last_walk_frame = frame
			_was_moving = true
			_distance = 0.0
			# Não dispara um som extra só por trocar de direção.
			if entered_frame and _is_contact_frame(animation, frame, frame_count):
				_play_step()
			return
	# Fallback para personagens sem um ciclo de caminhada utilizável.
	if not _was_moving:
		_distance = step_distance * 0.55
	_was_moving = true
	_distance += traveled
	if _distance >= step_distance:
		_distance = fmod(_distance, step_distance)
		_play_step()

func _is_contact_frame(animation: StringName, frame: int, frame_count: int) -> bool:
	if frame_count == 4:
		# Fase dos pés observada no SpriteFrames atual, por direção.
		return frame % 2 == (0 if animation == &"walk_left" else 1)
	return frame == 0 or frame == floori(float(frame_count) * 0.5)

func _play_step() -> void:
	# Evita contatos duplos em paradas/reinícios rápidos.
	if _step_cooldown > 0.0:
		return
	_step_cooldown = 0.08
	var surface: String = _surface_at(_player.to_global(foot_offset))
	var variant: int = randi_range(0, 3)
	if variant == int(_last_variant.get(surface, -1)):
		variant = (variant + randi_range(1, 3)) % 4
	_last_variant[surface] = variant
	get_parent().call("play_sfx", "step_" + surface, variant)

func _update_dust_step(displacement: Vector2, traveled: float, delta: float) -> void:
	if not dust_enabled or dust_intensity <= 0.0 or not is_instance_valid(_dust):
		_dust_distance = 0.0
		_dust_was_moving = false
		return
	var spacing: float = maxf(8.0, dust_step_distance)
	if not _dust_was_moving: _dust_distance = spacing * 0.55
	_dust_was_moving = true
	_dust_distance += traveled
	if _dust_distance < spacing: return
	_dust_distance = fmod(_dust_distance, spacing)
	var point: Vector2 = _player.to_global(foot_offset)
	var surface: String = _surface_at(point)
	if DUST.particle_surface(surface, "Ensolarado").is_empty(): return
	if not is_instance_valid(_world): return
	if _tile_present(_world.get_node_or_null("Water"), point): return
	# Evita poeira sobre construções/pisos que ainda não têm marcação sonora.
	if _tile_present(_world.get_node_or_null("Builds"), point): return
	if not is_instance_valid(_time_system):
		_time_system = get_tree().get_first_node_in_group("world_time_system")
	var weather: String = str(_time_system.get("weather")) if is_instance_valid(_time_system) else "Ensolarado"
	var direction: Vector2 = displacement.normalized()
	_dust_side *= -1.0
	# Alterna o pé sem deslocar a área consultada no mapa.
	point += Vector2(2.8 * _dust_side, 1.5) - direction * 2.0
	_dust.emit_step(point, direction, surface, weather, traveled / maxf(delta, 0.001), dust_intensity)

func _tile_present(layer: Node, point: Vector2) -> bool:
	if layer is TileMapLayer:
		var map_layer: TileMapLayer = layer as TileMapLayer
		return map_layer.tile_set != null and map_layer.get_cell_source_id(map_layer.local_to_map(map_layer.to_local(point))) != -1
	if layer is TileMap:
		var map: TileMap = layer as TileMap
		if map.tile_set == null: return false
		var cell: Vector2i = map.local_to_map(map.to_local(point))
		for i in range(map.get_layers_count()):
			if map.get_cell_source_id(i, cell) != -1: return true
	return false

func _surface_at(point: Vector2) -> String:
	if get_tree().get_first_node_in_group("interior_active") != null: return "wood"
	if not is_instance_valid(_world):
		return _normalize(default_surface)
	# Superfícies explicitamente marcadas têm prioridade (ex.: ponte sobre terra).
	for layer_name in ["FootstepSurface", "Walkable", "Objects", "Builds", "NonFarmable", "Paths", "Ground"]:
		var layer: Node = _world.get_node_or_null(layer_name)
		if layer_name == "Ground":
			var farm: Node = _world.get_node_or_null("Ground/FarmSoil")
			if is_instance_valid(farm) and farm.has_method("cell_at"):
				var cell: Vector2i = farm.call("cell_at", point)
				var soil: Dictionary = farm.get("soil")
				if soil.has(cell):
					return "wet" if bool(soil[cell]) else "tilled"
		var surface: String = _tile_surface(layer, point)
		if not surface.is_empty():
			return surface
	return _normalize(default_surface)

func _normalize(value: String) -> String:
	var key: String = value.strip_edges().to_lower()
	key = str(ALIASES.get(key, key))
	return key if key in SURFACES else "grass"

func _tile_surface(layer: Node, point: Vector2) -> String:
	var data: TileData = null
	var tileset: TileSet = null
	if layer is TileMapLayer:
		var map_layer: TileMapLayer = layer as TileMapLayer
		tileset = map_layer.tile_set
		if tileset == null:
			return ""
		data = map_layer.get_cell_tile_data(map_layer.local_to_map(map_layer.to_local(point)))
	elif layer is TileMap:
		var map: TileMap = layer as TileMap
		tileset = map.tile_set
		if tileset == null:
			return ""
		var cell: Vector2i = map.local_to_map(map.to_local(point))
		for index in range(map.get_layers_count() - 1, -1, -1):
			var candidate: TileData = map.get_cell_tile_data(index, cell)
			var value: String = _read_surface(tileset, candidate)
			if not value.is_empty():
				return value
		return ""
	return _read_surface(tileset, data)

func _read_surface(tileset: TileSet, data: TileData) -> String:
	if tileset == null or data == null:
		return ""
	for index in range(tileset.get_custom_data_layers_count()):
		if tileset.get_custom_data_layer_name(index) == "footstep_surface":
			var raw: String = str(data.get_custom_data_by_layer_id(index)).strip_edges().to_lower()
			var key: String = str(ALIASES.get(raw, raw))
			return key if key in SURFACES else ""
	return ""
