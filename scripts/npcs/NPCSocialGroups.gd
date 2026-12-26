extends RefCounted
## V2.4.4: atividades compartilhadas existentes, sem mudar horários ou posições.
const MAX_MEMBERS := 4
const MIN_DISTANCE := 24.0
const MAX_DISTANCE := 136.0
const COOLDOWN := 45.0
const TURN_SECONDS := 2.4
const GROUPS := {
	"miranda_house": {"meal": {"luiz": "luiz_meal", "elizabeth": "elizabeth_meal", "julia": "julia_meal", "rodrigo": "rodrigo_meal"}},
	"macedo_house": {"meal": {"eduardo": "eduardo_dining", "luna": "luna_dining"}},
	"almeida_house": {"meal": {"patricia": "patricia_meal", "astrid": "astrid_meal"}, "visit": {"patricia": "patricia_guest", "elizabeth": "elizabeth_guest"}},
	"carvalho_house": {"meal": {"matheus": "matheus_meal", "liza": "liza_meal"}},
	"beach": {"fishing": {"luiz": "luiz_fishing", "rodrigo": "rodrigo_fishing", "matheus": "matheus_fishing"}},
	"tavern": {"tavern_left": {"julia": "julia_tavern", "luna": "luna_tavern", "astrid": "astrid_tavern", "matheus": "matheus_tavern", "antonio": "antonio_tavern"}, "tavern_right": {"luiz": "luiz_tavern", "eduardo": "eduardo_tavern", "liza": "liza_tavern"}},
	"village": {"walk": {"matheus": "matheus_couple_walk", "liza": "liza_couple_walk"}}
}
const ACTIVITIES := {"meal": ["meal"], "visit": ["socialize"], "fishing": ["fishing"], "tavern_left": ["socialize", "cards"], "tavern_right": ["socialize", "cards"], "walk": ["leisure"]}
const LINES := {
	"meal": [["Bom apetite!", "Que bom ter companhia!", "Está uma delícia!", "Que bom estarmos juntos!"], ["Como foi o dia?", "Foi tranquilo!", "Temos muito para contar.", "Vamos aproveitar a refeição."]],
	"visit": [["Que bom receber você!", "Também estava com saudade!"]],
	"fishing": [["Alguma fisgada?", "Ainda estou esperando.", "Hoje parece um bom dia!"], ["Vamos ter paciência.", "O mar está bonito hoje.", "Espero uma boa pescaria!"]],
	"tavern_left": [["Que noite agradável!", "É bom encontrar vocês.", "Vamos aproveitar!", "Saúde!"], ["Como foi a semana?", "Foi bem movimentada.", "Hoje é dia de descansar.", "Concordo!"]],
	"tavern_right": [["Que bom ver vocês!", "Vamos conversar um pouco.", "Uma boa noite para todos!"], ["Como vão as coisas?", "Tudo caminhando bem.", "Hoje merecemos descansar."]],
	"walk": [["Que bom passear juntos.", "Também gosto desses momentos."]]
}

static func context_for(id: String, map_id: String, routine: Dictionary) -> String:
	if routine.get("map", "") != map_id or routine.get("status", "") != "no destino" or routine.get("agenda", "") == "v223b_debug": return ""
	var contexts: Dictionary = GROUPS.get(map_id, {})
	for kind in contexts:
		var members: Dictionary = contexts[kind]
		if members.has(id) and members[id] == routine.get("point", "") and routine.get("activity", "") in ACTIVITIES[kind]: return str(kind)
	return ""

static func permits_distance(distance: float) -> bool:
	return distance >= MIN_DISTANCE and distance <= MAX_DISTANCE

static func label(kind: String) -> String:
	return str({"meal": "Refeição em família", "visit": "Visita entre amigas", "fishing": "Pescaria em grupo", "tavern_left": "Conversa na taverna", "tavern_right": "Conversa na taverna", "walk": "Passeio do casal"}.get(kind, "Conversa espontânea"))

static func lines(kind: String, variant: int, count: int) -> Array[String]:
	var bank: Array = LINES.get(kind, [])
	var result: Array[String] = []
	if bank.is_empty() or count < 2 or count > MAX_MEMBERS: return result
	var source: Array = bank[posmod(variant, bank.size())]
	for i in range(count): result.append(str(source[i % source.size()]))
	return result
