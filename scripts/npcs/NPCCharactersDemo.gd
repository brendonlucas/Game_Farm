extends Node2D
## Cena de teste isolada: atores preview_only, nenhum save modificado.
var _actors: Array[Node] = []
var _phase := 0

func _ready() -> void:
	_actors = $NPCs.get_children()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_1: _phase = 1
		KEY_2: _phase = 2
		KEY_3: _phase = 0
		KEY_SPACE:
			for actor in _actors: actor.call("cancel_walk")
			$Status.text = "Parados. 1 / 2 / 3 para caminhar."
			get_viewport().set_input_as_handled()
			return
		_: return
	var suffix: String = ["_start", "_right", "_up"][_phase]
	for actor in _actors:
		actor.call("walk_to_point", str(actor.get("npc_id")) + suffix, "demo")
	$Status.text = "Destino: " + suffix + " | Movimento real com navegação A*."
	get_viewport().set_input_as_handled()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1120, 750), Color("#354936"))
	for i in range(13):
		var origin := Vector2(24 + (i % 4) * 270, 106 + floori(float(i) / 4.0) * 151)
		draw_rect(Rect2(origin, Vector2(250, 140)), Color("#647b51"))
		draw_rect(Rect2(origin, Vector2(250, 140)), Color("#a4ad80"), false, 2.0)
