extends RefCounted
## Sombra de silhueta idêntica ao inventário, sem participar do layout/input.
static func sync(icon: TextureRect, offset: Vector2 = Vector2(2, 2), opacity: float = 0.20) -> void:
	if not is_instance_valid(icon): return
	var shadow := icon.get_node_or_null("ItemIconShadow") as TextureRect
	if not is_instance_valid(shadow):
		shadow = TextureRect.new()
		shadow.name = "ItemIconShadow"
		shadow.show_behind_parent = true
		shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.add_child(shadow)
		shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shadow.offset_left = offset.x
	shadow.offset_top = offset.y
	shadow.offset_right = offset.x
	shadow.offset_bottom = offset.y
	shadow.stretch_mode = icon.stretch_mode
	shadow.flip_h = icon.flip_h
	shadow.flip_v = icon.flip_v
	shadow.texture = icon.texture
	shadow.self_modulate = Color(0.0, 0.0, 0.0, opacity)
	shadow.visible = icon.texture != null
