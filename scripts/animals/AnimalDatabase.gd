extends RefCounted
## Definições compartilhadas; nenhuma instância de animal é armazenada aqui.
const SPECIES := {
	"chicken": {"name": "Galinha", "building": "coop", "adult_age": 5, "senior_age": 112, "product": "ovo", "production_days": 1, "breeding_days": 3, "breeding_cooldown": 5},
	"cow": {"name": "Vaca", "building": "barn", "adult_age": 10, "senior_age": 224, "product": "leite", "production_days": 1, "breeding_days": 5, "breeding_cooldown": 7}
}
const BUILDINGS := {"coop": "Galinheiro", "barn": "Estábulo"}
const CAPACITIES := [0, 4, 8, 12]

static func species_info(id: String) -> Dictionary:
	var info: Dictionary = SPECIES.get(id, {})
	return info.duplicate(true)

static func capacity(level: int) -> int:
	return int(CAPACITIES[clampi(level, 0, CAPACITIES.size() - 1)])

# Crescimento e idade são independentes. Saves antigos já tinham maturidade por idade.
static func growth_days(species_id: String, animal: Dictionary) -> int:
	var limit := int(SPECIES.get(species_id, {}).get("adult_age", 1))
	return clampi(int(animal.get("growth_days", animal.get("age_days", 0))), 0, limit)

static func is_adult(species_id: String, animal: Dictionary) -> bool:
	return SPECIES.has(species_id) and growth_days(species_id, animal) >= int(SPECIES[species_id]["adult_age"])

static func life_stage(species_id: String, animal: Dictionary) -> String:
	if not SPECIES.has(species_id): return "Desconhecido"
	if not is_adult(species_id, animal): return "Filhote"
	if int(animal.get("age_days", 0)) >= int(SPECIES[species_id]["senior_age"]): return "Idoso"
	return "Adulto"

static func growth_info(species_id: String, animal: Dictionary) -> Dictionary:
	var info := species_info(species_id)
	if info.is_empty(): return {}
	var goal := int(info["adult_age"])
	var grown := growth_days(species_id, animal)
	return {"stage": life_stage(species_id, animal), "days": grown, "goal": goal,
		"remaining": goal - grown, "adult": grown >= goal}
