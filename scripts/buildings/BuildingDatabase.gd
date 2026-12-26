extends RefCounted
## Catálogo de instalações únicas da fazenda. Novos tipos podem ser acrescentados aqui.
## Duração provisória, em viradas do calendário (não em segundos reais).
const DEFINITIONS := {
	"coop": {"name": "Galinheiro", "construction_days": 3, "upgrade_days": [3, 4], "interior_sizes": [Vector2i(14, 12), Vector2i(16, 14), Vector2i(18, 16)], "cells": Vector2i(4, 3)},
	"barn": {"name": "Estábulo", "construction_days": 4, "upgrade_days": [4, 5], "interior_sizes": [Vector2i(16, 14), Vector2i(18, 16), Vector2i(20, 18)], "cells": Vector2i(6, 4)}
}
const FARM_SCENE := "res://scenes/world/test_map.tscn" # Mapa de testes até existir a fazenda definitiva.
const FARM_MAP := "farm" # ID lógico estável; independente do caminho da cena.

static func info(id: String) -> Dictionary:
	var definition: Dictionary = DEFINITIONS.get(id, {})
	return definition.duplicate(true)

static func integer(value: Variant, low: int, high: int) -> bool:
	if not (value is int or value is float): return false
	return float(value) >= float(low) and float(value) <= float(high) and floorf(float(value)) == float(value)

static func valid_site(site: Variant) -> bool:
	if not site is Dictionary: return false
	return str(site.get("map", "")) == FARM_MAP and integer(site.get("x"), -1000000, 1000000) and integer(site.get("y"), -1000000, 1000000) and site.get("provisional") is bool

# V1.0/V1.1: level sem phase é um registro lógico legado, sem terreno.
static func valid_record(record: Variant) -> bool:
	if not record is Dictionary or not integer(record.get("level"), 0, 3): return false
	if not record.has("phase"):
		if record.has("upgrade"): return false
		return not record.has("site") and not record.has("elapsed_days") and not record.has("total_days")
	var level := int(record["level"])
	if not integer(record.get("total_days"), 1, 365): return false
	var total := int(record["total_days"])
	if not integer(record.get("elapsed_days"), 0, total): return false
	var elapsed := int(record["elapsed_days"])
	if record.has("upgrade"):
		if str(record["phase"]) != "ready" or level < 1 or level >= 3: return false
		var upgrade: Variant = record["upgrade"]
		if not upgrade is Dictionary: return false
		if not integer(upgrade.get("target_level"), level + 1, level + 1): return false
		if not integer(upgrade.get("total_days"), 1, 365): return false
		if not integer(upgrade.get("elapsed_days"), 0, int(upgrade["total_days"]) - 1): return false
	match str(record["phase"]):
		"purchased": return level == 0 and elapsed == 0 and not record.has("site")
		"building": return level == 0 and elapsed < total and valid_site(record.get("site"))
		"ready": return level >= 1 and elapsed == total and valid_site(record.get("site"))
		_: return false

static func footprint(id: String, cell: Vector2i) -> Rect2i:
	if not DEFINITIONS.has(id): return Rect2i()
	return Rect2i(cell, DEFINITIONS[id]["cells"])

static func interior_size(id: String, level: int) -> Vector2i:
	if not DEFINITIONS.has(id): return Vector2i.ZERO
	return DEFINITIONS[id]["interior_sizes"][clampi(level, 1, 3) - 1]

static func upgrade_days(id: String, level: int) -> int:
	if not DEFINITIONS.has(id) or level < 1 or level >= 3: return 0
	return int(DEFINITIONS[id]["upgrade_days"][level - 1])

# V1.8 — custo por nível de destino; valores provisórios de balanceamento.
const CONTRACT_COSTS := {
	"coop": [
		{"gold": 1800, "materials": {"madeira": 100, "pedra": 50}},
		{"gold": 3000, "materials": {"madeira": 150, "pedra": 75, "barra_cobre": 4}},
		{"gold": 4800, "materials": {"madeira": 200, "pedra": 100, "barra_ferro": 6}}
	],
	"barn": [
		{"gold": 3500, "materials": {"madeira": 180, "pedra": 100}},
		{"gold": 5500, "materials": {"madeira": 250, "pedra": 140, "barra_cobre": 8}},
		{"gold": 8500, "materials": {"madeira": 320, "pedra": 200, "barra_ferro": 12}}
	]
}

static func contract_cost(id: String, target: int) -> Dictionary:
	if not CONTRACT_COSTS.has(id) or target < 1 or target > 3: return {}
	return CONTRACT_COSTS[id][target - 1].duplicate(true)
