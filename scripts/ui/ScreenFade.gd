extends CanvasLayer
## Root-owned transition, independent of the scene being replaced.
signal failed(error: int)
const FADE_OUT_SECONDS := 0.35
const FADE_IN_SECONDS := 0.65
var curtain: ColorRect

func _ready() -> void:
	layer = 101
	process_mode = Node.PROCESS_MODE_ALWAYS
	curtain = ColorRect.new()
	curtain.color = Color.BLACK
	curtain.modulate.a = 0.0
	curtain.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(curtain)
	curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _input(_event: InputEvent) -> void:
	get_viewport().set_input_as_handled()

func cover() -> void:
	await _fade_to(1.0, FADE_OUT_SECONDS)

func reveal() -> void:
	await _fade_to(0.0, FADE_IN_SECONDS)

func _fade_to(alpha: float, duration: float) -> void:
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_ignore_time_scale(true)
	tween.tween_property(curtain, "modulate:a", alpha, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished

func return_to_main() -> void:
	var tree := get_tree()
	await cover()
	# Hold an opaque frame before potentially synchronous scene loading.
	await tree.process_frame
	var result := tree.change_scene_to_file("res://scenes/menus/MainMenu.tscn")
	if result != OK:
		await reveal()
		failed.emit(result)
		queue_free()
		return
	# This overlay stays alive even after the pause manager is freed.
	await tree.scene_changed
	tree.paused = false
	await tree.process_frame
	await tree.process_frame
	await reveal()
	queue_free()
