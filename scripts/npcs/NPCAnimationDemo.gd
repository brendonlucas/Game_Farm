extends Node2D
## Demonstração isolada, não lê nem modifica registros de NPC do save.
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const VISUAL = preload("res://scripts/npcs/NPCVisual.gd")
var actors: Array[VISUAL] = []
var moving := true
var status: Label

func _ready() -> void:
	_label("NPCs V1.2 • Animações", Vector2(24, 20), 25)
	_label("Espaço: alternar caminhada / idle. 1–4: mudar direção de todos. 0: mostrar as quatro.", Vector2(24, 56), 15)
	status = _label("Caminhada", Vector2(24, 85), 16)
	var test_ids := ["test_merchant", "test_resident"]
	for i in range(test_ids.size()):
		var id: String = test_ids[i]
		_label(str(DB.info(id)["name"]), Vector2(24, 148 + i * 145), 17)
		for j in range(VISUAL.DIRECTIONS.size()):
			var actor := VISUAL.new()
			add_child(actor)
			actor.position = Vector2(240 + j * 126, 214 + i * 145)
			actor.configure(str(DB.info(id)["sprite"]))
			actor.set_facing(VISUAL.DIRECTIONS[j])
			actors.append(actor)
			_label(["Baixo", "Esquerda", "Cima", "Direita"][j], actor.position + Vector2(-30, 14), 14)
	_update_motion()

func _label(value: String, pos: Vector2, fs: int) -> Label:
	var label := Label.new()
	label.text = value
	label.position = pos
	label.add_theme_font_size_override("font_size", fs)
	label.add_theme_color_override("font_color", Color("#fff0ce"))
	add_child(label)
	return label

func _update_motion() -> void:
	var vectors := {"down": Vector2.DOWN, "left": Vector2.LEFT, "up": Vector2.UP, "right": Vector2.RIGHT}
	for actor in actors:
		actor.set_motion(vectors[actor.facing] if moving else Vector2.ZERO)
	status.text = "Caminhada (no lugar)" if moving else "Idle (parado)"

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode == KEY_SPACE:
		moving = not moving
	elif event.keycode == KEY_0:
		for i in range(actors.size()): actors[i].set_facing(VISUAL.DIRECTIONS[i % 4])
	elif event.keycode >= KEY_1 and event.keycode <= KEY_4:
		for actor in actors: actor.set_facing(VISUAL.DIRECTIONS[int(event.keycode) - KEY_1])
	else: return
	_update_motion()
	get_viewport().set_input_as_handled()
