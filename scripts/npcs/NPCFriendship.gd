extends RefCounted
## Amizade e progressão adicional após o namoro.
const ROMANCE = preload("res://scripts/npcs/NPCRomance.gd")
const POINTS_PER_HEART := 250
const MAX_HEARTS := 10
const MAX_POINTS := POINTS_PER_HEART * MAX_HEARTS
const AFFINITY_POINTS := {-2: -20, -1: -10, 0: 10, 1: 20, 2: 30}

static func max_points(record: Dictionary) -> int:
	return ROMANCE.DATING_POINTS if ROMANCE.partnered(record) else MAX_POINTS

static func max_hearts(record: Dictionary) -> int:
	return ROMANCE.DATING_HEARTS if ROMANCE.partnered(record) else MAX_HEARTS

static func hearts(points: int, capacity: int = MAX_HEARTS) -> int:
	return floori(float(clampi(points, 0, capacity * POINTS_PER_HEART)) / POINTS_PER_HEART)

static func level_name(points: int) -> String:
	var h := hearts(points)
	if h >= 10: return "Amizade máxima"
	if h >= 8: return "Grande amigo"
	if h >= 6: return "Amigo próximo"
	if h >= 4: return "Amigo"
	if h >= 2: return "Amigável"
	return "Conhecido"

static func eligible(record: Dictionary, day: int) -> bool:
	# Usa dia absoluto, inclusive após a meia-noite do dia de jogo.
	return day > 0 and bool(record.get("met", false)) and int(record.get("friendship_dialogue_day", -1)) < day

static func dialogue_points(entry: Dictionary) -> int:
	if entry.is_empty(): return 0
	if not entry.has("topic"): return 15
	match str(entry.get("reaction", "")):
		"busy", "reserved": return 0
		"brief": return 5
		"close": return 25
	return int(AFFINITY_POINTS.get(int(entry.get("affinity", 0)), 0))

## Retorna cópia; sem mutação do save. Uma tentativa concluída por NPC/dia,
## mesmo quando dá zero por reserva, ocupação ou limite de pontos.
static func apply_dialogue(record: Dictionary, entry: Dictionary, day: int) -> Dictionary:
	var result := record.duplicate(true)
	if not eligible(record, day) or entry.is_empty(): return result
	var previous := int(record.get("friendship", 0))
	# Não reduzir automaticamente um valor legado acima do limite.
	var maximum := maxi(max_points(record), previous)
	result["friendship"] = clampi(previous + dialogue_points(entry), 0, maximum)
	result["friendship_dialogue_day"] = day
	return result
