extends RefCounted
## Serviço global sem cache: usa exclusivamente o snapshot do mundo ativo.
## V1.8: cuidados, produção e reprodução persistente.
const DB = preload("res://scripts/animals/AnimalDatabase.gd")
const BUILDING_DB = preload("res://scripts/buildings/BuildingDatabase.gd")
const PROFESSIONS = preload("res://scripts/crafting/ProfessionProgress.gd")
const PROFESSION_ID := "criacao_animais"
const XP_PET := 5
const XP_FEED := 3
const XP_PRODUCT := 10
const SAVE_KEY := "animal_farm"
const VERSION := 1
const FEED_ITEM := "trigo"
const HUNGER_LOSS := 30
const THIRST_LOSS := 40
# Valores de balanceamento V1.4, centralizados para ajuste posterior.
const PET_FRIENDSHIP := 5
const PET_HAPPINESS := 8
const DAILY_CARE_BONUS := 3
const DAILY_MISSING_PENALTY := 8
const DAILY_NO_PET_PENALTY := 2
const HEALTH_LOW_NEED := 40
const HEALTH_LOSS_PER_NEED := 8
const HEALTH_RECOVERY := 5
const PRODUCT_QUALITIES := ["Normal", "Superior", "Excelente"]
const BREED_HEALTH := 80
const BREED_HAPPINESS := 70
const BREED_NEED := 80
const STATS := ["satiety", "hydration", "happiness", "health", "friendship"]

static func _active() -> bool:
	return not str(Saves.current.get("id", "")).is_empty()

static func _empty_state() -> Dictionary:
	var buildings := {}
	for id in BUILDING_DB.DEFINITIONS:
		buildings[id] = {"level": 0}
	return {"version": VERSION, "next_id": 1, "days_elapsed": 0,
		"buildings": buildings, "animals": {}, "breeding": {}}

# Não altera saves antigos ao consultar. Não sobrescreve estado inválido ou versão futura.
static func snapshot() -> Dictionary:
	if not _active(): return {}
	if not Saves.current.has(SAVE_KEY): return _empty_state()
	var raw: Variant = Saves.current[SAVE_KEY]
	if not raw is Dictionary: return {}
	var state: Dictionary = raw.duplicate(true)
	if int(state.get("version", -1)) != VERSION: return {}
	if not state.get("buildings") is Dictionary or not state.get("animals") is Dictionary: return {}
	var buildings: Dictionary = state["buildings"]
	var animals: Dictionary = state["animals"]
	for key in buildings:
		if not BUILDING_DB.DEFINITIONS.has(key) or not BUILDING_DB.valid_record(buildings[key]): return {}
	# Mantém os registros antigos; novos tipos no catálogo começam não adquiridos.
	for key in BUILDING_DB.DEFINITIONS:
		if not buildings.has(key):
			if DB.BUILDINGS.has(key): return {}
			buildings[key] = {"level": 0}
	if not _valid_integer(state.get("next_id"), 1, 2000000000): return {}
	if not _valid_integer(state.get("days_elapsed"), 0, 2000000000): return {}
	var counts := {"coop": 0, "barn": 0}
	for key in animals:
		var animal: Variant = animals[key]
		if not animal is Dictionary: return {}
		var id := str(key)
		if not id.begins_with("animal_") or not id.trim_prefix("animal_").is_valid_int(): return {}
		var number := int(id.trim_prefix("animal_"))
		if number < 1 or number >= int(state["next_id"]) or str(animal.get("id", "")) != id: return {}
		var species := DB.species_info(str(animal.get("species", "")))
		if species.is_empty(): return {}
		var home := str(animal.get("building", ""))
		if home != str(species["building"]): return {}
		if not animal.get("name") is String or str(animal["name"]).strip_edges().is_empty(): return {}
		if not _valid_integer(animal.get("age_days"), 0, 2000000000): return {}
		# Migração sem reverter adultos ou retirar dias de crescimento dos saves V1.4.
		var growth_limit := mini(int(species["adult_age"]), int(animal["age_days"]))
		if not _valid_integer(animal.get("growth_days", growth_limit), 0, growth_limit): return {}
		animal["growth_days"] = int(animal.get("growth_days", growth_limit))
		# Saves anteriores não têm produto pendente nem contador de produção.
		var quality: Variant = animal.get("pending_quality", "")
		if not quality is String or (quality != "" and quality not in PRODUCT_QUALITIES): return {}
		if quality != "" and not DB.is_adult(str(animal["species"]), animal): return {}
		var interval := maxi(1, int(species.get("production_days", 1)))
		if not _valid_integer(animal.get("production_progress", 0), 0, interval - 1): return {}
		animal["pending_quality"] = quality
		animal["production_progress"] = int(animal.get("production_progress", 0))
		if not _valid_integer(animal.get("breeding_cooldown", 0), 0, int(species["breeding_cooldown"])): return {}
		animal["breeding_cooldown"] = int(animal.get("breeding_cooldown", 0))
		for stat in STATS:
			if not _valid_integer(animal.get(stat), 0, 100): return {}
		counts[home] = int(counts[home]) + 1
	for home in counts:
		if int(counts[home]) > DB.capacity(int(buildings[home]["level"])): return {}
	# Campos opcionais: saves V1.2.7 continuam válidos.
	if not state.get("supplies", {}) is Dictionary: return {}
	var supplies: Dictionary = state.get("supplies", {})
	for home in supplies:
		if not DB.BUILDINGS.has(home) or not supplies[home] is Dictionary: return {}
		for kind in ["food", "water"]:
			if not _valid_integer(supplies[home].get(kind, 0), 0, 24): return {}
	for animal in animals.values():
		for flag in ["fed_today", "drank_today", "petted_today"]:
			if not animal.get(flag, false) is bool: return {}
	# Registros opcionais para manter compatibilidade com todos os saves anteriores.
	var jobs: Variant = state.get("breeding", {})
	if not jobs is Dictionary: return {}
	var used := {}
	for key in jobs:
		var job: Variant = jobs[key]
		if not key is String or not job is Dictionary: return {}
		var partner: Variant = job.get("partner")
		if not partner is String or key == partner: return {}
		if not animals.has(key) or not animals.has(partner): return {}
		if used.has(key) or used.has(partner): return {}
		var first: Dictionary = animals[key]
		var second: Dictionary = animals[partner]
		var species_id := str(first["species"])
		if second["species"] != species_id or first["building"] != second["building"]: return {}
		if not DB.is_adult(species_id, first) or not DB.is_adult(species_id, second): return {}
		if not _valid_integer(job.get("remaining"), 1, int(DB.SPECIES[species_id]["breeding_days"])): return {}
		if not job.get("paused", false) is bool: return {}
		used[key] = true
		used[partner] = true
		var home := str(first["building"])
		counts[home] = int(counts[home]) + 1
	for home in counts:
		if int(counts[home]) > DB.capacity(int(buildings[home]["level"])): return {}
	state["breeding"] = jobs
	return state

static func _valid_integer(value: Variant, low: int, high: int) -> bool:
	if not (value is int or value is float): return false
	return float(value) >= float(low) and float(value) <= float(high) and floorf(float(value)) == float(value)

static func _store(state: Dictionary) -> void:
	Saves.current[SAVE_KEY] = state

static func _failure(reason: String) -> Dictionary:
	return {"ok": false, "message": reason}

static func _count(state: Dictionary, building: String) -> int:
	var count := 0
	for animal in state["animals"].values():
		if str(animal["building"]) == building: count += 1
	return count

static func occupancy(building: String) -> int:
	var state := snapshot()
	return 0 if state.is_empty() else _count(state, building)

# APIs de teste legadas (V1.0). Não são chamadas pela interface a partir de V1.2.0.
# Não permitem interferir em contratos e obras do novo gerenciador.
static func build(building: String) -> Dictionary:
	var state := snapshot()
	if state.is_empty(): return _failure("Mundo ou registro de animais indisponível.")
	if not DB.BUILDINGS.has(building): return _failure("Instalação inválida.")
	if state["buildings"][building].has("phase"): return _failure("Use o gerenciador de construções.")
	if int(state["buildings"][building]["level"]) > 0: return _failure("Já existe uma instalação desse tipo.")
	state["buildings"][building]["level"] = 1
	_store(state)
	return {"ok": true, "message": "%s registrado no nível 1." % DB.BUILDINGS[building]}

static func upgrade(building: String) -> Dictionary:
	var state := snapshot()
	if state.is_empty() or not DB.BUILDINGS.has(building): return _failure("Instalação indisponível.")
	if state["buildings"][building].has("phase"): return _failure("Use o gerenciador de construções.")
	var level := int(state["buildings"][building]["level"])
	if level < 1: return _failure("Registre a instalação primeiro.")
	if level >= 3: return _failure("A instalação já está no nível máximo.")
	state["buildings"][building]["level"] = level + 1
	_store(state)
	return {"ok": true, "message": "%s melhorado para o nível %d." % [DB.BUILDINGS[building], level + 1]}

static func remove_building(building: String) -> Dictionary:
	var state := snapshot()
	if state.is_empty() or not DB.BUILDINGS.has(building): return _failure("Instalação indisponível.")
	if state["buildings"][building].has("phase"): return _failure("Use o gerenciador de construções.")
	if int(state["buildings"][building]["level"]) == 0: return _failure("Instalação não registrada.")
	if _count(state, building) > 0: return _failure("Retire os animais antes de remover a instalação.")
	state["buildings"][building]["level"] = 0
	_store(state)
	return {"ok": true, "message": "Instalação removida."}

static func create_animal(species_id: String, custom_name: String, adult: bool = false) -> Dictionary:
	var state := snapshot()
	if state.is_empty(): return _failure("Mundo ou registro de animais indisponível.")
	var species := DB.species_info(species_id)
	if species.is_empty(): return _failure("Espécie desconhecida.")
	var home := str(species["building"])
	var limit := DB.capacity(int(state["buildings"][home]["level"]))
	if limit == 0: return _failure("Conclua a construção do %s primeiro." % DB.BUILDINGS[home])
	if _count(state, home) + reserved_births(state, home) >= limit: return _failure("Instalação lotada. Melhore a capacidade.")
	var number := int(state["next_id"])
	if number >= 2000000000: return _failure("Limite de identificadores atingido.")
	var id := "animal_%d" % number
	var display_name := custom_name.strip_edges().replace("\n", " ").replace("\r", " ").left(24)
	if display_name.is_empty(): display_name = "%s %d" % [species["name"], number]
	state["animals"][id] = {"id": id, "species": species_id, "building": home,
		"name": display_name, "age_days": int(species["adult_age"]) if adult else 0,
		"growth_days": int(species["adult_age"]) if adult else 0,
		"satiety": 100, "hydration": 100, "happiness": 50, "health": 100, "friendship": 0,
		"petted_today": false, "pending_quality": "", "production_progress": 0, "breeding_cooldown": 0}
	state["next_id"] = number + 1
	_store(state)
	return {"ok": true, "id": id, "message": "%s cadastrado(a)." % display_name}

static func remove_animal(id: String) -> Dictionary:
	var state := snapshot()
	if state.is_empty() or not state["animals"].has(id): return _failure("Animal não encontrado.")
	# Remover um dos pais cancela somente a reprodução correspondente.
	var job_id := _breeding_key(state, id)
	if not job_id.is_empty(): state["breeding"].erase(job_id)
	state["animals"].erase(id)
	_store(state)
	return {"ok": true, "message": "Animal removido do cadastro."}

# Chamado uma vez pela virada real do TimeSystem, inclusive quando o Dev usa +1 dia.
# Alterar manualmente a data não envelhece animais.
static func advance_day() -> void:
	if not _active() or not Saves.current.has(SAVE_KEY): return
	var state := snapshot()
	if state.is_empty():
		push_warning("Registro de animais inválido; virada ignorada para preservar o save.")
		return
	state["days_elapsed"] = mini(2000000000, int(state["days_elapsed"]) + 1)
	var cared := {}
	for id in daily_care_order(state):
		var animal: Dictionary = state["animals"][id]
		animal["breeding_cooldown"] = maxi(0, int(animal.get("breeding_cooldown", 0)) - 1)
		var adult_before := DB.is_adult(str(animal["species"]), animal)
		animal["age_days"] = mini(2000000000, int(animal["age_days"]) + 1)
		var home := str(animal["building"])
		var stock := _stock(state, home)
		var care_delta := 0
		var fully_cared := true
		for pair in [["food", "fed_today", "satiety", HUNGER_LOSS], ["water", "drank_today", "hydration", THIRST_LOSS]]:
			var kind: String = pair[0]
			var flag: String = pair[1]
			var stat: String = pair[2]
			var satisfied := bool(animal.get(flag, false))
			if not satisfied and int(stock[kind]) > 0:
				stock[kind] = int(stock[kind]) - 1
				satisfied = true
			if not satisfied: fully_cared = false
			animal[stat] = 100 if satisfied else maxi(0, int(animal[stat]) - int(pair[3]))
			animal[flag] = false
			care_delta += DAILY_CARE_BONUS if satisfied else -DAILY_MISSING_PENALTY
		# Carinho tem bônus imediato, sem duplicar na virada do dia.
		if not bool(animal.get("petted_today", false)):
			care_delta -= DAILY_NO_PET_PENALTY
		animal["happiness"] = clampi(int(animal["happiness"]) + care_delta, 0, 100)
		var hunger := int(animal["satiety"])
		var thirst := int(animal["hydration"])
		var health_delta := 0
		if hunger < HEALTH_LOW_NEED: health_delta -= HEALTH_LOSS_PER_NEED
		if thirst < HEALTH_LOW_NEED: health_delta -= HEALTH_LOSS_PER_NEED
		if hunger >= 80 and thirst >= 80: health_delta += HEALTH_RECOVERY
		animal["health"] = clampi(int(animal["health"]) + health_delta, 0, 100)
		# Amizade é duradoura; só necessidades severas provocam perda.
		if hunger < HEALTH_LOW_NEED or thirst < HEALTH_LOW_NEED:
			animal["friendship"] = maxi(0, int(animal["friendship"]) - 2)
		animal["petted_today"] = false
		# A idade sempre avança; somente dias com comida e água contam para maturidade.
		# Nunca perde desenvolvimento nem regride para filhote.
		var species_id := str(animal["species"])
		if fully_cared and not DB.is_adult(species_id, animal):
			animal["growth_days"] = DB.growth_days(species_id, animal) + 1
		# Um filhote que amadureceu hoje só começa a produzir no próximo ciclo.
		# Um produto pendente fica preservado até a coleta, sem acumular infinitamente.
		if adult_before and fully_cared and int(animal["health"]) >= 60 and str(animal["pending_quality"]).is_empty():
			var interval := maxi(1, int(DB.SPECIES[species_id].get("production_days", 1)))
			animal["production_progress"] = int(animal["production_progress"]) + 1
			if int(animal["production_progress"]) >= interval:
				animal["pending_quality"] = product_quality(animal)
				animal["production_progress"] = 0
		cared[id] = fully_cared
	# Filhotes nascem depois de processar os animais existentes: idade zero.
	_advance_breeding(state, cared)
	_store(state)

# Estoques persistentes por instalação; duas porções por vaga.
static func _stock(state: Dictionary, home: String) -> Dictionary:
	if not state.has("supplies"): state["supplies"] = {}
	var supplies: Dictionary = state["supplies"]
	if not supplies.has(home): supplies[home] = {"food": 0, "water": 0}
	var stock: Dictionary = supplies[home]
	for kind in ["food", "water"]:
		if not stock.has(kind): stock[kind] = 0
	return stock

static func supply_info(home: String) -> Dictionary:
	var state := snapshot()
	if state.is_empty() or not DB.BUILDINGS.has(home): return {}
	var stock := _stock(state, home)
	return {"food": int(stock["food"]), "water": int(stock["water"]), "capacity": DB.capacity(int(state["buildings"][home]["level"])) * 2}

# O chamador valida e debita o inventário antes de registrar a porção.
static func deposit(home: String, kind: String, amount: int) -> int:
	var state := snapshot()
	if state.is_empty() or not DB.BUILDINGS.has(home) or kind not in ["food", "water"] or amount <= 0: return 0
	var stock := _stock(state, home)
	var limit := DB.capacity(int(state["buildings"][home]["level"])) * 2
	var accepted := clampi(amount, 0, maxi(0, limit - int(stock[kind])))
	if accepted > 0:
		stock[kind] = int(stock[kind]) + accepted
		_store(state)
	return accepted

static func feed_animal(id: String) -> bool:
	var fed := mark_grazed([id])
	if fed: PROFESSIONS.award(PROFESSION_ID, XP_FEED)
	return fed

# Um único commit para todos os animais pastando no ciclo. Nunca consome trigo.
static func mark_grazed(ids: Array) -> bool:
	if ids.is_empty(): return false
	var state := snapshot()
	if state.is_empty(): return false
	var changed := false
	for id in ids:
		if not state["animals"].has(id): continue
		var animal: Dictionary = state["animals"][id]
		if bool(animal.get("fed_today", false)): continue
		animal["fed_today"] = true
		animal["satiety"] = 100
		changed = true
	if changed: _store(state)
	return changed

# Uma ação por animal e por dia, persistente inclusive ao trocar de mapa.
static func pet_animal(id: String) -> Dictionary:
	var state := snapshot()
	if state.is_empty() or not state["animals"].has(id): return _failure("Animal não encontrado.")
	var animal: Dictionary = state["animals"][id]
	if bool(animal.get("petted_today", false)):
		return _failure("%s já recebeu carinho hoje." % animal["name"])
	animal["petted_today"] = true
	animal["friendship"] = mini(100, int(animal["friendship"]) + PET_FRIENDSHIP)
	animal["happiness"] = mini(100, int(animal["happiness"]) + PET_HAPPINESS)
	_store(state)
	PROFESSIONS.award(PROFESSION_ID, XP_PET)
	return {"ok": true, "message": "%s recebeu carinho!" % animal["name"]}

# Estado derivado da saúde; não adiciona doenças, morte ou remédios nesta etapa.
static func health_status(health: int) -> String:
	if health <= 30: return "Debilitado"
	if health < 80: return "Precisa de cuidados"
	return "Saudável"

# Exclusivo do menu Dev: testa mudanças de fase sem avançar o calendário inteiro.
static func advance_life_stage_for_test(id: String) -> Dictionary:
	var state := snapshot()
	if state.is_empty() or not state["animals"].has(id): return _failure("Animal não encontrado.")
	var animal: Dictionary = state["animals"][id]
	var species_id := str(animal["species"])
	var info := DB.species_info(species_id)
	var stage := DB.life_stage(species_id, animal)
	if stage == "Idoso": return _failure("O animal já está na última fase.")
	if stage == "Filhote":
		animal["growth_days"] = int(info["adult_age"])
		animal["age_days"] = maxi(int(animal["age_days"]), int(info["adult_age"]))
	else:
		animal["age_days"] = maxi(int(animal["age_days"]), int(info["senior_age"]))
	_store(state)
	return {"ok": true, "message": "%s: %s (teste)." % [animal["name"], DB.life_stage(species_id, animal)]}


# Qualidade determinada no momento da produção; não muda após ser guardada.
static func product_quality(animal: Dictionary) -> String:
	var score := float(animal.get("friendship", 0)) * 0.40 + float(animal.get("happiness", 0)) * 0.35 + float(animal.get("health", 0)) * 0.25
	if score >= 90.0: return "Excelente"
	if score >= 65.0: return "Superior"
	return "Normal"

static func product_status(animal: Dictionary) -> String:
	var quality := str(animal.get("pending_quality", ""))
	if not quality.is_empty(): return "Disponível (%s)" % quality
	if not DB.is_adult(str(animal.get("species", "")), animal): return "Filhote"
	return "Aguardando produção"

# Ordem numérica estável para distribuir as galinhas pelos ninhos.
static func coop_nest_ids(state: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	for id in state.get("animals", {}):
		if str(state["animals"][id].get("species", "")) == "chicken": ids.append(str(id))
	ids.sort_custom(func(a: String, b: String) -> bool: return int(a.trim_prefix("animal_")) < int(b.trim_prefix("animal_")))
	return ids

# Inserção síncrona de uma unidade. O produto só é retirado depois do aceite.
static func collect_product(id: String, receive: Callable) -> Dictionary:
	var state := snapshot()
	if state.is_empty() or not state["animals"].has(id): return _failure("Animal não encontrado.")
	var animal: Dictionary = state["animals"][id]
	var quality := str(animal["pending_quality"])
	if quality.is_empty(): return _failure("Nenhum produto disponível.")
	var product := str(DB.SPECIES[str(animal["species"])]["product"])
	var stack := {"id": product, "quantity": 1}
	# Normal é compatível com os ovos e leites já existentes no inventário.
	if quality != "Normal": stack["animal_quality"] = quality
	if not receive.is_valid() or int(receive.call(stack)) != 0:
		return _failure("Sem espaço no inventário. Produto preservado.")
	animal["pending_quality"] = ""
	_store(state)
	PROFESSIONS.award(PROFESSION_ID, XP_PRODUCT)
	return {"ok": true, "message": "%s coletado(a)! Qualidade: %s" % ["Ovo" if product == "ovo" else "Leite", quality]}


# V1.8 — reprodução abstrata, sem sexo/genética nesta etapa. Uma vaga por processo.
static func reserved_births(state: Dictionary, home: String) -> int:
	var count := 0
	var animals: Dictionary = state.get("animals", {})
	for key in state.get("breeding", {}):
		if str(animals.get(key, {}).get("building", "")) == home: count += 1
	return count

static func _breeding_key(state: Dictionary, id: String) -> String:
	for key in state.get("breeding", {}):
		if key == id or str(state["breeding"][key]["partner"]) == id: return str(key)
	return ""

static func breeding_status(state: Dictionary, id: String) -> String:
	var key := _breeding_key(state, id)
	if not key.is_empty():
		var job: Dictionary = state["breeding"][key]
		var other := str(job["partner"]) if key == id else key
		var other_name := str(state["animals"][other]["name"])
		return "%s: %d dia(s) • %s" % ["Pausada" if bool(job.get("paused", false)) else "Reprodução", int(job["remaining"]), other_name]
	var animal: Dictionary = state.get("animals", {}).get(id, {})
	if animal.is_empty(): return "Animal não encontrado."
	var cooldown := int(animal.get("breeding_cooldown", 0))
	if cooldown > 0: return "Descanso: %d dia(s)" % cooldown
	var reason := _parent_reason(state, id)
	if not reason.is_empty(): return reason
	var home := str(animal["building"])
	if _count(state, home) + reserved_births(state, home) >= DB.capacity(int(state["buildings"][home]["level"])):
		return "Sem vaga livre para filhote."
	if breeding_candidates(state, id).is_empty(): return "Sem outro adulto apto."
	return "Apto para reprodução."

static func _parent_reason(state: Dictionary, id: String) -> String:
	var animal: Dictionary = state.get("animals", {}).get(id, {})
	if animal.is_empty(): return "Animal não encontrado."
	if not _breeding_key(state, id).is_empty(): return "Reprodução em andamento."
	if DB.life_stage(str(animal["species"]), animal) != "Adulto": return "Apenas adultos podem reproduzir."
	if int(animal.get("breeding_cooldown", 0)) > 0: return "Em período de descanso."
	if int(animal["health"]) < BREED_HEALTH or int(animal["happiness"]) < BREED_HAPPINESS:
		return "Requer saúde 80 e felicidade 70."
	if int(animal["satiety"]) < BREED_NEED or int(animal["hydration"]) < BREED_NEED:
		return "Requer saciedade e hidratação 80."
	var record: Dictionary = state["buildings"][animal["building"]]
	if int(record["level"]) < 1 or str(record.get("phase", "ready")) != "ready":
		return "Instalação não concluída."
	return ""

static func breeding_candidates(state: Dictionary, id: String) -> Array[String]:
	var result: Array[String] = []
	if not _parent_reason(state, id).is_empty(): return result
	var animal: Dictionary = state["animals"][id]
	var home := str(animal["building"])
	if _count(state, home) + reserved_births(state, home) >= DB.capacity(int(state["buildings"][home]["level"])): return result
	for other in state["animals"]:
		if other == id: continue
		var partner: Dictionary = state["animals"][other]
		if partner["species"] == animal["species"] and partner["building"] == home and _parent_reason(state, str(other)).is_empty():
			result.append(str(other))
	return result

static func start_breeding(id: String, partner: String) -> Dictionary:
	var state := snapshot()
	if state.is_empty(): return _failure("Cadastro indisponível.")
	if partner not in breeding_candidates(state, id): return _failure("Par indisponível ou instalação sem vaga.")
	var species_id := str(state["animals"][id]["species"])
	var duration := int(DB.SPECIES[species_id]["breeding_days"])
	state["breeding"][id] = {"partner": partner, "remaining": duration, "paused": false}
	_store(state)
	return {"ok": true, "message": "Reprodução iniciada: %d dias de cuidados." % duration}

static func cancel_breeding(id: String) -> Dictionary:
	var state := snapshot()
	if state.is_empty(): return _failure("Cadastro indisponível.")
	var key := _breeding_key(state, id)
	if key.is_empty(): return _failure("Nenhuma reprodução em andamento.")
	state["breeding"].erase(key)
	_store(state)
	return {"ok": true, "message": "Reprodução cancelada. Vaga liberada."}

static func _advance_breeding(state: Dictionary, cared: Dictionary) -> void:
	var jobs: Dictionary = state["breeding"]
	var animals: Dictionary = state["animals"]
	for key in jobs.keys():
		var job: Dictionary = jobs[key]
		var partner := str(job["partner"])
		var first: Dictionary = animals[key]
		var second: Dictionary = animals[partner]
		var species_id := str(first["species"])
		var species: Dictionary = DB.SPECIES[species_id]
		var home := str(first["building"])
		# Carência pausa a reprodução, mas nunca apaga o progresso ou a vaga.
		var ready := bool(cared.get(key, false)) and bool(cared.get(partner, false)) and int(first["health"]) >= 60 and int(second["health"]) >= 60
		job["paused"] = not ready
		if not ready: continue
		var remaining := int(job["remaining"])
		if remaining > 1:
			job["remaining"] = remaining - 1
			continue
		var number := int(state["next_id"])
		if number >= 2000000000 or _count(state, home) >= DB.capacity(int(state["buildings"][home]["level"])):
			job["paused"] = true
			continue
		var id := "animal_%d" % number
		var baby_name := "Pintinho" if species_id == "chicken" else "Bezerro" if species_id == "cow" else str(species["name"])
		animals[id] = {"id": id, "species": species_id, "building": home,
			"name": "%s %d" % [baby_name, number], "age_days": 0, "growth_days": 0,
			"satiety": 100, "hydration": 100, "happiness": 50, "health": 100, "friendship": 0,
			"fed_today": false, "drank_today": false, "petted_today": false,
			"pending_quality": "", "production_progress": 0, "breeding_cooldown": 0}
		state["next_id"] = number + 1
		first["breeding_cooldown"] = int(species["breeding_cooldown"])
		second["breeding_cooldown"] = int(species["breeding_cooldown"])
		jobs.erase(key)

# Revezamento por instalação, mesmo após salvar/carregar. Mantém o consumo e os
# atributos existentes; evita que o primeiro ID monopolize suprimentos escassos.
static func daily_care_order(state: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var records: Dictionary = state.get("animals", {})
	for home in DB.BUILDINGS:
		var ids: Array[String] = []
		for id in records:
			if str(records[id].get("building", "")) == home: ids.append(str(id))
		ids.sort_custom(func(a: String, b: String) -> bool: return int(a.trim_prefix("animal_")) < int(b.trim_prefix("animal_")))
		if ids.is_empty(): continue
		var start := posmod(int(state.get("days_elapsed", 0)) - 1, ids.size())
		for index in range(ids.size()): result.append(ids[(start + index) % ids.size()])
	return result
