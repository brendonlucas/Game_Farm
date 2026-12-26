extends Node2D
## Recursos visuais de decoração, sem alterar save ou colisões.
const ART := "res://assets/world/placeables/decor/"
const LIGHT = preload("res://assets/world/placeables/decor/light.png")
const GATE_ART = preload("res://assets/world/placeables/decor/portao_anim.png")
const GATE_FRAMES := 7
const GATE_FRAME_SECONDS := 0.045
const TORCH = preload("res://assets/world/placeables/decor/tocha_anim.png")
static var atlas_cache: Dictionary = {}
var lamp: PointLight2D
var target: Sprite2D
var item_id := ""
var elapsed := 0.0
var frame_index := -1
var torch_frames: Array[Texture2D] = []
var light_base_offset := Vector2.ZERO

static func is_fence(id: String) -> bool:
	return id in ["cerca_madeira", "cerca_reforcada", "portao_madeira"]

static func fence_texture(id: String, mask: int, opened: bool, vertical: bool) -> Texture2D:
	if id == "portao_madeira":
		return gate_texture(vertical, GATE_FRAMES - 1 if opened else 0)
	var index := mask & 15
	var key := id + ":" + str(index)
	if not atlas_cache.has(key):
		var texture := AtlasTexture.new()
		texture.atlas = load(ART + id + "_atlas.png") as Texture2D
		texture.region = Rect2(index * 32, 0, 32, 48)
		texture.filter_clip = true
		atlas_cache[key] = texture
	return atlas_cache[key] as Texture2D

static func gate_texture(vertical: bool, frame: int) -> Texture2D:
	var index := (GATE_FRAMES if vertical else 0) + clampi(frame, 0, GATE_FRAMES - 1)
	var key := "gate_anim:" + str(index)
	if not atlas_cache.has(key):
		var texture := AtlasTexture.new()
		texture.atlas = GATE_ART
		texture.region = Rect2(index * 32, 0, 32, 48)
		texture.filter_clip = true
		atlas_cache[key] = texture
	return atlas_cache[key] as Texture2D

func setup_light(id: String, sprite: Sprite2D, tile_width: float) -> void:
	item_id = id
	target = sprite
	elapsed = float(sprite.get_instance_id() % 17) * 0.07
	lamp = PointLight2D.new()
	lamp.texture = LIGHT
	lamp.color = Color("#ffd092") if id == "tocha" else Color("#ffe0a6")
	lamp.texture_scale = tile_width * (6.0 if id == "tocha" else 10.0) / float(LIGHT.get_width())
	light_base_offset = (Vector2(0, -16) if id == "tocha" else Vector2(9, 0))
	_update_light_anchor()
	lamp.energy = 0.0
	lamp.shadow_enabled = false
	lamp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(lamp)
	if id == "tocha":
		for i in range(6):
			var texture := AtlasTexture.new()
			texture.atlas = TORCH
			texture.region = Rect2(i * 32, 0, 32, 48)
			texture.filter_clip = true
			torch_frames.append(texture)

func update_light(delta: float, darkness: float) -> void:
	elapsed += delta
	if not is_instance_valid(lamp) or not is_instance_valid(target): return
	var flicker := 1.0 + sin(elapsed * 9.0) * 0.07 + sin(elapsed * 15.0) * 0.025
	lamp.enabled = darkness > 0.015
	lamp.energy = clampf(darkness * 2.0, 0.0, 1.0) * (0.92 if item_id == "tocha" else 1.05) * flicker
	if item_id == "tocha" and torch_frames.size() == 6:
		var frame := posmod(floori(elapsed / 0.12), 6)
		if frame != frame_index:
			target.texture = torch_frames[frame]
			frame_index = frame

func _update_light_anchor() -> void:
	if not is_instance_valid(lamp) or not is_instance_valid(target): return
	var offset := light_base_offset
	if item_id == "luminaria" and target.flip_h:
		offset.x = -offset.x
	lamp.position = target.position + offset * target.scale

func set_facing(flipped: bool) -> void:
	if not is_instance_valid(target): return
	target.flip_h = flipped
	_update_light_anchor()
