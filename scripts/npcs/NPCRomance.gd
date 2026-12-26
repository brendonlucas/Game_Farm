extends RefCounted
## V1.11: regras puras, sem dependência de cenas ou inventário.
const DECLARATION_POINTS := 2500
const DATING_HEARTS := 14
const DATING_POINTS := 3500

static func available(definition: Dictionary) -> bool:
	return bool(definition.get("romanceable", false)) and int(definition.get("age", 0)) >= 18

static func dating(record: Dictionary) -> bool:
	return str(record.get("romance_status", "single")) == "dating"

static func engaged(record: Dictionary) -> bool:
	return str(record.get("romance_status", "single")) == "engaged"

static func married(record: Dictionary) -> bool:
	return str(record.get("romance_status", "single")) == "married"

static func partnered(record: Dictionary) -> bool:
	return dating(record) or engaged(record) or married(record)

static func valid_record(record: Dictionary) -> bool:
	var status: Variant = record.get("romance_status", "single")
	if not status is String or status not in ["single", "dating", "engaged", "married"]: return false
	var day: Variant = record.get("romance_day", -1)
	if not (day is int or day is float) or not is_finite(float(day)) or float(day) < -1.0 or floorf(float(day)) != float(day): return false
	if partnered(record) and (not bool(record.get("met", false)) or int(day) <= 0): return false
	return true

static func refusal(record: Dictionary, definition: Dictionary, day: int, other_partner: bool, action: String) -> String:
	if record.is_empty() or not valid_record(record) or day <= 0: return "Romance indisponível."
	if not available(definition) or not bool(record.get("met", false)): return "Este NPC não está disponível para romance."
	match action:
		"declare":
			if partnered(record): return "Vocês já têm um relacionamento."
			if other_partner: return "Você já está em outro namoro."
			if int(record.get("romance_day", -1)) >= day: return "Espere até o próximo dia."
			if int(record.get("friendship", 0)) < DECLARATION_POINTS: return "Declaração: requer 10 corações."
		"break_up":
			if not dating(record): return "Vocês não estão namorando."
		_: return "Ação desconhecida."
	return ""

static func apply(record: Dictionary, definition: Dictionary, day: int, other_partner: bool, action: String) -> Dictionary:
	if not refusal(record, definition, day, other_partner, action).is_empty(): return {}
	var result := record.duplicate(true)
	result["romance_status"] = "dating" if action == "declare" else "single"
	result["romance_day"] = day
	if action == "break_up": result["friendship"] = mini(int(result.get("friendship", 0)), DECLARATION_POINTS)
	return result

static func label(record: Dictionary) -> String:
	if married(record): return "Casados"
	if engaged(record): return "Noivos"
	return "Namorando" if dating(record) else "Solteiro"
