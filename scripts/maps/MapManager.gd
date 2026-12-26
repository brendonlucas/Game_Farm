extends Node
## Serviço por partida: ambientes independentes na mesma sessão de simulação.
## O mapa da fazenda permanece residente para manter relógio, animais e máquinas.
signal map_changed(map_id: String)
const FADE = preload("res://scripts/ui/ScreenFade.gd")
const BUILDINGS = preload("res://scripts/buildings/BuildingManager.gd")
const BUILDING_DB = preload("res://scripts/buildings/BuildingDatabase.gd")
const ROOMS := {"coop": "res://scenes/world/interiors/coop.tscn", "barn": "res://scenes/world/interiors/barn.tscn"}
const SAVE_KEY := "interior_location"
const VILLAGE_SAVE_KEY := "village_location"
const REGIONS = preload("res://scripts/maps/RegionRegistry.gd")
const REGION_BANNER = preload("res://scripts/maps/RegionBanner.gd")
const FARM_TRANSITIONS = preload("res://scenes/world/regions/farm_transitions.tscn")
const SHOP_SCENES := {"matilda_house": "Residência de Matilda", "antonio_house": "Casa do prefeito", "town_hall": "Prefeitura", "carvalho_house": "Casa de Matheus e Liza", "general_store": "Loja geral", "carpentry": "Carpintaria", "blacksmith": "Ferraria", "animal_shop": "Loja de animais", "tavern": "Taverna", "cece_house": "Casa da Cece", "miranda_house": "Casa dos Miranda", "macedo_house": "Casa dos Macedo", "almeida_house": "Casa das Almeida", "atelier": "Ateliê de costura", "fishing_shop": "Loja de pesca"}
const CIVIC = preload("res://scripts/economy/VillageCivicService.gd")
const CIVIC_PANEL = preload("res://scripts/economy/VillageCivicPanel.gd")
const SHOP_PANEL = preload("res://scripts/economy/ShopPanel.gd")
const NPC_DIALOGUE = preload("res://scripts/npcs/NPCDialoguePanel.gd")
const NPC_EVENT_DIRECTOR = preload("res://scripts/npcs/events/NPCEventDirector.gd")
const NPC_INTERACTION = preload("res://scripts/npcs/NPCDialogueInteraction.gd")
const NPC_SHOP = preload("res://scripts/npcs/NPCShopService.gd")
const NPC_SHOP_SETUP = preload("res://scripts/npcs/NPCShopSetup.gd")
const SHOP_COUNTER_RADIUS := 30.0
const SHOP_CATALOGS := {"general_store": "agriculture", "carpentry": "carpenter", "blacksmith": "blacksmith", "animal_shop": "animals", "tavern": "tavern", "fishing_shop": "fishing"}
const SHOP_ORIGIN := Vector2(36000, 36000)
const VILLAGE_ORIGIN := Vector2(24000, 24000)
const GATE_RADIUS := 36.0
const FOOT := Vector2(0, 28)
const ENTRY_RADIUS := 20.0
const ENTRY_HALF_WIDTH := 14.0
## Margem curta ao redor das paredes; o HUD é reservado separadamente.
const INTERIOR_MARGIN := 12.0
const INTERIOR_MAX_ZOOM := 3.0
var _world: Node2D
var _player: CharacterBody2D
var _controller: Node
var _clock: Node
var _camera: Camera2D
var _room: Node2D
var _room_id := ""
var _return_position := Vector2.ZERO
var _transitioning := false
var _camera_state: Dictionary = {}
var _origin := Vector2(50000, 50000)
var _entry_prompt: Label
var _village: Node2D
var _farm_transitions: Node2D
var _region_id: String = "farm"
var _region_banner: CanvasLayer
var _shop_room: Node2D
var _shop_id := ""
var _shop_return := Vector2.ZERO
var _trade_layer: CanvasLayer
var _trade_panel: Control
var _trade_owns_pause := false
var _npc_event_director: Node
var _event_location_elapsed := 0.0
var _event_location_inside: Dictionary = {}
# Uma tentativa automática por visita. Não encadeia o evento de 4 logo após o de 2.
var _event_entry_remaining := 0.0
var _event_entry_consumed := false

func setup(world: Node2D, player: CharacterBody2D, controller: Node, clock: Node) -> void:
	_world = world
	_player = player
	_controller = controller
	_clock = clock
	_camera = player.get_node_or_null("Camera2D") as Camera2D
	_npc_event_director = NPC_EVENT_DIRECTOR.new()
	_npc_event_director.name = "NPCEventDirector"
	add_child(_npc_event_director)
	_npc_event_director.call("setup", self, _player, _camera)
	add_to_group("map_manager")
	get_viewport().size_changed.connect(_fit_camera)
	_build_entry_prompt()
	_build_farm_gate()
	_region_banner = REGION_BANNER.new()
	add_child(_region_banner)
	map_changed.connect(NPCManager.on_social_map_changed)
	map_changed.connect(_on_event_map_changed)
	map_changed.connect(_announce_region)
	map_changed.connect(func(_id: String): NPCManager.sync_world_population.call_deferred())
	_restore_saved.call_deferred()
	_announce_initial.call_deferred()

func current_map_id() -> String:
	if in_shop(): return "village_" + _shop_id
	if in_village(): return _region_id
	return "farm" if _room_id.is_empty() else _room_id

## Mapa físico da instância, não o mapa lógico de residência do NPC.
## A fazenda permanece carregada quando se visita outra região ou interior.
func npc_scene_map_id(actor: Node2D) -> String:
	if not is_instance_valid(actor) or not is_instance_valid(_world) or not _world.is_ancestor_of(actor): return ""
	if in_shop() and _shop_room.is_ancestor_of(actor): return current_map_id()
	if inside() and is_instance_valid(_room) and _room.is_ancestor_of(actor): return _room_id
	if in_village() and _village.is_ancestor_of(actor): return _region_id
	return "farm"

## A vila já fica residente ao entrar em lojas. Mantém a caminhada física
## nela, sem recriar NPCs ou carregar interiores adicionais.
func npc_population_root(logical_map: String) -> Node2D:
	if not is_instance_valid(_world) or not _world.is_inside_tree(): return null
	if in_village() and logical_map == _region_id: return _village
	if current_map_id().trim_prefix("village_") != logical_map: return null
	if in_shop(): return _shop_room
	if in_village(): return _village
	if inside(): return _room
	return _world if logical_map == "farm" else null

## Retira da instância em execução os antigos NPCs de demonstração da vila.
## A cena no disco e os testes manuais da fazenda não são alterados.
func _prepare_npc_population(branch: Node) -> void:
	for child in branch.get_children():
		if child.has_method("is_manual_placement") and bool(child.call("is_manual_placement")) and not bool(child.get("keep_manual_in_managed_maps")) and str(child.get("manual_test_destination")).strip_edges().is_empty():
			branch.remove_child(child)
			child.free()
		else: _prepare_npc_population(child)

# Consulta somente leitura para representar animais na sala atualmente carregada.
func active_animal_room() -> Node2D:
	if inside() and is_instance_valid(_room) and not _room.is_queued_for_deletion(): return _room
	return null

func inside() -> bool:
	return not _room_id.is_empty()

## Nome legado: indica qualquer região externa à fazenda, para manter os bloqueios existentes.
func in_village() -> bool:
	return is_instance_valid(_village) and not _village.is_queued_for_deletion()

func in_shop() -> bool:
	return is_instance_valid(_shop_room) and not _shop_room.is_queued_for_deletion()

func active_shop_room() -> Node2D:
	return _shop_room if in_shop() else null

func _ready_site(id: String) -> bool:
	if not ROOMS.has(id): return false
	var info: Dictionary = BUILDINGS.snapshot().get(id, {})
	var site: Dictionary = info.get("site", {})
	return int(info.get("stage", -1)) == 3 and not site.is_empty() and not bool(site.get("provisional", true))

func _entrance(id: String) -> Marker2D:
	for candidate in get_tree().get_nodes_in_group("building_entrances"):
		var marker := candidate as Marker2D
		if is_instance_valid(marker) and not marker.is_queued_for_deletion() and str(marker.get_meta("building_id", "")) == id:
			return marker
	return null

# Acesso pela frente da porta social, a partir dos pés do jogador.
static func within_entrance(foot: Vector2, arrival: Vector2) -> bool:
	return absf(foot.x - arrival.x) <= ENTRY_HALF_WIDTH and foot.distance_to(arrival) <= ENTRY_RADIUS

func _near_entrance() -> Marker2D:
	if inside() or in_village() or not _can_transition(): return null
	var foot := _player.to_global(FOOT)
	var nearest: Marker2D = null
	var best := INF
	# Só há marcadores das construções concluídas; sem snapshots a cada frame.
	for candidate in get_tree().get_nodes_in_group("building_entrances"):
		var marker := candidate as Marker2D
		if not is_instance_valid(marker) or marker.is_queued_for_deletion() or not ROOMS.has(str(marker.get_meta("building_id", ""))): continue
		var arrival := marker.get_parent().get_node_or_null("ExteriorArrival") as Marker2D
		if not is_instance_valid(arrival) or not within_entrance(foot, arrival.global_position): continue
		var distance := foot.distance_squared_to(arrival.global_position)
		if distance < best:
			nearest = marker
			best = distance
	return nearest

func has_nearby_entrance() -> bool:
	return not _near_shop_counter().is_empty() or _near_village_gate() or not _near_shop().is_empty() or is_instance_valid(_near_entrance()) or is_instance_valid(_near_npc_dialogue())

# O clique direito sobre a porta não inicia obra, ferramenta ou transição.
func is_door_at(point: Vector2) -> bool:
	if inside() or in_village() or _transitioning: return false
	for candidate in get_tree().get_nodes_in_group("building_entrances"):
		var marker := candidate as Marker2D
		if is_instance_valid(marker) and not marker.is_queued_for_deletion() and Rect2(marker.global_position - Vector2(12, 20), Vector2(24, 32)).has_point(point): return true
	return false

func _build_entry_prompt() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 6
	add_child(layer)
	_entry_prompt = Label.new()
	_entry_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_entry_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_entry_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_entry_prompt.add_theme_font_size_override("font_size", 16)
	_entry_prompt.add_theme_color_override("font_color", Color("#ffe7bc"))
	_entry_prompt.add_theme_color_override("font_outline_color", Color("#302015"))
	_entry_prompt.add_theme_constant_override("outline_size", 5)
	layer.add_child(_entry_prompt)
	_entry_prompt.size = Vector2(390, 24)
	_entry_prompt.hide()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED and is_instance_valid(_entry_prompt): _entry_prompt.hide()

func _on_event_map_changed(_id: String) -> void:
	_event_location_inside.clear()
	_event_entry_remaining = 6.0
	_event_entry_consumed = false

func _process(delta: float) -> void:
	# A janela conta somente enquanto a entrada já estiver concluída e o jogador livre.
	if _event_entry_remaining > 0.0 and _can_transition():
		_event_entry_remaining = maxf(0.0, _event_entry_remaining - delta)
	_event_location_elapsed += delta
	if _event_location_elapsed >= 0.4:
		_event_location_elapsed = 0.0
		_check_map_entry_events()
		_check_location_events()
	if not is_instance_valid(_entry_prompt): return
	if get_tree().get_first_node_in_group("npc_interaction_active") != null:
		_entry_prompt.hide()
		return
	var catalog := _near_shop_counter()
	if not catalog.is_empty():
		var service := _counter_service(catalog)
		var key := OS.get_keycode_string(int(Settings.values.get("interact", KEY_F)))
		if CIVIC.is_service(catalog):
			_show_prompt("[%s] Atendimento" % key if bool(service["can_trade"]) else "[%s] Expediente / informações" % key)
			return
		if is_instance_valid(_counter_dialogue_actor(catalog)): _show_prompt("[%s] Conversar / loja" % key if bool(service["can_trade"]) else "[%s] Conversar" % key)
		elif bool(service["can_trade"]): _show_prompt("[%s] Comprar / vender" % key)
		elif service["code"] == "closed": _show_prompt("[%s] Loja fechada • Horários" % key)
		else: _show_prompt("[%s] Sem atendente • Info" % key)
		return
	var shop := _near_shop()
	if not shop.is_empty():
		_show_prompt("[%s] Entrar • %s" % [OS.get_keycode_string(int(Settings.values.get("interact", KEY_F))), SHOP_SCENES[shop]])
		return
	if _near_village_gate():
		_show_prompt("[%s] Ir para %s" % [OS.get_keycode_string(int(Settings.values.get("interact", KEY_F))), REGIONS.title(_near_region_target())])
		return
	var marker := _near_entrance()
	if not is_instance_valid(marker):
		var actor := _near_npc_dialogue()
		if is_instance_valid(actor):
			var info := NPCManager.definition(str(actor.get("npc_id")))
			_show_prompt("[%s] Conversar • %s" % [OS.get_keycode_string(int(Settings.values.get("interact", KEY_F))), str(info.get("name", "NPC"))])
		else:
			_entry_prompt.hide()
		return
	var key_name := OS.get_keycode_string(int(Settings.values.get("interact", KEY_F)))
	var title := "Galinheiro" if str(marker.get_meta("building_id", "")) == "coop" else "Estábulo"
	var caption := "[%s] Entrar • %s" % [key_name, title]
	_show_prompt(caption)

func _show_prompt(caption: String) -> void:
	if _entry_prompt.text != caption: _entry_prompt.text = caption
	var pos := _player.get_global_transform_with_canvas().origin - Vector2(195, 48)
	var view := get_viewport().get_visible_rect().size
	_entry_prompt.position = pos.clamp(Vector2.ZERO, (view - _entry_prompt.size).max(Vector2.ZERO))
	_entry_prompt.show()

# Prioridade sobre as interações de cama (que usam _unhandled_key_input).
func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or not event.is_action_pressed("interact"): return
	var catalog := _near_shop_counter()
	if not catalog.is_empty():
		get_viewport().set_input_as_handled()
		if CIVIC.is_service(catalog):
			_open_counter_shop.call_deferred(catalog)
			return
		var counter_actor := _counter_dialogue_actor(catalog)
		if is_instance_valid(counter_actor):
			_open_npc_dialogue.call_deferred(str(counter_actor.get("npc_id")), catalog)
		else:
			_open_counter_shop.call_deferred(catalog)
		return
	var shop := _near_shop()
	if not shop.is_empty():
		get_viewport().set_input_as_handled()
		_travel_shop.call_deferred(shop)
		return
	if _near_village_gate():
		get_viewport().set_input_as_handled()
		_travel_village.call_deferred()
		return
	var marker := _near_entrance()
	if not is_instance_valid(marker):
		var actor := _near_npc_dialogue()
		if is_instance_valid(actor):
			get_viewport().set_input_as_handled()
			_open_npc_dialogue.call_deferred(str(actor.get("npc_id")))
		return
	var id := str(marker.get_meta("building_id", ""))
	get_viewport().set_input_as_handled()
	_transition.call_deferred(id)

func _can_transition() -> bool:
	if _transitioning or _trade_owns_pause or get_tree().paused or get_tree().get_first_node_in_group("npc_event_active") != null or get_tree().get_first_node_in_group("npc_interaction_active") != null or not is_instance_valid(_player) or not is_instance_valid(_camera): return false
	if _player.has_method("is_mounted") and bool(_player.call("is_mounted")): return false
	var ui := get_tree().get_first_node_in_group("player_inventory_ui")
	if not is_instance_valid(ui) or bool(ui.get("inventory_visible")) or bool(ui.get("dragging")): return false
	return not bool(_controller.call("is_busy")) and get_tree().get_first_node_in_group("building_placement_active") == null

func _physics_process(_delta: float) -> void:
	if in_shop() and _can_transition():
		var foot := _shop_room.to_local(_player.to_global(FOOT))
		var exit: Rect2 = _shop_room.call("exit_zone")
		if exit.has_point(foot): _travel_shop.call_deferred("")
		return
	if inside() and _can_transition() and is_instance_valid(_room):
		var local_foot := _room.to_local(_player.to_global(FOOT))
		var zone: Rect2 = _room.call("exit_zone")
		if zone.has_point(local_foot): _transition.call_deferred("")

func _transition(id: String) -> void:
	if not _can_transition(): return
	if not id.is_empty():
		var marker := _near_entrance()
		if not is_instance_valid(marker) or str(marker.get_meta("building_id", "")) != id or not _ready_site(id): return
	if id.is_empty() and not inside(): return
	_transitioning = true
	if is_instance_valid(_entry_prompt): _entry_prompt.hide()
	add_to_group("map_transition_active")
	_player.velocity = Vector2.ZERO
	_player.call("update_animation", Vector2.ZERO)
	var fade := FADE.new()
	get_tree().root.add_child(fade)
	await fade.cover()
	if id.is_empty():
		_leave(true)
	elif not _enter(id):
		_controller.call("_say", "Não foi possível abrir o interior.")
	await get_tree().process_frame
	await fade.reveal()
	fade.queue_free()
	remove_from_group("map_transition_active")
	_transitioning = false

func _enter(id: String, local_foot: Variant = null) -> bool:
	if inside() or in_village() or not _ready_site(id) or not is_instance_valid(_camera): return false
	var packed := load(str(ROOMS[id])) as PackedScene
	if packed == null: return false
	var room := packed.instantiate() as Node2D
	if room == null: return false
	# Não abre uma sala de outra instalação, mesmo se uma cena for associada incorretamente.
	if str(room.get_meta("building_id", "")) != id:
		push_error("Interior incompatível com a construção: " + id)
		room.free()
		return false
	if not room.has_method("bounds") or not room.has_method("spawn_foot") or not room.has_method("valid_foot") or not room.has_method("exit_zone"):
		room.free()
		return false
	# Definir dimensões antes de _ready gerar piso, paredes e móveis.
	var info: Dictionary = BUILDINGS.snapshot().get(id, {})
	var level := clampi(int(info.get("level", 1)), 1, 3)
	room.set("room_size", BUILDING_DB.interior_size(id, level))
	room.set("building_level", level)
	_return_position = _player.global_position
	_camera_state = {"zoom": _camera.zoom, "left": _camera.limit_left, "right": _camera.limit_right, "top": _camera.limit_top, "bottom": _camera.limit_bottom, "smoothing": _camera.position_smoothing_enabled}
	_room = room
	_room.name = "ActiveInterior"
	_world.add_child(_room)
	_room.global_position = _origin
	_room_id = id
	add_to_group("interior_active")
	var spawn: Vector2 = _room.call("spawn_foot")
	if local_foot is Vector2 and bool(_room.call("valid_foot", local_foot)): spawn = local_foot
	_player.global_position = _room.to_global(spawn) - FOOT
	_camera.position_smoothing_enabled = false
	_fit_camera()
	_clock.call("set_interior", true)
	_camera.reset_smoothing()
	_camera.force_update_scroll()
	capture_location()
	map_changed.emit(current_map_id())
	return true

static func interior_zoom(view_size: Vector2, room_size: Vector2) -> float:
	var padded := room_size + Vector2.ONE * INTERIOR_MARGIN * 2.0
	return maxf(0.001, minf(INTERIOR_MAX_ZOOM, minf(view_size.x / padded.x, view_size.y / padded.y)))

# Projeção da sala na área livre acima do HUD, usada também no teste de regressão.
static func interior_view_layout(view_size: Vector2, room_bounds: Rect2, bottom_reserve: float) -> Dictionary:
	var reserve := clampf(bottom_reserve, 0.0, view_size.y * 0.70)
	var usable := Vector2(view_size.x, maxf(1.0, view_size.y - reserve))
	var zoom_value := interior_zoom(usable, room_bounds.size)
	return {"zoom": zoom_value, "center": room_bounds.get_center() + Vector2(0, reserve / (2.0 * zoom_value))}

func _fit_camera() -> void:
	if in_shop():
		_fit_shop_camera()
		return
	if in_village():
		_fit_village_camera()
		return
	if not inside() or not is_instance_valid(_room) or not is_instance_valid(_camera): return
	var size: Vector2 = get_viewport().get_visible_rect().size
	var bounds: Rect2 = _room.call("visual_bounds") if _room.has_method("visual_bounds") else _room.call("bounds")
	if size.x <= 1.0 or size.y <= 1.0: return
	var ui := get_tree().get_first_node_in_group("player_inventory_ui")
	var reserve := 110.0
	if is_instance_valid(ui) and ui.has_method("interior_hud_reserve"):
		reserve = float(ui.call("interior_hud_reserve", size))
	var layout := interior_view_layout(size, bounds, reserve)
	var zoom_value := float(layout["zoom"])
	_camera.zoom = Vector2.ONE * zoom_value
	# Limites iguais à área visível: enquadramento central, sem seguir os passos.
	var extents := size / zoom_value
	var center := _room.to_global(layout["center"])
	_camera.limit_left = floori(center.x - extents.x * 0.5)
	_camera.limit_right = ceili(center.x + extents.x * 0.5)
	_camera.limit_top = floori(center.y - extents.y * 0.5)
	_camera.limit_bottom = ceili(center.y + extents.y * 0.5)
	_camera.reset_smoothing()
	_camera.force_update_scroll()

func _leave(move_player: bool) -> void:
	if not inside(): return
	NPCManager.capture_population_travel()
	var entrance := _entrance(_room_id)
	var destination := _return_position
	if is_instance_valid(entrance):
		var arrival := entrance.get_parent().get_node_or_null("ExteriorArrival") as Marker2D
		if is_instance_valid(arrival):
			var candidate := arrival.global_position - FOOT
			var collider := _player.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if is_instance_valid(collider) and collider.shape != null:
				var query := PhysicsShapeQueryParameters2D.new()
				query.shape = collider.shape
				query.transform = Transform2D(collider.global_rotation, candidate + FOOT)
				query.exclude = [_player.get_rid()]
				query.collision_mask = _player.collision_mask
				if _player.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty(): destination = candidate
	if move_player: _player.global_position = destination
	_player.velocity = Vector2.ZERO
	_room_id = ""
	remove_from_group("interior_active")
	if is_instance_valid(_room):
		_room.hide()
		_room.queue_free()
	_room = null
	_camera.zoom = _camera_state["zoom"]
	_camera.limit_left = _camera_state["left"]
	_camera.limit_right = _camera_state["right"]
	_camera.limit_top = _camera_state["top"]
	_camera.limit_bottom = _camera_state["bottom"]
	_camera.position_smoothing_enabled = _camera_state["smoothing"]
	_camera_state.clear()
	_clock.call("set_interior", false)
	_camera.reset_smoothing()
	_camera.force_update_scroll()
	Saves.current.erase(SAVE_KEY)
	if move_player: capture_location()
	map_changed.emit(current_map_id())

# Chamado pela recuperação de sono enquanto a tela já está coberta.
func leave_for_sleep() -> void:
	if in_village():
		_leave_village()
	else:
		_leave(false)

func capture_location() -> void:
	if Saves.current.is_empty(): return
	if in_village():
		var local_foot := _shop_return if in_shop() else _village.to_local(_player.to_global(FOOT))
		var village_data := {"region_id": _region_id, "x": local_foot.x, "y": local_foot.y}
		if in_shop():
			var shop_foot := _shop_room.to_local(_player.to_global(FOOT))
			village_data["shop"] = _shop_id
			village_data["shop_x"] = shop_foot.x
			village_data["shop_y"] = shop_foot.y
		Saves.current[VILLAGE_SAVE_KEY] = village_data
		Saves.current.erase(SAVE_KEY)
		Saves.current["x"] = _return_position.x
		Saves.current["y"] = _return_position.y
		Saves.current["map"] = _world.scene_file_path
		Saves.current["position_saved"] = true
		return
	Saves.current.erase(VILLAGE_SAVE_KEY)
	if inside() and is_instance_valid(_room):
		var local_foot := _room.to_local(_player.to_global(FOOT))
		Saves.current[SAVE_KEY] = {"id": _room_id, "x": local_foot.x, "y": local_foot.y}
		# x/y legados continuam sendo uma posição segura na fazenda.
		Saves.current["x"] = _return_position.x
		Saves.current["y"] = _return_position.y
	else:
		Saves.current.erase(SAVE_KEY)
		Saves.current["x"] = _player.global_position.x
		Saves.current["y"] = _player.global_position.y
	Saves.current["map"] = _world.scene_file_path
	Saves.current["position_saved"] = true

func _restore_saved() -> void:
	var village_data: Variant = Saves.current.get(VILLAGE_SAVE_KEY, {})
	if village_data is Dictionary and not village_data.is_empty():
		var point := _saved_point(village_data)
		var saved_shop := str(village_data.get("shop", ""))
		var shop_point := _saved_point({"x": village_data.get("shop_x"), "y": village_data.get("shop_y")})
		var region_id := str(village_data.get("region_id", "village"))
		# O layout antigo é diferente: saves sem region_id entram no spawn novo.
		if not village_data.has("region_id"): point = Vector2(INF, INF)
		if _enter_region(region_id, "", point):
			if SHOP_SCENES.has(saved_shop): _enter_shop(saved_shop, shop_point)
			return
		Saves.current.erase(VILLAGE_SAVE_KEY)
	elif Saves.current.has(VILLAGE_SAVE_KEY):
		Saves.current.erase(VILLAGE_SAVE_KEY)
	var data: Variant = Saves.current.get(SAVE_KEY, {})
	if not data is Dictionary or data.is_empty(): return
	var id := str(data.get("id", ""))
	var x: Variant = data.get("x")
	var y: Variant = data.get("y")
	var point: Variant = null
	if (x is float or x is int) and (y is float or y is int):
		if is_finite(float(x)) and is_finite(float(y)): point = Vector2(float(x), float(y))
	if not _enter(id, point): Saves.current.erase(SAVE_KEY)

func _saved_point(data: Dictionary) -> Vector2:
	var x: Variant = data.get("x")
	var y: Variant = data.get("y")
	if (x is int or x is float) and (y is int or y is float):
		return Vector2(float(x), float(y))
	return Vector2(INF, INF)

func _announce_region(id: String) -> void:
	var title_text := REGIONS.title(id)
	if title_text.is_empty() and id.begins_with("village_"):
		title_text = str(SHOP_SCENES.get(id.trim_prefix("village_"), ""))
	if id == "coop": title_text = "Galinheiro"
	if id == "barn": title_text = "Estábulo"
	if is_instance_valid(_region_banner): _region_banner.call("announce", title_text)

func _announce_initial() -> void:
	if current_map_id() == "farm": _announce_region("farm")

func _build_farm_gate() -> void:
	# Caso tenha instanciado a cena manualmente, usa os marcadores editados.
	_farm_transitions = _world.get_node_or_null("MapTransitions") as Node2D
	if not is_instance_valid(_farm_transitions):
		var template := _world.get_node_or_null("FarmTransitionTemplate") as Node2D
		if not is_instance_valid(template):
			template = FARM_TRANSITIONS.instantiate() as Node2D
			_world.add_child(template)
		_farm_transitions = template.get_node_or_null("MapTransitions") as Node2D

func _region_points() -> Node2D:
	if in_village(): return _village.get_node_or_null("MapTransitions") as Node2D
	return _farm_transitions

func _near_region_target() -> String:
	if inside() or in_shop() or not _can_transition(): return ""
	var points := _region_points()
	if not is_instance_valid(points): return ""
	var foot := _player.to_global(FOOT)
	var best := GATE_RADIUS
	var target: String = ""
	for node in points.get_children():
		var marker := node as Marker2D
		if not is_instance_valid(marker): continue
		var id := str(marker.get_meta("target_map", ""))
		if id == current_map_id() or REGIONS.title(id).is_empty(): continue
		var distance := foot.distance_to(marker.global_position)
		if distance <= best:
			best = distance
			target = id
	return target

func _near_village_gate() -> bool:
	return not _near_region_target().is_empty()

func _arrival_marker(points: Node2D, from_id: String) -> Marker2D:
	if not is_instance_valid(points): return null
	for node in points.get_children():
		if node is Marker2D and str(node.get_meta("target_map", "")) == from_id:
			return node.get_node_or_null("Arrival") as Marker2D
	return null

func _travel_village() -> void:
	var target := _near_region_target()
	if target.is_empty(): return
	var from_id := current_map_id()
	_transitioning = true
	_entry_prompt.hide()
	add_to_group("map_transition_active")
	_player.velocity = Vector2.ZERO
	_player.call("update_animation", Vector2.ZERO)
	var fade := FADE.new()
	get_tree().root.add_child(fade)
	await fade.cover()
	if target == "farm":
		var marker := _arrival_marker(_farm_transitions, from_id)
		if is_instance_valid(marker): _return_position = marker.global_position - FOOT
		_leave_village()
	elif not _enter_region(target, from_id):
		_controller.call("_say", "Não foi possível abrir a região.")
	await get_tree().process_frame
	await fade.reveal()
	fade.queue_free()
	remove_from_group("map_transition_active")
	_transitioning = false

func _enter_region(id: String, from_id: String = "", saved_foot: Vector2 = Vector2(INF, INF)) -> bool:
	if inside() or in_shop() or id == "farm" or not is_instance_valid(_camera): return false
	var path := REGIONS.scene_path(id)
	if path.is_empty(): return false
	var packed := load(path) as PackedScene
	if packed == null: return false
	var region := packed.instantiate() as Node2D
	if region == null: return false
	for method in ["bounds", "spawn_foot", "valid_foot", "transition_points"]:
		if not region.has_method(method):
			region.free()
			return false
	# Sem dependência de assets da vila experimental; um único exterior ativo.
	var spawn: Vector2 = region.call("spawn_foot")
	var points := region.get_node_or_null("MapTransitions") as Node2D
	var arrival := _arrival_marker(points, from_id)
	if is_instance_valid(arrival):
		# A cena ainda está fora da árvore; usa as transformações locais.
		var gate := arrival.get_parent() as Node2D
		spawn = points.transform * (gate.transform * arrival.position)
	if bool(region.call("valid_foot", saved_foot)): spawn = saved_foot
	if not bool(region.call("valid_foot", spawn)):
		region.free()
		return false
	if not in_village():
		_return_position = _player.global_position
		_camera_state = {"zoom": _camera.zoom, "left": _camera.limit_left, "right": _camera.limit_right, "top": _camera.limit_top, "bottom": _camera.limit_bottom, "smoothing": _camera.position_smoothing_enabled}
	else:
		NPCManager.capture_population_travel()
		var previous := _village
		_village = null
		previous.hide()
		_world.remove_child(previous)
		previous.queue_free()
	# Mantém o Player de teste na cena editável, mas não cria uma segunda
	# instância do jogador/relógio ao carregar a região na partida.
	var embedded_player := region.get_node_or_null("Player") as CharacterBody2D
	if embedded_player != null and embedded_player.scene_file_path == "res://scenes/player/player.tscn":
		region.remove_child(embedded_player)
		embedded_player.free()
	var preview_camera := region.get_node_or_null("Camera2D") as Camera2D
	if is_instance_valid(preview_camera): preview_camera.enabled = false
	_prepare_npc_population(region)
	region.name = "ActiveRegion"
	region.position = _world.to_local(VILLAGE_ORIGIN)
	_region_id = id
	_village = region
	_world.add_child(region)
	if not is_in_group("village_active"): add_to_group("village_active")
	_player.global_position = region.to_global(spawn) - FOOT
	_player.velocity = Vector2.ZERO
	_fit_village_camera()
	_camera.make_current()
	_camera.reset_smoothing()
	_camera.force_update_scroll()
	capture_location()
	map_changed.emit(current_map_id())
	return true

func _fit_village_camera() -> void:
	if not in_village() or not is_instance_valid(_camera): return
	var bounds: Rect2 = _village.call("bounds")
	var top_left := _village.to_global(bounds.position)
	var bottom_right := _village.to_global(bounds.end)
	var view := get_viewport().get_visible_rect().size
	var zoom_value := maxf(float(_camera_state["zoom"].x), maxf(view.x / bounds.size.x, view.y / bounds.size.y))
	_camera.zoom = Vector2.ONE * zoom_value
	_camera.limit_left = floori(top_left.x)
	_camera.limit_top = floori(top_left.y)
	_camera.limit_right = ceili(bottom_right.x)
	_camera.limit_bottom = ceili(bottom_right.y)
	_camera.position_smoothing_enabled = bool(_camera_state["smoothing"])
	_camera.reset_smoothing()
	_camera.force_update_scroll()

func _leave_village() -> void:
	if not in_village(): return
	if in_shop(): _leave_shop()
	NPCManager.capture_population_travel()
	var village := _village
	_village = null
	_region_id = "farm"
	remove_from_group("village_active")
	_player.global_position = _return_position
	_player.velocity = Vector2.ZERO
	village.hide()
	village.queue_free()
	_camera.zoom = _camera_state["zoom"]
	_camera.limit_left = _camera_state["left"]
	_camera.limit_right = _camera_state["right"]
	_camera.limit_top = _camera_state["top"]
	_camera.limit_bottom = _camera_state["bottom"]
	_camera.position_smoothing_enabled = _camera_state["smoothing"]
	_camera_state.clear()
	_camera.reset_smoothing()
	_camera.force_update_scroll()
	capture_location()
	map_changed.emit(current_map_id())


# As lojas são independentes dos interiores de criação de animais.
func _shop_marker(id: String) -> Marker2D:
	# O segundo andar usa a mesma entrada externa da taverna no save.
	if id == "matilda_house": return _shop_marker("tavern")
	var required_region := "beach" if id == "fishing_shop" else "village"
	if not in_village() or _region_id != required_region: return null
	# A porta editável dos NPCs também é a entrada do jogador.
	var found: Marker2D = null
	for node in get_tree().get_nodes_in_group("npc_location_points"):
		if not node is Marker2D or node.is_queued_for_deletion() or not _village.is_ancestor_of(node): continue
		if str(node.get("map_id")) != required_region or str(node.get("marker_kind")) != "transition" or str(node.get("target_map_id")) != id: continue
		if found != null: return null # não escolher porta duplicada arbitrariamente
		found = node as Marker2D
	if found != null: return found
	var objects := _village.get_node_or_null("Objects")
	if objects == null: return null
	for node in objects.get_children():
		if str(node.get_meta("building_id", "")) == id:
			return node.get_node_or_null("Entrance") as Marker2D
	return null

func _near_shop() -> String:
	if not in_village() or not _can_transition(): return ""
	var foot := _player.to_global(FOOT)
	if in_shop():
		if _shop_id != "tavern": return ""
		var stairs := _shop_room.get_node_or_null("matilda_stairs") as Marker2D
		return "matilda_house" if is_instance_valid(stairs) and foot.distance_to(stairs.global_position) < 24.0 else ""
	var closest := ""
	var distance := 30.0
	for id in SHOP_SCENES:
		if id == "matilda_house": continue # apenas pela escada interna
		var marker := _shop_marker(str(id))
		if marker == null: continue
		var d := foot.distance_to(marker.global_position)
		if d < distance:
			distance = d
			closest = str(id)
	return closest

func _travel_shop(id: String) -> void:
	if not _can_transition(): return
	if id.is_empty():
		if not in_shop(): return
		var zone: Rect2 = _shop_room.call("exit_zone")
		if not zone.has_point(_shop_room.to_local(_player.to_global(FOOT))): return
	elif _near_shop() != id: return
	_transitioning = true
	_entry_prompt.hide()
	add_to_group("map_transition_active")
	_player.velocity = Vector2.ZERO
	_player.call("update_animation", Vector2.ZERO)
	var fade := FADE.new()
	get_tree().root.add_child(fade)
	await fade.cover()
	if id.is_empty():
		if _shop_id == "matilda_house":
			if not _enter_shop("tavern", Vector2(INF, INF), true):
				_controller.call("_say", "Não foi possível descer para a taverna.")
		else: _leave_shop()
	elif not _enter_shop(id, Vector2(INF, INF), in_shop()):
		_controller.call("_say", "Não foi possível abrir a loja.")
	await get_tree().process_frame
	await fade.reveal()
	fade.queue_free()
	remove_from_group("map_transition_active")
	_transitioning = false

func _enter_shop(id: String, saved_foot: Vector2 = Vector2(INF, INF), nested: bool = false) -> bool:
	if not in_village() or not SHOP_SCENES.has(id): return false
	if nested:
		if not in_shop() or not ((_shop_id == "tavern" and id == "matilda_house") or (_shop_id == "matilda_house" and id == "tavern")): return false
	elif in_shop(): return false
	var previous_room := _shop_room
	var previous_id := _shop_id
	var previous_return := _shop_return
	var marker := _shop_marker(id)
	if marker == null: return false
	var packed := load("res://scenes/world/village/interiors/%s.tscn" % id) as PackedScene
	if packed == null: return false
	var room := packed.instantiate() as Node2D
	if room == null: return false
	if str(room.get_meta("building_id", "")) != id:
		room.free()
		return false
	var destination := _village.to_local(marker.global_position)
	if not bool(_village.call("valid_foot", destination)):
		destination = _village.to_local(_player.to_global(FOOT))
	if not bool(_village.call("valid_foot", destination)): destination = _village.call("spawn_foot")
	if nested: NPCManager.capture_population_travel()
	_shop_return = previous_return if nested else destination
	_shop_room = room
	_shop_id = id
	_prepare_npc_population(room)
	room.name = "ActiveVillageShopNext" if nested else "ActiveVillageShop"
	room.position = _world.to_local(SHOP_ORIGIN)
	_world.add_child(room)
	var spawn: Vector2 = room.call("spawn_foot")
	if not bool(room.call("valid_foot", spawn)):
		room.free()
		_shop_room = previous_room
		_shop_id = previous_id
		_shop_return = previous_return
		return false
	if nested and is_instance_valid(previous_room):
		previous_room.hide()
		previous_room.queue_free()
		if id == "tavern":
			var stairs := room.get_node_or_null("matilda_stairs") as Marker2D
			if is_instance_valid(stairs):
				var landing := room.to_local(stairs.global_position) + Vector2(0, 32)
				if bool(room.call("valid_foot", landing)): spawn = landing
	# A vila V2.2.3 usa as cenas individuais e os marcadores já fornecidos.
	if room.get_node_or_null("NPCNavigationArea") == null:
		NPC_SHOP_SETUP.attach(room, id, catalog_for_building(id))
	var zone: Rect2 = room.call("exit_zone")
	if bool(room.call("valid_foot", saved_foot)) and not zone.has_point(saved_foot): spawn = saved_foot
	add_to_group("village_shop_active")
	_player.global_position = room.to_global(spawn) - FOOT
	_player.velocity = Vector2.ZERO
	_clock.call("set_interior", true)
	_fit_shop_camera()
	_camera.make_current()
	capture_location()
	map_changed.emit(current_map_id())
	return true

func _fit_shop_camera() -> void:
	if not in_shop() or not is_instance_valid(_camera): return
	var view := get_viewport().get_visible_rect().size
	if view.x <= 1.0 or view.y <= 1.0: return
	var bounds: Rect2 = _shop_room.call("visual_bounds")
	var ui := get_tree().get_first_node_in_group("player_inventory_ui")
	var reserve := 110.0
	if is_instance_valid(ui) and ui.has_method("interior_hud_reserve"):
		reserve = float(ui.call("interior_hud_reserve", view))
	var layout := interior_view_layout(view, bounds, reserve)
	var zoom_value := float(layout["zoom"])
	_camera.zoom = Vector2.ONE * zoom_value
	var extents := view / zoom_value
	var center := _shop_room.to_global(layout["center"])
	_camera.limit_left = floori(center.x - extents.x * 0.5)
	_camera.limit_right = ceili(center.x + extents.x * 0.5)
	_camera.limit_top = floori(center.y - extents.y * 0.5)
	_camera.limit_bottom = ceili(center.y + extents.y * 0.5)
	_camera.position_smoothing_enabled = false
	_camera.reset_smoothing()
	_camera.force_update_scroll()

func _leave_shop() -> void:
	_close_counter_shop()
	if not in_shop(): return
	NPCManager.capture_population_travel()
	var room := _shop_room
	_shop_room = null
	_shop_id = ""
	remove_from_group("village_shop_active")
	_player.global_position = _village.to_global(_shop_return) - FOOT
	_player.velocity = Vector2.ZERO
	room.hide()
	room.queue_free()
	_clock.call("set_interior", false)
	_fit_village_camera()
	capture_location()
	map_changed.emit(current_map_id())


# V1.6: expediente e atendimento físico para lojas com responsável cadastrado.
static func counter_in_range(foot: Vector2, customer: Vector2) -> bool:
	return foot.is_finite() and customer.is_finite() and foot.distance_squared_to(customer) <= SHOP_COUNTER_RADIUS * SHOP_COUNTER_RADIUS

static func catalog_for_building(id: String) -> String:
	return str(SHOP_CATALOGS.get(id, ""))

func _near_shop_counter() -> String:
	if not in_shop() or not _can_transition() or is_instance_valid(_trade_panel): return ""
	return _shop_counter_at_player()

func _shop_counter_at_player() -> String:
	if not in_shop() or not is_instance_valid(_player): return ""
	if CIVIC.is_service(_shop_id): return _shop_id if _civic_counter_in_range(_shop_id) else ""
	var catalog := catalog_for_building(_shop_id)
	if catalog.is_empty() or str(_shop_room.get_meta("shop_id", "")) != catalog: return ""
	if not _shop_room.has_method("customer_point"): return ""
	var point: Vector2 = _shop_room.call("customer_point")
	var foot := _shop_room.to_local(_player.to_global(FOOT))
	return catalog if counter_in_range(foot, point) else ""

func _civic_counter_in_range(id: String) -> bool:
	if not CIVIC.is_service(id) or not in_shop() or _shop_id != id or not is_instance_valid(_player): return false
	var marker := NPCManager.find_point(id, str(CIVIC.COUNTERS[id]))
	return is_instance_valid(marker) and _shop_room.is_ancestor_of(marker) and counter_in_range(_player.to_global(FOOT), marker.global_position)

func _civic_access(id: String) -> bool:
	return _civic_counter_in_range(id) and bool(_counter_service(id).get("can_trade", false))

func _shop_access(catalog: String) -> bool:
	return not catalog.is_empty() and _shop_counter_at_player() == catalog and bool(_counter_service(catalog).get("can_trade", false))

func _counter_service(catalog: String) -> Dictionary:
	if CIVIC.is_service(catalog): return CIVIC.status(catalog, NPC_DIALOGUE.context(_clock), _shop_room)
	return NPC_SHOP.status(catalog, NPC_DIALOGUE.context(_clock), _shop_room)

func _open_counter_shop(catalog: String) -> void:
	# Revalidação após o input deferido: nunca abre outra loja ou a distância.
	if catalog.is_empty() or _near_shop_counter() != catalog: return
	if not CIVIC.is_service(catalog) and Economy.shop_catalog(catalog).is_empty(): return
	var service := _counter_service(catalog)
	if not bool(service["can_trade"]):
		_controller.call("_say", str(service["message"]))
		return
	var ui := get_tree().get_first_node_in_group("player_inventory_ui")
	if not is_instance_valid(ui): return
	var inv = ui.get("manager")
	if not Economy._shipping_inventory_valid(inv):
		_controller.call("_say", "Inventário indisponível para negociar.")
		return
	var layer := CanvasLayer.new()
	layer.name = "VillageTradeLayer"
	layer.layer = 85
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	_trade_layer = layer
	var root := Control.new()
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel: Control = CIVIC_PANEL.new() if CIVIC.is_service(catalog) else SHOP_PANEL.new()
	_trade_panel = panel
	root.add_child(panel)
	panel.connect("closed", _release_counter_shop.bind(panel))
	panel.tree_exiting.connect(_release_counter_shop.bind(panel))
	_player.velocity = Vector2.ZERO
	_player.call("update_animation", Vector2.ZERO)
	_entry_prompt.hide()
	_trade_owns_pause = true
	get_tree().paused = true
	if CIVIC.is_service(catalog):
		panel.call("setup", catalog, _player, NPC_DIALOGUE.context(_clock), service, _civic_access.bind(catalog))
	else: panel.call("setup", ui, catalog, service, _shop_access.bind(catalog))

func _close_counter_shop() -> void:
	if is_instance_valid(_trade_panel):
		_trade_panel.call("close")
	elif _trade_owns_pause:
		_release_counter_shop(_trade_panel)

func _release_counter_shop(panel: Control) -> void:
	if panel != _trade_panel: return
	_trade_panel = null
	var layer := _trade_layer
	_trade_layer = null
	if is_instance_valid(layer) and not layer.is_queued_for_deletion():
		layer.queue_free()
	if _trade_owns_pause:
		_trade_owns_pause = false
		if is_inside_tree(): get_tree().paused = false

func _exit_tree() -> void:
	if _trade_owns_pause:
		_trade_owns_pause = false
		get_tree().paused = false


# V1.5: mantém a prioridade de portas, saídas e balcões da V1.9.
func _near_npc_dialogue() -> Node2D:
	if not _can_transition() or not NPCManager.has_world(): return null
	return NPC_INTERACTION.nearest(_player, _player.to_global(FOOT), current_map_id())

## Integração futura da campanha e dos gatilhos de localização: não inventa locais.
## O chamador precisa fornecer um evento existente e flags narrativas verificáveis.
func try_start_npc_event(id: String, event_id: String, trigger: String, story_flags: Dictionary = {}) -> bool:
	if trigger not in ["location", "story", "dialogue"] or not _can_transition(): return false
	var actor := NPCManager.active_actor(id) as Node2D
	if not is_instance_valid(actor) or not actor.is_visible_in_tree(): return false
	if npc_scene_map_id(actor) != current_map_id(): return false
	var ctx := NPC_DIALOGUE.context(_clock)
	ctx["player_map"] = NPC_INTERACTION.logical_map(current_map_id())
	ctx["npc_point"] = str(NPCManager.state(id).get("point", ""))
	ctx["story_flags"] = story_flags.duplicate(true)
	var selected: Dictionary = NPCManager.relationship_event_by_id(id, ctx, event_id, trigger)
	if selected.is_empty(): return false
	# O gatilho de diálogo continua disponível manualmente; a entrada automática
	# só pode forçar eventos explicitamente autorizados no catálogo.
	if trigger == "dialogue" and not bool(selected.get("auto_on_map_enter", false)): return false
	var panel := NPC_DIALOGUE.new()
	add_child(panel)
	if not panel.open_dialogue(id, ctx, null, Callable(), actor, event_id, trigger):
		panel.queue_free()
		return false
	_player.velocity = Vector2.ZERO
	_player.call("update_animation", Vector2.ZERO)
	_entry_prompt.hide()
	return true

## Gatilho por visita: espera a população física chegar. Em mapas externos,
## não arrasta o jogador através da vila para encontrar um NPC distante.
func _check_map_entry_events() -> void:
	if _event_entry_consumed or not _can_transition() or not NPCManager.has_world(): return
	var physical_map := current_map_id()
	var logical_map := NPC_INTERACTION.logical_map(physical_map)
	# O ponto dos lírios fica longe das entradas do lago. Mantém a checagem
	# de proximidade somente nesse mapa, sem ampliar os gatilhos anteriores.
	if _event_entry_remaining <= 0.0 and logical_map != "lake": return
	var ctx := NPC_DIALOGUE.context(_clock)
	ctx["player_map"] = logical_map
	for id in NPCManager.ids():
		# Consulta regras antes de procurar atores; apenas eventos opt-in.
		ctx["npc_point"] = str(NPCManager.state(id).get("point", ""))
		for event in NPCManager.relationship_event_offers(id, ctx, "dialogue"):
			if not bool(event.get("auto_on_map_enter", false)): continue
			if _event_entry_remaining <= 0.0 and not bool(event.get("auto_nearby", false)): continue
			var actor := NPCManager.active_actor(id) as Node2D
			if not is_instance_valid(actor) or not actor.is_visible_in_tree() or npc_scene_map_id(actor) != physical_map: continue
			if not actor.has_method("begin_event_control"): continue
			if not in_shop() and _player.to_global(FOOT).distance_to(Vector2(actor.call("navigation_foot_position"))) > 140.0: continue
			if try_start_npc_event(id, str(event["id"]), "dialogue"):
				_event_entry_consumed = true
				return

## Ativação automática por marcador: mantém a infraestrutura de localização existente.
func _check_location_events() -> void:
	if not _can_transition() or not NPCManager.has_world(): return
	var physical_map := current_map_id()
	var logical_map := NPC_INTERACTION.logical_map(physical_map)
	var ctx := NPC_DIALOGUE.context(_clock)
	ctx["player_map"] = logical_map
	var foot := _player.to_global(FOOT)
	var inside_now := {}
	var selected := {}
	for id in NPCManager.ids():
		var actor := NPCManager.active_actor(id) as Node2D
		if not is_instance_valid(actor) or not actor.is_visible_in_tree() or npc_scene_map_id(actor) != physical_map: continue
		ctx["npc_point"] = str(NPCManager.state(id).get("point", ""))
		for event in NPCManager.relationship_event_offers(id, ctx, "location"):
			if not bool(event.get("auto_start", false)): continue
			var point := str(event.get("trigger_point", ""))
			if point.is_empty(): continue
			var marker := NPCManager.find_point(logical_map, point)
			if not is_instance_valid(marker) or not marker.is_visible_in_tree(): continue
			var radius := clampf(float(event.get("trigger_radius", 40.0)), 12.0, 72.0)
			if foot.distance_squared_to(marker.global_position) <= radius * radius:
				var key := logical_map + ":" + id + ":" + str(event.get("id", ""))
				inside_now[key] = true
				if not _event_location_inside.has(key):
					_event_location_inside[key] = true
					if selected.is_empty(): selected = {"npc": id, "event": str(event.get("id", ""))}
	for key in _event_location_inside.keys():
		if not inside_now.has(key): _event_location_inside.erase(key)
	if not selected.is_empty(): try_start_npc_event(str(selected["npc"]), str(selected["event"]), "location")

func _counter_dialogue_actor(catalog: String) -> Node2D:
	var actor := _near_npc_dialogue()
	if not is_instance_valid(actor): return null
	var owner := str(_counter_service(catalog).get("owner", ""))
	return actor if not owner.is_empty() and owner == str(actor.get("npc_id")) else null

func _open_npc_dialogue(id: String, counter_catalog: String = "") -> void:
	if not _can_transition() or not _near_shop().is_empty() or _near_village_gate() or is_instance_valid(_near_entrance()): return
	var counter := _near_shop_counter()
	if counter != counter_catalog: return
	var actor := _near_npc_dialogue() if counter.is_empty() else _counter_dialogue_actor(counter)
	if not is_instance_valid(actor) or str(actor.get("npc_id")) != id: return
	var panel := NPC_DIALOGUE.new()
	add_child(panel)
	var shop_action := Callable()
	if not counter.is_empty() and bool(_counter_service(counter).get("can_trade", false)):
		shop_action = _open_counter_shop.bind(counter)
	if not panel.open_dialogue(id, NPC_DIALOGUE.context(_clock), null, shop_action, actor):
		panel.queue_free()
		return
	NPC_INTERACTION.face_player(actor, _player.to_global(FOOT))
	_player.velocity = Vector2.ZERO
	_player.call("update_animation", Vector2.ZERO)
	_entry_prompt.hide()
