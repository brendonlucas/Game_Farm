extends SceneTree
# godot --headless --path . --script res://tests/test_station_geometry.gd
const Placeables = preload("res://scripts/world/PlaceableManager.gd")
const IDS := ["bancada_trabalho", "ferreiro_1", "ferreiro_2", "fornalha_1", "fornalha_2", "carpintaria", "estacao_culinaria", "composteira", "maquina_maionese", "maquina_queijo", "maquina_geleia", "gerador_sementes"]
func _initialize() -> void:
	for id in IDS:
		var definition: Dictionary = Placeables.DEFINITIONS[id]
		var cells: Vector2i = definition["cells"]
		var rect := Rect2(Vector2(100, 200), Vector2(cells) * 32.0)
		var body := Placeables._body_rect(id, rect)
		assert(rect.encloses(body))
		assert(body.size.y <= 24.0)
		assert(body.has_point(body.get_center()))
		assert(not body.has_point(Vector2(rect.get_center().x, rect.position.y)))
		assert(not body.intersects(Placeables._body_rect(id, Rect2(rect.position + Vector2(rect.size.x, 0), rect.size))))
		assert(ResourceLoader.exists(str(definition["texture"])))
		var tex := load(str(definition["texture"])) as Texture2D
		assert(tex != null)
		var icon := load("res://assets/items/crafting/" + str(id) + ".png") as Texture2D
		assert(icon != null and icon.get_size() == Vector2(32, 32))
	var mixer := Placeables._body_rect("maquina_maionese", Rect2(0, 0, 32, 32))
	assert(mixer.size == Vector2(20, 16))
	assert(is_equal_approx(mixer.get_center().x, 12.0))
	print("Station geometry: OK")
	quit()
