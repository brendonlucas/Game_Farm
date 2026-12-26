extends RefCounted
## V1.6 — catálogo com filtros ambientais (habitat, horário, clima e estação).
const RARITY_WEIGHTS: Array[float] = [50.0, 28.0, 15.0, 6.0, 1.0]
const SPECIES: Array[Dictionary] = [
	{"item_id": "peixe_carpa", "name": "Carpa", "rarity": "Comum", "rarity_index": 0, "min_cm": 20, "max_cm": 85, "profile_id": "calm", "description": "Peixe resistente que prefere águas calmas.", "icon": "res://assets/items/fishing/peixe_carpa.png", "base_xp": 10, "habitats": ["lake", "pond"], "times": ["day", "afternoon"], "weathers": ["sunny", "cloudy", "rain"], "seasons": ["spring", "summer", "autumn"]},
	{"item_id": "peixe_tilapia", "name": "Tilápia", "rarity": "Comum", "rarity_index": 0, "min_cm": 15, "max_cm": 50, "profile_id": "calm", "description": "Peixe de corpo achatado e escamas prateadas.", "icon": "res://assets/items/fishing/peixe_tilapia.png", "base_xp": 10, "habitats": ["lake", "river", "pond"], "times": ["day", "afternoon"], "weathers": ["sunny", "cloudy"], "seasons": ["spring", "summer"]},
	{"item_id": "peixe_lambari", "name": "Lambari", "rarity": "Comum", "rarity_index": 0, "min_cm": 5, "max_cm": 18, "profile_id": "restless", "description": "Pequeno peixe veloz de águas doces.", "icon": "res://assets/items/fishing/peixe_lambari.png", "base_xp": 10, "habitats": ["river", "lake"], "times": ["morning", "day"], "weathers": ["sunny", "cloudy"], "seasons": ["spring", "summer", "autumn"]},
	{"item_id": "peixe_truta", "name": "Truta", "rarity": "Comum", "rarity_index": 0, "min_cm": 15, "max_cm": 60, "profile_id": "jumper", "description": "Peixe de águas frescas com pequenas manchas.", "icon": "res://assets/items/fishing/peixe_truta.png", "base_xp": 10, "habitats": ["river", "mountain", "lake"], "times": ["morning", "day"], "weathers": ["cloudy", "rain"], "seasons": ["autumn", "winter", "spring"]},
	{"item_id": "peixe_perca", "name": "Perca", "rarity": "Incomum", "rarity_index": 1, "min_cm": 15, "max_cm": 55, "profile_id": "restless", "description": "Peixe de listras escuras e nadadeiras marcantes.", "icon": "res://assets/items/fishing/peixe_perca.png", "base_xp": 18, "habitats": ["lake", "river"], "times": ["afternoon", "night"], "weathers": ["sunny", "cloudy", "rain"], "seasons": ["spring", "summer", "autumn"]},
	{"item_id": "peixe_salmao", "name": "Salmão", "rarity": "Incomum", "rarity_index": 1, "min_cm": 35, "max_cm": 120, "profile_id": "jumper", "description": "Peixe forte que enfrenta a correnteza.", "icon": "res://assets/items/fishing/peixe_salmao.png", "base_xp": 18, "habitats": ["river", "waterfall"], "times": ["morning", "day"], "weathers": ["cloudy", "rain"], "seasons": ["autumn", "winter"]},
	{"item_id": "peixe_pacu", "name": "Pacu", "rarity": "Incomum", "rarity_index": 1, "min_cm": 20, "max_cm": 80, "profile_id": "calm", "description": "Peixe arredondado de nadadeiras avermelhadas.", "icon": "res://assets/items/fishing/peixe_pacu.png", "base_xp": 18, "habitats": ["lake", "pond"], "times": ["day", "afternoon"], "weathers": ["sunny", "rain"], "seasons": ["summer", "spring"]},
	{"item_id": "peixe_bagre", "name": "Bagre", "rarity": "Raro", "rarity_index": 2, "min_cm": 25, "max_cm": 150, "profile_id": "diver", "description": "Peixe de fundo com longos barbilhões.", "icon": "res://assets/items/fishing/peixe_bagre.png", "base_xp": 30, "habitats": ["river", "lake", "swamp"], "times": ["night", "afternoon"], "weathers": ["rain", "cloudy"], "seasons": ["spring", "summer", "autumn"]},
	{"item_id": "peixe_dourado", "name": "Dourado", "rarity": "Raro", "rarity_index": 2, "min_cm": 30, "max_cm": 100, "profile_id": "restless", "description": "Predador de escamas douradas e nado veloz.", "icon": "res://assets/items/fishing/peixe_dourado.png", "base_xp": 30, "habitats": ["river"], "times": ["day", "afternoon"], "weathers": ["sunny", "cloudy"], "seasons": ["spring", "summer"]},
	{"item_id": "peixe_enguia", "name": "Enguia", "rarity": "Raro", "rarity_index": 2, "min_cm": 25, "max_cm": 110, "profile_id": "diver", "description": "Peixe alongado que se esconde no fundo.", "icon": "res://assets/items/fishing/peixe_enguia.png", "base_xp": 30, "habitats": ["lake", "swamp", "river"], "times": ["night"], "weathers": ["rain", "cloudy"], "seasons": ["autumn", "winter"]},
	{"item_id": "peixe_koi", "name": "Carpa Koi", "rarity": "Épico", "rarity_index": 3, "min_cm": 25, "max_cm": 90, "profile_id": "jumper", "description": "Carpa ornamental de manchas alaranjadas.", "icon": "res://assets/items/fishing/peixe_koi.png", "base_xp": 50, "habitats": ["pond", "lake"], "times": ["morning", "day"], "weathers": ["sunny"], "seasons": ["spring", "summer"]},
	{"item_id": "peixe_esturjao", "name": "Esturjão", "rarity": "Épico", "rarity_index": 3, "min_cm": 45, "max_cm": 180, "profile_id": "diver", "description": "Peixe antigo de corpo protegido por placas.", "icon": "res://assets/items/fishing/peixe_esturjao.png", "base_xp": 50, "habitats": ["river", "deep_lake"], "times": ["afternoon", "night"], "weathers": ["cloudy", "rain"], "seasons": ["autumn", "winter"]},
	{"item_id": "peixe_cristal", "name": "Peixe Cristal", "rarity": "Épico", "rarity_index": 3, "min_cm": 15, "max_cm": 55, "profile_id": "erratic", "description": "Espécie fantástica de escamas translúcidas.", "icon": "res://assets/items/fishing/peixe_cristal.png", "base_xp": 50, "habitats": ["lake", "cave", "mountain"], "times": ["night", "morning"], "weathers": ["cloudy", "rain", "storm"], "seasons": ["winter", "autumn"]},
	{"item_id": "peixe_carpa_lunar", "name": "Carpa Lunar", "rarity": "Lendário", "rarity_index": 4, "min_cm": 40, "max_cm": 130, "profile_id": "erratic", "description": "Carpa fantástica de escamas que lembram a lua.", "icon": "res://assets/items/fishing/peixe_carpa_lunar.png", "base_xp": 90, "habitats": ["lake", "pond", "deep_lake"], "times": ["night"], "weathers": ["sunny", "cloudy"], "seasons": ["winter", "autumn"]},
	{"item_id": "peixe_solar", "name": "Peixe Solar", "rarity": "Lendário", "rarity_index": 4, "min_cm": 35, "max_cm": 115, "profile_id": "erratic", "description": "Espécie fantástica de nadadeiras luminosas.", "icon": "res://assets/items/fishing/peixe_solar.png", "base_xp": 90, "habitats": ["lake", "river"], "times": ["day"], "weathers": ["sunny", "clear"], "seasons": ["summer"]},
]

static func roll_species(context: Dictionary = {}) -> Dictionary:
	var habitat := str(context.get("habitat", "lake")).to_lower()
	var period := str(context.get("period", "day")).to_lower()
	var weather := str(context.get("weather", "sunny")).to_lower()
	var season := str(context.get("season", "spring")).to_lower()
	# Raridades sem espécies elegíveis não participam do sorteio.
	var pools: Array = []
	var weights: Array[float] = RARITY_WEIGHTS.duplicate()
	var total := 0.0
	for tier in range(weights.size()):
		var candidates := _candidates_for_tier(tier, habitat, period, weather, season)
		pools.append(candidates)
		if candidates.is_empty():
			weights[tier] = 0.0
			continue
		if weather == "rain" or weather == "storm":
			if tier == 2: weights[tier] += 3.0
			if tier == 3: weights[tier] += 1.0
		if period == "night":
			if tier == 2: weights[tier] += 2.0
			if tier == 4: weights[tier] += 0.6
		if tier >= 2: weights[tier] *= 1.0 + maxf(0.0, float(context.get("rare_bonus", 0.0)))
		if tier >= 3: weights[tier] *= 1.0 + maxf(0.0, float(context.get("epic_bonus", 0.0)))
		total += weights[tier]
	if total <= 0.0: return {}
	var roll := randf() * total
	for tier in range(weights.size()):
		if weights[tier] <= 0.0: continue
		roll -= weights[tier]
		if roll <= 0.0:
			var candidates: Array = pools[tier]
			return candidates[randi_range(0, candidates.size() - 1)].duplicate(true)
	# Proteção contra arredondamento no limite superior.
	for tier in range(weights.size()-1, -1, -1):
		if weights[tier] > 0.0:
			var candidates: Array = pools[tier]
			return candidates[randi_range(0, candidates.size() - 1)].duplicate(true)
	return {}

static func roll_size_cm(species: Dictionary) -> float:
	return float(randi_range(int(species["min_cm"]) * 10, int(species["max_cm"]) * 10)) / 10.0

static func _candidates_for_tier(tier: int, habitat: String, period: String, weather: String, season: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for fish in SPECIES:
		if int(fish.get("rarity_index", 0)) != tier:
			continue
		if _matches(fish, habitat, period, weather, season):
			out.append(fish)
	return out

static func _matches(fish: Dictionary, habitat: String, period: String, weather: String, season: String) -> bool:
	return _contains_value(fish.get("habitats", []), habitat) \
		and _contains_value(fish.get("times", []), period) \
		and _contains_value(fish.get("weathers", []), weather) \
		and _contains_value(fish.get("seasons", []), season)

static func _contains_value(source: Variant, value: String) -> bool:
	if source is Array:
		for entry in source:
			if str(entry).to_lower() == value or str(entry).to_lower() == "any":
				return true
	return false
