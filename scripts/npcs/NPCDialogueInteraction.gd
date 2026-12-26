extends RefCounted
## Seleção compartilhada pela partida e pela demonstração. Distância entre os pés.
const RANGE := 56.0
const GROUP := "npc_walk_actors"

static func logical_map(map_id: String) -> String:
	# MapManager nomeia os interiores comerciais como village_<id>; as agendas usam <id>.
	return map_id.trim_prefix("village_") if map_id.begins_with("village_") else map_id

static func nearest(player: CharacterBody2D, foot: Vector2, map_id: String) -> Node2D:
	if not is_instance_valid(player) or not player.is_inside_tree(): return null
	var chosen: Node2D = null
	var best := RANGE * RANGE
	var logical := logical_map(map_id)
	for node in player.get_tree().get_nodes_in_group(GROUP):
		if not node is Node2D or node.is_queued_for_deletion(): continue
		var actor := node as Node2D
		if bool(actor.get("preview_only")) or not actor.is_visible_in_tree(): continue
		var manual := actor.has_method("is_manual_placement") and bool(actor.call("is_manual_placement"))
		var actor_map := str(actor.call("interaction_map_id")) if manual else str(actor.get("map_id"))
		if actor_map.is_empty() or logical_map(actor_map) != logical: continue
		var target: Vector2 = actor.call("navigation_foot_position") if actor.has_method("navigation_foot_position") else actor.global_position
		var distance := foot.distance_squared_to(target)
		if distance > best: continue
		var id := str(actor.get("npc_id"))
		if manual:
			if NPCManager.state(id).is_empty(): continue
		elif NPCManager.active_actor(id) != actor: continue
		# Não permite conversar através de paredes/objetos sólidos.
		if distance > 0.01:
			var exclude: Array[RID] = [player.get_rid()]
			if actor is CollisionObject2D: exclude.append((actor as CollisionObject2D).get_rid())
			var ray := PhysicsRayQueryParameters2D.create(foot, target, int(actor.get("world_mask")), exclude)
			if not player.get_world_2d().direct_space_state.intersect_ray(ray).is_empty(): continue
		if chosen != null and is_equal_approx(distance, best) and id >= str(chosen.get("npc_id")): continue
		chosen = actor
		best = distance
	return chosen

static func face_player(actor: Node2D, foot: Vector2) -> void:
	var target: Vector2 = actor.call("navigation_foot_position") if actor.has_method("navigation_foot_position") else actor.global_position
	var offset := foot - target
	actor.call("set_motion", Vector2.ZERO)
	if offset.length_squared() > 0.01:
		var direction := "right" if offset.x > 0.0 else "left"
		if absf(offset.y) >= absf(offset.x): direction = "down" if offset.y > 0.0 else "up"
		actor.call("set_facing", direction)
