extends SceneTree
## Executar: godot --headless --path . --script res://tests/test_npc_portraits_v256.gd
const DIALOGUE = preload("res://scripts/npcs/NPCDialoguePanel.gd")
const INVENTORY = preload("res://scripts/inventory/PlayerInventoryUI.gd")
const FRAME_PATH := "res://assets/ui/inventory_reference/relationships/portrait.png"

func _initialize() -> void:
	_run.call_deferred()

func _texture(color: Color, dims: Vector2i) -> ImageTexture:
	var pixels := Image.create(dims.x, dims.y, false, Image.FORMAT_RGBA8)
	pixels.fill(color)
	return ImageTexture.create_from_image(pixels)

func _run() -> void:
	# O helper da lista e da ficha é testado sem abrir o inventário completo.
	var inventory := INVENTORY.new()
	inventory.game_bold_font = SystemFont.new()
	for side in [60.0, 85.0]:
		var card := Control.new()
		root.add_child(card)
		var origin := Vector2(12, 17)
		var dims := Vector2.ONE * float(side)
		inventory._relationship_portrait(card, {"name": "Teste", "portrait": FRAME_PATH}, origin, dims)
		var well := card.get_node("RelationshipPortraitWell") as Control
		var image := well.get_node("RelationshipPortraitImage") as TextureRect
		assert(well.clip_contents and well.mouse_filter == Control.MOUSE_FILTER_IGNORE)
		assert(well.position == origin + Vector2.ONE * ceilf(float(side) * 0.17))
		assert(well.size.x <= float(side) * 0.66 and well.size.y <= float(side) * 0.66)
		assert(image.position == Vector2.ZERO and image.size == well.size)
		assert(image.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		card.free()
	var missing := Control.new()
	root.add_child(missing)
	inventory._relationship_portrait(missing, {"name": "Cece", "portrait": ""}, Vector2.ZERO, Vector2(60, 60))
	assert((missing.get_node("RelationshipPortraitWell").get_child(0) as Label).text == "C")
	missing.free()
	inventory.free()
	var panel := DIALOGUE.new()
	root.add_child(panel)
	var current: TextureRect = panel.get("_portrait")
	var previous: TextureRect = panel.get("_portrait_previous")
	var placeholder: Label = panel.get("_portrait_placeholder")
	assert((current.get_parent() as Control).clip_contents)
	assert(previous.get_index() < current.get_index())
	var a := _texture(Color.RED, Vector2i(64, 128))
	var b := _texture(Color.BLUE, Vector2i(256, 128))
	var c := _texture(Color.GREEN, Vector2i(64, 64))
	panel._set_portrait_texture(a, false)
	assert(current.texture == a and not previous.visible and not placeholder.visible)
	panel._set_portrait_texture(b, true)
	assert(current.texture == b and previous.texture == a and previous.visible)
	var transition: Tween = panel.get("_portrait_tween")
	panel._set_portrait_texture(b, true)
	assert(panel.get("_portrait_tween") == transition)
	panel._set_portrait_texture(c, true)
	assert(current.texture == c and previous.texture == b)
	await create_timer(0.30).timeout
	assert(current.texture == c and is_equal_approx(current.modulate.a, 1.0))
	assert(not previous.visible and previous.texture == null)
	panel._set_portrait_texture(null, true)
	assert(current.texture == null and placeholder.visible and not previous.visible)
	panel._set_portrait_texture(a, true)
	assert(current.texture == a and not previous.visible and not placeholder.visible)
	panel.free()
	print("OK: molduras, proporção, ausência de retrato e transição rápida de expressões")
	quit()
