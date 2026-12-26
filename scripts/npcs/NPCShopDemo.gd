extends "res://scripts/npcs/NPCScheduleDemo.gd"
const SHOP = preload("res://scripts/npcs/NPCShopService.gd")
var _last_attempt := ""

func _ready() -> void:
	super._ready()
	$Status.position.y = 580.0
	$Status.add_theme_font_size_override("font_size", 14)
	$Title.text = "NPCs V1.6 • Expediente e atendimento"
	$Help2.text = "C: clima • D: domingo/segunda • I: estação • F: testar balcão (sem compras reais)"

func _update_labels() -> void:
	super._update_labels()
	var service := SHOP.status("agriculture", context)
	$StoreLabel.text = "LOJA GERAL • " + ("ABERTA" if service["can_trade"] else "FECHADA")
	$StoreLabel.add_theme_color_override("font_color", Color("#d9ffb8") if service["can_trade"] else Color("#ffcfad"))
	$Status.text += "\n" + str(service["message"])
	if not _last_attempt.is_empty(): $Status.text += "\nÚltima tentativa: " + _last_attempt

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F:
		if not _owns_world: return
		var service := SHOP.status("agriculture", context)
		_last_attempt = "Autorizada (simulação)" if service["can_trade"] else "Recusada (" + str(service["code"]) + ")"
		_update_labels()
		get_viewport().set_input_as_handled()
		return
	super._unhandled_key_input(event)
