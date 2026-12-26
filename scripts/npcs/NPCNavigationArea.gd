@tool
extends Node2D
## Uma área por mapa. Gera uma grade compartilhada a partir das colisões do cenário.
## O nó deve ter escala 1 e rotação 0. As consultas são feitas no tick de física.
const GROUP := "npc_navigation_areas"
const PLAYER_GROUP := "npc_navigation_player"
const MAX_CELLS := 32768
const BODY_RADIUS := 8.0
@export var map_id := "village":
	set(value):
		map_id = value
		_editor_refresh()
@export var bounds := Rect2(0, 0, 2048, 1536):
	set(value):
		bounds = value
		_dirty = true
		_editor_refresh()
@export_range(8, 32, 1) var cell_size := 16:
	set(value):
		cell_size = value
		_dirty = true
		_editor_refresh()
@export_flags_2d_physics var obstacle_mask := 1:
	set(value):
		obstacle_mask = value
		_dirty = true
		_editor_refresh()
## Raio de segurança, em pixels do mundo. Deve cobrir a colisão dos pés.
@export_range(2.0, 64.0, 0.5) var agent_radius := BODY_RADIUS:
	set(value):
		agent_radius = value
		_dirty = true
		_editor_refresh()
@export var show_editor_area := true:
	set(value):
		show_editor_area = value
		_editor_refresh()
var _grid := AStarGrid2D.new()
var _origin := Vector2.ZERO
var _size := Vector2i.ZERO
var _built := false
var _built_transform := Transform2D.IDENTITY
var _dirty := true
var _last_build_frame := -1
var _last_retry_invalidation := -3000
const RETRY_REBUILD_INTERVAL_MS := 3000

func _enter_tree() -> void:
	if Engine.is_editor_hint():
		_editor_refresh()
		return
	add_to_group(GROUP)

func _editor_refresh() -> void:
	if Engine.is_editor_hint() and is_inside_tree():
		queue_redraw()
		update_configuration_warnings()

func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()
	if map_id.strip_edges().is_empty(): warnings.append("Informe o Map Id da área.")
	if not bounds.has_area(): warnings.append("Bounds precisa ter largura e altura positivas.")
	if cell_size < 8 or cell_size > 32:
		warnings.append("Cell Size deve estar entre 8 e 32.")
	else:
		var cells := Vector2i(floori(bounds.size.x / cell_size), floori(bounds.size.y / cell_size))
		if cells.x <= 0 or cells.y <= 0 or cells.x * cells.y > MAX_CELLS:
			warnings.append("A grade deve ter de 1 a %d células. Ajuste Bounds ou Cell Size." % MAX_CELLS)
	if agent_radius < 2.0 or agent_radius > 64.0: warnings.append("Agent Radius deve estar entre 2 e 64 px.")
	if obstacle_mask == 0: warnings.append("Selecione a camada física de obstáculos.")
	if is_inside_tree() and (not global_transform.x.is_equal_approx(Vector2.RIGHT) or not global_transform.y.is_equal_approx(Vector2.DOWN)):
		warnings.append("A área e seus pais devem ter escala 1 e rotação 0.")
	return warnings

func _draw() -> void:
	if not Engine.is_editor_hint() or not show_editor_area or not bounds.has_area(): return
	var tint := Color("#b39be5")
	draw_rect(bounds, Color(tint.r, tint.g, tint.b, 0.045))
	draw_rect(bounds, tint, false, 1.5)
	var corner_size := 14.0
	for corner in [bounds.position, Vector2(bounds.end.x, bounds.position.y), bounds.end, Vector2(bounds.position.x, bounds.end.y)]:
		draw_circle(corner, 3.0, tint)
	var label := "NPC Navigation • %s • %d px • r %.1f" % [map_id, cell_size, agent_radius]
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	var origin := bounds.position + Vector2(5, -corner_size - 8)
	draw_rect(Rect2(origin, Vector2(width + 10, 20)), Color(0.12, 0.09, 0.19, 0.9))
	draw_string(font, origin + Vector2(5, 14), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, tint)

## Exceções por corpo: preserva a máscara física e as colisões do cenário.
## Chamado também durante a caminhada para reconhecer jogadores recém-instanciados.
static func ignore_player_for_actor(actor: CharacterBody2D) -> void:
	if not is_instance_valid(actor) or not actor.is_inside_tree(): return
	for node in actor.get_tree().get_nodes_in_group(PLAYER_GROUP):
		if not node is PhysicsBody2D or node == actor or node.is_queued_for_deletion(): continue
		var player := node as PhysicsBody2D
		if not actor.get_collision_exceptions().has(player):
			actor.add_collision_exception_with(player)

func invalidate() -> void:
	_dirty = true

## Tentativas de caminhada não precisam reconstruir a grade completa a cada falha.
## A invalidação explícita de cenário continua imediata.
func request_retry_rebuild() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_retry_invalidation < RETRY_REBUILD_INTERVAL_MS: return
	_last_retry_invalidation = now
	invalidate()

## Use após alterar as colisões de um mapa em tempo de execução.
## Não chamar fora de _physics_process (consultas ao espaço físico).
func _rebuild() -> bool:
	var frame := Engine.get_physics_frames()
	if _last_build_frame == frame: return _built and not _dirty
	_last_build_frame = frame
	_built = false
	if not global_transform.x.is_equal_approx(Vector2.RIGHT) or not global_transform.y.is_equal_approx(Vector2.DOWN):
		return false
	if cell_size < 8 or cell_size > 32 or obstacle_mask == 0 or agent_radius < 2.0 or agent_radius > 64.0: return false
	_size = Vector2i(floori(bounds.size.x / cell_size), floori(bounds.size.y / cell_size))
	if _size.x <= 0 or _size.y <= 0 or _size.x * _size.y > MAX_CELLS: return false
	_origin = to_global(bounds.position)
	_grid.region = Rect2i(Vector2i.ZERO, _size)
	_grid.cell_size = Vector2(cell_size, cell_size)
	_grid.offset = _origin + Vector2.ONE * float(cell_size) * 0.5
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	_grid.update()
	# update() pode não limpar os pontos se a configuração não mudou.
	_grid.fill_solid_region(_grid.region, false)
	var shape := CircleShape2D.new()
	# Cobertura conservadora de toda a célula (incluindo os cantos).
	shape.radius = agent_radius + float(cell_size) * 0.707107 + 0.15
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = obstacle_mask
	query.collide_with_areas = false
	query.collide_with_bodies = true
	# As exceções do CharacterBody2D não são herdadas por consultas ao espaço.
	var ignored: Array[RID] = []
	for node in get_tree().get_nodes_in_group(PLAYER_GROUP):
		if node is PhysicsBody2D and not node.is_queued_for_deletion():
			ignored.append((node as PhysicsBody2D).get_rid())
	query.exclude = ignored
	var space := get_world_2d().direct_space_state
	for y in range(_size.y):
		for x in range(_size.x):
			var cell := Vector2i(x, y)
			var center := _grid.get_point_position(cell)
			# Não permitir que os pés saiam da área configurada.
			var local := center - _origin
			var extent := Vector2(_size * cell_size)
			if local.x < agent_radius or local.y < agent_radius or local.x > extent.x - agent_radius or local.y > extent.y - agent_radius:
				_grid.set_point_solid(cell)
				continue
			query.transform = Transform2D(0.0, center)
			for hit in space.intersect_shape(query, 32):
				# Inclui obstáculos móveis, exceto o jogador explicitamente excluído.
				# Os NPCs têm collision_layer = 0 e não aparecem nesta consulta.
				_grid.set_point_solid(cell)
				break
	_built_transform = global_transform
	_built = true
	_dirty = false
	return true

func _cell_at(world_position: Vector2) -> Vector2i:
	var offset := (world_position - _origin) / float(cell_size)
	return Vector2i(floori(offset.x), floori(offset.y))

## Valida o segmento usando a mesma forma/máscara do CharacterBody2D.
## A transformação fictícia desloca o corpo inteiro, mantendo o offset dos pés.
func segment_clear(actor: CharacterBody2D, from_foot: Vector2, to_foot: Vector2) -> bool:
	if not is_instance_valid(actor): return true
	ignore_player_for_actor(actor)
	var motion := to_foot - from_foot
	if motion.length_squared() < 0.000001: return true
	var pose := actor.global_transform
	pose.origin += from_foot - Vector2(actor.call("navigation_foot_position"))
	return not actor.test_move(pose, motion, null, actor.safe_margin, false)

## Uma célula conservadora pode estar sólida mesmo com os pés em local livre.
## Busca centros próximos que possam ser alcançados SEM atravessar colisões.
func _endpoint_cells(point: Vector2, actor: CharacterBody2D, entering: bool) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var cell := _cell_at(point)
	if not is_instance_valid(actor):
		if not _grid.is_point_solid(cell): result.append(cell)
		return result
	var candidates: Array[Vector2i] = []
	for dy in range(-3, 4):
		for dx in range(-3, 4):
			var candidate := cell + Vector2i(dx, dy)
			if _grid.region.has_point(candidate) and not _grid.is_point_solid(candidate):
				candidates.append(candidate)
	candidates.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return point.distance_squared_to(_grid.get_point_position(a)) < point.distance_squared_to(_grid.get_point_position(b)))
	for candidate in candidates:
		var center := _grid.get_point_position(candidate)
		if segment_clear(actor, center if entering else point, point if entering else center):
			result.append(candidate)
			if result.size() >= 6: break
	return result

func route(start_world: Vector2, target: Vector2, actor: CharacterBody2D = null, avoid: PackedVector2Array = PackedVector2Array()) -> PackedVector2Array:
	if Engine.is_editor_hint(): return PackedVector2Array()
	if not global_transform.is_equal_approx(_built_transform): _dirty = true
	if (_dirty or not _built) and not _rebuild(): return PackedVector2Array()
	if not _grid.region.has_point(_cell_at(start_world)) or not _grid.region.has_point(_cell_at(target)): return PackedVector2Array()
	var extent := Vector2(_size * cell_size)
	for p in [start_world, target]:
		var local: Vector2 = p - _origin
		if local.x < agent_radius or local.y < agent_radius or local.x > extent.x - agent_radius or local.y > extent.y - agent_radius:
			return PackedVector2Array()
	# Bloqueios descobertos durante a caminhada valem apenas para esta consulta.
	var temporary: Array[Vector2i] = []
	for point in avoid:
		var cell := _cell_at(point)
		if _grid.region.has_point(cell) and not _grid.is_point_solid(cell):
			_grid.set_point_solid(cell, true)
			temporary.append(cell)
	var path := _route_between_endpoints(start_world, target, actor)
	for cell in temporary: _grid.set_point_solid(cell, false)
	return path

func _route_between_endpoints(start_world: Vector2, target: Vector2, actor: CharacterBody2D) -> PackedVector2Array:
	# Atalho só quando a colisão real confirma que o destino está livre.
	# Não pula os pontos da grade em trajetos longos.
	if is_instance_valid(actor) and start_world.distance_to(target) <= float(cell_size) and segment_clear(actor, start_world, target):
		return PackedVector2Array([target])
	var starts := _endpoint_cells(start_world, actor, false)
	var finishes := _endpoint_cells(target, actor, true)
	for start in starts:
		for finish in finishes:
			var path := _grid.get_point_path(start, finish)
			if path.is_empty(): continue
			if start_world.distance_to(path[0]) <= 0.05: path.remove_at(0)
			if path.is_empty() or path[path.size() - 1].distance_to(target) > 0.05: path.append(target)
			return path
	return PackedVector2Array()
