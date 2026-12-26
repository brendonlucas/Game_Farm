extends SceneTree
const MAPS = preload("res://scripts/maps/MapManager.gd")
const DB = preload("res://scripts/buildings/BuildingDatabase.gd")
const STYLE = preload("res://scripts/ui/FarmPanelStyle.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for id in ["coop", "barn"]:
		for level in range(1, 4):
			var dims := Vector2(DB.interior_size(id, level) * 32)
			var bounds := Rect2(Vector2(0, -32), dims + Vector2(0, 32))
			for view in [Vector2(640, 360), Vector2(1119, 904), Vector2(1280, 720), Vector2(1920, 1080), Vector2(2560, 1440)]:
				for reserve in [60.0, 110.0, 170.0]:
					var layout := MAPS.interior_view_layout(view, bounds, reserve)
					var zoom_value := float(layout["zoom"])
					var center: Vector2 = layout["center"]
					var lower := (bounds.end - center) * zoom_value + view * 0.5
					var upper := (bounds.position - center) * zoom_value + view * 0.5
					assert(lower.y < view.y - reserve)
					assert(upper.x >= 0.0 and upper.y >= 0.0 and lower.x <= view.x)
					var old_padded := bounds.size + Vector2.ONE * 96.0
					var old_zoom := minf(2.4, minf(view.x / old_padded.x, (view.y - reserve) / old_padded.y))
					assert(zoom_value > old_zoom)
					assert(zoom_value <= MAPS.INTERIOR_MAX_ZOOM)
	for name in ["chicken", "chick", "cow", "calf", "companion_dog", "companion_horse"]:
		var tex := load("res://assets/sprites/animals/" + name + ".png") as Texture2D
		var side := 96 if name == "companion_horse" else 64
		assert(tex.get_size() == Vector2(side * 6, side * 4))
	for state in ["normal", "hover", "pressed", "disabled"]:
		assert(STYLE.style("button_" + state).texture != null)
	print("Farm polish V1.11.3: OK")
	quit()
