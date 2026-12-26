extends SceneTree

func _initialize() -> void:
	var file := FileAccess.open("res://docs/cursor_hotspots.json", FileAccess.READ)
	assert(file != null)
	var metadata: Dictionary = JSON.parse_string(file.get_as_text())
	assert(metadata.size() == 30)
	for key in metadata:
		var path := "res://assets/ui/cursors/%s.png" % str(key)
		var texture := load(path) as Texture2D
		assert(texture != null, path)
		assert(texture.get_size() == Vector2(32, 32), path)
		var image := texture.get_image()
		assert(image != null and image.get_pixel(0, 0).a == 0.0, path)
		var hotspot: Array = metadata[key]["hotspot"]
		assert(hotspot.size() == 2)
		assert(int(hotspot[0]) >= 0 and int(hotspot[0]) < 32)
		assert(int(hotspot[1]) >= 0 and int(hotspot[1]) < 32)
	print("30 sprites verificadas")
	quit()
