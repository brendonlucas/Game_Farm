extends RefCounted
## IDs estáveis: não renomear depois que existirem saves.
const REGIONS := {
	"farm": {"name": "Fazenda", "scene": ""},
	"village": {"name": "Vila", "scene": "res://scenes/world/regions/village.tscn"},
	"forest": {"name": "Floresta", "scene": "res://scenes/world/regions/forest.tscn"},
	"mountain": {"name": "Montanha", "scene": "res://scenes/world/regions/mountain.tscn"},
	"beach": {"name": "Praia", "scene": "res://scenes/world/regions/beach.tscn"},
	"lake": {"name": "Lago", "scene": "res://scenes/world/regions/lake.tscn"},
	"mine": {"name": "Caverna de mineração", "scene": "res://scenes/world/regions/mine.tscn"},
	"grove_pond": {"name": "Bosque do laguinho", "scene": "res://scenes/world/regions/grove_pond.tscn"},
	"path_village_farm": {"name": "Caminho entre vila e fazenda", "scene": "res://scenes/world/regions/path_village_farm.tscn"},
	"path_village_lake": {"name": "Caminho entre vila e lago", "scene": "res://scenes/world/regions/path_village_lake.tscn"},
}

static func title(id: String) -> String:
	if not REGIONS.has(id): return ""
	return str(REGIONS[id]["name"])

static func scene_path(id: String) -> String:
	if not REGIONS.has(id): return ""
	return str(REGIONS[id]["scene"])
