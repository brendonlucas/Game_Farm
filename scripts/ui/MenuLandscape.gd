extends Node2D
## Render one weather state at the reference's native resolution.
const ART := "res://assets/ui/menu_animated/"
const NATIVE := Vector2(836.0, 470.0)
const LANDSCAPE_SHADER = preload("res://assets/ui/menu_animated/landscape.gdshader")
@export_enum("day", "rain", "snow", "storm") var mode: String = "day"
var rotor: Sprite2D
var particles: Array[Vector4] = []
var rng := RandomNumberGenerator.new()
var clock := 0.0
var next_flash := 12.0
var flash := 0.0
var wind := 1.0
var rain_count := 0
var snow_count := 0
var effects: Node2D

func _ready() -> void:
	setup(mode)

func setup(weather: String) -> void:
	if is_instance_valid(rotor): return
	mode = weather
	rng.randomize()
	var base_name := "rain" if mode == "storm" else mode
	wind = 1.7 if mode == "storm" else (1.25 if mode == "rain" else 0.8)
	var landscape := Sprite2D.new()
	landscape.centered = false
	landscape.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	landscape.texture = load(ART + base_name + ".png") as Texture2D
	var mat := ShaderMaterial.new()
	mat.shader = LANDSCAPE_SHADER
	mat.set_shader_parameter("regions", load(ART + base_name + "_mask.png"))
	mat.set_shader_parameter("wind", wind)
	mat.set_shader_parameter("sun", 1.0 if mode == "day" else 0.0)
	mat.set_shader_parameter("storm", 1.0 if mode == "storm" else 0.0)
	landscape.material = mat
	add_child(landscape)
	rotor = Sprite2D.new()
	rotor.texture = load(ART + base_name + "_rotor.png") as Texture2D
	rotor.position = Vector2(554, 260)
	rotor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if mode == "storm": rotor.modulate = Color(0.68,0.72,0.82)
	add_child(rotor)
	effects = Node2D.new()
	add_child(effects)
	effects.draw.connect(_draw_weather)
	rain_count = 180 if mode == "rain" else (330 if mode == "storm" else 0)
	snow_count = 110 if mode == "snow" else 0
	for i in range(rain_count + snow_count):
		particles.append(Vector4(rng.randf_range(-20, NATIVE.x + 20), rng.randf_range(-20, NATIVE.y + 20), rng.randf_range(0.7,1.35), rng.randf_range(0,TAU)))
	next_flash = rng.randf_range(11.0,24.0)

func _process(delta: float) -> void:
	if not is_instance_valid(rotor): return
	clock += delta
	rotor.rotation = fposmod(rotor.rotation + delta * 0.30 * wind, TAU)
	for i in range(particles.size()):
		var p := particles[i]
		if rain_count > 0:
			p.x -= delta * 95.0 * wind * p.z
			p.y += delta * 290.0 * wind * p.z
		else:
			p.x += delta * (12.0 + sin(clock * 0.85 + p.w) * 15.0) * p.z
			p.y += delta * 23.0 * p.z
		if p.y > NATIVE.y + 20.0:
			p.y = -20.0
			p.x = rng.randf_range(0,NATIVE.x)
		if p.x < -22.0: p.x = NATIVE.x + 20.0
		if p.x > NATIVE.x + 22.0: p.x = -20.0
		particles[i] = p
	if mode == "storm":
		next_flash -= delta
		if next_flash <= 0.0:
			flash = 0.20
			next_flash = rng.randf_range(11.0,24.0)
		flash = maxf(0.0, flash - delta * 0.80)
	effects.queue_redraw()

func _draw_weather() -> void:
	for p in particles:
		var point := Vector2(floor(p.x),floor(p.y))
		if rain_count > 0:
			effects.draw_line(point, point + Vector2(-4.0 * wind, 12.0 * p.z), Color(0.72,0.85,1.0,0.23 if mode == "rain" else 0.35), 1.0)
		else:
			var flake_size := 2.0 if p.z > 1.0 else 1.0
			effects.draw_rect(Rect2(point,Vector2.ONE * flake_size),Color(0.96,0.98,1.0,0.8))
	if flash > 0.0:
		effects.draw_rect(Rect2(Vector2.ZERO,NATIVE),Color(0.83,0.89,1.0,flash))
