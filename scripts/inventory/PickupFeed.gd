extends Control
const ItemShadow = preload("res://scripts/ui/ItemIconShadow.gd")
## Avisos de itens efetivamente recebidos. Não altera o inventário.
const HOLD: float = 3.0
const FADE: float = 0.45
const MAX_ROWS: int = 5
const ROW_HEIGHT: float = 36.0
const ROW_GAP: float = 5.0
var entries: Array[Dictionary] = []

func _ready() -> void:
	name = "PickupFeed"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 20

func notify_item(id: String, item_name: String, icon: Texture2D, amount: int) -> void:
	for i in range(entries.size()):
		var entry: Dictionary = entries[i]
		if str(entry["id"]) == id:
			entry["amount"] = int(entry["amount"]) + amount
			entry["age"] = 0.0
			var label: Label = entry["quantity"] as Label
			label.text = "+%d" % int(entry["amount"])
			entries.remove_at(i)
			entries.push_front(entry)
			return
	var panel := Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.19, 0.105, 0.065, 0.90)
	style.border_color = Color("#d49a48")
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.shadow_color = Color(0, 0, 0, 0.22)
	style.shadow_size = 2
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var image := TextureRect.new()
	image.texture = icon
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.position = Vector2(6, 4)
	image.size = Vector2(28, 28)
	panel.add_child(image)
	ItemShadow.sync(image)
	var label := _make_label(item_name, Color("#fff0d5"))
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	panel.add_child(label)
	var quantity := _make_label("+%d" % amount, Color("#f9d078"))
	quantity.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	panel.add_child(quantity)
	entries.push_front({"id": id, "amount": amount, "age": 0.0, "panel": panel, "label": label, "quantity": quantity})
	if entries.size() > MAX_ROWS:
		_remove_entry(entries.size() - 1)

func _make_label(value: String, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", color)
	return label

func _remove_entry(index: int) -> void:
	var panel: Panel = entries[index]["panel"] as Panel
	panel.hide()
	panel.queue_free()
	entries.remove_at(index)

func update_feed(delta: float, viewport_size: Vector2, hotbar_top: float) -> void:
	for i in range(entries.size() - 1, -1, -1):
		var entry: Dictionary = entries[i]
		entry["age"] = float(entry["age"]) + delta
		if float(entry["age"]) >= HOLD + FADE:
			_remove_entry(i)
	var factor: float = clampf(viewport_size.x / 1000.0, 0.65, 1.0)
	var width: float = 250.0
	var bottom: float = hotbar_top - 4.0
	for i in range(entries.size()):
		var entry: Dictionary = entries[i]
		var panel: Panel = entry["panel"] as Panel
		var label: Label = entry["label"] as Label
		var quantity: Label = entry["quantity"] as Label
		panel.size = Vector2(width, ROW_HEIGHT)
		panel.scale = Vector2.ONE * factor
		panel.position = Vector2(14.0, bottom - (ROW_HEIGHT + float(i) * (ROW_HEIGHT + ROW_GAP)) * factor)
		label.position = Vector2(40, 0)
		label.size = Vector2(150, ROW_HEIGHT)
		quantity.position = Vector2(190, 0)
		quantity.size = Vector2(53, ROW_HEIGHT)
		panel.modulate.a = clampf((HOLD + FADE - float(entry["age"])) / FADE, 0.0, 1.0)
