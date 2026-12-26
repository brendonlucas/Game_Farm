extends RefCounted
## Serviço alternativo à fabricação: conserva a progressão por nível da ferramenta.
const TYPES := ["machado", "enxada", "picareta", "foice", "regador", "espada"]
const METALS := ["cobre", "ferro", "ouro", "mithril", "diamante"]
const FEES := [150, 350, 650, 1200]
const DAYS := [1, 2, 2, 3]
const HEARTS := [0, 4, 6, 8]
const BARS := 3

static func recipe(id: String) -> Dictionary:
	for kind in TYPES:
		for i in range(METALS.size() - 1):
			if id == kind + "_" + METALS[i]:
				return {"source": id, "target": kind + "_" + METALS[i + 1], "material": "barra_" + METALS[i + 1], "quantity": BARS, "fee": FEES[i], "days": DAYS[i], "hearts": HEARTS[i]}
	return {}

static func valid_job(raw: Variant) -> bool:
	if not raw is Dictionary: return false
	if raw.is_empty(): return true
	var r := recipe(str(raw.get("source", "")))
	if r.is_empty() or raw.get("target") != r["target"]: return false
	var remaining: Variant = raw.get("remaining")
	return (remaining is int or remaining is float) and is_finite(float(remaining)) and remaining == floor(remaining) and remaining >= 0 and remaining <= int(r["days"])
