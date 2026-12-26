extends SceneTree
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const VISUAL = preload("res://scripts/npcs/NPCVisual.gd")
const CONTROLLER = preload("res://scripts/npcs/NPCController.gd")
const POINT = preload("res://scripts/npcs/NPCLocation.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var before: Dictionary = Saves.current.duplicate(true)
	for id in ["test_merchant", "test_resident"]:
		var visual := VISUAL.new()
		root.add_child(visual)
		assert(visual.configure(str(DB.info(id)["sprite"])))
		assert(visual.sprite_frames.get_animation_names().size() == 8)
		for direction in VISUAL.DIRECTIONS:
			assert(visual.sprite_frames.get_frame_count("walk_" + direction) == 4)
			assert(visual.sprite_frames.get_frame_count("idle_" + direction) == 1)
		visual.set_motion(Vector2.RIGHT)
		assert(visual.animation == &"walk_right")
		visual.set_frame_and_progress(2, 0.4)
		visual.set_motion(Vector2(70, 0))
		assert(visual.frame == 2)
		visual.set_motion(Vector2.ZERO)
		assert(visual.animation == &"idle_right")
		visual.set_motion(Vector2.UP)
		assert(visual.animation == &"walk_up")
		assert(not visual.configure(""))
		assert(visual.sprite_frames == null)
		visual.free()
	var point := POINT.new()
	point.map_id = "village"
	point.point_id = "merchant_home"
	point.position = Vector2(120, 80)
	root.add_child(point)
	var actor := CONTROLLER.new()
	actor.npc_id = "test_merchant"
	actor.preview_only = true
	actor.show_debug_marker = false
	root.add_child(actor)
	actor.refresh()
	assert(actor.visible and actor.visual.visible)
	assert(actor.global_position == point.global_position)
	assert(actor.visual.offset == Vector2(-16, -32))
	actor.set_motion(Vector2.LEFT)
	assert(actor.visual.animation == &"walk_left")
	actor.map_id = "other_map"
	actor.refresh()
	assert(not actor.visible)
	actor.free()
	point.free()
	assert(Saves.current == before)
	print("NPCs V1.2: OK")
	quit()
