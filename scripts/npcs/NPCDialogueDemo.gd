extends Node2D
## Laboratório F6. Estado temporário em memória; nunca grava um mundo no disco.
const DEMO_ID := "npc_dialogue_preview_v1_5"
const CALENDAR = preload("res://scripts/npcs/NPCSocialCalendar.gd")
const PANEL = preload("res://scripts/npcs/NPCDialoguePanel.gd")
const INTERACTION = preload("res://scripts/npcs/NPCDialogueInteraction.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
@export var manual_test := false
@export var marriage_test := false
var _routine_elapsed := 0.0
const INVENTORY = preload("res://scripts/inventory/InventoryManager.gd")
var _gift_inventory = INVENTORY.new()
var _gift_slot := 30
var _previous: Dictionary = {}
var _owns_world := false
var context := {"minute": 600, "absolute_day": 1, "season": "Primavera", "weather": "Ensolarado"}
@onready var _player: CharacterBody2D = $Player

func _enter_tree() -> void:
	if manual_test or NPCManager.has_world(): return
	_previous = Saves.current.duplicate(true)
	Saves.current = {"id": DEMO_ID}
	_owns_world = true
	Saves.world_changed.emit()
	NPCManager.set_schedules_enabled(false)
	_gift_inventory.world_id = DEMO_ID
	_gift_inventory._load_database()
	_gift_inventory._load_inventory()
	for i in range(3):
		var item: String = ["maca", "mel", "carvao"][i]
		if _gift_inventory.item_db.has(item): _gift_inventory.inventory[30 + i] = {"id": item, "quantity": 8}
	_gift_inventory._save_inventory()

func _ready() -> void:
	if not _owns_world:
		set_physics_process(false)
		set_process_unhandled_key_input(false)
		if not manual_test: $Status.text = "Abra diretamente com F6, sem uma partida em andamento."

func _exit_tree() -> void:
	if _owns_world and str(Saves.current.get("id", "")) == DEMO_ID:
		Saves.current = _previous
		Saves.world_changed.emit()

func _physics_process(_delta: float) -> void:
	if not _owns_world: return
	var direction := Vector2((1.0 if Input.is_physical_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_physical_key_pressed(KEY_A) else 0.0), (1.0 if Input.is_physical_key_pressed(KEY_S) else 0.0) - (1.0 if Input.is_physical_key_pressed(KEY_W) else 0.0)).normalized()
	_player.velocity = direction * 170.0
	_player.move_and_slide()
	_player.position = _player.position.clamp(Vector2(56, 174), Vector2(920, 552))
	var actor := _near_actor()
	var status := "WASD: aproxime-se de um NPC"
	if actor != null:
		var id := str(actor.get("npc_id"))
		status = "F: %s • %d amizade" % [str(NPCManager.definition(id).get("name", "NPC")), int(NPCManager.state(id).get("friendship", 0))]
	var minute := posmod(int(context["minute"]), 1440)
	var date := CALENDAR.date_from_day(int(context["absolute_day"]))
	$Status.text = "Dia %d • %02d:%02d • %s • %s | %s" % [int(date["day"]), floori(float(minute) / 60.0), minute % 60, context["season"], context["weather"], status]
	var stack: Dictionary = _gift_inventory.inventory[_gift_slot]
	var item_name := str(_gift_inventory.item_db.get(str(stack.get("id", "")), {}).get("name", "Vazio"))
	$GiftStatus.text = "G: escolher presente • %s × %d  |  E: +1000 amizade • L: máximo" % [item_name, int(stack.get("quantity", 0))]
	if marriage_test:
		$GiftStatus.text = "L: afinidade máxima • K: pré-requisitos • N: dia +1 • H: rotinas • T: horário"
		_routine_elapsed += _delta
		if _routine_elapsed >= 0.25:
			_routine_elapsed = 0.0
			NPCManager.tick_schedules(context)
	queue_redraw()

func _near_actor() -> Node2D:
	var actor := INTERACTION.nearest(_player, _player.global_position, "village")
	if actor == null and marriage_test: actor = INTERACTION.nearest(_player, _player.global_position, "farm")
	return actor

func _unhandled_key_input(event: InputEvent) -> void:
	if not _owns_world or not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_F:
			var actor := _near_actor()
			if actor == null: return
			var panel := PANEL.new()
			add_child(panel)
			if panel.open_dialogue(str(actor.get("npc_id")), context, self, Callable(), actor):
				INTERACTION.face_player(actor, _player.global_position)
				_player.velocity = Vector2.ZERO
			else:
				panel.queue_free()
		KEY_C: context["weather"] = SCHEDULE.WEATHER[(SCHEDULE.WEATHER.find(context["weather"]) + 1) % 4]
		KEY_I:
			_set_demo_day(int(context["absolute_day"]) + 28)
		KEY_T: context["minute"] = 1140 if int(context["minute"]) < 1080 else 600
		KEY_B:
			# Exclusivo para o mundo descartável da demonstração; não concede amizade na partida.
			for id in NPCManager.ids():
				var record: Dictionary = Saves.current[NPCManager.SAVE_KEY]["characters"][id]
				record["friendship"] = 300 if int(record["friendship"]) == 0 else 0
		KEY_E:
			for id in NPCManager.ids(): NPCManager.debug_adjust_friendship(id, 1000)
		KEY_L:
			# Eleva somente a moradora no mundo temporário do F6.
			NPCManager.debug_adjust_friendship("test_resident", 3500)
		KEY_K:
			if not marriage_test: return
			# Atalho de teste: não inicia o namoro nem realiza casamento automaticamente.
			NPCManager.debug_adjust_friendship("test_resident", 3500)
			var record := NPCManager.state("test_resident")
			if str(record.get("romance_status", "single")) == "dating":
				NPCManager.complete_relationship_event("test_resident", context, "resident_quiet", "listen")
				NPCManager.complete_relationship_event("test_resident", context, "resident_future", "together")
		KEY_H:
			if not marriage_test: return
			NPCManager.set_schedules_enabled(not NPCManager.schedules_enabled)
		KEY_N: _set_demo_day(int(context["absolute_day"]) + 1)
		KEY_J:
			var current := int(context["absolute_day"])
			for offset in range(1, CALENDAR.DAYS_PER_YEAR + 1):
				var candidate := current + offset
				var date := CALENDAR.date_from_day(candidate)
				var found := false
				for id in NPCManager.ids():
					var birthday: Dictionary = NPCManager.definition(id).get("birthday", {})
					if birthday.get("season") == date["season"] and int(birthday.get("day", 0)) == int(date["day"]): found = true
				if found:
					_set_demo_day(candidate)
					break
		KEY_G: _gift_slot = 30 + ((_gift_slot - 30 + 1) % 3)
		KEY_R:
			for id in NPCManager.ids(): NPCManager.reset_test(id)
		_: return
	get_viewport().set_input_as_handled()

func _set_demo_day(day: int) -> void:
	context["absolute_day"] = day
	context["season"] = CALENDAR.date_from_day(day)["season"]

func _draw() -> void:
	draw_rect(Rect2(12, 12, 980, 600), Color("#333b2d"))
	draw_rect(Rect2(40, 150, 900, 420), Color("#77955a"))
	for y in range(150, 570, 16):
		draw_line(Vector2(40, y), Vector2(940, y), Color(0.1, 0.2, 0.1, 0.1))
	draw_rect(Rect2(70, 323, 840, 66), Color("#c8ac7a"))
	draw_rect(Rect2(476, 174, 24, 90), Color("#654b37"))
	if marriage_test:
		draw_rect(Rect2(758, 150, 182, 420), Color("#91a96e"))
		draw_rect(Rect2(798, 285, 100, 48), Color("#a87a4f"))
		draw_line(Vector2(750, 150), Vector2(750, 570), Color("#e6d4a5"), 2.0)
		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(780, 180), "FAZENDA (teste)")
		draw_string(font, Vector2(55, 180), "VILA (teste)")
	if is_instance_valid(_player):
		draw_circle(_player.position, INTERACTION.RANGE, Color(1, 0.95, 0.7, 0.09))
		draw_arc(_player.position, INTERACTION.RANGE, 0, TAU, 48, Color(1, 0.95, 0.7, 0.55), 1.0)


func npc_gift_offer(id: String, ctx: Dictionary) -> Dictionary:
	if not _owns_world: return {"ok": false, "message": "Demonstração indisponível."}
	return NPCManager.gift_offer(id, ctx, _gift_inventory, _gift_slot)

func npc_give_selected_gift(id: String, ctx: Dictionary, offer: Dictionary) -> Dictionary:
	if not _owns_world or int(offer.get("index", -1)) != _gift_slot: return {"ok": false, "message": "Item alterado."}
	return NPCManager.give_gift(id, ctx, _gift_inventory, _gift_slot, offer.get("item", {}))
