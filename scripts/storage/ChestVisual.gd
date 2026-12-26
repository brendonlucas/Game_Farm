extends RefCounted
## Cada linha do atlas corresponde a uma cor; cada coluna, a um quadro.
## Recursos explicitamente referenciados para a importação e a exportação.
const LAST_FRAME := 8
const FRAME_SECONDS := 0.045
const ROOT := "res://assets/world/placeables/carpentry/"
const FRAME_SIZE := 32
const WOOD_ATLAS = preload("res://assets/world/placeables/carpentry/bau_madeira_animacao_cores.png")
const REINFORCED_ATLAS = preload("res://assets/world/placeables/carpentry/bau_reforcado_animacao_cores.png")
static var _images: Dictionary = {}
static var _textures: Dictionary = {}

static func texture(item_id: String, color_index: int, frame: int = 0) -> Texture2D:
	if item_id not in ["bau_madeira", "bau_reforcado"]: return null
	if color_index < 0 or color_index >= 8:
		push_warning("Índice de cor de baú inválido: %d" % color_index)
		return null
	var step := clampi(frame, 0, LAST_FRAME)
	var key := "%s|%d|%d" % [item_id, color_index, step]
	if _textures.has(key): return _textures[key] as Texture2D
	if not _images.has(item_id):
		var atlas: Texture2D = WOOD_ATLAS if item_id == "bau_madeira" else REINFORCED_ATLAS
		var source := atlas.get_image()
		if source == null or source.is_empty():
			push_error("Atlas de baú indisponível: " + item_id)
			return null
		if source.is_compressed() and source.decompress() != OK:
			push_error("Não foi possível descomprimir o atlas: " + item_id)
			return null
		if source.get_size() != Vector2i(288, 256):
			push_error("Dimensões inválidas do atlas: " + item_id)
			return null
		source.convert(Image.FORMAT_RGBA8)
		_images[item_id] = source
	var image: Image = _images[item_id]
	var region := image.get_region(Rect2i(step * FRAME_SIZE, color_index * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE))
	var result := ImageTexture.create_from_image(region)
	_textures[key] = result
	return result

# Máscara de silhueta com margem de 1 pixel, inclusive na base do sprite.
static func outline_image(source: Image) -> Image:
	if source == null or source.is_empty(): return null
	var size := source.get_size()
	var result := Image.create(size.x + 2, size.y + 2, false, Image.FORMAT_RGBA8)
	result.fill(Color.TRANSPARENT)
	for y in range(size.y):
		for x in range(size.x):
			if source.get_pixel(x, y).a <= 0.01: continue
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					result.set_pixel(x + 1 + dx, y + 1 + dy, Color.WHITE)
	return result
