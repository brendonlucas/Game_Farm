extends SceneTree
# godot --headless --path . --script res://tests/test_animal_homes_v1_2_6.gd
const FIELD = preload("res://scripts/animals/AnimalField.gd")
const ANIMALS = preload("res://scripts/animals/AnimalManager.gd")
const BUILDINGS = preload("res://scripts/buildings/BuildingManager.gd")
const MAPS = preload("res://scripts/maps/MapManager.gd")

class TestClock extends Node:
	var minute_of_day := 720
	var season_index := 0
	var weather := "Ensolarado"
	func is_clock_stopped() -> bool: return false

class TestMaps extends Node:
	var room: Node2D
	func active_animal_room() -> Node2D: return room

# Isola a lógica de sincronização da geometria da fazenda real.
class TestField extends "res://scripts/animals/AnimalField.gd":
	func _find_spawn(_id: String, anchor: Vector2, room: Node2D, _radius: float, _ignore: Node2D) -> Vector2:
		if is_instance_valid(room): return room.to_global(Vector2(144, 140))
		return anchor + Vector2(0, 40)

func _initialize() -> void:
	_run.call_deferred()

func _arrival(world: Node2D, id: String, point: Vector2) -> Marker2D:
	var site := Node2D.new()
	world.add_child(site)
	site.position = point
	var entrance := Marker2D.new()
	site.add_child(entrance)
	entrance.set_meta("building_id", id)
	entrance.add_to_group("building_entrances")
	var arrival := Marker2D.new()
	arrival.name = "ExteriorArrival"
	site.add_child(arrival)
	return arrival

func _run() -> void:
	assert(not FIELD.should_shelter(720, 0, "Ensolarado"))
	assert(FIELD.should_shelter(1140, 0, "Ensolarado"))
	assert(not FIELD.should_shelter(1140, 1, "Ensolarado"))
	assert(FIELD.should_shelter(360, 3, "Ensolarado"))
	assert(FIELD.should_shelter(1500, 0, "Ensolarado"))
	for weather in ["Chuva", "Tempestade", "Neve"]:
		assert(FIELD.should_shelter(720, 0, weather))
	assert(not FIELD.has_real_home({"level": 1}))
	assert(not FIELD.has_real_home({"phase": "ready", "level": 1, "site": {"provisional": true}}))
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "animal_homes_test", "name": "Teste", "farm": "Teste"}
	for id in ["coop", "barn"]:
		assert(BUILDINGS.register_contract(id)["ok"])
		assert(BUILDINGS.commit_site(id, Vector2i(10 if id == "coop" else 30, 10))["ok"])
	for i in range(4): BUILDINGS.advance_day()
	assert(ANIMALS.create_animal("chicken", "Lola")["ok"])
	assert(ANIMALS.create_animal("cow", "Mimosa")["ok"])
	var world := Node2D.new()
	root.add_child(world)
	var player := Node2D.new()
	world.add_child(player)
	var clock := TestClock.new()
	world.add_child(clock)
	var maps := TestMaps.new()
	world.add_child(maps)
	maps.add_to_group("map_manager")
	var coop_arrival := _arrival(world, "coop", Vector2(100, 100))
	_arrival(world, "barn", Vector2(500, 100))
	var field := TestField.new()
	world.add_child(field)
	field.setup(world, clock, player)
	field.set_physics_process(false)
	field._sync()
	assert(field.actors.size() == 2)
	var chicken: Node2D = field.actors["animal_1"]
	assert(chicken.global_position == Vector2(100, 140))
	assert(field.actors["animal_2"].global_position == Vector2(500, 140))
	field._sync()
	assert(field.actors["animal_1"] == chicken)
	# Mover instalação reposiciona o mesmo ator.
	coop_arrival.position += Vector2(80, 0)
	field._sync()
	assert(field.actors["animal_1"] == chicken and chicken.global_position == Vector2(180, 140))
	var room := (load(MAPS.ROOMS["coop"]) as PackedScene).instantiate() as Node2D
	world.add_child(room)
	room.position = Vector2(50000, 50000)
	maps.room = room
	clock.weather = "Chuva"
	field._sync()
	assert(field.actors.size() == 1 and field.actors["animal_1"] == chicken)
	assert(chicken.get("in_home") and chicken.global_position == room.to_global(Vector2(144, 140)))
	assert(not room.call("animal_can_walk", room.call("exit_zone").get_center(), 8.0))
	assert(not room.call("animal_can_walk", Vector2(56, 55), 8.0))
	assert(room.call("animal_can_walk", Vector2(144, 140), 8.0))
	clock.weather = "Ensolarado"
	field._sync()
	assert(field.actors.size() == 2 and not chicken.get("in_home"))
	clock.minute_of_day = 1200
	field._sync()
	assert(field.actors.size() == 1 and chicken.get("in_home"))
	maps.room = null
	field._sync()
	assert(field.actors.is_empty())
	assert(ANIMALS.snapshot()["animals"].size() == 2)
	world.queue_free()
	await process_frame
	Saves.current = original
	print("Animal homes V1.2.6: schedule and representation OK")
	quit()
