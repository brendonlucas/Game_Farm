@tool
extends Marker2D
## Marcador reutilizável. O desenho existe apenas no editor; o ponto permanece
## disponível para NPCManager.find_point() durante o jogo.
const COLORS := {"point": Color("#83c779"), "activity": Color("#e4b454"), "transition": Color("#6baef0")}
const DIRECTIONS := {"down": Vector2.DOWN, "up": Vector2.UP, "left": Vector2.LEFT, "right": Vector2.RIGHT}

@export_group("Identificação")
@export var map_id := "village":
	set(value):
		map_id = value
		_editor_refresh()
@export var point_id := "":
	set(value):
		point_id = value
		_editor_refresh()
@export_enum("point", "activity", "transition") var marker_kind := "point":
	set(value):
		marker_kind = value
		_editor_refresh()
@export_group("Atividade")
## Metadados para a futura agenda. Não mudam a atividade do save nesta etapa.
@export var activity_id := "idle":
	set(value):
		activity_id = value
		_editor_refresh()
@export_enum("keep", "down", "left", "up", "right") var facing := "keep":
	set(value):
		facing = value
		_editor_refresh()
@export var activity_animation := "":
	set(value):
		activity_animation = value
		_editor_refresh()
@export_range(1, 16, 1) var capacity := 1
@export_group("Transição")
## O par de chegada será consumido pelo sistema de transições da V2.2.3.
@export var target_map_id := "":
	set(value):
		target_map_id = value
		_editor_refresh()
@export var target_point_id := "":
	set(value):
		target_point_id = value
		_editor_refresh()
@export_group("Visual no editor")
@export var show_editor_marker := true:
	set(value):
		show_editor_marker = value
		_editor_refresh()

func _enter_tree() -> void:
	if Engine.is_editor_hint():
		_editor_refresh()
		return
	if not map_id.strip_edges().is_empty() and not point_id.strip_edges().is_empty():
		add_to_group("npc_location_points")

func _exit_tree() -> void:
	if is_in_group("npc_location_points"): remove_from_group("npc_location_points")

func _editor_refresh() -> void:
	if Engine.is_editor_hint() and is_inside_tree():
		queue_redraw()
		update_configuration_warnings()

func marker_data() -> Dictionary:
	return {"map": map_id, "point": point_id, "kind": marker_kind, "activity": activity_id, "facing": facing, "animation": activity_animation, "capacity": capacity, "target_map": target_map_id, "target_point": target_point_id}

func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()
	if map_id.strip_edges().is_empty() or point_id.strip_edges().is_empty():
		warnings.append("Preencha Map Id e Point Id com identificadores únicos no mapa.")
	elif map_id != map_id.strip_edges() or point_id != point_id.strip_edges() or map_id.length() > 96 or point_id.length() > 96:
		warnings.append("Os IDs devem ter até 96 caracteres, sem espaços nas extremidades.")
	if marker_kind == "activity" and activity_id.strip_edges().is_empty():
		warnings.append("Informe o Activity Id da atividade.")
	if marker_kind == "transition":
		if target_map_id.strip_edges().is_empty() or target_point_id.strip_edges().is_empty():
			warnings.append("Informe Target Map Id e Target Point Id para a futura conexão.")
		elif target_map_id == map_id:
			warnings.append("A transição entre mapas deve apontar para outro mapa.")
	return warnings

func _draw() -> void:
	if not Engine.is_editor_hint() or not show_editor_marker: return
	var tint: Color = COLORS.get(marker_kind, COLORS["point"])
	var ink := Color("#25352e")
	draw_circle(Vector2.ZERO, 8.0, ink)
	if marker_kind == "activity":
		draw_rect(Rect2(-5, -5, 10, 10), tint)
	elif marker_kind == "transition":
		draw_colored_polygon(PackedVector2Array([Vector2(0, -7), Vector2(7, 0), Vector2(0, 7), Vector2(-7, 0)]), tint)
	else:
		draw_circle(Vector2.ZERO, 5.0, tint)
	draw_line(Vector2(-11, 0), Vector2(-8, 0), tint, 1.0)
	draw_line(Vector2(8, 0), Vector2(11, 0), tint, 1.0)
	if facing != "keep":
		var dir: Vector2 = DIRECTIONS.get(facing, Vector2.DOWN)
		var tip := dir * 17.0
		draw_line(dir * 8.0, tip, tint, 2.0)
		draw_line(tip, tip - dir * 5.0 + dir.orthogonal() * 3.0, tint, 2.0)
		draw_line(tip, tip - dir * 5.0 - dir.orthogonal() * 3.0, tint, 2.0)
	var title := "%s / %s" % [map_id, point_id if not point_id.is_empty() else "(sem ID)"]
	var detail := ""
	if marker_kind == "activity": detail = activity_id
	elif marker_kind == "transition": detail = "→ %s / %s" % [target_map_id, target_point_id]
	var font := ThemeDB.fallback_font
	var w := maxf(font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x, font.get_string_size(detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x)
	var h := 19.0 if detail.is_empty() else 33.0
	var label_pos := Vector2(13, -h - 5)
	draw_rect(Rect2(label_pos, Vector2(w + 10, h)), Color(0.10, 0.15, 0.12, 0.88))
	draw_rect(Rect2(label_pos, Vector2(w + 10, h)), tint, false, 1.0)
	draw_string(font, label_pos + Vector2(5, 13), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, tint)
	if not detail.is_empty():
		draw_string(font, label_pos + Vector2(5, 27), detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#e8e9e4"))
