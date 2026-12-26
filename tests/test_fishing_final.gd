extends SceneTree
# Importar o projeto no Godot antes de rodar: godot --headless --path . --script res://tests/test_fishing_final.gd
const Skills = preload("res://scripts/skills/SkillProgress.gd")
const Fishing = preload("res://scripts/fishing/FishingController.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var backup: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "test_fishing_final", "level": 7}
	for category in range(4):
		Skills.add_xp(category, 1000)
		assert(Skills.buy(category, 1))
		var before := Skills.snapshot(category)
		assert(Skills.reset(category, true))
		var after := Skills.snapshot(category)
		assert(after["level"] == before["level"] and after["xp"] == before["xp"])
		assert(int(after["points"]) == int(before["points"]) + 1)
		assert(Skills.rank(category, 1) == 0)
	assert(Skills.reset(3))
	assert(Skills.snapshot(3)["level"] == 1 and Skills.snapshot(3)["points"] == 0)
	assert(Skills.snapshot(0)["level"] > 1 and Saves.current["level"] == 7)
	assert(not Skills.reset(-1) and not Skills.reset(4))
	var controller := Fishing.new()
	controller.session_rod = {"id": "vara_pesca_basica", "slot": 33}
	for active in [Fishing.State.CHARGING, Fishing.State.CASTING, Fishing.State.WAITING, Fishing.State.BITE, Fishing.State.MINIGAME]:
		controller.state = active
		controller._suspended = false
		controller._charge_elapsed = 0.4
		controller._charge_held = true
		controller._suspend_session()
		assert(controller.state == active)
		assert(controller.locked_hotbar_slot() == 33)
		assert(controller._suspended and controller._needs_clean_input and not controller._charge_held)
		assert(is_equal_approx(controller._charge_elapsed, 0.4))
	controller._set_state(Fishing.State.IDLE)
	assert(controller.locked_hotbar_slot() == -1 and not controller._suspended)
	controller.free()
	Saves.current = backup
	print("FishingFinal: testes concluídos.")
	quit()
