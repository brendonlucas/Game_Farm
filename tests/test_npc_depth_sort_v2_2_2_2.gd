extends SceneTree
## Regressão: origem Y-Sort acompanha os pés sem alterar a física ou a navegação.
const VISUAL = preload("res://scripts/npcs/NPCVisual.gd")
const ACTOR = preload("res://scripts/npcs/NPCController.gd")

func _initialize() -> void:
	_run.call_deferred()

func _frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	for direction in VISUAL.DIRECTIONS:
		for prefix in ["idle_", "walk_"]:
			var key := StringName(prefix + direction)
			frames.add_animation(key)
			var height := 64 if prefix == "idle_" else 32
			var image := Image.create(32, height, false, Image.FORMAT_RGBA8)
			image.fill(Color.WHITE)
			frames.add_frame(key, ImageTexture.create_from_image(image))
	return frames

func _frame_bottom(sprite: AnimatedSprite2D) -> Vector2:
	var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, 0)
	return sprite.to_global(sprite.offset + Vector2(tex.get_width() * 0.5, tex.get_height()))

func _run() -> void:
	var world := Node2D.new()
	world.y_sort_enabled = true
	root.add_child(world)
	var container := Node2D.new()
	world.add_child(container)
	var actor := ACTOR.new()
	actor.npc_id = "cece"
	actor.preview_only = true
	actor.position = Vector2(80, 90)
	var feet := CollisionShape2D.new()
	feet.name = "CollisionShape2D"
	feet.position = Vector2(-1, 23)
	var shape := CircleShape2D.new()
	shape.radius = 10
	feet.shape = shape
	actor.add_child(feet)
	var sprite := VISUAL.new()
	sprite.name = "AnimatedSprite2D"
	sprite.auto_frame_layout = true
	sprite.display_frame_height = 48
	sprite.sprite_frames = _frames()
	actor.add_child(sprite)
	container.add_child(actor)
	assert(sprite.configure("", true))
	actor._configure_sort_parent()
	assert(actor.y_sort_enabled and container.y_sort_enabled)
	assert(actor.position == Vector2(80, 90))
	assert(feet.position == Vector2(-1, 23) and shape.radius == 10)
	assert(sprite.position == feet.position)
	assert(actor.get_node("AnimatedSprite2D") == sprite)
	assert(sprite.scale.is_equal_approx(Vector2.ONE * 0.75))
	assert(_frame_bottom(sprite).is_equal_approx(feet.global_position))
	for i in range(12):
		sprite.set_motion(Vector2.RIGHT)
		assert(sprite.scale.is_equal_approx(Vector2.ONE * 1.5))
		assert(_frame_bottom(sprite).is_equal_approx(feet.global_position))
		sprite.set_motion(Vector2.ZERO)
		assert(_frame_bottom(sprite).is_equal_approx(feet.global_position))
	actor._align_visual_depth()
	assert(_frame_bottom(sprite).is_equal_approx(feet.global_position))
	# Layout manual: o ponto de ordenação muda, mas o desenho não.
	var manual := VISUAL.new()
	manual.position = Vector2(5, -2)
	manual.scale = Vector2(0.5, 0.75)
	manual.centered = false
	manual.offset = Vector2(-16, -32)
	manual.sprite_frames = _frames()
	world.add_child(manual)
	assert(manual.configure("", true))
	var before := manual.to_global(manual.offset)
	manual.align_depth_origin(Vector2(1, 23))
	assert(manual.position == Vector2(1, 23))
	assert(manual.to_global(manual.offset).is_equal_approx(before))
	manual.align_depth_origin(Vector2(1, 23))
	assert(manual.to_global(manual.offset).is_equal_approx(before))
	assert(manual.configure("", true))
	assert(manual.to_global(manual.offset).is_equal_approx(before))
	world.free()
	print("NPC V2.2.2.2: Y-Sort OK")
	quit()
