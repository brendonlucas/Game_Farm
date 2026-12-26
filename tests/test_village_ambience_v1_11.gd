extends SceneTree
## godot --headless --path . --script res://tests/test_village_ambience_v1_11.gd
const AMBIENCE = preload("res://scripts/maps/VillageAmbience.gd")
class MockClock extends Node:
	signal season_changed(season: int)
	var season_index := 0
	var minute_of_day := 720
	var weather := "Ensolarado"
	func get_visual_minute() -> float:
		return float(minute_of_day)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var clock := MockClock.new()
	root.add_child(clock)
	clock.add_to_group("world_time_system")
	var packed := load("res://scenes/world/village.tscn") as PackedScene
	var village := packed.instantiate() as Node2D
	village.set("preview_mode", false)
	root.add_child(village)
	var effect := village.get_node("VillageAmbience")
	var lamps: Array = effect.get("_lamps")
	var ok := lamps.size() == 11
	ok = ok and float(AMBIENCE.lamp_strength(720, 0)) == 0.0
	ok = ok and float(AMBIENCE.lamp_strength(1320, 0)) == 1.0
	ok = ok and float(AMBIENCE.lamp_strength(1500, 0)) == 1.0
	ok = ok and bool(village.call("valid_foot", village.call("spawn_foot")))
	for entry in lamps:
		ok = ok and not bool(entry["light"].enabled)
	clock.minute_of_day = 1320
	effect.call("_sync", true)
	for entry in lamps:
		ok = ok and bool(entry["light"].enabled)
		ok = ok and entry["sprite"].texture.resource_path.ends_with("lamp_on.png")
	clock.season_index = 3
	clock.season_changed.emit(3)
	ok = ok and int(village.call("village_season")) == 3
	for entry in lamps:
		ok = ok and entry["sprite"].texture.resource_path.contains("seasons/winter/")
	var overlay: Sprite2D = effect.get("_fountain_overlay")
	ok = ok and not overlay.visible
	var interior := Node.new()
	root.add_child(interior)
	interior.add_to_group("village_shop_active")
	effect.call("_sync", true)
	for entry in lamps:
		ok = ok and not bool(entry["light"].enabled)
	for player in effect.get("_sounds"):
		ok = ok and not player.playing
	interior.free()
	clock.season_index = 0
	clock.season_changed.emit(0)
	clock.minute_of_day = 720
	effect.call("_sync", true)
	ok = ok and overlay.visible
	ok = ok and bool(village.call("valid_foot", village.call("spawn_foot")))
	village.free()
	clock.free()
	if not ok: push_error("Falha nos efeitos de ambiente da vila")
	quit(0 if ok else 1)
