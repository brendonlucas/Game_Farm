extends SceneTree
## Execute com Godot --headless --path . --script res://tests/test_npc_interaction_popup_v2_1_3.gd
const PANEL = preload("res://scripts/npcs/NPCDialoguePanel.gd")
const CTX := {"minute": 600, "absolute_day": 1, "season": "Primavera", "weather": "Ensolarado"}

class MockActor extends Node2D:
	var visual: AnimatedSprite2D

class MockGift extends Node:
	var available := false
	var delivered := 0
	func npc_gift_offer(_id: String, _ctx: Dictionary) -> Dictionary:
		return {"ok": available, "name": "Maçã", "message": "Selecione um item", "count": 0}
	func npc_give_selected_gift(_id: String, _ctx: Dictionary, _offer: Dictionary) -> Dictionary:
		delivered += 1
		return {"ok": true, "name": "Maçã", "reaction": "Obrigada!", "delta": 20, "count": 1, "taste": "like"}

func _initialize() -> void:
	_run.call_deferred()

func _new_panel(actor: Node2D, gift: Node, shop: Callable = Callable()) -> CanvasLayer:
	var panel := PANEL.new()
	root.add_child(panel)
	assert(panel.open_dialogue("cece", CTX, gift, shop, actor))
	return panel

func _finish(panel: CanvasLayer) -> void:
	panel.call("close", false)
	await create_timer(0.3, true).timeout
	assert(get_first_node_in_group("npc_interaction_active") == null)

func _run() -> void:
	var previous: Dictionary = Saves.current.duplicate(true)
	var previous_style: int = int(Settings.values.get("npc_interaction_style", 0))
	Saves.current = {"id": "npc_popup_test"}
	Saves.world_changed.emit()
	Settings.values["npc_interaction_style"] = 0
	var actor := MockActor.new()
	root.add_child(actor)
	actor.position = Vector2(100, 150)
	var gift := MockGift.new()
	root.add_child(gift)
	var panel = _new_panel(actor, gift)
	await process_frame
	await process_frame
	var active := get_first_node_in_group("npc_interaction_active") != null
	assert(active and not paused and panel._floating.visible and not panel._frame.visible)
	assert(panel._floating_buttons[panel._conversation_button].visible)
	assert(not panel._floating_buttons[panel._gift_button].visible)
	assert(not panel._floating_buttons[panel._shop_button].visible)
	# Posição em coordenadas de tela e inversão de lado perto da borda.
	assert(panel._floating.position.x > actor.position.x)
	actor.position.x = root.get_visible_rect().size.x - 25.0
	await process_frame
	await process_frame
	assert(panel._floating.position.x < actor.position.x)
	panel._floating_buttons[panel._conversation_button].pressed.emit()
	active = get_first_node_in_group("npc_interaction_active") != null
	assert(not panel._floating.visible and panel._frame.visible and panel._dialogue.visible and active)
	await _finish(panel)
	assert(not NPCManager.state("cece")["met"])
	NPCManager.mark_met("cece")
	panel = _new_panel(actor, gift)
	assert(not panel._floating_buttons[panel._gift_button].visible)
	await _finish(panel)
	gift.available = true
	panel = _new_panel(actor, gift)
	assert(panel._floating_buttons[panel._gift_button].visible)
	panel._floating_buttons[panel._gift_button].pressed.emit()
	assert(gift.delivered == 0 and panel._floating.visible)
	panel._floating_buttons[panel._gift_button].pressed.emit()
	assert(gift.delivered == 1 and not panel._floating.visible and panel._frame.visible)
	await _finish(panel)
	var shop_state := {"opened": false}
	panel = _new_panel(actor, gift, func(): shop_state["opened"] = true)
	assert(panel._floating_buttons[panel._shop_button].visible)
	panel._floating_buttons[panel._shop_button].pressed.emit()
	await create_timer(0.3, true).timeout
	assert(shop_state["opened"] and get_first_node_in_group("npc_interaction_active") == null)
	Settings.values["npc_interaction_style"] = 1
	panel = _new_panel(actor, gift)
	assert(not panel._floating.visible and panel._frame.visible and panel._menu.visible)
	await _finish(panel)
	actor.free()
	gift.free()
	Settings.values["npc_interaction_style"] = previous_style
	Saves.current = previous
	Saves.world_changed.emit()
	print("NPC interaction popup V2.1.3: OK")
	quit()
