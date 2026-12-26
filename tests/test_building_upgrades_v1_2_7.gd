extends SceneTree
const B = preload("res://scripts/buildings/BuildingManager.gd")
const DB = preload("res://scripts/buildings/BuildingDatabase.gd")
const A = preload("res://scripts/animals/AnimalManager.gd")
const AD = preload("res://scripts/animals/AnimalDatabase.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "upgrade_test"}
	for id in ["coop", "barn"]:
		assert(not B.register_upgrade(id)["ok"])
		assert(B.register_contract(id)["ok"])
		assert(B.commit_site(id, Vector2i(10 if id == "coop" else 30, 10))["ok"])
	for day in range(4): B.advance_day()
	for id in ["coop", "barn"]:
		var species := "chicken" if id == "coop" else "cow"
		for i in range(4): assert(A.create_animal(species, "Animal %d" % i)["ok"])
		assert(B.register_upgrade(id)["ok"])
		assert(not B.register_upgrade(id)["ok"])
		assert(B.site_action(id).is_empty())
		assert(not B.commit_site(id, Vector2i(100, 100))["ok"])
		assert(not A.create_animal(species, "Lotado")["ok"])
		var before: Dictionary = A.snapshot()["animals"].duplicate(true)
		var site: Dictionary = B.snapshot()[id]["site"].duplicate(true)
		for level in [2, 3]:
			if level == 3: assert(B.register_upgrade(id)["ok"])
			var days := DB.upgrade_days(id, level - 1)
			assert(B.snapshot()[id]["upgrade_progress"] == 0)
			for i in range(days - 1):
				B.advance_day()
				assert(B.snapshot()[id]["upgrade_progress"] == floori(100.0 * float(i + 1) / float(days)))
			assert(B.snapshot()[id]["level"] == level - 1)
			assert(B.snapshot()[id]["upgrade_remaining"] == 1)
			Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
			assert(not A.snapshot().is_empty())
			B.advance_day()
			assert(B.snapshot()[id]["level"] == level)
			assert(not B.snapshot()[id]["upgrading"])
			assert(B.snapshot()[id]["site"] == site)
			assert(AD.capacity(level) == level * 4)
			assert(B.site_action(id) == "move")
		assert(not B.register_upgrade(id)["ok"])
		assert(A.snapshot()["animals"] == before)
		for i in range(8): assert(A.create_animal(species, "Novo %d" % i)["ok"])
		assert(A.occupancy(id) == 12)
		assert(not A.create_animal(species, "Lotado novamente")["ok"])
		for level in [1, 2, 3]:
			var scene := load("res://scenes/world/interiors/%s.tscn" % id) as PackedScene
			var room := scene.instantiate() as Node2D
			room.set("room_size", DB.interior_size(id, level))
			room.set("building_level", level)
			root.add_child(room)
			assert(room.call("valid_foot", room.call("spawn_foot")))
			var count := 0
			for child in room.get_children():
				if child is Marker2D and str(child.name).begins_with("AnimalSpawn"):
					count += 1
					assert(room.call("animal_can_walk", child.position, 13.0 if id == "barn" else 8.0))
			assert(count == level * 4)
			room.free()
	Saves.current = original
	print("Melhorias V1.2.7: testes concluídos.")
	quit()
