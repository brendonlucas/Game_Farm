extends RefCounted
## Perfis de movimento associados às espécies na V1.5.
## Os campos de movimento serão usados pelo minigame V1.4.
const PROFILES: Array[Dictionary] = [
	{"id": "calm", "name": "Calmo", "weight": 32.0, "speed": 0.65, "change_interval": 1.35, "jump_chance": 0.05, "vertical_bias": 0.0, "tug": 0.65},
	{"id": "restless", "name": "Agitado", "weight": 25.0, "speed": 1.15, "change_interval": 0.55, "jump_chance": 0.12, "vertical_bias": 0.0, "tug": 1.0},
	{"id": "jumper", "name": "Saltador", "weight": 18.0, "speed": 1.3, "change_interval": 0.85, "jump_chance": 0.38, "vertical_bias": 0.45, "tug": 1.25},
	{"id": "diver", "name": "Mergulhador", "weight": 15.0, "speed": 1.25, "change_interval": 0.9, "jump_chance": 0.28, "vertical_bias": -0.45, "tug": 1.4},
	{"id": "erratic", "name": "Errático", "weight": 10.0, "speed": 1.6, "change_interval": 0.32, "jump_chance": 0.45, "vertical_bias": 0.0, "tug": 1.65},
]

static func profile_for(id: String) -> Dictionary:
	for profile in PROFILES:
		if str(profile["id"]) == id:
			return profile.duplicate(true)
	return PROFILES[0].duplicate(true)

static func roll_profile() -> Dictionary:
	var total: float = 0.0
	for profile in PROFILES:
		total += float(profile["weight"])
	var roll := randf() * total
	for profile in PROFILES:
		roll -= float(profile["weight"])
		if roll < 0.0:
			return profile.duplicate(true)
	return PROFILES[0].duplicate(true)

# Deslocamento visual da boia durante a fisgada, em unidades do mundo.
static func bobber_tug(profile: Dictionary, elapsed: float) -> Vector2:
	var strength := float(profile.get("tug", 1.0))
	var id := str(profile.get("id", "calm"))
	var wave := sin(elapsed * 13.0)
	var horizontal := wave * 1.8
	var vertical := 2.5 + absf(sin(elapsed * 10.0)) * 2.0
	match id:
		"calm":
			horizontal = sin(elapsed * 6.0)
		"restless":
			horizontal = wave * 2.5
		"jumper":
			vertical = 2.0 + sin(elapsed * 15.0) * 3.0
		"diver":
			vertical = 3.0 + absf(sin(elapsed * 8.0)) * 2.8
		"erratic":
			horizontal = sin(elapsed * 19.0) * 1.8 + sin(elapsed * 31.0)
	return Vector2(horizontal, vertical) * strength
