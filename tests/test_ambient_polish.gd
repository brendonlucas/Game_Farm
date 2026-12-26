extends SceneTree
const LIGHT = preload("res://scripts/world/WorldDayLight.gd")
const CLOUDS = preload("res://scripts/world/CloudShadows.gd")
const LEAVES = preload("res://scripts/world/WindLeaves.gd")
const FIREFLIES = preload("res://scripts/world/Fireflies.gd")
const DUST = preload("res://scripts/world/FootstepDust.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var light := LIGHT.new()
	root.add_child(light)
	var clouds := light.get_node("CloudShadows") as CLOUDS
	var leaves := light.get_node("WindLeaves") as LEAVES
	var flies := light.get_node("Fireflies") as FIREFLIES
	assert(clouds != null and leaves != null and flies != null)
	light.update_light(720.0, "Ensolarado", 0)
	assert(is_equal_approx(clouds._target, 0.34))
	assert(is_zero_approx(flies._target))
	# Hora de teste funciona sem nova chamada do TimeSystem.
	light.preview_hour = 21.0
	light._process(0.2)
	assert(is_zero_approx(clouds._target))
	assert(is_equal_approx(flies._target, 1.0))
	light.preview_hour = -1.0
	light._process(0.2)
	assert(is_equal_approx(clouds._target, 0.34))
	assert(is_zero_approx(flies._target))
	light.cloud_shadows_enabled = false
	light.wind_leaves_frequency = 0.0
	light.fireflies_density = 0.0
	light._process(0.2)
	assert(not clouds.enabled)
	assert(is_zero_approx(leaves.frequency))
	assert(is_zero_approx(flies.density))
	light.update_light(1260.0, "Tempestade", 0)
	assert(is_zero_approx(clouds._target))
	assert(is_zero_approx(flies._target))
	assert(leaves._weather == "Tempestade")
	assert(DUST.particle_surface("dirt", "Tempestade").is_empty())
	assert(DUST.MAX_PARTICLES == 64 and LEAVES.MAX_LEAVES == 32 and FIREFLIES.MAX_FIREFLIES == 24)
	light.free()
	print("Ambientacao V1.5: integracao OK")
	quit()
