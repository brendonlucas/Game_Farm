extends RefCounted
## Preferências por personagem. Acessórios ficam no inventário; iscas gastam uma unidade por lançamento válido.
const KEY := "fishing_gear"
const BAITS := {
	"isca_simples": {"wait":0.15, "rare":0.0},
	"isca_premium": {"wait":0.25, "rare":0.15},
}
const ACCESSORIES := {
	"boia_precisao": {"zone":0.12},
	"anzol_firme": {"loss":0.15},
	"atrativo_tesouros": {"treasure":0.15},
}

static func selected(kind: String) -> String:
	var data: Variant = Saves.current.get(KEY, {})
	return str(data.get(kind, "")) if data is Dictionary else ""

static func toggle(kind: String, id: String) -> bool:
	if str(Saves.current.get("id", "")).is_empty(): return false
	if not ((kind == "bait" and BAITS.has(id)) or (kind == "accessory" and ACCESSORIES.has(id))): return false
	var raw: Variant = Saves.current.get(KEY, {})
	var data: Dictionary = raw.duplicate(true) if raw is Dictionary else {}
	data[kind] = "" if selected(kind) == id else id
	Saves.current[KEY] = data
	return true

static func active(ui: Node) -> Dictionary:
	if not is_instance_valid(ui) or not ui.has_method("fishing_has_item"): return {}
	var bait := selected("bait")
	var accessory := selected("accessory")
	if not BAITS.has(bait) or not bool(ui.call("fishing_has_item", bait)): bait = ""
	if not ACCESSORIES.has(accessory) or not bool(ui.call("fishing_has_item", accessory)): accessory = ""
	return {"bait_id":bait, "accessory_id":accessory, "bait":BAITS.get(bait, {}), "accessory":ACCESSORIES.get(accessory, {})}

static func roll_treasure(bonus: float) -> String:
	if randf() >= clampf(0.05 + bonus, 0.0, 0.5): return ""
	# Presentes raros: chance condicional ao tesouro, não à captura.
	var gift_roll := randf()
	if gift_roll < 0.08: return "perola"
	if gift_roll < 0.14: return "moeda_antiga"
	if gift_roll < 0.16: return "reliquia_antiga"
	var roll := randf()
	if roll < 0.45: return "minerio_ferro"
	if roll < 0.75: return "minerio_ouro"
	if roll < 0.9: return "safira"
	return "rubi"
