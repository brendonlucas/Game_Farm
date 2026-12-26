extends Node2D
## Laboratório isolado: relógio simulado, sem TimeSystem, sem gravação em disco.
const DEMO_ID := "npc_schedule_preview_v1_4"
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
@export var manual_test := false
var _previous: Dictionary = {}
var _owns_world := false
var context := {"minute": 360, "absolute_day": 1, "season": "Primavera", "weather": "Ensolarado"}
var running := false
var _elapsed := 0.0
var _tick := 0.0

func _enter_tree() -> void:
	if manual_test: return
	# Não tocar em uma partida já ativa (por exemplo se a cena for instanciada nela).
	if NPCManager.has_world(): return
	_previous = Saves.current.duplicate(true)
	Saves.current = {"id": DEMO_ID}
	_owns_world = true
	Saves.world_changed.emit()

func _ready() -> void:
	if not _owns_world:
		set_process(false)
		set_process_unhandled_key_input(false)
		if not manual_test: $Help.text = "Abra esta cena diretamente por F6, sem uma partida ativa."

func _exit_tree() -> void:
	if _owns_world and str(Saves.current.get("id", "")) == DEMO_ID:
		Saves.current = _previous
		Saves.world_changed.emit()

func _process(delta: float) -> void:
	if not _owns_world or str(Saves.current.get("id", "")) != DEMO_ID: return
	if running:
		_elapsed += delta
		if _elapsed >= 0.8:
			_elapsed -= 0.8
			_advance(10)
	_tick += delta
	if _tick >= 0.25:
		_tick = 0.0
		NPCManager.tick_schedules(context)
		_update_labels()
	queue_redraw()

func _advance(minutes: int) -> void:
	context["minute"] = int(context["minute"]) + minutes
	if int(context["minute"]) >= 1560:
		context["minute"] = 360
		context["absolute_day"] = int(context["absolute_day"]) + 1
		context["season"] = SCHEDULE.SEASONS[posmod(floori(float(int(context["absolute_day"]) - 1) / 28.0), 4)]

func _update_labels() -> void:
	var minute := posmod(int(context["minute"]), 1440)
	var days := ["Seg", "Ter", "Qua", "Qui", "Sex", "Sáb", "Dom"]
	$Clock.text = "%02d:%02d  |  %s  |  %s  |  %s  |  %s" % [floori(float(minute) / 60.0), minute % 60, days[SCHEDULE.weekday(context)], context["season"], context["weather"], "relógio rodando" if running else "hora fixa"]
	var lines := PackedStringArray()
	for id in ["test_merchant", "test_resident"]:
		var state := NPCManager.state(id)
		var goal := NPCManager.routine_info(id)
		lines.append("%s: %s / %s  →  %s (%s)" % ["Comerciante" if id == "test_merchant" else "Moradora", state.get("map", "-"), state.get("point", "-"), goal.get("point", "-"), goal.get("status", "-")])
	$Status.text = "\n".join(lines)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_1: context["minute"] = 360
		KEY_2: context["minute"] = 480
		KEY_3: context["minute"] = 600
		KEY_4: context["minute"] = 1080
		KEY_5: context["minute"] = 1260
		KEY_SPACE: running = not running
		KEY_RIGHT: _advance(30)
		KEY_C:
			context["weather"] = SCHEDULE.WEATHER[(SCHEDULE.WEATHER.find(context["weather"]) + 1) % 4]
		KEY_D:
			context["absolute_day"] = int(context["absolute_day"]) - SCHEDULE.weekday(context) + (0 if SCHEDULE.weekday(context) == 6 else 6)
		KEY_I:
			# Mantém o dia da semana: 84 dias (3 estações) são múltiplo de sete.
			var day := int(context["absolute_day"])
			var winter: bool = context["season"] == "Inverno"
			context["absolute_day"] = posmod(day - 1, 28) + 1 + (0 if winter else 84)
			context["season"] = "Primavera" if winter else "Inverno"
		_:
			return
	get_viewport().set_input_as_handled()

func _draw() -> void:
	draw_rect(Rect2(12, 12, 1000, 650), Color("#282f25"))
	draw_rect(Rect2(48, 160, 680, 410), Color("#77955a"))
	draw_rect(Rect2(760, 160, 224, 410), Color("#b88f63"))
	for y in range(160, 570, 16):
		draw_line(Vector2(48, y), Vector2(728, y), Color(0.15, 0.22, 0.13, 0.12))
	var wall := Rect2(320, 255, 112, 184)
	draw_rect(wall, Color("#584536"))
	draw_rect(wall.grow(-5), Color("#947658"))
	for node in $Points.get_children():
		draw_circle(node.position, 7, Color("#f3d18b"))
		draw_circle(node.position, 3, Color("#513a27"))
	for actor in $NPCs.get_children():
		if not actor.visible: continue
		var path: PackedVector2Array = actor.debug_route()
		if path.size() >= 2:
			var local := PackedVector2Array()
			for point in path: local.append(to_local(point))
			draw_polyline(local, Color("#fff0b3") if actor.npc_id == "test_merchant" else Color("#bff5e9"), 2.0)
