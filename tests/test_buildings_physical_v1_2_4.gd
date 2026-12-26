extends SceneTree
# godot --headless --path . --script res://tests/test_buildings_physical_v1_2_4.gd
const Placement = preload("res://scripts/buildings/BuildingPlacement.gd")
const DB = preload("res://scripts/buildings/BuildingDatabase.gd")

class TestManager extends Node2D:
	func building_bounds(area: Rect2i) -> Rect2:
		return Rect2(Vector2(area.position) * 32.0, Vector2(area.size) * 32.0)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var manager := TestManager.new()
	root.add_child(manager)
	var placement := Placement.new()
	manager.add_child(placement)
	placement.set_physics_process(false)
	placement.manager = manager
	for id in ["coop", "barn"]:
		for stage in range(3):
			for season in range(4):
				assert(Placement.stage_texture(id, stage, season) == Placement.stage_texture(id, stage, 0))
		for season in range(4):
			var tex := Placement.stage_texture(id, 3, season)
			assert(tex != null)
			assert(tex.get_size() == (Vector2(128, 160) if id == "coop" else Vector2(192, 208)))
			if season > 0: assert(tex != Placement.stage_texture(id, 3, season - 1))
	placement.cached_sites = {"coop": DB.footprint("coop", Vector2i(10, 10))}
	placement.cached_info = {"coop": {"stage": 1}}
	placement.cached_season = 0
	placement._sync_site_sprites()
	var body := placement.site_bodies["coop"] as StaticBody2D
	assert(body.collision_layer == 1)
	assert(body.get_node("Footprint").shape.size == Vector2(124, 92))
	assert(not body.get_node("Entrance").is_in_group("building_entrances"))
	placement.cached_info["coop"]["stage"] = 3
	placement._sync_site_sprites()
	var entry := body.get_node("Entrance") as Marker2D
	assert(entry.is_in_group("building_entrances"))
	assert(placement.entrance_at(entry.global_position) == "coop")
	var initial_rid := placement.collision_rid("coop")
	var original_pos := body.global_position
	placement.cached_season = 3
	placement._sync_site_sprites()
	assert(placement.site_sprites["coop"].texture == Placement.stage_texture("coop", 3, 3))
	assert(body.global_position == original_pos)
	placement.cached_sites["coop"] = DB.footprint("coop", Vector2i(11, 10))
	placement._sync_site_sprites()
	assert(body.global_position == original_pos + Vector2(32, 0))
	assert(placement.collision_rid("coop") == initial_rid)
	placement.cached_sites.clear()
	placement._sync_site_sprites()
	assert(placement.site_bodies.is_empty())
	assert(body.collision_layer == 0)
	manager.queue_free()
	print("Construções físicas V1.2.4: OK")
	quit()
