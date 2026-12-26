extends Node2D
## Somente apresentação. Nunca altera colisão, inventário, relógio ou save.
const ART := "res://assets/world/placeables/stations/animation/"
const FRAME_COUNT := 8
const FRAME_SECONDS := 0.11
const PULSE_SECONDS := 0.88
const FURNACES := ["fornalha_1", "fornalha_2"]
const PROCESSORS := ["composteira", "maquina_maionese", "maquina_queijo", "maquina_geleia", "gerador_sementes"]
const STATIONS := ["bancada_trabalho", "ferreiro_1", "ferreiro_2", "carpintaria", "estacao_culinaria"]
const ProcessorReadyVisual = preload("res://scripts/processing/ProcessorReadyVisual.gd")
const READY_ART = preload("res://assets/world/placeables/stations/animation/ready.png")
const FIRE_LIGHT = preload("res://assets/world/placeables/decor/light.png")
const SMOKE_ART = preload("res://assets/world/placeables/stations/animation/smoke_puffs.png")
const SMOKE_COUNT := 7
const SMOKE_INTERVAL := 0.30
const SMOKE_LIFETIME := 1.85
static var frames_cache: Dictionary = {}
var item_id := ""
var target: Sprite2D
var idle: Texture2D
var frame_textures: Array[Texture2D] = []
var smoke_frames: Array[Texture2D] = []
var smoke: Node2D
var smoke_puffs: Array[Sprite2D] = []
var smoke_births: Array[float] = []
var smoke_serial := 0
var smoke_next := 0.0
var smoke_was_active := false
var product_badge: ProcessorReadyVisual
var badge: Sprite2D
var badge_origin := Vector2.ZERO
var smoke_origin := Vector2.ZERO
var last_frame := -1
var pulse_start := -10.0
var processor_active := false
var processor_ready := false
var phase_offset := 0.0
var furnace_light: PointLight2D
var fire_intensity := 0.0
var base_sprite_position := Vector2.ZERO
var receive_start := -10.0
const RECEIVE_SECONDS := 0.20
const STATION_BOUNCE_SECONDS := 0.34
const STATION_SETTLE_SECONDS := 0.16

static func supports(id: String) -> bool:
	return id in FURNACES or id in PROCESSORS or id in STATIONS

static func furnace_flags(state: Dictionary) -> Vector2i:
	return Vector2i(1 if int(state.get("pending", 0)) > 0 else 0, 1 if int(state.get("ready", 0)) > 0 else 0)

# A fornalha tem um único produto por pedido; apenas barras concluídas entram no balão.
static func furnace_products(state: Dictionary) -> Dictionary:
	var ready: int = int(state.get("ready", 0))
	var output_id: String = str(state.get("output_id", ""))
	return {output_id: ready} if ready > 0 and not output_id.is_empty() else {}

static func atlas_frames(atlas: Texture2D, frame_size: Vector2i) -> Array[Texture2D]:
	var frames: Array[Texture2D] = []
	if atlas == null or frame_size.x <= 0 or frame_size.y <= 0: return frames
	if Vector2i(atlas.get_size()) != Vector2i(frame_size.x * FRAME_COUNT, frame_size.y): return frames
	for i in range(FRAME_COUNT):
		var texture := AtlasTexture.new()
		texture.atlas = atlas
		texture.region = Rect2(Vector2(i * frame_size.x, 0), Vector2(frame_size))
		texture.filter_clip = true
		frames.append(texture)
	return frames

func setup(id: String, sprite: Sprite2D) -> void:
	item_id = id
	target = sprite
	base_sprite_position = sprite.position
	idle = sprite.texture
	phase_offset = float(sprite.get_instance_id() % 8) * FRAME_SECONDS
	if not frames_cache.has(id):
		var atlas := load(ART + id + ".png") as Texture2D
		frames_cache[id] = atlas_frames(atlas, Vector2i(idle.get_size()))
	frame_textures.assign(frames_cache[id])
	if frame_textures.size() != FRAME_COUNT: push_warning("Animação de estação indisponível: " + id)
	# Escala segue a arte existente, sem influenciar o sprite nem a colisão.
	var native_scale := sprite.scale
	var visual := idle.get_size() * native_scale
	if id in FURNACES:
		badge = Sprite2D.new()
		badge.texture = READY_ART
		badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		badge.scale = native_scale * 0.75
		badge_origin = Vector2(visual.x * 0.33, -visual.y - 3.0 * native_scale.y)
		badge.position = badge_origin
		badge.z_index = 3 if id in FURNACES else 1
		badge.hide()
		add_child(badge)
	if id in FURNACES or id in PROCESSORS:
		product_badge = ProcessorReadyVisual.new()
		product_badge.name = "ProcessorReadyProducts"
		add_child(product_badge)
		var factor: float = clampf(visual.x / 32.0, 0.65, 1.25)
		var top := sprite.position - Vector2(0, visual.y * 0.5 + 15.0 * factor)
		if id in FURNACES: top.y -= 3.0 * factor
		product_badge.setup(top, factor)
	if id in FURNACES:
		_setup_furnace_light(sprite, native_scale)
		if not frames_cache.has("smoke_puffs"):
			frames_cache["smoke_puffs"] = atlas_frames(SMOKE_ART, Vector2i(16, 16))
		smoke_frames.assign(frames_cache["smoke_puffs"])
		# Coordenadas em pixels da arte, não do limite da imagem transparente.
		var mouth := Vector2(15.5, 13.0) if id == "fornalha_1" else Vector2(25.0, 4.0)
		smoke_origin = sprite.position + (mouth - idle.get_size() * 0.5) * native_scale
		smoke = Node2D.new()
		smoke.name = "ChimneySmoke"
		smoke.z_index = 1
		smoke.hide()
		add_child(smoke)
		for i in range(SMOKE_COUNT):
			var puff := Sprite2D.new()
			puff.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			puff.hide()
			smoke.add_child(puff)
			smoke_puffs.append(puff)
			smoke_births.append(-100.0)

# Luz na boca do fogo; o nó acompanha a fornalha e é descartado com ela.
func _setup_furnace_light(sprite: Sprite2D, native_scale: Vector2) -> void:
	var tier_two: bool = item_id == "fornalha_2"
	var fire_anchor: Vector2 = Vector2(29.0, 37.0) if tier_two else Vector2(16.0, 37.0)
	furnace_light = PointLight2D.new()
	furnace_light.name = "FurnaceFireLight"
	furnace_light.texture = FIRE_LIGHT
	furnace_light.color = Color("#ffc079") if tier_two else Color("#ffb16b")
	furnace_light.position = sprite.position + (fire_anchor - idle.get_size() * 0.5) * native_scale
	# A largura do halo segue a altura visual, inclusive em mapas escalados.
	var diameter: float = idle.get_height() * native_scale.y * (4.6 if tier_two else 3.8)
	furnace_light.texture_scale = diameter / float(FIRE_LIGHT.get_width())
	furnace_light.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	furnace_light.shadow_enabled = false
	furnace_light.energy = 0.0
	furnace_light.enabled = false
	add_child(furnace_light)

# A energia depende da produção, não da presença de produtos prontos.
static func fire_light_level(intensity: float, darkness: float, clock: float, tier_two: bool) -> float:
	var flicker: float = 1.0 + sin(clock * 8.1) * 0.055 + sin(clock * 13.7) * 0.025
	var ambient: float = lerpf(0.10, 1.0, clampf(darkness * 2.0, 0.0, 1.0))
	return clampf(intensity, 0.0, 1.0) * ambient * (1.10 if tier_two else 0.87) * flicker

func _update_furnace_light(clock: float, active: bool, delta: float, darkness: float) -> void:
	if not is_instance_valid(furnace_light): return
	fire_intensity = move_toward(fire_intensity, 1.0 if active else 0.0, maxf(delta, 0.0) * (3.2 if active else 2.2))
	furnace_light.energy = fire_light_level(fire_intensity, darkness, clock + phase_offset, item_id == "fornalha_2")
	furnace_light.enabled = fire_intensity > 0.001

# Pool fixo por fornalha: cada nuvem tem idade, deriva, expansão e transparência próprias.
# Usa o relógio visual já pausável. Não modifica o tempo de fabricação.
func _update_smoke(clock: float, active: bool) -> void:
	if not is_instance_valid(smoke) or smoke_frames.size() != FRAME_COUNT: return
	if active:
		if not smoke_was_active: smoke_next = clock
		# Evita acumular emissões antigas se um frame atrasar.
		smoke_next = maxf(smoke_next, clock - SMOKE_LIFETIME)
		while smoke_next <= clock:
			var slot := posmod(smoke_serial, SMOKE_COUNT)
			smoke_births[slot] = smoke_next
			smoke_puffs[slot].texture = smoke_frames[posmod(smoke_serial, FRAME_COUNT)]
			smoke_serial += 1
			smoke_next += SMOKE_INTERVAL
	smoke_was_active = active
	var any_visible := false
	var native_scale := target.scale
	var size_factor := 1.0 if item_id == "fornalha_1" else 1.10
	for i in range(SMOKE_COUNT):
		var puff := smoke_puffs[i]
		var age := clock - smoke_births[i]
		puff.visible = age >= 0.0 and age < SMOKE_LIFETIME
		if not puff.visible: continue
		any_visible = true
		var t := clampf(age / SMOKE_LIFETIME, 0.0, 1.0)
		var wave := sin(t * 3.4 + float(i) * 1.7) * t * 2.4
		var drift := -8.0 * t * t + wave
		var rise := 2.0 + 23.0 * t
		puff.position = smoke_origin + Vector2(drift, -rise) * native_scale
		var expansion := lerpf(0.48, 1.30, t) * size_factor
		puff.scale = native_scale * expansion
		var fade_in := smoothstep(0.0, 0.13, t)
		var fade_out := 1.0 - smoothstep(0.38, 1.0, t)
		puff.modulate.a = 0.76 * fade_in * fade_out
		# Partículas antigas atrás das novas, sem depender da ordem de reciclagem.
		puff.z_index = 1 if t < 0.5 else 0
	smoke.visible = any_visible

func pulse(clock: float) -> void:
	pulse_start = clock

# Reação somente na sprite: a base, a sombra e a colisão não se movem.
func receive_item(clock: float) -> void:
	if item_id in PROCESSORS or item_id in FURNACES: receive_start = clock

static func receive_offset(elapsed: float, amplitude: float) -> float:
	if elapsed <= 0.0 or elapsed >= RECEIVE_SECONDS: return 0.0
	return -sin(PI * elapsed / RECEIVE_SECONDS) * amplitude

static func station_pulse_offset(elapsed: float, amplitude: float) -> float:
	if elapsed <= 0.0 or elapsed >= PULSE_SECONDS: return 0.0
	var t := clampf(elapsed / PULSE_SECONDS, 0.0, 1.0)
	var attack := smoothstep(0.0, STATION_BOUNCE_SECONDS / PULSE_SECONDS, t)
	var release := 1.0 - smoothstep((STATION_BOUNCE_SECONDS + STATION_SETTLE_SECONDS) / PULSE_SECONDS, 1.0, t)
	var envelope := maxf(0.0, attack * release)
	var wobble := sin(t * PI * 3.2) * 0.75 + sin(t * PI * 6.4) * 0.25
	return -amplitude * envelope * maxf(0.0, wobble)

func set_processor_state(active: bool, ready: bool) -> void:
	processor_active = active
	processor_ready = ready

func set_processor_products(products: Dictionary, database: Dictionary, clock: float) -> void:
	if is_instance_valid(product_badge): product_badge.set_products(products, database, clock)

func update_furnace(clock: float, state: Dictionary, delta: float = 0.0, darkness: float = 0.0) -> void:
	var flags := furnace_flags(state)
	_apply(clock, flags.x != 0, flags.y != 0, false)
	_update_furnace_light(clock, flags.x != 0, delta, darkness)
	if is_instance_valid(product_badge): product_badge.update_visual(clock)
	if is_instance_valid(target):
		var lift := receive_offset(clock - receive_start, maxf(2.0, absf(target.scale.y) * 3.0))
		target.position = base_sprite_position + Vector2(0, lift)

func update_visual(clock: float) -> void:
	if item_id in PROCESSORS:
		_apply(clock, processor_active, processor_ready, false)
		if is_instance_valid(product_badge): product_badge.update_visual(clock)
		if is_instance_valid(target):
			var lift := receive_offset(clock - receive_start, maxf(2.0, absf(target.scale.y) * 3.0))
			target.position = base_sprite_position + Vector2(0, lift)
	else:
		var active := clock - pulse_start < PULSE_SECONDS
		_apply(clock, active, false, true)
		if is_instance_valid(target):
			var amplitude := maxf(2.0, absf(target.scale.y) * (2.6 if item_id in STATIONS else 1.7))
			var lift := station_pulse_offset(clock - pulse_start, amplitude) if active else 0.0
			target.position = base_sprite_position + Vector2(0, lift)

func _apply(clock: float, active: bool, ready: bool, single_pulse: bool) -> void:
	if not is_instance_valid(target): return
	var elapsed := clock - pulse_start if single_pulse else clock + phase_offset
	var frame := posmod(floori(maxf(0.0, elapsed) / FRAME_SECONDS), FRAME_COUNT) if active else -1
	if frame != last_frame:
		target.texture = frame_textures[frame] if frame >= 0 and frame_textures.size() == FRAME_COUNT else idle
		last_frame = frame
	_update_smoke(clock, active)
	if is_instance_valid(badge):
		var use_generic_badge := ready and not (item_id in FURNACES) and not is_instance_valid(product_badge)
		badge.visible = use_generic_badge
		if use_generic_badge: badge.position = badge_origin + Vector2(0, sin(clock * 4.0) * 1.5 * target.scale.y)
