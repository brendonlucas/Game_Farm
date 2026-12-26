extends Node2D
## Indicador de produtos concluídos. Não modifica estado, inventário ou save.
const CYCLE_SECONDS := 1.65
const BOB_AMPLITUDE := 1.5
var products: Dictionary = {}
var ids: Array[String] = []
var textures: Dictionary = {}
var icon: Sprite2D
var shadow: Sprite2D
var amount: Label
var shown_id: String = ""
var changed_at: float = 0.0
var anchor: Vector2 = Vector2.ZERO

func setup(top: Vector2, factor: float) -> void:
	anchor = top
	position = anchor
	scale = Vector2.ONE * maxf(factor, 0.25)
	z_index = 4
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon = Sprite2D.new()
	icon.position = Vector2(-6, -1)
	shadow = Sprite2D.new()
	shadow.modulate = Color(0, 0, 0, 0.20)
	shadow.position = icon.position + Vector2(1, 1)
	add_child(shadow)
	add_child(icon)
	amount = Label.new()
	amount.position = Vector2(2, -7)
	amount.size = Vector2(21, 14)
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	amount.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	amount.mouse_filter = Control.MOUSE_FILTER_IGNORE
	amount.add_theme_font_size_override("font_size", 9)
	amount.add_theme_color_override("font_color", Color("#4d3821"))
	add_child(amount)
	hide()

func set_products(next: Dictionary, database: Dictionary, clock: float) -> void:
	if products == next: return
	var previous_id: String = shown_id
	products = next.duplicate(true)
	ids.clear()
	for key in products:
		if int(products[key]) > 0: ids.append(str(key))
	ids.sort()
	if ids.is_empty():
		shown_id = ""
		hide()
		return
	if not ids.has(previous_id):
		changed_at = clock
		shown_id = ids[0]
	else:
		# Preserva o sabor exibido quando uma coleta é parcial.
		changed_at = clock - float(ids.find(previous_id)) * CYCLE_SECONDS
		shown_id = previous_id
	for id in ids:
		if textures.has(id): continue
		var data: Dictionary = database.get(id, {})
		var path: String = str(data.get("icon", ""))
		if not path.is_empty() and ResourceLoader.exists(path):
			textures[id] = load(path) as Texture2D
	_show_product(shown_id)
	show()

func _show_product(id: String) -> void:
	shown_id = id
	var tex := textures.get(id) as Texture2D
	icon.texture = tex
	shadow.texture = tex
	if tex != null:
		var dims: Vector2 = tex.get_size()
		icon.scale = Vector2.ONE * 16.0 / maxf(dims.x, dims.y)
		shadow.scale = icon.scale
	amount.text = str(products.get(id, 0))
	amount.add_theme_font_size_override("font_size", 7 if amount.text.length() >= 4 else 9)
	amount.size = Vector2(21, 14)
	queue_redraw()

func update_visual(clock: float) -> void:
	if ids.is_empty(): return
	var index: int = posmod(floori(maxf(0.0, clock - changed_at) / CYCLE_SECONDS), ids.size())
	if shown_id != ids[index]: _show_product(ids[index])
	position = anchor + Vector2(0, sin(clock * 4.0) * BOB_AMPLITUDE * scale.y)

func _draw() -> void:
	# Moldura pixelada, sem fundo opaco fora da área do balão.
	draw_rect(Rect2(-17, -10, 42, 22), Color(0, 0, 0, 0.18))
	draw_colored_polygon(PackedVector2Array([Vector2(-18,-11),Vector2(24,-11),Vector2(24,10),Vector2(5,10),Vector2(0,15),Vector2(-5,10),Vector2(-18,10)]), Color("#79502f"))
	draw_colored_polygon(PackedVector2Array([Vector2(-17,-10),Vector2(23,-10),Vector2(23,9),Vector2(4,9),Vector2(0,13),Vector2(-4,9),Vector2(-17,9)]), Color("#fff0c4"))
	draw_line(Vector2(-16,-9), Vector2(22,-9), Color("#e3b86f"), 1.0)
	if ids.size() > 1:
		# Pequeno sinal de que existem outros tipos aguardando coleta.
		draw_rect(Rect2(19,-8,2,2), Color("#809b4c"))
		draw_rect(Rect2(16,-8,2,2), Color("#809b4c"))
