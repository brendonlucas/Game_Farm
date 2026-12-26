extends RefCounted
## V1.13: pedido, noivado e cerimônia; regras puras e dias absolutos.
const ROMANCE = preload("res://scripts/npcs/NPCRomance.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const WAIT_DAYS := 3
const FARM_MAP := "farm"
const HOME := "spouse_home"
const YARD := "spouse_yard"
const GATE := "village_gate"
const VILLAGE_GATE := "farm_gate"

static func _whole(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floorf(float(value))

static func valid_record(record: Dictionary) -> bool:
	var wedding: Variant = record.get("wedding_day", -1)
	var married_day: Variant = record.get("married_day", -1)
	if not _whole(wedding) or not _whole(married_day): return false
	if ROMANCE.engaged(record): return int(wedding) == int(record.get("romance_day", -1)) + WAIT_DAYS and int(married_day) == -1
	if ROMANCE.married(record): return int(wedding) > 0 and int(married_day) >= int(wedding) and int(record.get("romance_day", -1)) == int(married_day)
	return int(wedding) == -1 and int(married_day) == -1

static func action(record: Dictionary) -> String:
	if ROMANCE.dating(record): return "propose"
	if ROMANCE.engaged(record): return "ceremony"
	return ""

static func refusal(record: Dictionary, definition: Dictionary, ctx: Dictionary, other_partner: bool, act: String) -> String:
	if record.is_empty() or not ROMANCE.valid_record(record) or not valid_record(record) or not SCHEDULE.valid_context(ctx): return "Casamento indisponível."
	if not ROMANCE.available(definition) or not bool(record.get("met", false)) or other_partner: return "Casamento indisponível."
	var day := int(ctx["absolute_day"])
	if day < int(record.get("romance_day", -1)): return "Data inválida."
	match act:
		"propose":
			if not ROMANCE.dating(record): return "É necessário estar namorando."
			if day <= int(record.get("romance_day", -1)): return "Espere até o próximo dia."
			if int(record.get("friendship", 0)) < ROMANCE.DATING_POINTS: return "Casamento: requer 14 corações."
			for event in definition.get("marriage_requires", []):
				if not record.get("relationship_events", {}).has(event): return "Viva os eventos românticos primeiro."
		"ceremony":
			if not ROMANCE.engaged(record): return "Não há noivado ativo."
			if day < int(record["wedding_day"]): return "Cerimônia em %d dia(s)." % (int(record["wedding_day"]) - day)
		"cancel_engagement":
			if not ROMANCE.engaged(record): return "Não há noivado ativo."
		_: return "Ação desconhecida."
	return ""

static func apply(record: Dictionary, definition: Dictionary, ctx: Dictionary, other_partner: bool, act: String) -> Dictionary:
	if not refusal(record, definition, ctx, other_partner, act).is_empty(): return {}
	var result := record.duplicate(true)
	var day := int(ctx["absolute_day"])
	result["romance_day"] = day
	match act:
		"propose":
			result["romance_status"] = "engaged"
			result["wedding_day"] = day + WAIT_DAYS
			result["married_day"] = -1
		"ceremony":
			result["romance_status"] = "married"
			result["married_day"] = day
		"cancel_engagement":
			result["romance_status"] = "dating"
			result.erase("wedding_day")
			result.erase("married_day")
	return result

## Mantém trabalho original; atividades de casa passam para a fazenda.
## Mau tempo cancela passeios, não o trabalho definido na agenda original.
static func spouse_goal(record: Dictionary, original: Dictionary, ctx: Dictionary, residence_ready: bool) -> Dictionary:
	if original.is_empty() or not ROMANCE.married(record) or not residence_ready or not SCHEDULE.valid_context(ctx): return original
	var goal := original.duplicate(true)
	goal["agenda"] = "casamento/" + str(original.get("agenda", "default"))
	if original.get("activity") == "work": return goal
	if original.get("activity") != "home" and int(ctx["minute"]) >= 720 and int(ctx["minute"]) < 1020 and ctx["weather"] == "Ensolarado": return goal
	goal["map"] = FARM_MAP
	var outside: bool = str(ctx["weather"]) == "Ensolarado" and int(ctx["minute"]) >= 480 and int(ctx["minute"]) < 1080
	goal["point"] = YARD if outside else HOME
	goal["activity"] = "spouse_leisure" if outside else "home"
	return goal
