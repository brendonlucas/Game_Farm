extends SceneTree
# godot --headless --path . --script res://tests/test_buildings_v1_2_0.gd
const Buildings = preload("res://scripts/buildings/BuildingManager.gd")
const Animals = preload("res://scripts/animals/AnimalManager.gd")
const SaveScript = preload("res://autoload/SaveManager.gd")
const Clock = preload("res://scripts/world/TimeSystem.gd")

class TestController extends Node:
	var _farm: Node

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "buildings_test", "name": "Teste", "farm": "Teste"}
	assert(Buildings.snapshot()["coop"]["status"] == "unowned")
	assert(not Saves.current.has(Animals.SAVE_KEY))
	assert(not Buildings.begin_construction("coop", Vector2i.ZERO)["ok"])
	assert(not Buildings.register_contract("unknown")["ok"])
	assert(Buildings.register_contract("coop")["ok"])
	assert(Buildings.register_contract("barn")["ok"])
	assert(not Buildings.register_contract("coop")["ok"])
	assert(not Animals.build("coop")["ok"])
	assert(not Animals.create_animal("chicken", "Prematuro")["ok"])
	Buildings.advance_day()
	assert(Buildings.snapshot()["coop"]["days_elapsed"] == 0)
	assert(Buildings.begin_construction("coop", Vector2i(10, 10))["ok"])
	assert(not Buildings.begin_construction("coop", Vector2i(12, 12))["ok"])
	assert(not Buildings.begin_construction("barn", Vector2i(10, 10))["ok"])
	assert(Buildings.begin_construction("barn", Vector2i(20, 10))["ok"])
	assert(Buildings.snapshot()["coop"]["site"]["provisional"] == true)
	assert(Buildings.snapshot()["coop"]["stage"] == 0)
	assert(not Animals.create_animal("cow", "Prematuro")["ok"])
	# Testa a virada do relógio real, sem inserir a cena completa na árvore.
	var controller := TestController.new()
	var clock := Clock.new()
	controller.add_child(clock)
	clock._world_id = "buildings_test"
	clock.debug_set_date(20, 1, 2)
	assert(Buildings.snapshot()["coop"]["progress"] == 0)
	clock.advance_day()
	assert(Buildings.snapshot()["coop"]["progress"] == 33)
	assert(Buildings.snapshot()["barn"]["stage"] == 1)
	clock.advance_day()
	assert(Buildings.snapshot()["barn"]["progress"] == 50)
	assert(Buildings.snapshot()["barn"]["stage"] == 2)
	# Save intermediário em pasta isolada, mantendo os dados durante a obra.
	var disk := SaveScript.new()
	disk.storage_dir = "user://buildings_test_%d_%d" % [Time.get_ticks_usec(), randi()]
	disk.current = Saves.current.duplicate(true)
	assert(disk.save_current() == OK)
	assert(disk.load_world("buildings_test"))
	Saves.current = disk.current.duplicate(true)
	assert(Buildings.snapshot()["coop"]["days_remaining"] == 1)
	assert(Buildings.snapshot()["barn"]["site"]["x"] == 20)
	clock.advance_day()
	assert(Buildings.snapshot()["coop"]["status"] == "ready")
	assert(Buildings.snapshot()["coop"]["level"] == 1)
	assert(Buildings.snapshot()["coop"]["stage"] == 3)
	assert(Buildings.snapshot()["barn"]["progress"] == 75)
	assert(Animals.create_animal("chicken", "Lola")["ok"])
	assert(not Animals.create_animal("cow", "Ainda não")["ok"])
	clock.advance_day()
	assert(Animals.create_animal("cow", "Mimosa")["ok"])
	assert(not Buildings.register_contract("barn")["ok"])
	assert(not Animals.remove_building("coop")["ok"])
	assert(not Animals.upgrade("coop")["ok"])
	clock.advance_day()
	assert(Buildings.snapshot()["barn"]["progress"] == 100)
	assert(Buildings.snapshot()["barn"]["days_remaining"] == 0)
	controller.free()
	assert(disk.delete_world("buildings_test") == OK)
	assert(DirAccess.remove_absolute(disk.storage_dir) == OK)
	disk.free()
	# Mundo anterior com animais: preservar capacidade e bloquear nova aquisição.
	Saves.current = {"id": "legacy", "name": "Antigo", "farm": "Antigo"}
	assert(Animals.build("coop")["ok"])
	assert(Animals.upgrade("coop")["ok"])
	assert(Animals.create_animal("chicken", "Antiga", true)["ok"])
	assert(Buildings.snapshot()["coop"]["status"] == "legacy_ready")
	assert(Buildings.snapshot()["coop"]["level"] == 2)
	assert(not Buildings.register_contract("coop")["ok"])
	Buildings.advance_day()
	assert(Animals.occupancy("coop") == 1)
	assert(Buildings.snapshot()["coop"]["site"].is_empty())
	# Save inconsistente não pode ser sobrescrito pela próxima ação.
	Saves.current[Animals.SAVE_KEY]["buildings"]["barn"] = {"level": 0, "phase": "unknown"}
	var corrupt: Dictionary = Saves.current.duplicate(true)
	assert(Buildings.snapshot().is_empty())
	assert(not Buildings.register_contract("barn")["ok"])
	Buildings.advance_day()
	assert(Saves.current == corrupt)
	Saves.current = original
	print("Construções V1.2.0: testes concluídos.")
	quit()
