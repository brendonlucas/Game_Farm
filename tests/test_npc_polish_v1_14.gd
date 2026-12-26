extends SceneTree
const LOCATION = preload("res://scripts/npcs/NPCLocation.gd")
const NAV = preload("res://scripts/npcs/NPCNavigationArea.gd")
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const ID := "test_merchant"

func _initialize() -> void:
	_run.call_deferred()

func _point(parent: Node, map_id: String, point_id: String) -> Marker2D:
	var node := LOCATION.new()
	node.map_id = map_id
	node.point_id = point_id
	parent.add_child(node)
	return node

func _run() -> void:
	var previous: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "npc_polish_test"}
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(false)
	assert(DB.validate().is_empty())
	var fixture := Node2D.new()
	root.add_child(fixture)
	_point(fixture, "general_store", "store_entrance")
	_point(fixture, "general_store", "store_entrance")
	_point(fixture, "farm", "spouse_home")
	assert(NPCManager.set_location(ID, "general_store", "merchant_counter", "work"))
	var snapshot: Dictionary = Saves.current.duplicate(true)
	var report := NPCManager.integration_report(ID)
	assert("Marcador duplicado: general_store / store_entrance" in report)
	assert("Marcador ausente: general_store / merchant_counter" in report)
	assert("Área de navegação ausente: general_store" in report)
	assert("Ator ausente: test_merchant / general_store" in report)
	assert(NPCManager.find_point("general_store", "store_entrance") == null)
	assert(Saves.current == snapshot)
	# A rota intermediária não pode substituir a meta da agenda: isso cancelava a caminhada a cada tick.
	var goal := {"map": "farm", "point": "spouse_home", "activity": "home", "agenda": "test"}
	NPCManager._execute_goal(ID, NPCManager.state(ID), goal)
	assert(NPCManager.routine_info(ID)["map"] == "farm")
	assert(NPCManager.routine_info(ID)["point"] == "spouse_home")
	assert(NPCManager.state(ID)["map"] == "general_store")
	var nav := NAV.new()
	fixture.add_child(nav)
	nav.request_retry_rebuild()
	var first := nav._last_retry_invalidation
	nav._dirty = false
	nav.request_retry_rebuild()
	assert(nav._last_retry_invalidation == first and not nav._dirty)
	nav.invalidate()
	assert(nav._dirty)
	fixture.free()
	Saves.current = previous
	Saves.world_changed.emit()
	print("NPCs V1.14: OK")
	quit()
