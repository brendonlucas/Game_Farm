extends RefCounted
## Fonte única de regras sazonais; índices iguais aos de TimeSystem.
const NAMES: Array[String] = ["Primavera", "Verão", "Outono", "Inverno"]
const SEED_SEASONS := {
	"semente_milho": [1, 2], "semente_tomate": [1], "semente_abobora": [2],
	"semente_repolho": [0, 2], "semente_alface": [0, 2], "semente_batata": [0],
	"semente_cebola": [0, 2], "semente_cenoura": [0, 2], "semente_beterraba": [2],
	"semente_pimenta": [1], "semente_berinjela": [1, 2], "semente_feijao": [0, 1],
	"semente_alho": [0], "semente_trigo": [1, 2], "semente_cana_de_acucar": [1, 2],
	"semente_lirio_branco": [0, 1],
	"semente_flores_campo": [0, 1, 2],
	"semente_uvas": [2],
	"semente_algodao": [1, 2],
	"semente_morango": [0],
	"semente_grao_cafe": [0, 1],
	"semente_folha_cha": [0, 1, 2],
	"semente_arroz": [0, 1]
}
# Amanhecer, começo do dia claro, início do entardecer, início da noite.
const LIGHT_PERIODS := [
	[360, 480, 1020, 1140], [360, 480, 1080, 1200],
	[360, 480, 1020, 1110], [420, 540, 960, 1080]
]

static func allows(seed_id: String, season: int) -> bool:
	return not SEED_SEASONS.has(seed_id) or season in SEED_SEASONS[seed_id]

static func seed_season_text(seed_id: String) -> String:
	var names := PackedStringArray()
	for index in SEED_SEASONS.get(seed_id, []):
		names.append(NAMES[int(index)])
	return " / ".join(names)

static func light_periods(season: int) -> Array:
	return LIGHT_PERIODS[clampi(season, 0, 3)]
