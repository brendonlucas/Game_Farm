@tool
extends "res://scripts/world/ResourceNode.gd"

@export_group("Árvore")
@export var upper_texture: Texture2D
@export var base_texture: Texture2D
@export var stump_texture: Texture2D
@export var leaf_texture: Texture2D
@export var chip_texture: Texture2D
@export var stump_scene: PackedScene
@export var fall_duration: float = 0.8
@export var idle_sway_degrees: float = 0.45
@export var idle_leaf_min: float = 15.0
@export var idle_leaf_max: float = 45.0
@export var trunk_collision_size: Vector2 = Vector2(22, 14)
@export var shadow_offset: Vector2 = Vector2(0, -10)
@export var shadow_radius: float = 12.0
@export var shadow_scale: Vector2 = Vector2(3.4, 1.8)
var _clock: float = 0.0
var _leaf_timer: float = 20.0
var _hit_timer: float = 0.0
var _falling: bool = false
var _fall_elapsed: float = 0.0
var _fall_direction: float = 1.0
var _reward_ui: Node
var _player_ref: Node2D
var _tree_alpha: float = 1.0

func _ready() -> void:
	super._ready()
	if Engine.is_editor_hint():
		return
	_player_ref = get_tree().get_first_node_in_group("mining_player") as Node2D
	_leaf_timer = randf_range(idle_leaf_min, maxf(idle_leaf_min, idle_leaf_max))
	_clock = randf() * TAU
	var shape := _body.get_child(0) as CollisionShape2D
	if shape != null:
		var rect := RectangleShape2D.new()
		rect.size = trunk_collision_size
		shape.shape = rect
		shape.position = Vector2(0, -2.5)
	_restore_tree_state()

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_clock += delta
	_hit_timer = maxf(0.0, _hit_timer - delta)
	if not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("mining_player") as Node2D
	var target_alpha := 1.0
	if _should_fade_for_player():
		target_alpha = 0.45
	_tree_alpha = lerpf(_tree_alpha, target_alpha, minf(1.0, delta * 10.0))
	if _falling:
		_fall_elapsed += delta
		if _fall_elapsed >= maxf(0.1, fall_duration):
			_finish_fall()
			return
	else:
		_leaf_timer -= delta
		if _leaf_timer <= 0.0:
			_emit_particles(1, false, false)
			_leaf_timer = randf_range(idle_leaf_min, maxf(idle_leaf_min, idle_leaf_max))
	queue_redraw()

func _should_fade_for_player() -> bool:
	if Engine.is_editor_hint() or not is_instance_valid(_player_ref) or upper_texture == null:
		return false
	var dims: Vector2 = upper_texture.get_size() * texture_scale
	# A origem do jogador fica acima dos pés. Use o mesmo ponto do Y-Sort.
	var feet: Node2D = _player_ref.get_node_or_null("CollisionShape2D") as Node2D
	var feet_world: Vector2 = feet.global_position if is_instance_valid(feet) else _player_ref.global_position
	var local: Vector2 = to_local(feet_world)
	# O jogador na frente da base nunca aciona a transparência.
	var within_x: bool = absf(local.x) <= dims.x * 0.42
	var within_y: bool = local.y >= -dims.y and local.y < -4.0
	return within_x and within_y

func validate_tool(data: Dictionary) -> String:
	if _falling:
		return "Árvore caindo!"
	return super.validate_tool(data)

func apply_tool_hit(power: int, ui: Node) -> String:
	if _falling or _broken or not destructible:
		return "Recurso indisponível!"
	_hp = maxi(0, _hp - maxi(1, power))
	_hit_timer = 0.25
	_emit_particles(randi_range(3, 6), false, false)
	_emit_particles(3, false, true)
	if _hp > 0:
		_write_tree_state("standing", _hp)
		return "%s: %d/%d" % [resource_name, _hp, resistance]
	_falling = true
	_play_resource_sound("tree_crack")
	_reward_ui = ui
	var player := get_tree().get_first_node_in_group("mining_player") as Node2D
	if is_instance_valid(player):
		_fall_direction = -1.0 if player.global_position.x > global_position.x else 1.0
	_fall_elapsed = 0.0
	return resource_name + " caindo!"

func _finish_fall() -> void:
	_play_resource_sound("tree_land")
	_falling = false
	_emit_particles(30, true, false)
	_emit_particles(8, true, true)
	_spawn_persistent_stump(stump_scene, false)
	if is_instance_valid(_reward_ui):
		# O método base entrega XP, sorteia a loot table e cria os drops na base.
		_hp = 1
		respawn_seconds = 0.0
		super.apply_tool_hit(1, _reward_ui)
	else:
		queue_free()

func _spawn_fragments(_count: int) -> void:
	# As partículas próprias substituem os fragmentos de pedra do script base.
	pass

func _emit_particles(count: int, burst: bool, wood: bool) -> void:
	var tex := chip_texture if wood else leaf_texture
	if tex == null:
		return
	for i in range(count):
		var particle := Sprite2D.new()
		particle.texture = tex
		particle.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		particle.scale = Vector2.ONE * randf_range(0.75, 1.25)
		particle.z_index = 4
		get_parent().add_child(particle)
		var spread := Vector2(randf_range(-22.0, 22.0), randf_range(-12.0, 12.0))
		if burst:
			particle.global_position = global_position + Vector2(_fall_direction * randf_range(10.0, 85.0), -8.0) + spread
		elif wood:
			particle.global_position = global_position + Vector2(randf_range(-6.0, 6.0), -12.0)
		else:
			particle.global_position = global_position + Vector2(randf_range(-24.0, 24.0), -65.0) + spread
		var duration := randf_range(0.65, 1.35) if not wood else randf_range(0.3, 0.55)
		var dest := particle.position + Vector2(randf_range(-30.0, 30.0), randf_range(25.0, 55.0) if not burst and not wood else randf_range(-10.0, 16.0))
		var tween := particle.create_tween().set_parallel(true)
		tween.tween_property(particle, "position", dest, duration)
		tween.tween_property(particle, "rotation", randf_range(-PI, PI), duration)
		tween.tween_property(particle, "modulate:a", 0.0, duration).set_delay(duration * 0.25)
		tween.chain().tween_callback(particle.queue_free)

func _draw() -> void:
	if _broken or upper_texture == null or base_texture == null:
		return
	var dims := upper_texture.get_size() * texture_scale
	var rect := Rect2(Vector2(-dims.x * 0.5, -dims.y + 4.0), dims)
	# Sombra única, recortada em degraus como pixel art, atrás das raízes.
	var outline := PackedVector2Array([
		Vector2(-4,-12), Vector2(3,-12), Vector2(3,-11), Vector2(7,-11),
		Vector2(7,-9), Vector2(9,-9), Vector2(9,-6), Vector2(11,-6),
		Vector2(11,-3), Vector2(12,-3), Vector2(12,3), Vector2(11,3),
		Vector2(11,6), Vector2(9,6), Vector2(9,9), Vector2(6,9),
		Vector2(6,11), Vector2(2,11), Vector2(2,12), Vector2(-4,12),
		Vector2(-4,11), Vector2(-7,11), Vector2(-7,9), Vector2(-9,9),
		Vector2(-9,6), Vector2(-11,6), Vector2(-11,3), Vector2(-12,3),
		Vector2(-12,-3), Vector2(-11,-3), Vector2(-11,-6), Vector2(-9,-6),
		Vector2(-9,-9), Vector2(-6,-9), Vector2(-6,-11), Vector2(-4,-11)
	])
	draw_set_transform(shadow_offset, 0.0, shadow_scale * (shadow_radius / 12.0))
	draw_colored_polygon(outline, Color(0.23, 0.13, 0.035, 0.24))
	draw_set_transform(Vector2.ZERO)
	var tree_mod := Color(1, 1, 1, _tree_alpha)
	if _falling:
		if stump_texture != null:
			var stump_dims := stump_texture.get_size()
			draw_texture_rect(stump_texture, Rect2(Vector2(-stump_dims.x * 0.5, -stump_dims.y + 4.0), stump_dims), false)
		var t := clampf(_fall_elapsed / maxf(0.1, fall_duration), 0.0, 1.0)
		draw_set_transform(Vector2.ZERO, _fall_direction * PI * 0.5 * t * t)
		draw_texture_rect(base_texture, rect, false, tree_mod)
		draw_texture_rect(upper_texture, rect, false, tree_mod)
		draw_set_transform(Vector2.ZERO)
		return
	draw_texture_rect(base_texture, rect, false, tree_mod)
	var sway := deg_to_rad(idle_sway_degrees) * sin(_clock * 1.8)
	if _hit_timer > 0.0:
		sway += deg_to_rad(3.5) * sin(_hit_timer * 75.0) * (_hit_timer / 0.25)
	var pivot := Vector2(0, -dims.y * 0.25 + 4.0)
	draw_set_transform(pivot, sway)
	draw_texture_rect(upper_texture, Rect2(rect.position - pivot, dims), false, tree_mod)
	draw_set_transform(Vector2.ZERO)
	if not Engine.is_editor_hint() and _hp < resistance:
		var top := -dims.y - 4.0
		draw_rect(Rect2(-22, top, 44, 6), Color("#32231b"))
		draw_rect(Rect2(-20, top + 1, 40.0 * float(_hp) / float(maxi(1, resistance)), 4), Color("#e9b64d"))


func _restore_tree_state() -> void:
	var record: Dictionary = _read_tree_state()
	if record.is_empty():
		return
	match str(record["state"]):
		"removed":
			_disable_restored_tree()
			queue_free()
		"stump":
			_disable_restored_tree()
			call_deferred("_restore_cut_tree", stump_scene)
		"standing":
			_hp = clampi(int(record["hp"]), 1, resistance)
