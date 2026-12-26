extends Node2D
## Efeito puramente visual: pool limitado, em coordenadas de mundo.
const MAX_PARTICLES: int = 64
const WALK_SPEED: float = 80.0
const PALETTES: Dictionary = {
	"dirt": [Color("#b98b50"), Color("#dbaf70"), Color("#f0cc91")],
	"sand": [Color("#c8a46b"), Color("#e6c78b"), Color("#f5dfad")],
	"tilled": [Color("#906039"), Color("#bd8852"), Color("#dbad71")],
	"snow": [Color("#adc5d7"), Color("#dbeaf1"), Color("#f6faff")]
}

class DustParticle:
	var origin: Vector2 = Vector2.ZERO
	var velocity: Vector2 = Vector2.ZERO
	var life: float = 0.5
	var age: float = 0.0
	var size: float = 2.0
	var tint: Color = Color.WHITE
	var puff: bool = false

var _particles: Array[DustParticle] = []
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	# Filho do controlador: desaparece ao sair do mapa. Não acompanha o jogador.
	top_level = true
	global_transform = Transform2D.IDENTITY
	z_as_relative = false
	z_index = 0 # Acima do terreno, abaixo das nuvens e das interfaces.
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_rng.randomize()
	set_process(false)

static func particle_surface(surface: String, weather: String) -> String:
	if weather in ["Chuva", "Tempestade"]: return ""
	if surface not in PALETTES: return ""
	return "snow" if weather == "Neve" else surface

static func particles_for_speed(speed: float, intensity: float) -> int:
	if intensity <= 0.0: return 0
	var fast: float = clampf((speed - WALK_SPEED) / 75.0, 0.0, 1.0)
	return clampi(roundi(lerpf(5.0, 8.0, fast) * intensity), 1, 12)

func emit_step(point: Vector2, direction: Vector2, surface: String, weather: String, speed: float, intensity: float = 1.0) -> void:
	var kind: String = particle_surface(surface, weather)
	if kind.is_empty() or direction.is_zero_approx(): return
	var count: int = particles_for_speed(speed, intensity)
	if count == 0: return
	var colors: Array = PALETTES[kind]
	var heading: Vector2 = direction.normalized()
	var across: Vector2 = Vector2(-heading.y, heading.x)
	var local_point: Vector2 = to_local(point)
	var fast: float = clampf((speed - WALK_SPEED) / 75.0, 0.0, 1.0)
	for i in range(count):
		if _particles.size() >= MAX_PARTICLES: _particles.pop_front()
		var p := DustParticle.new()
		p.puff = i < 2 and kind != "snow"
		p.origin = local_point - heading * _rng.randf_range(0.0, 4.0) + across * _rng.randf_range(-4.0, 4.0)
		p.velocity = -heading * _rng.randf_range(10.0, 23.0) * (1.0 + fast * 0.45) + across * _rng.randf_range(-12.0, 12.0)
		p.life = _rng.randf_range(0.32, 0.58) if kind != "snow" else _rng.randf_range(0.28, 0.48)
		p.size = _rng.randf_range(2.8, 4.3) if p.puff else _rng.randf_range(1.5, 2.7)
		p.tint = colors[_rng.randi_range(0, colors.size() - 1)]
		p.tint.a = _rng.randf_range(0.48, 0.74) * clampf(intensity, 0.0, 1.0)
		_particles.append(p)
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	for i in range(_particles.size() - 1, -1, -1):
		var p: DustParticle = _particles[i]
		p.age += maxf(delta, 0.0)
		if p.age >= p.life: _particles.remove_at(i)
	queue_redraw()
	if _particles.is_empty(): set_process(false)

func _draw() -> void:
	for p in _particles:
		var t: float = clampf(p.age / p.life, 0.0, 1.0)
		# Desacelera e sobe poucos pixels, sem arrastar a nuvem com a câmera.
		var travel: float = p.life * (t - 0.38 * t * t)
		var point: Vector2 = (p.origin + p.velocity * travel + Vector2(0.0, -7.0 * t)).round()
		var tint: Color = p.tint
		tint.a *= (1.0 - smoothstep(0.12, 1.0, t))
		var size_px: float = maxf(1.0, roundf(p.size * lerpf(1.0, 1.45, t)))
		if p.puff:
			# Silhueta pixelada de uma pequena nuvem, sem blur nem textura externa.
			var half: float = maxf(1.0, floorf(size_px * 0.5))
			draw_rect(Rect2(point - Vector2(size_px, half), Vector2(size_px * 2.0, size_px)), tint)
			draw_rect(Rect2(point - Vector2(half, size_px), Vector2(size_px, half)), tint)
		else:
			draw_rect(Rect2(point - Vector2.ONE * floorf(size_px * 0.5), Vector2.ONE * size_px), tint)
