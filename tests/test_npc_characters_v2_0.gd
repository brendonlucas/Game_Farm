extends SceneTree
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const IDS := ["cece", "julia", "luna", "astrid", "eduardo", "patricia", "luiz", "elizabeth", "matilda", "antonio", "rodrigo", "matheus", "liza"]

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	assert(DB.validate().is_empty())
	assert(DIALOGUES.validate().is_empty())
	var before: Dictionary = Saves.current.duplicate(true)
	for id in IDS:
		var info := DB.info(id)
		assert(info["portraits"].size() == 5)
		var scene := load("res://scenes/npcs/characters/" + id + ".tscn") as PackedScene
		assert(scene != null)
		var actor := scene.instantiate() as CharacterBody2D
		actor.set("preview_only", true)
		root.add_child(actor)
		actor.call("refresh")
		assert(actor.visible)
		var sprite := actor.get_node("AnimatedSprite2D") as AnimatedSprite2D
		assert(sprite.sprite_frames.get_animation_names().size() == 8)
		assert(actor.get_child_count() == 3)
		actor.call("set_motion", Vector2.RIGHT)
		assert(sprite.animation == &"walk_right")
		actor.call("set_motion", Vector2.ZERO)
		assert(sprite.animation == &"idle_right")
		var dialogue := DIALOGUES.select(id, DB.initial_state(id), {})
		assert(not dialogue.is_empty() and dialogue["expressions"].size() == dialogue["lines"].size())
		actor.free()
	assert(Saves.current == before)
	print("NPCs V2.0: OK")
	quit()
