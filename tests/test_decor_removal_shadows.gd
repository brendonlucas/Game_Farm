extends SceneTree
const Manager = preload("res://scripts/world/PlaceableManager.gd")

func _initialize() -> void:
	assert(not Manager._state_blocks_removal("luminaria", {}))
	for facing in [true, false]:
		assert(not Manager._state_blocks_removal("luminaria", {"flip_h": facing}))
		assert(not Manager._state_blocks_removal("portao_madeira", {"open": facing}))
	assert(Manager._state_blocks_removal("luminaria", {"flip_h": false, "items": [1]}))
	assert(Manager._state_blocks_removal("luminaria", {"flip_h": 1}))
	assert(Manager._state_blocks_removal("fornalha_1", {"pending": 1}))
	assert(Manager._state_blocks_removal("fornalha_2", {"ready": 1}))
	for item in ["cerca_madeira", "cerca_reforcada"]:
		for mask in range(16):
			var count := 1
			for i in range(4):
				if (mask & (1 << i)) != 0: count += 1
			var rect := Rect2(16, 32, 32, 32)
			var parts := Manager._fence_shadow_parts(item, rect, mask, false, false)
			assert(parts.size() == count)
			for part in parts: assert(part.has_area())
	for axis in [false, true]:
		var rect := Rect2(16, 32, 32, 32)
		var closed := Manager._fence_shadow_parts("portao_madeira", rect, 0, axis, false)
		var opened := Manager._fence_shadow_parts("portao_madeira", rect, 0, axis, true)
		assert(closed.size() == 3 and opened.size() == 2)
		assert(closed[0] == opened[0] and closed[1] == opened[1])
	print("Remoção e sombras de decoração: OK")
	quit()
