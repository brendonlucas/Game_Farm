extends SceneTree
const Fireflies = preload("res://scripts/world/Fireflies.gd")
func _initialize() -> void:
	assert(is_zero_approx(Fireflies.night_factor(720.0, "Ensolarado", 0)))
	assert(is_equal_approx(Fireflies.night_factor(1200.0, "Ensolarado", 0), 1.0))
	assert(Fireflies.night_factor(1100.0, "Ensolarado", 0) > 0.0)
	assert(is_equal_approx(Fireflies.night_factor(1500.0, "Ensolarado", 1), 1.0))
	assert(Fireflies.night_factor(330.0, "Ensolarado", 1) < 1.0)
	assert(is_zero_approx(Fireflies.night_factor(360.0, "Ensolarado", 0)))
	for weather in ["Chuva", "Tempestade", "Neve"]:
		assert(is_zero_approx(Fireflies.night_factor(1250.0, weather, 0)))
	assert(is_zero_approx(Fireflies.night_factor(1250.0, "Ensolarado", 3)))
	assert(Fireflies.target_count(1, 1.0) > Fireflies.target_count(0, 1.0))
	assert(Fireflies.target_count(0, 10.0) == Fireflies.MAX_FIREFLIES)
	assert(Fireflies.target_count(3, 2.0) == 0)
	assert(Fireflies.target_count(0, 0.0) == 0)
	for i in range(100):
		var value: float = Fireflies.pulse(float(i) * 0.1, 0.0)
		assert(value >= 0.0 and value <= 1.0)
	print("Fireflies: regras OK")
	quit()
