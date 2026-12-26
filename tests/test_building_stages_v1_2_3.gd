extends SceneTree
# godot --headless --path . --script res://tests/test_building_stages_v1_2_3.gd
const Buildings = preload("res://scripts/buildings/BuildingManager.gd")
const DB = preload("res://scripts/buildings/BuildingDatabase.gd")
const Placement = preload("res://scripts/buildings/BuildingPlacement.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "construction_stages_test"}
	for id in ["coop", "barn"]:
		assert(Placement.stage_texture(id, -1) == null)
		for stage in range(4):
			var texture := Placement.stage_texture(id, stage)
			assert(texture != null)
			assert(texture.get_size() == (Vector2(128, 160) if id == "coop" else Vector2(192, 208)))
		assert(Buildings.register_contract(id)["ok"])
	assert(Buildings.real_sites().is_empty())
	Buildings.advance_day()
	assert(Buildings.snapshot()["coop"]["stage"] == -1)
	assert(Buildings.commit_site("coop", Vector2i(10, 10))["ok"])
	assert(Buildings.commit_site("barn", Vector2i(20, 10))["ok"])
	var expected_coop := [0, 1, 2, 3, 3]
	var expected_barn := [0, 1, 2, 2, 3]
	for day in range(5):
		var snapshot := Buildings.snapshot()
		assert(snapshot["coop"]["stage"] == expected_coop[day])
		assert(snapshot["barn"]["stage"] == expected_barn[day])
		assert(Buildings.real_sites().size() == 2)
		if day < 4: Buildings.advance_day()
	assert(Buildings.commit_site("coop", Vector2i(2, 2))["ok"])
	assert(Buildings.snapshot()["coop"]["stage"] == 3)
	assert(Buildings.real_sites()["coop"].position == Vector2i(2, 2))
	assert(not Buildings.reserved_at(Vector2i(10, 10)))
	Saves.current = original
	print("Estágios visuais V1.2.3: OK")
	quit()
