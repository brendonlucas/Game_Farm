
extends CharacterBody2D

@export var speed: float = 30

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var tool_controller: Node = $ToolController

var last_direction: String = "down"
const ACTION_ALIASES := {
	"machado": ["machado", "axe"],
	"picareta": ["picareta", "pickaxe"],
	"enxada": ["enxada", "hoe"],
	"foice": ["foice", "scythe", "sickle"],
	"regador": ["regador", "watering_can", "water"],
	"espada": ["espada", "sword", "attack"]
}
var _missing_actions: Dictionary = {}
const WARDROBE = preload("res://scripts/player/AtelierWardrobe.gd")
const COMPANIONS = preload("res://scripts/animals/CompanionController.gd")
var companions: Node

func is_mounted() -> bool:
	return is_instance_valid(companions) and bool(companions.get("mounted"))

func dismount_companion() -> void:
	if is_instance_valid(companions): companions.call("dismount")



## NPCs ignoram apenas o corpo do jogador, não a camada física do cenário.
func _enter_tree() -> void:
	add_to_group("npc_navigation_player")

func _ready() -> void:
	var id: String = "female"
	if not Saves.current.is_empty():
		id = Saves.character_id(Saves.current)
		var path := "res://scenes/player/" + id + "_movement.tres"
		if ResourceLoader.exists(path, "SpriteFrames"):
			var frames := load(path) as SpriteFrames
			var valid := frames != null
			if valid:
				for direction in ["down", "up", "left", "right"]:
					if not frames.has_animation("idle_" + direction) or not frames.has_animation("walk_" + direction):
						valid = false
			if valid: sprite.sprite_frames = frames
			else: push_warning("Animações incompletas: " + path)
		else: push_warning("SpriteFrames ausente: " + path + "; usando personagem atual.")
	_load_tool_frames(id)
	sprite.play("idle_down")
	WARDROBE.apply(sprite)
	sprite.frame_changed.connect(_refresh_atelier_frame)
	sprite.animation_changed.connect(_refresh_atelier_frame)
	call_deferred("_configure_world_y_sort")
	if get_parent().scene_file_path == "res://scenes/world/test_map.tscn":
		companions = COMPANIONS.new()
		companions.name = "Companions"
		add_child(companions)
		companions.call("setup", self)


func _refresh_atelier_frame() -> void:
	if sprite.material != null: WARDROBE.refresh_frame(sprite)

func _physics_process(_delta: float) -> void:
	if get_tree().get_first_node_in_group("building_placement_active") != null or get_tree().get_first_node_in_group("map_transition_active") != null or get_tree().get_first_node_in_group("npc_event_active") != null or get_tree().get_first_node_in_group("npc_interaction_active") != null:
		velocity = Vector2.ZERO
		update_animation(Vector2.ZERO)
		return
	if bool(tool_controller.call("is_busy")):
		velocity = Vector2.ZERO
		return
	for ui in get_tree().get_nodes_in_group("player_inventory_ui"):
		if bool(ui.get("inventory_visible")):
			velocity = Vector2.ZERO
			update_animation(Vector2.ZERO)
			return
	var direction = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	velocity = direction * speed * (float(companions.call("speed_multiplier")) if is_instance_valid(companions) else 1.0)
	move_and_slide()

	update_animation(direction)


func update_animation(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		sprite.play("idle_" + last_direction)
		return

	if not is_zero_approx(direction.x):
		if direction.x > 0:
			last_direction = "right"
		else:
			last_direction = "left"
	else:
		if direction.y > 0:
			last_direction = "down"
		else:
			last_direction = "up"

	sprite.play(("idle_" if is_mounted() else "walk_") + last_direction)


func _load_tool_frames(id: String) -> void:
	# Opcional: mantenha as animações de ação em um SpriteFrames separado.
	var path := "res://scenes/player/" + id + "_tools.tres"
	if not ResourceLoader.exists(path, "SpriteFrames"):
		return
	var extra := load(path) as SpriteFrames
	if extra == null or sprite.sprite_frames == null:
		return
	var combined := sprite.sprite_frames.duplicate() as SpriteFrames
	for animation_name in extra.get_animation_names():
		if extra.get_frame_count(animation_name) == 0:
			continue
		if combined.has_animation(animation_name):
			continue
		combined.add_animation(animation_name)
		combined.set_animation_speed(animation_name, extra.get_animation_speed(animation_name))
		combined.set_animation_loop(animation_name, false)
		for index in range(extra.get_frame_count(animation_name)):
			combined.add_frame(animation_name, extra.get_frame_texture(animation_name, index), extra.get_frame_duration(animation_name, index))
	sprite.sprite_frames = combined

func play_tool_animation(action: String, direction: Vector2) -> float:
	if not direction.is_zero_approx():
		if not is_zero_approx(direction.x):
			last_direction = "right" if direction.x > 0.0 else "left"
		else:
			last_direction = "down" if direction.y > 0.0 else "up"
	velocity = Vector2.ZERO
	var frames := sprite.sprite_frames
	if frames == null:
		return 0.0
	var aliases: Array = ACTION_ALIASES.get(action, [action])
	for alias in aliases:
		for pattern in ["%s_%s", "use_%s_%s", "tool_%s_%s"]:
			var animation_name: String = pattern % [alias, last_direction]
			if not frames.has_animation(animation_name) or frames.get_frame_count(animation_name) == 0:
				continue
			var units := 0.0
			for index in range(frames.get_frame_count(animation_name)):
				units += frames.get_frame_duration(animation_name, index)
			var duration := units / maxf(0.01, frames.get_animation_speed(animation_name))
			sprite.stop()
			sprite.play(animation_name)
			sprite.set_frame_and_progress(0, 0.0)
			return duration
	# Sem sprite específico, permanece voltado para o alvo; nunca gira o ícone do item.
	var key := action + "_" + last_direction
	if not _missing_actions.has(key):
		_missing_actions[key] = true
		push_warning("Animação de ferramenta ausente: " + key)
	sprite.play("idle_" + last_direction)
	return 0.0

func finish_tool_animation() -> void:
	sprite.play("idle_" + last_direction)

## Mesmo ponto físico usado pelo MapManager e pelas rotas cinematográficas.
func navigation_foot_position() -> Vector2:
	var feet := get_node_or_null("CollisionShape2D") as CollisionShape2D
	return feet.global_position if is_instance_valid(feet) else to_global(Vector2(0, 28))

func get_facing_direction() -> Vector2:
	match last_direction:
		"up": return Vector2.UP
		"left": return Vector2.LEFT
		"right": return Vector2.RIGHT
		_: return Vector2.DOWN


func _configure_world_y_sort() -> void:
	var world := get_parent() as Node2D
	if world == null:
		return
	world.y_sort_enabled = true
	# Camadas: terreno -3, pisos colocados -2, drops -1, entidades 0.
	# Mantém o Y-Sort das entidades e evita esconder drops no TileMap.
	for child in world.get_children():
		if child is TileMap or child is TileMapLayer:
			if child.z_index == 0 or child.z_index == -1:
				child.z_index = -3
	# Agrupadores de recursos precisam participar do mesmo Y-Sort.
	for resource in get_tree().get_nodes_in_group("tool_resources"):
		var ancestor := resource.get_parent()
		while ancestor != null and ancestor != world:
			if ancestor is Node2D:
				ancestor.y_sort_enabled = true
			ancestor = ancestor.get_parent()
	# Ordena o desenho pelo ponto de contato com o chão, sem deslocar o visual.
	y_sort_enabled = true
	var feet := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if feet != null:
		var displacement := Vector2(0.0, feet.position.y - sprite.position.y)
		sprite.offset -= sprite.transform.affine_inverse().basis_xform(displacement)
		sprite.position += displacement
