extends RefCounted
## Interações síncronas: não há await entre débito e atualização do cadastro.
const ANIMALS = preload("res://scripts/animals/AnimalManager.gd")
const DB = preload("res://scripts/animals/AnimalDatabase.gd")
const AUDIO = preload("res://scripts/audio/AnimalAudio.gd")

static func interact(controller: Node, ui: Node, maps: Node, player: Node2D, point: Vector2, fill: bool) -> bool:
	var foot := player.to_global(Vector2(0, 28))
	var room: Node2D = null
	if is_instance_valid(maps): room = maps.call("active_animal_room") as Node2D
	if is_instance_valid(room):
		# Os ovos ficam nos ninhos, não no sprite móvel da galinha.
		if str(room.get_meta("building_id", "")) == "coop":
			var state := ANIMALS.snapshot()
			var ids := ANIMALS.coop_nest_ids(state)
			for i in range(1, 13):
				var nest := room.get_node_or_null("Nest%d" % i) as Sprite2D
				if not is_instance_valid(nest) or not nest.get_rect().has_point(nest.to_local(point)): continue
				var access := room.get_node_or_null("NestAccess%d" % i) as Marker2D
				if not is_instance_valid(access) or foot.distance_to(access.global_position) > 56.0:
					controller.call("_say", "Aproxime-se do ninho.")
				elif i > ids.size():
					controller.call("_say", "Ninho vazio.")
				else:
					var result := ANIMALS.collect_product(ids[i - 1], Callable(ui, "add_animal_product"))
					controller.call("_say", str(result["message"]), bool(result["ok"]))
					if bool(result["ok"]): AUDIO.play(controller, "animal_collect", nest.global_position)
					if room.has_method("refresh_nest_products"): room.call("refresh_nest_products")
				return true
		for fixture in ["Feeder", "Water"]:
			var sprite := room.get_node_or_null(fixture) as Sprite2D
			if not is_instance_valid(sprite) or not sprite.get_rect().has_point(sprite.to_local(point)): continue
			var access := room.get_node_or_null(fixture + "Access") as Marker2D
			if not is_instance_valid(access) or foot.distance_to(access.global_position) > 56.0:
				controller.call("_say", "Aproxime-se do recipiente.")
				return true
			_refill(controller, ui, str(room.get_meta("building_id", "")), "food" if fixture == "Feeder" else "water", fill, sprite.global_position)
			if room.has_method("refresh_supply_visuals"): room.call("refresh_supply_visuals")
			return true
	# Clique no sprite, não em um animal que está em outro ambiente.
	var closest: Node2D = null
	var distance := INF
	for node in player.get_tree().get_nodes_in_group("farm_animals"):
		var actor := node as Node2D
		if not is_instance_valid(actor) or actor.is_queued_for_deletion() or not actor.visible: continue
		if bool(actor.get("in_home")) != is_instance_valid(room): continue
		if is_instance_valid(room) and actor.get("home_room") != room: continue
		var sprite := actor.get("sprite") as Sprite2D
		if not is_instance_valid(sprite) or not sprite.get_rect().has_point(sprite.to_local(point)): continue
		var d := point.distance_to(actor.global_position)
		if d < distance:
			closest = actor
			distance = d
	if not is_instance_valid(closest): return false
	if foot.distance_to(closest.global_position) > 56.0:
		controller.call("_say", "Aproxime-se do animal.")
		return true
	var id := str(closest.get("animal_id"))
	var state := ANIMALS.snapshot()
	var animal: Dictionary = state.get("animals", {}).get(id, {})
	if animal.is_empty(): return true
	# Shift + clique: consulta sem alimentar, acariciar ou recolher produto.
	if fill:
		ui.call("open_animal_panel", id)
		return true
	var stack: Dictionary = ui.call("get_selected_item")
	if str(stack.get("id", "")) == ANIMALS.FEED_ITEM:
		if bool(animal.get("fed_today", false)):
			controller.call("_say", "Este animal já comeu hoje.")
		elif bool(ui.call("animal_consume_feed", 1)) and ANIMALS.feed_animal(id):
			controller.call("_say", "%s alimentado(a)!" % animal["name"], true)
			AUDIO.play(controller, "animal_feed", closest.global_position)
		else: controller.call("_say", "Não foi possível alimentar.")
	elif str(animal["species"]) == "cow" and not str(animal.get("pending_quality", "")).is_empty():
		var milk_result := ANIMALS.collect_product(id, Callable(ui, "add_animal_product"))
		controller.call("_say", str(milk_result["message"]), bool(milk_result["ok"]))
		if bool(milk_result["ok"]): AUDIO.play(controller, "animal_collect", closest.global_position)
	else:
		var result := ANIMALS.pet_animal(id)
		var ok := bool(result.get("ok", false))
		controller.call("_say", str(result["message"]), ok)
		if ok: AUDIO.play(controller, "animal_pet", closest.global_position)
		if ok and closest.has_method("show_pet_feedback"):
			closest.call("show_pet_feedback")
	return true

static func _refill(controller: Node, ui: Node, home: String, kind: String, fill: bool, point: Vector2) -> void:
	var info := ANIMALS.supply_info(home)
	if info.is_empty(): return
	var label := "Comedouro" if kind == "food" else "Bebedouro"
	var stock := int(info[kind])
	var limit := int(info["capacity"])
	var available := maxi(0, limit - stock)
	var selected: Dictionary = ui.call("get_selected_item")
	var item_id := str(selected.get("id", ""))
	var amount := 0
	if kind == "food" and item_id == ANIMALS.FEED_ITEM:
		amount = mini(available, mini(int(selected.get("quantity", 0)), available if fill else 1))
		if amount > 0 and not bool(ui.call("animal_consume_feed", amount)): amount = 0
	elif kind == "water" and int(ui.call("selected_water_capacity")) > 0:
		var water := int(ui.call("selected_water"))
		amount = mini(available, mini(water, available if fill else 1))
		if amount > 0 and not bool(ui.call("set_selected_water", int(ui.call("hotbar_inventory_index")), item_id, water - amount)): amount = 0
	if amount > 0:
		var deposited := ANIMALS.deposit(home, kind, amount)
		stock += deposited
		if deposited > 0: AUDIO.play(controller, "animal_feed" if kind == "food" else "animal_water", point)
	var hint := "trigo" if kind == "food" else "regador com água"
	controller.call("_say", "%s: %d/%d | %s" % [label, stock, limit, hint], amount > 0)
