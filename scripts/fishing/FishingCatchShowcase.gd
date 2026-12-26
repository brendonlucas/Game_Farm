extends Control
## Cartão da captura: camada de interface, sem capturar mouse nem pausar o mundo.
const PAPER := Color("#f4e3bd")
const INK := Color("#573a29")
const MUTED := Color("#89633f")
const CARD_WIDTH := 228.0
var _data: Dictionary = {}
var _treasure: Dictionary = {}
var _icon: Texture2D
var _treasure_icon: Texture2D
var _accent: Color = Color("#9b825d")
var _badge: String = ""
var _xp_text: String = ""
var _frame: StyleBoxFlat
var _slot: StyleBoxFlat

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hide()

func _style(fill: Color, border_color: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.anti_aliasing = false
	return style

func _load_icon(data: Dictionary) -> Texture2D:
	var path := str(data.get("icon", ""))
	if not path.is_empty() and ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null

func _rarity_color(rarity: String) -> Color:
	match rarity:
		"Incomum": return Color("#729c50")
		"Raro": return Color("#4e8db8")
		"Épico": return Color("#9866b8")
		"Lendário": return Color("#c79436")
		_: return Color("#a1835c")

func begin(data: Dictionary, record: Dictionary, award: Dictionary, treasure: Dictionary, delivery: String) -> void:
	_data = data.duplicate(true)
	_treasure = treasure.duplicate(true)
	_icon = _load_icon(_data)
	_treasure_icon = _load_icon(_treasure)
	_accent = _rarity_color(str(_data.get("rarity", "Comum")))
	_badge = "Nova espécie!" if bool(record.get("first", false)) else ("Novo recorde!" if bool(record.get("record", false)) else "")
	_xp_text = ""
	if int(award.get("gained", 0)) > 0:
		_xp_text = "+%d EXP pesca" % int(award["gained"])
	if int(award.get("levels", 0)) > 0:
		_xp_text += "  •  Nv. %d (+%d pt)" % [int(award.get("level", 1)), int(award["levels"])]
	if delivery != "inventory":
		_data["on_ground"] = true
	var height := 83.0
	if not _badge.is_empty(): height += 18.0
	if not _xp_text.is_empty(): height += 17.0
	if not _treasure.is_empty(): height += 25.0
	size = Vector2(CARD_WIDTH, height)
	_frame = _style(PAPER, _accent.darkened(0.32), 8)
	_frame.shadow_color = Color(0.12, 0.07, 0.03, 0.30)
	_frame.shadow_size = 3
	_frame.shadow_offset = Vector2(2, 3)
	_slot = _style(Color("#e8c999"), _accent, 4)
	show()
	queue_redraw()

func close_card() -> void:
	hide()
	_data.clear()
	_treasure.clear()
	_icon = null
	_treasure_icon = null

# Coordenadas da tela, calculadas pelo controlador usando a câmera atual.
func follow_anchor(anchor: Vector2, body: Vector2) -> void:
	var view := get_viewport_rect().size
	var factor := minf(1.0, minf((view.x - 16.0) / maxf(1.0, size.x), (view.y - 16.0) / maxf(1.0, size.y)))
	scale = Vector2.ONE * maxf(0.1, factor)
	var extent := size * scale
	var pos := anchor - Vector2(extent.x * 0.5, extent.y + 12.0)
	if pos.y < 8.0:
		pos = body + Vector2(46.0, -extent.y * 0.5 - 20.0)
		if pos.x + extent.x > view.x - 8.0:
			pos.x = body.x - extent.x - 46.0
	position = Vector2(clampf(pos.x, 8.0, maxf(8.0, view.x - extent.x - 8.0)), clampf(pos.y, 8.0, maxf(8.0, view.y - extent.y - 8.0))).round()

func _text_at(value: String, pos: Vector2, width: float, font_size: int, color: Color, centered: bool = false) -> void:
	var font := ThemeDB.fallback_font
	var fs := font_size
	while fs > 9 and font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs).x > width:
		fs -= 1
	draw_string(font, pos, value, HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT, width, fs, color)

func _draw() -> void:
	if _data.is_empty() or _frame == null: return
	draw_style_box(_frame, Rect2(Vector2.ZERO, size))
	# Acabamento discreto com a cor da raridade.
	draw_rect(Rect2(8, 5, size.x - 16, 3), _accent)
	_text_at(str(_data.get("name", "Captura")), Vector2(8, 26), size.x - 16, 16, INK, true)
	var slot := Rect2(13, 33, 45, 45)
	draw_style_box(_slot, slot)
	if _icon != null:
		draw_texture_rect(_icon, Rect2(slot.position + Vector2(5, 5), Vector2(35, 35)), false)
	var detail := "Quantidade: %d" % maxi(1, int(_data.get("quantity", 1)))
	if float(_data.get("size_cm", 0.0)) > 0.0:
		detail = ("Comprimento: %.1f cm" % float(_data["size_cm"])).replace(".", ",")
	_text_at(detail, Vector2(66, 51), size.x - 74, 13, INK)
	var rarity := str(_data.get("rarity", ""))
	if bool(_data.get("on_ground", false)):
		rarity += " • No chão" if not rarity.is_empty() else "No chão"
	_text_at(rarity, Vector2(66, 69), size.x - 74, 12, _accent.darkened(0.34))
	var y := 83.0
	if not _badge.is_empty():
		draw_rect(Rect2(11, y, size.x - 22, 16), Color("#e8d29a"))
		_text_at(_badge, Vector2(12, y + 12), size.x - 24, 12, Color("#84621e"), true)
		y += 18.0
	if not _xp_text.is_empty():
		_text_at(_xp_text, Vector2(10, y + 12), size.x - 20, 11, Color("#52743c"), true)
		y += 17.0
	if not _treasure.is_empty():
		draw_line(Vector2(12, y + 1), Vector2(size.x - 12, y + 1), Color("#c6a477"), 1.0)
		if _treasure_icon != null:
			draw_texture_rect(_treasure_icon, Rect2(13, y + 3, 19, 19), false)
		var label := "Tesouro: " + str(_treasure.get("name", "Item")) + " ×1"
		if bool(_treasure.get("on_ground", false)): label += " (chão)"
		_text_at(label, Vector2(36, y + 16), size.x - 44, 12, MUTED)
