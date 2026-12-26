extends SceneTree
# godot --headless --path . --script res://tests/test_animals_visual_v1_1.gd
const Actor = preload("res://scripts/animals/AnimalActor.gd")

class TestClock extends Node:
	var minute_of_day: int = 720
	var season_index: int = 0
	var weather: String = "Ensolarado"
	var stopped: bool = false
	func is_clock_stopped() -> bool:
		return stopped

class TestField extends Node2D:
	func can_step(_actor: Node2D, _point: Vector2, _radius: float) -> bool:
		return true

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var clock := TestClock.new()
	root.add_child(clock)
	var field := TestField.new()
	root.add_child(field)
	var player := Node2D.new()
	root.add_child(player)
	player.position = Vector2(200, 200)
	var animal := Actor.new()
	field.add_child(animal)
	animal.setup({"id": "animal_1", "species": "chicken", "age_days": 0}, field, clock, player, Vector2.ZERO)
	assert(not animal.adult)
	assert(animal.sprite.texture == Actor.CHICK)
	assert(animal.sprite.texture.get_size() == Vector2(384, 256))
	assert(animal.sprite.hframes == 6 and animal.sprite.vframes == 4)
	assert(animal.sprite.scale == Vector2.ONE)
	assert(animal.sprite.position == Vector2(0, -24))
	animal.refresh({"age_days": 5})
	assert(animal.adult and animal.sprite.texture == Actor.CHICKEN)
	clock.minute_of_day = 1200
	animal._physics_process(0.1)
	assert(animal.state == "sleep" and animal.status.visible)
	clock.minute_of_day = 720
	clock.weather = "Chuva"
	animal._physics_process(0.1)
	assert(animal.state == "rest" and not animal.status.visible)
	clock.weather = "Ensolarado"
	animal._physics_process(0.1)
	assert(animal.state == "idle")
	var calf := Actor.new()
	field.add_child(calf)
	calf.setup({"id": "animal_2", "species": "cow", "age_days": 0}, field, clock, player, Vector2.ZERO)
	assert(calf.sprite.texture == Actor.CALF)
	calf.refresh({"age_days": 10})
	assert(calf.sprite.texture == Actor.COW)
	print("Animais V1.1: sprites e estados básicos OK.")
	quit()
