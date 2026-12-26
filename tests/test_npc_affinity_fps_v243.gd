extends SceneTree
const AFFINITY = preload("res://scripts/npcs/NPCSocialAffinity.gd")
const FPS = preload("res://scripts/ui/FPSCounter.gd")
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	assert(AFFINITY.NPC_IDS.size() == 13)
	var pairs := 0
	for a in AFFINITY.NPC_IDS:
		for b in AFFINITY.NPC_IDS:
			assert(AFFINITY.tier(a, b) == AFFINITY.tier(b, a))
			if a == b:
				assert(AFFINITY.encounter_chance(a, b) == 0.0)
			elif a < b:
				pairs += 1
				assert(AFFINITY.encounter_chance(a, b) > 0.0)
	assert(pairs == 78)
	assert(AFFINITY.tier("cece", "julia") == "close")
	assert(AFFINITY.tier("eduardo", "luna") == "family")
	assert(AFFINITY.tier("cece", "astrid") == "acquaintance")
	assert(AFFINITY.tier("matilda", "antonio") == "acquaintance")
	assert(AFFINITY.encounter_chance("cece", "julia") > AFFINITY.encounter_chance("cece", "astrid"))
	assert(AFFINITY.encounter_chance("test_merchant", "cece") == 0.0)
	var counter := FPS.new()
	root.add_child(counter)
	var panel: PanelContainer = counter.get("_panel")
	var timer: Timer = counter.get("_timer")
	assert(not panel.visible and timer.is_stopped())
	counter.set_enabled(true)
	assert(panel.visible and not timer.is_stopped())
	assert(timer.wait_time == 0.5)
	assert(FPS.fps_color(60) == Color("#a4e69a"))
	assert(FPS.fps_color(30) == Color("#f4d27b"))
	assert(FPS.fps_color(29) == Color("#ff9390"))
	counter.set_enabled(false)
	assert(not panel.visible and timer.is_stopped())
	counter.free()
	print("V2.4.3: 78 pares, afinidades simétricas e contador FPS OK")
	quit()
