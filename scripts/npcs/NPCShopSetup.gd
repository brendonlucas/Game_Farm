extends RefCounted
## Adaptador para os interiores provisórios V1.8. Não grava cenas nem edita mapas.
const SERVICE = preload("res://scripts/npcs/NPCShopService.gd")
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const LOCATION = preload("res://scripts/npcs/NPCLocation.gd")
const NAV = preload("res://scripts/npcs/NPCNavigationArea.gd")
const ACTOR = preload("res://scenes/npcs/npc_actor.tscn")

static func attach(room: Node2D, map_id: String, catalog: String) -> void:
	var ids := SERVICE.owners(catalog, NPCManager.population_active())
	if ids.size() != 1: return
	var id := ids[0]
	var info := DB.info(id)
	var work: Dictionary = info.get("work", {})
	if work.get("map") != map_id: return
	# Um interior personalizado pode fornecer sua própria configuração completa.
	for group in ["npc_location_points", "npc_navigation_areas", "npc_walk_actors"]:
		for node in room.get_tree().get_nodes_in_group(group):
			if not node.is_queued_for_deletion() and room.is_ancestor_of(node) and str(node.get("map_id")) == map_id: return
	for method in ["bounds", "spawn_foot", "merchant_point", "valid_foot"]:
		if not room.has_method(method): return
	var home: Dictionary = info.get("home", {})
	var link := DB.map_link(map_id, str(home.get("map", "")))
	var entrance := str(link.get("exit", ""))
	var work_point := str(work.get("point", ""))
	if entrance.is_empty() or work_point.is_empty() or entrance == work_point: return
	var spawn: Vector2 = room.call("spawn_foot")
	var counter: Vector2 = room.call("merchant_point")
	if not bool(room.call("valid_foot", spawn)) or not bool(room.call("valid_foot", counter)): return
	var nav := NAV.new()
	nav.name = "NPCShopNavigation"
	nav.map_id = map_id
	nav.bounds = room.call("bounds")
	nav.cell_size = 8
	room.add_child(nav)
	_add_point(room, map_id, entrance, spawn)
	_add_point(room, map_id, work_point, counter)
	var actor := ACTOR.instantiate()
	actor.name = "ShopAttendant"
	actor.set("npc_id", id)
	actor.set("map_id", map_id)
	room.add_child(actor)

static func _add_point(room: Node2D, map_id: String, id: String, position: Vector2) -> void:
	var marker := LOCATION.new()
	marker.name = "NPCPoint_" + id
	marker.map_id = map_id
	marker.point_id = id
	marker.position = position
	room.add_child(marker)
