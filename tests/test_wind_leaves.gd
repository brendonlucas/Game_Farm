extends SceneTree
const Leaves = preload("res://scripts/world/WindLeaves.gd")
func _initialize() -> void:
	assert(Leaves.spawn_rate(2, "Ensolarado") > Leaves.spawn_rate(0, "Ensolarado"))
	assert(Leaves.spawn_rate(0, "Ensolarado") > Leaves.spawn_rate(1, "Ensolarado"))
	assert(Leaves.spawn_rate(1, "Ensolarado") > Leaves.spawn_rate(3, "Ensolarado"))
	assert(Leaves.wind_factor("Tempestade") > Leaves.wind_factor("Chuva"))
	assert(Leaves.spawn_rate(2, "Tempestade") > Leaves.spawn_rate(2, "Ensolarado"))
	assert(is_zero_approx(Leaves.leaf_alpha(0.0, 10.0)))
	assert(is_equal_approx(Leaves.leaf_alpha(5.0, 10.0), 1.0))
	assert(is_zero_approx(Leaves.leaf_alpha(10.0, 10.0)))
	assert(Leaves.MAX_LEAVES == 32)
	print("WindLeaves: regras OK")
	quit()
