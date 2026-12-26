extends SceneTree
const FarmCursor = preload("res://scripts/cursors/FarmCursor.gd")
const Placeables = preload("res://scripts/world/PlaceableManager.gd")
const Manager = preload("res://autoload/CursorManager.gd")

class FakeFarm extends Node2D:
	var ground: Node2D
	var soil: Dictionary = {}
	var crop: bool = false
	var hand_ready: bool = false
	var scythe_ready: bool = false
	var sapling: bool = false
	var water_source: bool = false
	var allowed: bool = true
	func cell_at(_point: Vector2) -> Vector2i: return Vector2i.ZERO
	func has_crop(_cell: Vector2i) -> bool: return crop
	func can_harvest(_cell: Vector2i, scythe: bool) -> bool: return scythe_ready if scythe else hand_ready
	func has_sapling(_cell: Vector2i) -> bool: return sapling
	func is_water_source(_cell: Vector2i) -> bool: return water_source
	func supports_seed(id: String) -> bool: return id == "semente_tomate"
	func can_plant(_cell: Vector2i, _id: String) -> bool: return allowed
	func valid(_cell: Vector2i, _action: String) -> bool: return allowed

class FakeUI extends Node:
	var water: int = 5
	func selected_water() -> int: return water
	func selected_water_capacity() -> int: return 10

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var farm := FakeFarm.new()
	farm.ground = Node2D.new()
	farm.add_child(farm.ground)
	var ui := FakeUI.new()
	var p := Vector2.ZERO
	var seed := {"id": "semente_tomate"}
	var seed_data := {"category": "Semente"}
	var fertilizer := {"id": "fertilizante_basico"}
	var watering := {"category": "Ferramenta", "subcategory": "regador"}
	assert(FarmCursor.resolve(farm, p, ui, {}, {}, true) == "")
	assert(FarmCursor.resolve(farm, p, ui, seed, seed_data, true) == "plant")
	assert(FarmCursor.resolve(farm, p, ui, seed, seed_data, false) == "blocked")
	farm.allowed = false
	assert(FarmCursor.resolve(farm, p, ui, seed, seed_data, true) == "blocked")
	assert(FarmCursor.resolve(farm, p, ui, fertilizer, {}, true) == "blocked")
	farm.allowed = true
	assert(FarmCursor.resolve(farm, p, ui, fertilizer, {}, true) == "fertilize")
	farm.soil[Vector2i.ZERO] = false
	assert(FarmCursor.resolve(farm, p, ui, {}, watering, true) == "water")
	ui.water = 0
	assert(FarmCursor.resolve(farm, p, ui, {}, watering, true) == "blocked")
	farm.water_source = true
	assert(FarmCursor.resolve(farm, p, ui, {}, watering, true) == "water")
	ui.water = 10
	assert(FarmCursor.resolve(farm, p, ui, {}, watering, true) == "blocked")
	farm.crop = true
	farm.hand_ready = true
	assert(FarmCursor.resolve(farm, p, ui, {}, {}, true) == "harvest")
	farm.hand_ready = false
	farm.scythe_ready = true
	assert(FarmCursor.resolve(farm, p, ui, {}, {}, true) == "scythe")
	assert(Placeables.decor_cursor_kind("portao_madeira", {}) == "gate_open")
	assert(Placeables.decor_cursor_kind("portao_madeira", {"open": true}) == "gate_close")
	assert(Placeables.decor_cursor_kind("luminaria", {}) == "rotate")
	assert(Placeables.decor_cursor_kind("cama_solteiro", {}) == "sleep")
	assert(Placeables.decor_cursor_kind("cama_casal", {}) == "sleep")
	assert(Placeables.decor_cursor_kind("cerca_madeira", {}) == "")
	for key in ["hoe", "water", "plant", "fertilize", "harvest", "scythe", "axe", "pickaxe", "sleep", "gate_open", "gate_close", "rotate", "blocked", "remove"]:
		assert(Manager.valid_cursor(key))
	farm.free()
	ui.free()
	print("Cursor V1.4: agricultura e decoração OK")
	quit()
