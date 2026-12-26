extends SceneTree
const Visual = preload("res://scripts/world/StationVisual.gd")
func _initialize() -> void:
	assert(Visual.furnace_flags({}) == Vector2i.ZERO)
	assert(Visual.furnace_flags({"pending": 2, "ready": 0}) == Vector2i(1, 0))
	assert(Visual.furnace_flags({"pending": 2, "ready": 1}) == Vector2i(1, 1))
	assert(Visual.furnace_flags({"pending": 0, "ready": 1}) == Vector2i(0, 1))
	for id in Visual.FURNACES + Visual.STATIONS + Visual.PROCESSORS:
		var idle := load("res://assets/world/placeables/stations/" + id + ".png") as Texture2D
		var atlas := load(Visual.ART + id + ".png") as Texture2D
		var frames := Visual.atlas_frames(atlas, Vector2i(idle.get_size()))
		assert(frames.size() == Visual.FRAME_COUNT)
		for frame in frames: assert(frame.get_size() == idle.get_size())
	# Testa emissão, subida, extinção gradual e manutenção do indicador de coleta.
	for id in Visual.FURNACES:
		var sprite := Sprite2D.new()
		sprite.texture = load("res://assets/world/placeables/stations/" + id + ".png") as Texture2D
		var original := sprite.texture
		sprite.position = Vector2(0, -original.get_height() * 0.5)
		var visual := Visual.new()
		visual.setup(id, sprite)
		visual.update_furnace(1.0, {"pending": 1})
		assert(sprite.texture != original and visual.smoke.visible and not visual.badge.visible)
		var start := visual.smoke_puffs[0].position.y
		visual.update_furnace(1.6, {"pending": 1})
		assert(visual.smoke_puffs[0].position.y < start)
		assert(visual.smoke_puffs[0].modulate.a > 0.0)
		assert(visual.smoke_puffs.size() == Visual.SMOKE_COUNT)
		visual.update_furnace(1.7, {"pending": 0, "ready": 1})
		assert(sprite.texture == original and visual.smoke.visible and visual.badge.visible)
		visual.update_furnace(4.0, {"ready": 1})
		assert(not visual.smoke.visible and visual.badge.visible)
		visual.update_furnace(4.1, {})
		assert(not visual.badge.visible)
		visual.free()
		sprite.free()
	print("Station visual atlases and states: OK")
	quit()
