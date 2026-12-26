extends SceneTree
# godot --headless --path . --script res://tests/test_chest_visual.gd
const Visual = preload("res://scripts/storage/ChestVisual.gd")
const Storage = preload("res://scripts/storage/StorageCore.gd")
func _initialize() -> void:
	assert(Storage.COLORS.size() == 8)
	for id in ["bau_madeira", "bau_reforcado"]:
		var seam := 21 if id == "bau_madeira" else 22
		for n in range(Visual.LAST_FRAME + 1):
			var seen: Array[PackedByteArray] = []
			for color in range(8):
				var texture := Visual.texture(id, color, n)
				assert(texture != null)
				var frame := texture.get_image()
				assert(frame.get_size() == Vector2i(32, 32))
				assert(not seen.has(frame.get_data()), "Cor repetida no quadro %d" % n)
				seen.append(frame.get_data())
				var original := Visual.texture(id, color, 0).get_image()
				if n > 0:
					assert(frame.get_data() != Visual.texture(id, color, n - 1).get_image().get_data())
				for y in range(seam, 32):
					for x in range(32):
						assert(original.get_pixel(x, y) == frame.get_pixel(x, y))
				assert(Visual.outline_image(frame).get_size() == Vector2i(34, 34))
	print("Chest visual: OK")
	quit()
