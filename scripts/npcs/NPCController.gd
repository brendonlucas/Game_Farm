extends CharacterBody2D
## Posição física transitória; o save guarda o último destino alcançado.
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const VISUAL = preload("res://scripts/npcs/NPCVisual.gd")
const NAV = preload("res://scripts/npcs/NPCNavigationArea.gd")
const GROUP := "npc_walk_actors"
const SOCIAL_BUBBLE = preload("res://scripts/npcs/NPCSocialBubble.gd")
const HOVER_SHADER = preload("res://scripts/npcs/NPCOutline.gdshader")
const MAX_RETRIES := 6
const RETRY_DELAY := 0.75
signal walk_finished(point_id: String, success: bool, reason: String)
signal event_walk_finished(point_id: String, success: bool, reason: String)
@export var npc_id := ""
@export var map_id := "village"
@export var preview_only := false
@export var show_debug_marker := false
@export var show_missing_sprite_marker := false
@export var use_scene_spawn := false
## Cenas individuais ficam no local colocado pelo editor até ativar as agendas.
@export var follow_schedule := false
## Mantém uma instância manual na vila/interior, em vez da população automática.
@export var keep_manual_in_managed_maps := false
## Teste opcional: caminha uma vez até o Point Id ao abrir o mapa, sem alterar o save.
@export var manual_test_destination := ""
## Em sprites com Auto Frame Layout, alinha a base do frame à colisão dos pés.
## Desative para preservar um posicionamento visual personalizado.
@export var align_auto_frame_to_feet := true
var _scene_spawn := Vector2.ZERO
var _authored_visual := false
@export_enum("down", "left", "up", "right") var initial_facing := "down"
@export_range(20.0, 180.0, 1.0) var walk_speed := 72.0
@export_flags_2d_physics var world_mask := 1
var _label: Label
var _hovered := false
var _hover_material: ShaderMaterial
var _hover_texture: Texture2D
var _original_material: Material
var visual: VISUAL
var _configured_path := ""
var _has_visual := false
var _record_point := ""
var _record_map := ""
var _preview_record := {}
var _target: Marker2D
var _target_id := ""
var _manual_walk := false
var _interaction_suspended := false
# Event-directed movement has its own path and never overwrites schedule/travel state.
var _event_controlled := false
var _event_facing := "down"
var _event_target_id := ""
var _event_target: Marker2D
var _event_requires_marker := false
var _event_nav: NAV
var _event_route := PackedVector2Array()
var _event_route_index := 0
var _event_elapsed := 0.0

var _social_paused := false
var _social_previous_status := "idle"
var _social_previous_facing := "down"
var _social_bubble: SOCIAL_BUBBLE
var _activity := "idle"
var _nav: NAV
var _path := PackedVector2Array()
var _path_index := 0
var _planned_target := Vector2.ZERO
var _needs_path := false
var _retry_timer := 0.0
var _stalled := 0.0
var _retries := 0
var _avoid := PackedVector2Array()
var _validated_index := -1
@export var show_debug_route := false
var navigation_status := "idle"

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 0 # não bloqueia o jogador nem outros NPCs nesta etapa
	collision_mask = world_mask
	NAV.ignore_player_for_actor(self)
	_scene_spawn = global_position
	if get_node_or_null("CollisionShape2D") == null:
		var feet := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = NAV.BODY_RADIUS
		feet.shape = shape
		add_child(feet)
	add_to_group(GROUP)
	set_physics_process(false)
	visual = get_node_or_null("AnimatedSprite2D") as VISUAL
	_authored_visual = visual != null
	if visual == null:
		visual = VISUAL.new()
		visual.name = "Visual"
		add_child(visual)
	# Mesmo Y-Sort do jogador, mas o layout automático da sprite não pode
	# desfazer o ponto de ordenação a cada troca de animação.
	y_sort_enabled = true
	_align_visual_depth()
	_configure_sort_parent.call_deferred()
	visual.set_facing(initial_facing)
	_hover_material = ShaderMaterial.new()
	_hover_material.shader = HOVER_SHADER
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.z_index = 1 # Nome/feedback não deve sumir atrás de uma bancada.
	_label.position = Vector2(-125, -91)
	_label.size = Vector2(250, 24)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_color_override("font_color", Color("#fff1cd"))
	_label.add_theme_color_override("font_outline_color", Color("#30251b"))
	_label.add_theme_constant_override("outline_size", 3)
	_label.add_theme_color_override("font_shadow_color", Color("#30251b"))
	_label.add_theme_constant_override("shadow_offset_x", 1)
	_label.add_theme_constant_override("shadow_offset_y", 1)
	add_child(_label)
	_preview_record = DB.initial_state(npc_id)
	if not preview_only:
		NPCManager.npc_changed.connect(_on_npc_changed)
		NPCManager.roster_changed.connect(_on_world_changed)
	refresh.call_deferred()
	if not manual_test_destination.strip_edges().is_empty(): _start_manual_test.call_deferred()

## Ordena a sprite pela posição física dos pés; não move corpo, forma ou destino.
func _align_visual_depth() -> void:
	if not is_instance_valid(visual): return
	visual.align_depth_origin(to_local(navigation_foot_position()), align_auto_frame_to_feet)

## Objetos e NPCs precisam compartilhar a mesma árvore de Y-Sort.
## Em mapas com agrupadores Node2D, liga os intermediários até a raiz já ordenada.
func _configure_sort_parent() -> void:
	var parent := get_parent() as Node2D
	if parent == null: return
	var branch: Array[Node2D] = []
	var ancestor: Node2D = parent
	while ancestor != null:
		if ancestor.y_sort_enabled:
			for group in branch: group.y_sort_enabled = true
			return
		branch.append(ancestor)
		ancestor = ancestor.get_parent() as Node2D
	# Mapas simples sem raiz configurada: ao menos os irmãos imediatos são ordenados.
	parent.y_sort_enabled = true

func _on_npc_changed(id: String) -> void:
	if id == npc_id: refresh()

func _on_world_changed() -> void:
	force_refresh()

func force_refresh() -> void:
	if _social_paused: NPCManager.stop_social_for(npc_id)
	cancel_walk()
	_record_point = ""
	_record_map = ""
	refresh()

## O modo manual não altera o mapa lógico nem o progresso social no save.
func is_manual_placement() -> bool:
	return use_scene_spawn and not follow_schedule and not preview_only

func interaction_map_id() -> String:
	if is_manual_placement():
		var maps := get_tree().get_first_node_in_group("map_manager")
		if is_instance_valid(maps) and maps.has_method("npc_scene_map_id"):
			return str(maps.call("npc_scene_map_id", self))
	return map_id

func refresh() -> void:
	if not is_instance_valid(visual): return
	var record := _preview_record if preview_only else NPCManager.state(npc_id)
	if record.is_empty():
		_hide_actor()
		return
	if is_manual_placement():
		_refresh_visual()
		return
	if str(record.get("map", "")) != map_id:
		_hide_actor()
		return
	var point := NPCManager.find_point(map_id, str(record["point"]))
	var home: Dictionary = DB.info(npc_id).get("home", {})
	var use_origin: bool = use_scene_spawn and map_id == str(home.get("map", "")) and str(record["point"]) == str(home.get("point", ""))
	if point == null and not use_origin:
		_hide_actor()
		return
	# Mudanças de amizade/diálogo não reiniciam uma caminhada em andamento.
	if _record_map != map_id or _record_point != str(record["point"]) or not visible:
		cancel_walk()
		if point != null:
			global_position += point.global_position - navigation_foot_position()
		else:
			global_position = _scene_spawn
		_record_map = map_id
		_record_point = str(record["point"])
	_refresh_visual()

func _refresh_visual() -> void:
	var info := DB.info(npc_id)
	var path := str(info.get("sprite", ""))
	if path != _configured_path or not _has_visual:
		_configured_path = path
		_has_visual = visual.configure(path, _authored_visual)
	visual.visible = _has_visual
	_label.text = str(info.get("name", npc_id))
	visible = _has_visual or show_debug_marker or show_missing_sprite_marker
	_update_marker()

func _hide_actor() -> void:
	if _social_paused: NPCManager.stop_social_for(npc_id)
	_clear_hover()
	cancel_walk()
	_record_map = ""
	_record_point = ""
	hide()

func set_facing(direction: String) -> void:
	if is_instance_valid(visual): visual.set_facing(direction)
	_update_marker()

func set_motion(actual_velocity: Vector2) -> void:
	if is_instance_valid(visual): visual.set_motion(actual_velocity)
	_update_marker()

## A origem do corpo pode não coincidir com os pés nas cenas individuais.
func navigation_foot_position() -> Vector2:
	var feet := get_node_or_null("CollisionShape2D") as CollisionShape2D
	return feet.global_position if is_instance_valid(feet) and not feet.disabled and feet.shape != null else global_position

## Limite conservador do raio da forma física, sem modificar a colisão original.
func restore_travel_position(feet: Vector2, facing: String) -> void:
	if not feet.is_finite(): return
	NAV.ignore_player_for_actor(self)
	# A posição pode ter sido estimada ou o cenário alterado durante o unload.
	# Mantém o último marcador seguro se a forma física não couber ali.
	var pose := global_transform
	pose.origin += feet - navigation_foot_position()
	if not test_move(pose, Vector2.ZERO, null, safe_margin, true):
		global_position = pose.origin
	set_facing(facing)

func navigation_required_radius() -> float:
	var feet := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if not is_instance_valid(feet) or feet.disabled or feet.shape == null: return 0.0
	var transform := feet.global_transform
	if feet.shape is CircleShape2D:
		return (feet.shape as CircleShape2D).radius * maxf(transform.x.length(), transform.y.length())
	var rect := feet.shape.get_rect()
	var radius := 0.0
	for corner in [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]:
		radius = maxf(radius, (transform.x * corner.x + transform.y * corner.y).length())
	return radius

func _find_navigation(logical_map: String) -> NAV:
	var found: NAV = null
	for node in get_tree().get_nodes_in_group(NAV.GROUP):
		if not node is NAV or node.is_queued_for_deletion(): continue
		var area := node as NAV
		if area.map_id != logical_map or not area.is_visible_in_tree(): continue
		if found != null: return null
		found = area
	return found

func _start_manual_test() -> void:
	# Aguarda o registro dos pontos, a atualização visual e as colisões do mapa.
	await get_tree().physics_frame
	if not is_inside_tree(): return
	await get_tree().physics_frame
	if not is_inside_tree() or not is_manual_placement(): return
	if not walk_manual_to_point(manual_test_destination.strip_edges()):
		push_warning("NPC %s: teste de navegação indisponível (%s)." % [npc_id, navigation_status])

func walk_manual_to_point(point_id: String) -> bool:
	if not is_manual_placement() or not is_visible_in_tree(): return false
	if get_tree().get_first_node_in_group("npc_interaction_active") != null: return false
	var logical := interaction_map_id()
	if logical.begins_with("village_"): logical = logical.trim_prefix("village_")
	return _begin_walk(logical, point_id, "idle", true)

func walk_to_point(point_id: String, activity: String = "idle") -> bool:
	if is_manual_placement(): return false
	if not is_visible_in_tree() or _record_map != map_id or activity.strip_edges().is_empty(): return false
	return _begin_walk(map_id, point_id, activity, false)

func _reject_walk(reason: String) -> bool:
	if not is_walking(): navigation_status = reason
	return false

func _begin_walk(logical_map: String, point_id: String, activity: String, manual: bool) -> bool:
	if _interaction_suspended or _social_paused or _event_controlled: return false
	if not DB.valid_destination(logical_map, point_id): return _reject_walk("invalid_destination")
	var marker := NPCManager.find_point(logical_map, point_id)
	if marker == null: return _reject_walk("missing_or_duplicate_point")
	var area := _find_navigation(logical_map)
	if area == null: return _reject_walk("missing_or_duplicate_navigation")
	if area.obstacle_mask != world_mask: return _reject_walk("obstacle_mask_mismatch")
	if navigation_required_radius() > area.agent_radius + 0.01: return _reject_walk("agent_radius_too_small")
	cancel_walk()
	_manual_walk = manual
	_target = marker
	_target_id = point_id
	_activity = activity
	_nav = area
	_retries = 0
	_avoid.clear()
	_validated_index = -1
	_stalled = 0.0
	_retry_timer = 0.0
	_needs_path = true
	navigation_status = "planning"
	set_physics_process(true)
	return true

## A direction action owns only the physical actor, not its schedule or saved destination.
func begin_event_control() -> bool:
	if preview_only or _event_controlled or not is_inside_tree() or not is_visible_in_tree() or is_queued_for_deletion(): return false
	if _social_paused: NPCManager.stop_social_for(npc_id)
	if _social_paused: return false
	_event_controlled = true
	_event_facing = visual.facing if is_instance_valid(visual) else initial_facing
	velocity = Vector2.ZERO
	set_motion(Vector2.ZERO)
	set_physics_process(false)
	return true

func event_walk_to_point(point_id: String) -> bool:
	if not _event_controlled or not _event_target_id.is_empty() or point_id.strip_edges().is_empty(): return false
	var logical := interaction_map_id()
	if logical.begins_with("village_"): logical = logical.trim_prefix("village_")
	var marker := NPCManager.find_point(logical, point_id)
	if not is_instance_valid(marker): return false
	return _begin_event_path(marker.global_position, point_id, marker)

## Destino físico transitório, validado pela mesma grade e colisão da rotina.
func event_walk_to_position(position_world: Vector2, action_id: String) -> bool:
	return _begin_event_path(position_world, action_id, null)

func _begin_event_path(position_world: Vector2, action_id: String, marker: Marker2D) -> bool:
	if not _event_controlled or not _event_target_id.is_empty() or action_id.is_empty() or not position_world.is_finite(): return false
	var logical := interaction_map_id().trim_prefix("village_")
	var area := _find_navigation(logical)
	if not is_instance_valid(area) or area.obstacle_mask != world_mask or navigation_required_radius() > area.agent_radius + 0.01: return false
	var route: PackedVector2Array = area.route(navigation_foot_position(), position_world, self, PackedVector2Array())
	if route.is_empty() and navigation_foot_position().distance_to(position_world) <= 0.2:
		route = PackedVector2Array([position_world])
	if route.is_empty(): return false
	_event_target_id = action_id
	_event_target = marker
	_event_requires_marker = is_instance_valid(marker)
	_event_nav = area
	_event_route = route
	_event_route_index = 0
	_event_elapsed = 0.0
	set_physics_process(true)
	return true

func _end_event_walk(success: bool, reason: String) -> void:
	var finished_id := _event_target_id
	_event_target_id = ""
	_event_target = null
	_event_requires_marker = false
	_event_nav = null
	_event_route.clear()
	_event_route_index = 0
	velocity = Vector2.ZERO
	set_motion(Vector2.ZERO)
	set_physics_process(false)
	event_walk_finished.emit(finished_id, success, reason)

func end_event_control() -> void:
	if not _event_controlled: return
	if not _event_target_id.is_empty(): _end_event_walk(false, "event_cancelled")
	_event_controlled = false
	velocity = Vector2.ZERO
	set_motion(Vector2.ZERO)
	set_facing(_event_facing)
	if _interaction_suspended or _social_paused or not is_inside_tree() or is_queued_for_deletion(): return
	# Re-plan the original schedule route from the new physical position.
	if is_walking():
		_path.clear()
		_path_index = 0
		_validated_index = -1
		_avoid.clear()
		_needs_path = true
		_retry_timer = 0.0
		_stalled = 0.0
		_retries = 0
		if is_instance_valid(_nav): _nav.request_retry_rebuild()
		navigation_status = "planning"
		set_physics_process(true)

func _event_physics(delta: float) -> void:
	if _event_target_id.is_empty(): return
	if not is_visible_in_tree() or not is_instance_valid(_event_nav) or not _event_nav.is_visible_in_tree() or (_event_requires_marker and (not is_instance_valid(_event_target) or not _event_target.is_visible_in_tree())):
		_end_event_walk(false, "event_destination_unavailable")
		return
	_event_elapsed += delta
	if _event_elapsed > 20.0:
		_end_event_walk(false, "event_timeout")
		return
	while _event_route_index < _event_route.size() and navigation_foot_position().distance_to(_event_route[_event_route_index]) <= 0.2:
		_event_route_index += 1
	if _event_route_index >= _event_route.size():
		_end_event_walk(true, "arrived")
		return
	var destination := _event_route[_event_route_index]
	if not _event_nav.segment_clear(self, navigation_foot_position(), destination):
		_end_event_walk(false, "event_path_blocked")
		return
	var offset := destination - navigation_foot_position()
	var step := offset.limit_length(walk_speed * delta)
	var before := global_position
	velocity = step / maxf(delta, 0.0001)
	var collision := move_and_collide(step)
	var actual := global_position - before
	set_motion(actual / maxf(delta, 0.0001))
	if collision != null and actual.dot(offset.normalized()) < step.length() - 0.05:
		_end_event_walk(false, "event_collision")
		return
	if actual.length_squared() <= 0.00001 and step.length_squared() > 0.01:
		_end_event_walk(false, "event_stalled")

func is_walking() -> bool:
	return not _target_id.is_empty()

func pending_point() -> String:
	return _target_id

## O horário pode mudar antes de alcançar o mesmo marcador (ex.: abrir loja).
## Atualiza apenas a atividade; não cancela nem reinicia o percurso físico.
func update_walk_activity(point_id: String, activity: String) -> bool:
	if not is_walking() or _manual_walk or _interaction_suspended or _social_paused or _target_id != point_id or activity.strip_edges().is_empty(): return false
	_activity = activity
	return true

## Interação não conclui nem cancela o destino lógico ou o teste manual.
func is_interaction_suspended() -> bool:
	return _interaction_suspended

func suspend_walk_for_interaction() -> void:
	if _interaction_suspended: return
	if _social_paused: NPCManager.stop_social_for(npc_id)
	_interaction_suspended = true
	velocity = Vector2.ZERO
	set_motion(Vector2.ZERO)
	set_physics_process(false)
	if is_walking(): navigation_status = "interacting"

func resume_walk_after_interaction() -> void:
	if not _interaction_suspended: return
	_interaction_suspended = false
	if _event_controlled: return
	if not is_inside_tree() or is_queued_for_deletion(): return
	# Um NPC parado (ou cujo destino foi legitimamente cancelado) não começa a andar.
	if not is_walking(): return
	# Replaneja a partir dos pés atuais; obstáculos podem ter mudado.
	_path.clear()
	_path_index = 0
	_validated_index = -1
	_avoid.clear()
	_needs_path = true
	_retry_timer = 0.0
	_stalled = 0.0
	_retries = 0
	if is_instance_valid(_nav) and not _nav.is_queued_for_deletion():
		_nav.request_retry_rebuild()
	navigation_status = "planning"
	set_physics_process(true)
	if show_debug_route: queue_redraw()

## Pausa social independente da interação com o jogador. Mantém a rota em memória.
func is_social_paused() -> bool:
	return _social_paused

## A direção usada em uma conversa é temporária, não faz parte da viagem salva.
func travel_facing() -> String:
	if _social_paused: return _social_previous_facing
	return visual.facing if is_instance_valid(visual) else initial_facing

func begin_social_pause(other_feet: Vector2) -> bool:
	if _social_paused or _interaction_suspended or _event_controlled or not is_inside_tree() or not is_visible_in_tree() or is_queued_for_deletion(): return false
	_social_paused = true
	_social_previous_status = navigation_status
	_social_previous_facing = visual.facing if is_instance_valid(visual) else initial_facing
	velocity = Vector2.ZERO
	set_motion(Vector2.ZERO)
	set_physics_process(false)
	face_social_target(other_feet)
	navigation_status = "socializing"
	return true

func face_social_target(other_feet: Vector2) -> void:
	if not _social_paused: return
	var direction := other_feet - navigation_foot_position()
	if direction.is_zero_approx(): return
	if absf(direction.x) > absf(direction.y):
		set_facing("right" if direction.x > 0.0 else "left")
	else:
		set_facing("down" if direction.y > 0.0 else "up")

func end_social_pause() -> void:
	if not _social_paused: return
	_social_paused = false
	hide_social_line()
	if not is_inside_tree() or is_queued_for_deletion() or _interaction_suspended: return
	set_facing(_social_previous_facing)
	navigation_status = _social_previous_status
	if is_walking():
		# Revalida o segmento atual, sem apagar posição, rota ou destino.
		_validated_index = -1
		set_physics_process(true)

func social_line_clear(other_feet: Vector2) -> bool:
	var area := _find_navigation(map_id)
	return is_instance_valid(area) and area.segment_clear(self, navigation_foot_position(), other_feet)

func show_social_line(message: String) -> void:
	if not _social_paused: return
	if not is_instance_valid(_social_bubble):
		_social_bubble = SOCIAL_BUBBLE.new()
		_social_bubble.name = "SocialBubble"
		_social_bubble.top_level = true
		add_child(_social_bubble)
	var anchor := navigation_foot_position() - Vector2(0, 78)
	if is_instance_valid(visual) and visual.has_drawable_frame():
		var texture := visual.sprite_frames.get_frame_texture(visual.animation, visual.frame)
		if texture != null:
			var dimensions := texture.get_size()
			var origin := visual.offset - (dimensions * 0.5 if visual.centered else Vector2.ZERO)
			if visual.flip_h: origin.x = -origin.x - dimensions.x
			if visual.flip_v: origin.y = -origin.y - dimensions.y
			anchor = visual.to_global(origin + Vector2(dimensions.x * 0.5, 0)) - Vector2(0, 12)
	_social_bubble.show_line(message, anchor)

func hide_social_line() -> void:
	if is_instance_valid(_social_bubble):
		_social_bubble.hide()

func cancel_walk() -> void:
	if _social_paused: NPCManager.stop_social_for(npc_id)
	_target = null
	_target_id = ""
	_manual_walk = false
	_nav = null
	_path = PackedVector2Array()
	_avoid.clear()
	_validated_index = -1
	_needs_path = false
	velocity = Vector2.ZERO
	set_motion(Vector2.ZERO)
	set_physics_process(false)
	navigation_status = "idle"
	if show_debug_route: queue_redraw()

func _finish(success: bool, reason: String) -> void:
	var id := _target_id
	var activity := _activity
	var manual := _manual_walk
	var marker := _target
	cancel_walk()
	if success:
		if is_instance_valid(marker) and marker.has_method("marker_data"):
			var data: Dictionary = marker.call("marker_data")
			var direction := str(data.get("facing", "keep"))
			if direction != "keep": set_facing(direction)
		if manual:
			pass # Movimento de teste não muda o registro lógico/social.
		elif preview_only:
			_preview_record["point"] = id
			_preview_record["activity"] = activity
			_record_point = id
		else:
			# A notificação de mudança não deve reposicionar o ator.
			var previous := _record_point
			_record_point = id
			if not NPCManager.complete_walk(npc_id, map_id, id, activity, self):
				_record_point = previous
				success = false
				reason = "save_unavailable"
	navigation_status = "arrived" if success else reason
	walk_finished.emit(id, success, reason)

func _retry(reason: String) -> void:
	velocity = Vector2.ZERO
	set_motion(Vector2.ZERO)
	if _retries >= MAX_RETRIES:
		if _manual_walk: push_warning("NPC %s: destino %s não alcançado (%s)." % [npc_id, _target_id, reason])
		_finish(false, reason)
		return
	_retries += 1
	_retry_timer = RETRY_DELAY
	_needs_path = true
	_stalled = 0.0
	navigation_status = "waiting"
	if is_instance_valid(_nav):
		if reason == "blocked":
			# Evita insistir na mesma célula que acabou de causar colisão.
			if _path_index < _path.size():
				_avoid.append(_path[_path_index])
				if _avoid.size() > 6: _avoid.remove_at(0)
			_nav.invalidate()
		else:
			# Obstáculos móveis podem sair do caminho enquanto esperamos.
			_avoid.clear()
			_nav.request_retry_rebuild()
	if show_debug_route: queue_redraw()

func _physics_process(delta: float) -> void:
	if _event_controlled:
		_event_physics(delta)
		return
	if _interaction_suspended or _social_paused: return
	NAV.ignore_player_for_actor(self)
	if not preview_only and NPCManager.is_managed_actor(self) and NPCManager.managed_travel_clock_stopped():
		if not velocity.is_zero_approx():
			velocity = Vector2.ZERO
			set_motion(Vector2.ZERO)
		return
	if not is_visible_in_tree():
		_finish(false, "map_hidden")
		return
	if not is_instance_valid(_target) or _target.is_queued_for_deletion() or not is_instance_valid(_nav) or _nav.is_queued_for_deletion():
		_finish(false, "destination_unloaded")
		return
	if not _target.is_visible_in_tree() or not _nav.is_visible_in_tree():
		_finish(false, "map_hidden")
		return
	if _retry_timer > 0.0:
		_retry_timer -= delta
		return
	if _needs_path:
		_planned_target = _target.global_position
		_path = _nav.route(navigation_foot_position(), _planned_target, self, _avoid)
		_path_index = 0
		_validated_index = -1
		_needs_path = false
		if _path.is_empty():
			_retry("no_path")
			return
		navigation_status = "walking"
	elif _target.global_position.distance_to(_planned_target) > 1.0:
		_needs_path = true
		return
	while _path_index < _path.size() and navigation_foot_position().distance_to(_path[_path_index]) <= 0.05:
		_path_index += 1
	if _path_index >= _path.size():
		_finish(true, "arrived")
		return
	# Teste físico do trecho antes de andar: captura mudanças desde o cálculo da grade.
	if _validated_index != _path_index:
		if not _nav.segment_clear(self, navigation_foot_position(), _path[_path_index]):
			_retry("blocked")
			return
		_validated_index = _path_index
	var offset := _path[_path_index] - navigation_foot_position()
	var step := offset.limit_length(walk_speed * delta)
	var before := global_position
	velocity = step / maxf(delta, 0.0001)
	var collision := move_and_collide(step)
	var actual := global_position - before
	set_motion(actual / maxf(delta, 0.0001))
	if show_debug_route: queue_redraw()
	if collision != null and actual.dot(offset.normalized()) < step.length() - 0.05:
		_retry("blocked")
		return
	if actual.dot(offset.normalized()) < minf(step.length() * 0.2, 0.1):
		_stalled += delta
		if _stalled >= 0.35: _retry("blocked")
	else:
		_stalled = 0.0

## Hover sem consultas físicas, leitura de imagens ou alterações de escala.
func _process(_delta: float) -> void:
	if preview_only or not is_visible_in_tree() or not is_instance_valid(visual) or not visual.visible or not visual.has_drawable_frame():
		_clear_hover()
		return
	var gui := get_viewport().gui_get_hovered_control()
	if is_instance_valid(gui) and gui.mouse_filter == Control.MOUSE_FILTER_STOP:
		_clear_hover()
		return
	var tex := visual.sprite_frames.get_frame_texture(visual.animation, visual.frame)
	if tex == null:
		_clear_hover()
		return
	var dimensions := tex.get_size()
	var origin := visual.offset - (dimensions * 0.5 if visual.centered else Vector2.ZERO)
	if visual.flip_h: origin.x = -origin.x - dimensions.x
	if visual.flip_v: origin.y = -origin.y - dimensions.y
	var bounds := Rect2(origin, dimensions)
	if not bounds.has_point(visual.get_local_mouse_position()):
		_clear_hover()
		return
	if not _hovered:
		_hovered = true
		_original_material = visual.material
		# Não substitui um material artístico já configurado manualmente.
		if _original_material == null: visual.material = _hover_material
		_update_marker()
	if _hover_texture != tex and visual.material == _hover_material:
		_hover_texture = tex
		var uv := Rect2(0, 0, 1, 1)
		if tex is AtlasTexture:
			var atlas_tex := tex as AtlasTexture
			if atlas_tex.atlas != null and atlas_tex.region.has_area():
				var atlas_size := atlas_tex.atlas.get_size()
				if atlas_size.x > 0.0 and atlas_size.y > 0.0:
					uv = Rect2(atlas_tex.region.position / atlas_size, atlas_tex.region.size / atlas_size)
		_hover_material.set_shader_parameter("frame_uv", Vector4(uv.position.x, uv.position.y, uv.end.x, uv.end.y))
		_hover_material.set_shader_parameter("outline_step", clampf(1.2 / maxf(absf(visual.global_scale.x), 0.01), 1.0, 6.0))
	var top := to_local(visual.to_global(origin + Vector2(dimensions.x * 0.5, 0)))
	_label.position = top - Vector2(_label.size.x * 0.5, 27.0)

func _clear_hover() -> void:
	if not _hovered: return
	_hovered = false
	_hover_texture = null
	if is_instance_valid(visual) and visual.material == _hover_material: visual.material = _original_material
	_original_material = null
	if is_instance_valid(_label): _label.position = Vector2(-125, -91)
	_update_marker()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED: _clear_hover()

func _missing_frame() -> bool:
	return not is_instance_valid(visual) or not visual.has_drawable_frame()

func _update_marker() -> void:
	if not is_instance_valid(_label): return
	var show_marker: bool = _hovered or show_debug_marker or (show_missing_sprite_marker and _missing_frame())
	if _label.visible != show_marker:
		_label.visible = show_marker
		queue_redraw()
	elif show_marker:
		queue_redraw()

func _draw() -> void:
	if show_debug_route:
		var route_points := debug_route()
		for i in range(route_points.size()):
			var point := to_local(route_points[i])
			draw_circle(point, 2.0, Color("#f6ce65"))
			if i > 0: draw_line(to_local(route_points[i - 1]), point, Color("#f6ce65"), 1.5)
	if not show_debug_marker and not (show_missing_sprite_marker and _missing_frame()): return
	draw_line(Vector2(-5, 0), Vector2(5, 0), Color("#67452c"), 3)
	if _missing_frame():
		draw_circle(Vector2(0, -12), 11, Color("#67452c"))
		draw_circle(Vector2(0, -12), 8, Color("#e6be77"))

## Cópia da rota restante para visualização de depuração.
func debug_route() -> PackedVector2Array:
	var points := PackedVector2Array()
	if is_walking() and not _needs_path:
		points.append(navigation_foot_position())
		for i in range(_path_index, _path.size()): points.append(_path[i])
	return points
