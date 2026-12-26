extends SceneTree
const Manager = preload("res://autoload/CursorManager.gd")
const ResourceCursor = preload("res://scripts/cursors/ResourceCursor.gd")
const Drop = preload("res://scripts/world/ItemDrop.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var button := Button.new()
	assert(Manager.control_cursor(button) == "point")
	button.disabled = true
	assert(Manager.control_cursor(button) == "ui_blocked")
	var edit := LineEdit.new()
	assert(Manager.control_cursor(edit) == "text")
	edit.editable = false
	assert(Manager.control_cursor(edit) == "ui_blocked")
	var plain := Panel.new()
	assert(Manager.control_cursor(plain) == "")
	plain.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	assert(Manager.control_cursor(plain) == "point")
	button.free()
	edit.free()
	plain.free()
	var drop := Drop.new()
	root.add_child(drop)
	drop.position = Vector2(100, 100)
	drop.setup("madeira", 1, {"name": "Madeira"}, null, null)
	drop.set_process(false)
	assert(ResourceCursor.drop_cursor(root, Vector2(100, 92)) == "pickup")
	assert(ResourceCursor.drop_cursor(root, Vector2(150, 150)) == "")
	drop.hide()
	assert(ResourceCursor.drop_cursor(root, Vector2(100, 92)) == "")
	drop.show()
	drop.queue_free()
	assert(ResourceCursor.drop_cursor(root, Vector2(100, 92)) == "")
	var candidates: Array = [{"cursor": "axe", "scope": "world", "priority": 10}, {"cursor": "pickup", "scope": "world", "priority": 100}]
	assert(Manager.select_cursor(candidates, false, false) == "pickup")
	assert(Manager.select_cursor(candidates, true, false) == "default")
	candidates.append({"cursor": "grab", "scope": "ui", "priority": 10})
	assert(Manager.select_cursor(candidates, true, false) == "grab")
	candidates.append({"cursor": "drag", "scope": "overlay", "priority": 0})
	assert(Manager.select_cursor(candidates, true, false) == "drag")
	print("Cursor V1.5: controles, prioridade e área visual de drops OK")
	quit()
