extends RefCounted
## Serviço central de obras. O registro buildings de animal_farm é a fonte única
## também para a capacidade dos animais. Sem cache, sem arquivos de save paralelos.
const DB = preload("res://scripts/buildings/BuildingDatabase.gd")
const ANIMALS = preload("res://scripts/animals/AnimalManager.gd")
const STATUS_NAMES := {"unowned": "Não adquirida", "purchased": "Aguardando posicionamento", "building": "Em construção", "ready": "Concluída", "legacy_ready": "Registrada anteriormente"}
const STAGE_NAMES := ["Terreno demarcado", "Fundação", "Estrutura", "Finalizada"]

static func _result(ok: bool, message: String) -> Dictionary:
	return {"ok": ok, "message": message}

static func _phase(record: Dictionary) -> String:
	return str(record.get("phase", "legacy_ready" if int(record.get("level", 0)) > 0 else "unowned"))

static func _stage(progress: int) -> int:
	if progress >= 100: return 3
	if progress >= 50: return 2
	if progress >= 25: return 1
	return 0

# Projeção para a futura bancada e o NPC; não altera o mundo ao consultar.
static func snapshot() -> Dictionary:
	var state := ANIMALS.snapshot()
	if state.is_empty(): return {}
	var result := {}
	for id in DB.DEFINITIONS:
		var record: Dictionary = state["buildings"][id]
		var phase := _phase(record)
		var total := int(record.get("total_days", 0))
		var elapsed := int(record.get("elapsed_days", 0))
		var progress := 100 if phase in ["ready", "legacy_ready"] else (floori(100.0 * float(elapsed) / float(total)) if total > 0 else 0)
		var stage := _stage(progress) if phase in ["building", "ready", "legacy_ready"] else -1
		var upgrade: Dictionary = record.get("upgrade", {})
		var upgrading := not upgrade.is_empty()
		var upgrade_total: int = maxi(1, int(upgrade.get("total_days", 0)))
		var upgrade_elapsed: int = int(upgrade.get("elapsed_days", 0))
		var upgrade_progress: int = clampi(floori(100.0 * float(upgrade_elapsed) / float(upgrade_total)), 0, 100)
		result[id] = {"id": id, "name": DB.DEFINITIONS[id]["name"], "status": phase,
			"status_name": STATUS_NAMES[phase], "level": int(record["level"]), "progress": progress,
			"stage": stage, "stage_name": STAGE_NAMES[stage] if stage >= 0 else "—",
			"days_total": total, "days_elapsed": elapsed, "days_remaining": maxi(0, total - elapsed),
			"site": record.get("site", {}).duplicate(true),
			"upgrading": upgrading, "upgrade_target": int(upgrade.get("target_level", 0)),
			"upgrade_remaining": int(upgrade.get("total_days", 0)) - int(upgrade.get("elapsed_days", 0)),
			"upgrade_progress": upgrade_progress,
			"interior_size": DB.interior_size(str(id), int(record["level"])) if int(record["level"]) > 0 else Vector2i.ZERO}
	return result

# Registro interno de obras: Economy valida o contrato, registra e liquida na
# mesma transação (com rollback). Dev também pode simular gratuitamente.
static func register_contract(id: String) -> Dictionary:
	var state := ANIMALS.snapshot()
	if state.is_empty(): return _result(false, "Mundo ou cadastro indisponível.")
	if not DB.DEFINITIONS.has(id): return _result(false, "Construção desconhecida.")
	if _phase(state["buildings"][id]) != "unowned":
		return _result(false, "Já existe uma aquisição ou instalação desse tipo.")
	state["buildings"][id] = {"level": 0, "phase": "purchased", "elapsed_days": 0,
		"total_days": int(DB.DEFINITIONS[id]["construction_days"])}
	ANIMALS._store(state)
	return _result(true, "%s contratado(a). Aguardando posicionamento." % DB.DEFINITIONS[id]["name"])

# Dev mantém a simulação de âncora. O fluxo físico valida o mapa antes de commit_site.
static func begin_construction(id: String, cell: Vector2i, provisional: bool = true) -> Dictionary:
	if not provisional: return commit_site(id, cell)
	var state := ANIMALS.snapshot()
	if state.is_empty() or not DB.DEFINITIONS.has(id): return _result(false, "Construção indisponível.")
	var record: Dictionary = state["buildings"][id]
	if _phase(record) != "purchased": return _result(false, "Contrate a construção primeiro; a obra só pode iniciar uma vez.")
	var site := {"map": DB.FARM_MAP, "x": cell.x, "y": cell.y, "provisional": provisional}
	if not DB.valid_site(site): return _result(false, "Coordenadas inválidas.")
	for other in state["buildings"]:
		if other == id: continue
		var other_site: Dictionary = state["buildings"][other].get("site", {})
		if not other_site.is_empty() and int(other_site["x"]) == cell.x and int(other_site["y"]) == cell.y:
			return _result(false, "Outra construção já usa essa âncora de teste.")
	record["site"] = site
	record["phase"] = "building"
	ANIMALS._store(state)
	return _result(true, "Obra iniciada. A conclusão depende das viradas do dia.")

# Executado apenas na virada real do TimeSystem. Contratos sem terreno não avançam.
static func advance_day() -> void:
	if not Saves.current.has(ANIMALS.SAVE_KEY): return
	var state := ANIMALS.snapshot()
	if state.is_empty(): return
	var changed := false
	for id in DB.DEFINITIONS:
		var record: Dictionary = state["buildings"][id]
		if record.has("upgrade"):
			var upgrade: Dictionary = record["upgrade"]
			upgrade["elapsed_days"] = int(upgrade["elapsed_days"]) + 1
			if int(upgrade["elapsed_days"]) >= int(upgrade["total_days"]):
				record["level"] = int(upgrade["target_level"])
				record.erase("upgrade")
			changed = true
			continue
		if _phase(record) != "building": continue
		var total := int(record["total_days"])
		record["elapsed_days"] = mini(total, int(record["elapsed_days"]) + 1)
		if int(record["elapsed_days"]) >= total:
			record["phase"] = "ready"
			record["level"] = 1
		changed = true
	if changed: ANIMALS._store(state)

# A área só é reservada depois de uma confirmação real, não durante a prévia.
static func real_sites() -> Dictionary:
	var result := {}
	for id in snapshot().values():
		var site: Dictionary = id["site"]
		if not site.is_empty() and not bool(site.get("provisional", true)):
			result[id["id"]] = DB.footprint(str(id["id"]), Vector2i(int(site["x"]), int(site["y"])))
	return result

# Consulta frequente do cursor/solo: só lê registros de terreno, sem copiar
# nem validar todos os animais. Não modifica o save; operações de escrita
# continuam usando snapshot() completo. Preserva reservas válidas mesmo se
# outra parte do cadastro estiver inválida (falha conservadora).
static func reserved_at(cell: Vector2i, ignore_id: String = "") -> bool:
	if str(Saves.current.get("id", "")).is_empty(): return false
	var raw: Variant = Saves.current.get(ANIMALS.SAVE_KEY, {})
	if not raw is Dictionary or int(raw.get("version", -1)) != ANIMALS.VERSION: return false
	var records: Variant = raw.get("buildings", {})
	if not records is Dictionary: return false
	for id in DB.DEFINITIONS:
		if id == ignore_id: continue
		var record: Variant = records.get(id, {})
		if not record is Dictionary: continue
		var site: Variant = record.get("site", {})
		if not DB.valid_site(site) or bool(site.get("provisional", true)): continue
		if not DB.valid_record(record): continue
		if DB.footprint(id, Vector2i(int(site["x"]), int(site["y"]))).has_point(cell): return true
	return false

static func site_action(id: String) -> String:
	var data := snapshot()
	if not data.has(id): return ""
	var item: Dictionary = data[id]
	var site: Dictionary = item["site"]
	var phase := str(item["status"])
	if bool(item.get("upgrading", false)): return ""
	if phase == "purchased" or phase == "legacy_ready": return "position"
	if phase == "ready": return "position" if site.is_empty() or bool(site.get("provisional", true)) else "move"
	if phase == "building" and bool(site.get("provisional", false)): return "position"
	return ""

# Chamador de gameplay valida terreno e colisões antes de confirmar.
# Revalida o estado e sobreposição de áreas na hora de gravar. Não consome itens.
static func commit_site(id: String, cell: Vector2i) -> Dictionary:
	var state := ANIMALS.snapshot()
	if state.is_empty() or not DB.DEFINITIONS.has(id): return _result(false, "Construção indisponível.")
	var action := site_action(id)
	if action.is_empty(): return _result(false, "Esta construção não pode ser posicionada ou movida agora.")
	var site := {"map": DB.FARM_MAP, "x": cell.x, "y": cell.y, "provisional": false}
	if not DB.valid_site(site): return _result(false, "Coordenadas inválidas.")
	var area := DB.footprint(id, cell)
	var sites := real_sites()
	for other in sites:
		if other != id and area.intersects(sites[other]): return _result(false, "Área reservada por outra construção.")
	var record: Dictionary = state["buildings"][id]
	var phase := _phase(record)
	if phase == "purchased": record["phase"] = "building"
	elif phase == "legacy_ready":
		# Migração sem reiniciar a obra ou perder nível/animais existentes.
		var days := int(DB.DEFINITIONS[id]["construction_days"])
		record["phase"] = "ready"
		record["total_days"] = days
		record["elapsed_days"] = days
	record["site"] = site
	ANIMALS._store(state)
	return _result(true, "Construção movida." if action == "move" else ("Obra iniciada." if phase == "purchased" else "Terreno definido."))

# Registro interno de melhoria: Economy cuida da cobrança; Dev simula sem cobrança.
static func register_upgrade(id: String) -> Dictionary:
	var state := ANIMALS.snapshot()
	if state.is_empty() or not DB.DEFINITIONS.has(id): return _result(false, "Construção indisponível.")
	var record: Dictionary = state["buildings"][id]
	if _phase(record) != "ready" or bool(record.get("site", {}).get("provisional", true)):
		return _result(false, "Conclua e posicione a instalação antes de melhorar.")
	if record.has("upgrade"): return _result(false, "Já existe uma melhoria em andamento.")
	var level := int(record["level"])
	var days := DB.upgrade_days(id, level)
	if days == 0: return _result(false, "A instalação já está no nível máximo.")
	record["upgrade"] = {"target_level": level + 1, "elapsed_days": 0, "total_days": days}
	ANIMALS._store(state)
	return _result(true, "Melhoria para o nível %d iniciada (%d dias)." % [level + 1, days])
