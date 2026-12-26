extends Node2D
## V1.2.4 — obras físicas, sprites sazonais e pontos de entrada.
const DB = preload("res://scripts/buildings/BuildingDatabase.gd")
const Buildings = preload("res://scripts/buildings/BuildingManager.gd")
const SITE_TEXTURES := {
	"coop": [preload("res://assets/world/buildings/stages/coop_0.png"), preload("res://assets/world/buildings/stages/coop_1.png"), preload("res://assets/world/buildings/stages/coop_2.png"), preload("res://assets/world/buildings/stages/coop_3.png")],
	"barn": [preload("res://assets/world/buildings/stages/barn_0.png"), preload("res://assets/world/buildings/stages/barn_1.png"), preload("res://assets/world/buildings/stages/barn_2.png"), preload("res://assets/world/buildings/stages/barn_3.png")]
}
const SEASONS = preload("res://scripts/world/SeasonRules.gd")
const FINAL_TEXTURES := {
	"coop": [preload("res://assets/world/buildings/stages/coop_3.png"), preload("res://assets/world/buildings/stages/coop_3_summer.png"), preload("res://assets/world/buildings/stages/coop_3_autumn.png"), preload("res://assets/world/buildings/stages/coop_3_winter.png")],
	"barn": [preload("res://assets/world/buildings/stages/barn_3.png"), preload("res://assets/world/buildings/stages/barn_3_summer.png"), preload("res://assets/world/buildings/stages/barn_3_autumn.png"), preload("res://assets/world/buildings/stages/barn_3_winter.png")]
}
var site_sprites: Dictionary = {}
var site_bodies: Dictionary = {}
var cached_season: int = -1
var manager: Node2D
var ui: Node
var selected := ""
var world_id := ""
var cell := Vector2i.ZERO
var rejection := ""
var cached_sites: Dictionary = {}
var cached_info: Dictionary = {}
var overlay: CanvasLayer
var banner: Label
var confirm_pending := false
var confirm_cell := Vector2i.ZERO
var status_message := ""
const CAMERA_SPEED := 480.0 # Pixels de tela por segundo, independente do zoom.
const START_ZOOM_FACTOR := 0.5
const MIN_ZOOM_FACTOR := 0.3
const MAX_ZOOM_FACTOR := 0.8
var build_camera: Camera2D
var previous_camera: Camera2D
var camera_bounds := Rect2()
var normal_zoom := 1.7
var camera_focused := true
const PREVIEW_REFRESH_MS := 100
const SITE_REFRESH_MS := 150
var _preview_next_ms := 0
var _site_next_ms := 0
var _preview_initialized := false
var _cached_action := ""

func setup(owner: Node2D) -> void:
	manager = owner
	z_index = 5
	z_as_relative = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	overlay = CanvasLayer.new()
	overlay.layer = 9
	add_child(overlay)
	banner = Label.new()
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	banner.add_theme_font_size_override("font_size", 15)
	banner.add_theme_color_override("font_color", Color("#fff1d5"))
	var background := StyleBoxFlat.new()
	background.bg_color = Color("#35271eee")
	background.border_color = Color("#a98150")
	background.set_border_width_all(2)
	background.set_corner_radius_all(5)
	background.content_margin_left = 10
	background.content_margin_right = 10
	background.content_margin_top = 5
	background.content_margin_bottom = 5
	banner.add_theme_stylebox_override("normal", background)
	overlay.add_child(banner)
	banner.hide()
	get_viewport().size_changed.connect(_layout)
	_layout()

func _layout() -> void:
	if not is_instance_valid(banner): return
	var view := get_viewport().get_visible_rect().size
	var width := minf(450.0, maxf(1.0, view.x - 24.0))
	banner.position = Vector2((view.x - width) * 0.5, 12)
	banner.size = Vector2(width, 88)
	if is_instance_valid(build_camera): _clamp_camera()

func active() -> bool:
	return not selected.is_empty()

func begin(id: String, owner_ui: Node) -> String:
	if active(): return "Já existe uma operação de construção."
	if Buildings.site_action(id).is_empty(): return "Esta construção não pode ser posicionada agora."
	if str(Saves.current.get("id", "")).is_empty(): return "Abra um mundo salvo para construir."
	if not _start_camera(): return "Câmera da fazenda indisponível."
	selected = id
	world_id = str(Saves.current.get("id", ""))
	ui = owner_ui
	confirm_pending = false
	status_message = ""
	_preview_initialized = false
	_preview_next_ms = 0
	_site_next_ms = 0
	_cached_action = ""
	add_to_group("building_placement_active")
	banner.show()
	return ""

func _end(message: String, success: bool = false) -> void:
	selected = ""
	confirm_pending = false
	status_message = ""
	_preview_initialized = false
	_site_next_ms = 0
	remove_from_group("building_placement_active")
	_restore_camera()
	banner.hide()
	queue_redraw()
	if is_instance_valid(manager) and is_instance_valid(manager.get("controller")):
		manager.get("controller").call("_say", message, success)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		camera_focused = false
		confirm_pending = false
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		camera_focused = true
	elif what == NOTIFICATION_PAUSED and active():
		_end("Operação cancelada.")

func _exit_tree() -> void:
	# Também restaura a câmera se a cena for removida sem confirmação.
	_restore_camera()
	# O corpo e seus filhos pertencem ao gerenciador para compartilhar o Y-sort.
	for id in site_bodies.keys():
		_remove_site(str(id))

func _start_camera() -> bool:
	previous_camera = get_viewport().get_camera_2d()
	var ground: Node2D = manager.get("ground") as Node2D
	if not is_instance_valid(previous_camera) or not is_instance_valid(ground): return false
	var used: Rect2i = ground.call("get_used_rect")
	if not used.has_area(): return false
	camera_bounds = manager.call("building_bounds", used)
	if not camera_bounds.has_area(): return false
	normal_zoom = maxf(0.01, previous_camera.zoom.x)
	var center := previous_camera.get_screen_center_position()
	build_camera = Camera2D.new()
	build_camera.name = "ConstructionCamera"
	build_camera.enabled = false
	build_camera.position_smoothing_enabled = false
	build_camera.zoom = Vector2.ONE * normal_zoom * START_ZOOM_FACTOR
	add_child(build_camera)
	build_camera.global_position = center
	camera_focused = get_window().has_focus()
	_clamp_camera()
	build_camera.enabled = true
	build_camera.make_current()
	build_camera.force_update_scroll()
	return true

func _restore_camera() -> void:
	if not is_instance_valid(build_camera):
		previous_camera = null
		return
	# A câmera original nunca teve zoom, posição ou opções modificadas.
	if is_instance_valid(previous_camera) and previous_camera.is_inside_tree() and not previous_camera.is_queued_for_deletion():
		previous_camera.make_current()
		previous_camera.reset_smoothing()
		previous_camera.force_update_scroll()
	build_camera.enabled = false
	build_camera.queue_free()
	build_camera = null
	previous_camera = null

static func bounded_center(center: Vector2, bounds: Rect2, screen: Vector2, zoom_value: float) -> Vector2:
	var half_view := screen / (2.0 * maxf(0.01, zoom_value))
	var lower := bounds.position + half_view
	var upper := bounds.end - half_view
	# Se a tela for maior que o mapa, centraliza aquele eixo.
	return Vector2(
		clampf(center.x, lower.x, upper.x) if lower.x <= upper.x else bounds.get_center().x,
		clampf(center.y, lower.y, upper.y) if lower.y <= upper.y else bounds.get_center().y
	)

func _clamp_camera() -> void:
	if not is_instance_valid(build_camera): return
	build_camera.global_position = bounded_center(build_camera.global_position, camera_bounds, get_viewport().get_visible_rect().size, build_camera.zoom.x)
	build_camera.force_update_scroll()

func _zoom_camera(direction: float) -> void:
	if not is_instance_valid(build_camera): return
	var next := clampf(build_camera.zoom.x * pow(1.15, direction), normal_zoom * MIN_ZOOM_FACTOR, normal_zoom * MAX_ZOOM_FACTOR)
	build_camera.zoom = Vector2.ONE * next
	_clamp_camera()

func _move_camera(delta: float) -> void:
	if not is_instance_valid(build_camera) or not camera_focused: return
	# Controles próprios: não dependem de ações de movimento do personagem.
	var right := Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
	var left := Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
	var down := Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)
	var up := Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)
	var direction := Vector2(float(right) - float(left), float(down) - float(up)).normalized()
	if not direction.is_zero_approx():
		build_camera.global_position += direction * CAMERA_SPEED * delta / build_camera.zoom.x
		_clamp_camera()

func _over_ui() -> bool:
	if is_instance_valid(banner) and banner.visible and banner.get_global_rect().has_point(get_viewport().get_mouse_position()): return true
	return not is_instance_valid(ui) or bool(manager.get("controller").call("_pointer_over_ui", ui))

func handle_input(event: InputEvent) -> void:
	if not active(): return
	if event is InputEventMouseButton:
		get_viewport().set_input_as_handled()
		if not event.pressed or not camera_focused: return
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_camera(1.0)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_camera(-1.0)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_end("Operação cancelada. Nenhum terreno alterado.")
		elif event.button_index == MOUSE_BUTTON_LEFT and not _over_ui():
			confirm_cell = manager.call("_cell_at", get_global_mouse_position())
			confirm_pending = true
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_end("Operação cancelada. Nenhum terreno alterado.")
		elif event.is_action_pressed("inventory") or event.keycode in [KEY_F9, KEY_0, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9]:
			get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:
	var now := Time.get_ticks_msec()
	if now >= _site_next_ms:
		_site_next_ms = now + SITE_REFRESH_MS
		var sites := Buildings.real_sites() if str(Saves.current.get("id", "")) == str(manager.get("world_id")) else {}
		var info := Buildings.snapshot() if not sites.is_empty() else {}
		var season := maxi(0, SEASONS.NAMES.find(str(Saves.current.get("season", "Primavera"))))
		if sites != cached_sites or info != cached_info or season != cached_season:
			cached_sites = sites
			cached_info = info
			cached_season = season
			_sync_site_sprites()
			queue_redraw()
	if not active(): return
	if not is_instance_valid(ui) or world_id != str(Saves.current.get("id", "")) or bool(ui.get("inventory_visible")):
		_end("Operação encerrada.")
		return
	_move_camera(delta)
	var next_cell: Vector2i = manager.call("_cell_at", get_global_mouse_position())
	# Atualiza ao mudar de célula; parado, só revalida 10 vezes por segundo.
	# A câmera continua fluida a cada tick, independentemente da validação.
	if not _preview_initialized or next_cell != cell or now >= _preview_next_ms:
		_cached_action = Buildings.site_action(selected)
		if _cached_action.is_empty():
			_end("Operação encerrada.")
			return
		var next_rejection := str(manager.call("building_rejection", selected, next_cell))
		var visual_changed := not _preview_initialized or next_cell != cell or next_rejection != rejection
		cell = next_cell
		rejection = next_rejection
		_preview_initialized = true
		_preview_next_ms = now + PREVIEW_REFRESH_MS
		if visual_changed: queue_redraw()
	if confirm_pending:
		confirm_pending = false
		# Nunca usa o resultado visual armazenado para gravar uma construção.
		var reason := str(manager.call("building_rejection", selected, confirm_cell))
		if reason.is_empty():
			var result := Buildings.commit_site(selected, confirm_cell)
			if bool(result.get("ok", false)):
				# Atualiza imediatamente após confirmar, inclusive a colisão do local antigo.
				cached_sites = Buildings.real_sites()
				cached_info = Buildings.snapshot()
				_sync_site_sprites()
				_end(str(result["message"]), true)
				return
			reason = str(result["message"])
		status_message = reason
		_preview_next_ms = 0
	var mode := "Mover" if _cached_action == "move" else "Posicionar"
	var dims: Vector2i = DB.DEFINITIONS[selected]["cells"]
	var message := rejection if not rejection.is_empty() else "Terreno livre"
	if not status_message.is_empty():
		if not rejection.is_empty(): message = rejection
		else: status_message = ""
	var next_text := "%s: %s (%d × %d)\n%s • (%d, %d)\nWASD/setas: câmera | Roda: zoom\nEsquerdo: confirmar | Direito/Esc: cancelar" % [mode, DB.DEFINITIONS[selected]["name"], dims.x, dims.y, message, cell.x, cell.y]
	if banner.text != next_text: banner.text = next_text

# Usa exclusivamente os snapshots já atualizados pelo modo de construção.
# Não acrescenta consultas ao terreno nem varreduras por célula/frame.
static func stage_texture(id: String, stage: int, season: int = 0) -> Texture2D:
	if not SITE_TEXTURES.has(id) or stage < 0 or stage > 3: return null
	if stage == 3: return FINAL_TEXTURES[id][clampi(season, 0, 3)] as Texture2D
	return SITE_TEXTURES[id][stage] as Texture2D

# Ponto da porta social, alinhado ao desenho (não ao portão de animais).
# As coordenadas são relativas à largura reservada e ao pé do sprite.
static func entrance_offset(id: String, size: Vector2) -> Vector2:
	return Vector2(size.x * (-0.18 if id == "coop" else -0.30), -size.x * 0.085)

func collision_rid(id: String) -> RID:
	var body := site_bodies.get(id) as StaticBody2D
	return body.get_rid() if is_instance_valid(body) else RID()

func _remove_site(id: String) -> void:
	var body := site_bodies.get(id) as StaticBody2D
	if is_instance_valid(body) and not body.is_queued_for_deletion():
		body.hide()
		body.collision_layer = 0
		body.queue_free()
	site_bodies.erase(id)
	site_sprites.erase(id)

func _sync_site_sprites() -> void:
	if not is_instance_valid(manager): return
	for id in site_bodies.keys():
		if not cached_sites.has(id): _remove_site(str(id))
	for id in cached_sites:
		var data: Dictionary = cached_info.get(id, {})
		var stage := int(data.get("stage", -1))
		var texture := stage_texture(str(id), stage, cached_season)
		if texture == null:
			_remove_site(str(id))
			continue
		var body := site_bodies.get(id) as StaticBody2D
		var sprite := site_sprites.get(id) as Sprite2D
		if not is_instance_valid(body):
			body = StaticBody2D.new()
			body.name = "ConstructionSite_" + str(id)
			body.collision_layer = 1
			body.collision_mask = 0
			body.set_meta("building_id", str(id))
			var collision := CollisionShape2D.new()
			collision.name = "Footprint"
			collision.shape = RectangleShape2D.new()
			body.add_child(collision)
			sprite = Sprite2D.new()
			sprite.name = "BuildingSprite"
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sprite.centered = false
			body.add_child(sprite)
			var entrance := Marker2D.new()
			entrance.name = "Entrance"
			body.add_child(entrance)
			var arrival := Marker2D.new()
			arrival.name = "ExteriorArrival"
			body.add_child(arrival)
			manager.add_child(body)
			site_bodies[id] = body
			site_sprites[id] = sprite
		var rect: Rect2 = manager.call("building_bounds", cached_sites[id])
		var pixel_size := texture.get_size()
		body.global_position = Vector2(rect.get_center().x, rect.end.y)
		body.global_scale = Vector2.ONE
		# O telhado pode passar da área reservada visualmente, mas não tem colisão.
		# Escala uniforme, mantendo a perspectiva aprovada sem achatar o prédio.
		sprite.texture = texture
		sprite.offset = Vector2(-pixel_size.x * 0.5, -pixel_size.y)
		sprite.scale = Vector2.ONE * (rect.size.x / pixel_size.x)
		var collision := body.get_node("Footprint") as CollisionShape2D
		var shape := collision.shape as RectangleShape2D
		var solid_size := (rect.size - Vector2(4, 4)).max(Vector2.ONE)
		if shape.size != solid_size: shape.size = solid_size
		collision.position = Vector2(0, -rect.size.y * 0.5)
		var entrance := body.get_node("Entrance") as Marker2D
		var arrival := body.get_node("ExteriorArrival") as Marker2D
		entrance.position = entrance_offset(str(id), rect.size)
		arrival.position = Vector2(entrance.position.x, 12.0)
		body.set_meta("building_ready", stage == 3)
		if stage == 3:
			if not entrance.is_in_group("building_entrances"): entrance.add_to_group("building_entrances")
			entrance.set_meta("building_id", str(id))
		else:
			if entrance.is_in_group("building_entrances"): entrance.remove_from_group("building_entrances")

# Consulta leve para a etapa de interiores. Não executa transição nesta versão.
func entrance_at(point: Vector2) -> String:
	for id in site_bodies:
		var body := site_bodies[id] as StaticBody2D
		if not is_instance_valid(body) or not bool(body.get_meta("building_ready", false)): continue
		var entrance := body.get_node("Entrance") as Marker2D
		if Rect2(entrance.global_position - Vector2(12, 20), Vector2(24, 32)).has_point(point): return str(id)
	return ""

func _local_bounds(area: Rect2i) -> Rect2:
	var rect: Rect2 = manager.call("building_bounds", area)
	return Rect2(to_local(rect.position), rect.size)

func _draw() -> void:
	# A arte permanece no mapa; grade, contorno e legendas só no modo de obra.
	if not is_instance_valid(manager) or not active(): return
	var font := ThemeDB.fallback_font
	for id in cached_sites:
		var rect := _local_bounds(cached_sites[id])
		var tint := Color("#ba9758")
		if active() and id == selected: tint = Color("#9bb9cb")
		draw_rect(rect, Color(tint.r, tint.g, tint.b, 0.12))
		draw_rect(rect, tint, false, 1.5)
		for p in [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]:
			draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), tint)
		var data: Dictionary = cached_info.get(id, {})
		var caption := str(DB.DEFINITIONS[id]["name"]) + " • " + str(data.get("status_name", "Terreno reservado"))
		draw_string_outline(font, rect.position + Vector2(1, -4), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 3, Color("#35271e"))
		draw_string(font, rect.position + Vector2(1, -4), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#fff0cf"))
	if not active(): return
	var area := DB.footprint(selected, cell)
	var rect := _local_bounds(area)
	var tint := Color("#81de79") if rejection.is_empty() else Color("#f46b60")
	draw_rect(rect, Color(tint.r, tint.g, tint.b, 0.28))
	var tile := rect.size / Vector2(area.size)
	for x in range(1, area.size.x):
		var px := rect.position.x + tile.x * x
		draw_line(Vector2(px, rect.position.y), Vector2(px, rect.end.y), Color(tint.r, tint.g, tint.b, 0.6))
	for y in range(1, area.size.y):
		var py := rect.position.y + tile.y * y
		draw_line(Vector2(rect.position.x, py), Vector2(rect.end.x, py), Color(tint.r, tint.g, tint.b, 0.6))
	draw_rect(rect, tint, false, 2)
