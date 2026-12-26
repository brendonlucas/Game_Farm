extends RefCounted
## V1.9 — histórico do personagem, independente da posse do catálogo.
const KEY := "fishing_collection"
const BOOK_ID := "catalogo_pesca"
const Species = preload("res://scripts/fishing/FishingSpecies.gd")

static func snapshot() -> Dictionary:
	var raw: Variant = Saves.current.get(KEY, {})
	return raw.duplicate(true) if raw is Dictionary else {}

static func record(catch_data: Dictionary, clock: Node) -> Dictionary:
	if str(Saves.current.get("id", "")).is_empty(): return {}
	var id := str(catch_data.get("item_id", ""))
	var valid := false
	for fish in Species.SPECIES:
		if str(fish["item_id"]) == id:
			valid = true
			break
	var length := roundf(float(catch_data.get("size_cm", 0.0)) * 10.0) / 10.0
	if not valid or length <= 0.0: return {}
	var data := snapshot()
	var raw: Variant = data.get(id, {})
	var old: Dictionary = raw if raw is Dictionary else {}
	var count := maxi(0, int(old.get("count", 0)))
	var best := float(old.get("max_cm", 0.0))
	var smallest := float(old.get("min_cm", length))
	var first := count == 0
	var improved := first or length > best
	var date := _date(clock)
	var entry := {"count":count + 1, "min_cm":length if first else minf(smallest, length), "max_cm":length if improved else best, "first_date":date if first else str(old.get("first_date", "—")), "record_date":date if improved else str(old.get("record_date", "—"))}
	data[id] = entry
	Saves.current[KEY] = data
	return {"first":first, "record":improved, "previous_cm":best, "entry":entry.duplicate(true)}

static func _date(clock: Node) -> String:
	var seasons: Array[String] = ["Primavera", "Verão", "Outono", "Inverno"]
	if is_instance_valid(clock):
		return "Dia %d • %s • Ano %d" % [int(clock.get("day")), seasons[clampi(int(clock.get("season_index")), 0, 3)], int(clock.get("year"))]
	return "Dia %d • %s • Ano %d" % [int(Saves.current.get("day", 1)), str(Saves.current.get("season", "Primavera")), int(Saves.current.get("year", 1))]
