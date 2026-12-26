extends SceneTree
# godot --headless --path . --script res://tests/test_processor_panel.gd
const PanelScript = preload("res://scripts/processing/ProcessorPanel.gd")
const Core = preload("res://scripts/processing/ProcessorCore.gd")

class FakeUI extends Control:
	var game_bold_font: Font = ThemeDB.fallback_font
	var item_db: Dictionary = {"fibra": {"name": "Fibra"}, "fertilizante_basico": {"name": "Fertilizante básico"}}
	func _craft_count(id: String) -> int:
		return 12 if id == "fibra" else 0
	func _item_texture(_id: String, _data: Dictionary) -> Texture2D:
		return null
	func _craft_control(value: String, p: Vector2, dims: Vector2, parent: Control) -> Button:
		var b := Button.new()
		b.text = value
		parent.add_child(b)
		b.position = p
		b.size = dims
		return b
	func _ui_sound(_id: String) -> void:
		pass

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var host := FakeUI.new()
	root.add_child(host)
	var source := Node.new()
	root.add_child(source)
	var panel := PanelScript.new()
	host.add_child(panel)
	panel.set_process(false)
	var state := {"version": 1, "queue": [], "partial": {}, "ready": {}, "elapsed": 0.0}
	var status := {"ok": true, "item_id": "composteira", "state": state, "capacity": 20, "pending": 0, "ready": 0, "active": false}
	panel.setup(host, source, "test", status)
	assert(panel.recipes.size() == 24)
	assert(panel.queue_cells.size() == Core.CAPACITY)
	assert(panel.maximum == 2 and panel.selected == 0)
	panel._max_amount()
	assert(panel.quantity == 2)
	state["partial"] = {"fibra": [{"id": "fibra", "quantity": 4}]}
	status["pending"] = 4
	panel._refresh(status)
	assert(panel.queue_marks[0].text == "•" and panel.queue_marks[3].text == "•")
	assert(not panel.cancel_button.disabled and panel.collect_button.disabled)
	state["partial"] = {}
	state["queue"] = [{"input": "fibra", "inputs": [{"id": "fibra", "quantity": 5}], "output_quantity": 1}]
	state["elapsed"] = 15.0
	state["ready"] = {"fertilizante_basico": 2}
	status["pending"] = 5
	status["ready"] = 2
	status["active"] = true
	panel._refresh(status)
	assert(is_equal_approx(panel.progress.value, 50.0))
	assert(not panel.collect_button.disabled and panel.cancel_button.disabled)
	assert(panel.ready_list.get_child_count() == 1)
	panel.fit(Vector2(800, 600), 90.0)
	assert(panel.position.x >= 0 and panel.position.y >= 0)
	assert(panel.position.y + panel.size.y * panel.scale.y < 510.0)
	host.free()
	source.free()
	print("ProcessorPanel: OK")
	quit()
