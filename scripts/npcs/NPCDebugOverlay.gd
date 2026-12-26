extends Node2D
## Ferramenta somente de leitura, independente da simulação e do save.
const TRAVEL = preload("res://scripts/npcs/NPCTravelProgress.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const ROUTE_COLOR := Color("#ffda75")
var selected_id := ""
var show_route := false
var show_points := false
var show_collision := false
var show_live := false
var tracking_enabled := false
var panel_open := false
var history: Dictionary = {}
var _last: Dictionary = {}
var _world_id := ""
var _elapsed := 0.0
var _live: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_live = Label.new()
	_live.position = Vector2(12, 110)
	_live.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_live.add_theme_font_size_override("font_size", 14)
	_live.add_theme_color_override("font_color", Color("#fff1ca"))
	_live.add_theme_color_override("font_outline_color", Color("#29221e"))
	_live.add_theme_constant_override("outline_size", 5)
	add_child(_live)
	_live.hide()

static func path_length(points: PackedVector2Array) -> float:
	var total := 0.0
	for i in range(1, points.size()):
		total += points[i - 1].distance_to(points[i])
	return total

func _map_id() -> String:
	var maps := get_tree().get_first_node_in_group("map_manager")
	return str(maps.call("current_map_id")).trim_prefix("village_") if is_instance_valid(maps) else ""

func displayed_actor(id: String) -> Node2D:
	# Preferir o ator realmente visível (inclusive instância manual da fazenda).
	var map_id := _map_id()
	var found: Node2D = null
	for node in get_tree().get_nodes_in_group("npc_walk_actors"):
		if not node is Node2D or node.is_queued_for_deletion() or not node.is_visible_in_tree(): continue
		if bool(node.get("preview_only")) or str(node.get("npc_id")) != id: continue
		if str(node.call("interaction_map_id")).trim_prefix("village_") != map_id: continue
		if found != null: return null
		found = node as Node2D
	return found

func read_status(id: String) -> Dictionary:
	var record := NPCManager.state(id)
	if record.is_empty(): return {}
	var routine := NPCManager.routine_info(id)
	var actor := NPCManager.active_actor(id) as Node2D
	var shown := displayed_actor(id)
	var manual := is_instance_valid(shown) and bool(shown.call("is_manual_placement"))
	if manual: actor = shown
	var result := {"map": str(record.get("map", "")), "point": str(record.get("point", "")), "activity": str(record.get("activity", "")), "goal_map": str(routine.get("map", "")), "goal_point": str(routine.get("point", "")), "routine": str(routine.get("status", "Sem meta publicada")), "mode": "Fora do mapa / sem instância", "nav": "not_loaded", "pending": "", "distance": -1.0, "speed": 0.0, "estimated": false, "position": "—"}
	if is_instance_valid(actor):
		result["mode"] = "Manual" if manual else "Instância física"
		if manual:
			result["map"] = _map_id()
			result["point"] = "— (manual)"
			result["goal_map"] = _map_id()
			result["goal_point"] = str(actor.call("pending_point"))
			result["activity"] = "Teste manual"
			result["routine"] = "Sem agenda (manual)"
		result["nav"] = str(actor.get("navigation_status"))
		result["pending"] = str(actor.call("pending_point"))
		result["speed"] = float(actor.get("walk_speed"))
		var feet: Vector2 = actor.call("navigation_foot_position")
		result["position"] = "%.1f, %.1f (mundo)" % [feet.x, feet.y]
		var path: PackedVector2Array = actor.call("debug_route")
		if path.size() > 1: result["distance"] = path_length(path)
		if bool(actor.call("is_walking")):
			result["activity"] = "walking"
		if actor.has_method("is_social_paused") and bool(actor.call("is_social_paused")):
			result["activity"] = "interacting"
			result["nav"] = "socializing"
		if bool(actor.call("is_interaction_suspended")):
			result["nav"] = "suspended"
			result["activity"] = "interacting"
	else:
		# Apenas leitura: não chama _journeys(), que inicializa campos do save.
		var system: Dictionary = Saves.current.get("npc_system", {})
		var journeys: Dictionary = system.get("journeys", {})
		var trip: Dictionary = journeys.get(id, {})
		if trip.get("map") == record.get("map") and trip.get("origin") == record.get("point"):
			var pos := TRAVEL.decode(trip.get("position"))
			if pos.is_finite():
				result["position"] = "%.1f, %.1f (local)" % [pos.x, pos.y]
				result["pending"] = str(trip.get("target", ""))
				result["speed"] = float(trip.get("speed", 0.0))
				result["estimated"] = bool(trip.get("estimated", false))
				result["nav"] = "blocked" if bool(trip.get("blocked", false)) else "offscreen"
				result["activity"] = "walking"
				var points := PackedVector2Array([pos])
				for raw in trip.get("path", []):
					var point := TRAVEL.decode(raw)
					if point.is_finite(): points.append(point)
				if points.size() > 1: result["distance"] = path_length(points)
	return result

func _process(delta: float) -> void:
	if not tracking_enabled: return
	var current := str(Saves.current.get("id", ""))
	if current != _world_id:
		_world_id = current
		history.clear()
		_last.clear()
	_elapsed += delta
	if _elapsed >= 0.5:
		_elapsed = 0.0
		if not current.is_empty():
			_sample()
		var info := read_status(selected_id) if show_live and not panel_open and not current.is_empty() else {}
		_live.visible = not info.is_empty()
		if _live.visible:
			_live.text = "%s • %s\n%s → %s\n%s" % [NPCManager.definition(selected_id).get("name", selected_id), info["mode"], info["map"], info["goal_point"], SCHEDULE.activity_label(str(info["activity"])) + " • " + str(info["nav"])]
	if show_route or show_points or show_collision: queue_redraw()

func _sample() -> void:
	var clock := get_tree().get_first_node_in_group("world_time_system")
	var stamp := str(clock.call("formatted_time")) if is_instance_valid(clock) else "—"
	for id in NPCManager.ids():
		if id.begins_with("test_"): continue
		var data := read_status(id)
		if data.is_empty(): continue
		var signature := "%s / %s → %s / %s • %s • %s • %s" % [data["map"], data["point"], data["goal_map"], data["goal_point"], SCHEDULE.activity_label(str(data["activity"])), data["nav"], data["routine"]]
		if _last.get(id, "") == signature: continue
		_last[id] = signature
		var entries: Array = history.get(id, [])
		entries.push_front(stamp + " | " + signature)
		if entries.size() > 12: entries.resize(12)
		history[id] = entries

func clear_history() -> void:
	history.clear()
	_last.clear()

func _draw() -> void:
	if panel_open or not tracking_enabled: return
	var actor := displayed_actor(selected_id) if show_route or show_collision else null
	if is_instance_valid(actor):
		var canvas := actor.get_canvas_transform()
		if show_route:
			var route: PackedVector2Array = actor.call("debug_route")
			for i in range(route.size()):
				var point := canvas * route[i]
				draw_circle(point, 3.0, ROUTE_COLOR)
				if i > 0: draw_line(canvas * route[i - 1], point, ROUTE_COLOR, 2.0, true)
		if show_collision:
			var shape_node := actor.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if is_instance_valid(shape_node) and not shape_node.disabled and shape_node.shape != null:
				var outline := PackedVector2Array()
				var shape := shape_node.shape
				if shape is CircleShape2D:
					for i in range(33): outline.append(Vector2.from_angle(TAU * i / 32.0) * shape.radius)
				elif shape is RectangleShape2D:
					var h: Vector2 = shape.size * 0.5
					outline = PackedVector2Array([-h, Vector2(h.x, -h.y), h, Vector2(-h.x, h.y), -h])
				elif shape is CapsuleShape2D:
					for i in range(33):
						var v := Vector2.from_angle(TAU * i / 32.0)
						outline.append(v * shape.radius + Vector2(0, signf(v.y) * maxf(0.0, shape.height * 0.5 - shape.radius)))
				var shape_to_canvas := shape_node.get_global_transform_with_canvas()
				for i in range(1, outline.size()): draw_line(shape_to_canvas * outline[i - 1], shape_to_canvas * outline[i], Color("#ff9085"), 2.0, true)
	if show_points:
		var map_id := _map_id()
		var view := get_viewport_rect().grow(32.0)
		for node in get_tree().get_nodes_in_group("npc_location_points"):
			if not node is Marker2D or node.is_queued_for_deletion() or not node.is_visible_in_tree() or str(node.get("map_id")) != map_id: continue
			var p: Vector2 = node.get_global_transform_with_canvas().origin
			if not view.has_point(p): continue
			var tint := Color("#76baf8") if str(node.get("marker_kind")) == "transition" else Color("#9ed78d")
			draw_circle(p, 5.0, Color("#30291f"))
			draw_circle(p, 3.5, tint)
			draw_string(ThemeDB.fallback_font, p + Vector2(8, -5), str(node.get("point_id")), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#fff4d5"))
