extends RefCounted
## V2.4.5: falas sociais locais. Seleção pura, sem acesso a save ou eventos de história.
const AFFINITY = preload("res://scripts/npcs/NPCSocialAffinity.gd")
const BANKS := {
	"generic": [
		[
			"Como foi seu dia?",
			"Tudo tranquilo por aqui."
		],
		[
			"Que bom te encontrar!",
			"Bom ver você também."
		],
		[
			"Como vão as coisas?",
			"Um dia de cada vez!"
		]
	],
	"formal": [
		[
			"Tudo em ordem por aqui?",
			"Sim, tudo em ordem."
		],
		[
			"Como vai a semana?",
			"Vai indo bem, por enquanto."
		]
	],
	"close": [
		[
			"Faz bem ter alguém com quem conversar.",
			"Também gosto da nossa companhia."
		],
		[
			"Que bom ter um tempinho livre!",
			"É, vamos aproveitar."
		]
	],
	"family": [
		[
			"Vamos aproveitar o tempo juntos.",
			"Com certeza!"
		],
		[
			"Como você está se sentindo hoje?",
			"Estou bem. E você?"
		]
	],
	"morning": [
		[
			"O dia está só começando.",
			"Que seja um bom dia!"
		],
		[
			"Já começou seus afazeres?",
			"Estou me organizando ainda."
		]
	],
	"afternoon": [
		[
			"A tarde está passando rápido.",
			"Nem percebi o tempo passar."
		],
		[
			"Uma pausa na tarde faz bem.",
			"Concordo, sem pressa."
		]
	],
	"night": [
		[
			"Já está ficando tarde.",
			"O dia passou depressa."
		],
		[
			"Uma noite tranquila faz bem.",
			"Espero que continue assim."
		]
	],
	"rain": [
		[
			"Essa chuva não dá trégua.",
			"É bom procurar um abrigo."
		],
		[
			"Gosto do som da chuva.",
			"Tem algo relaxante mesmo."
		]
	],
	"storm": [
		[
			"Que tempestade lá fora!",
			"Melhor ficar aqui por enquanto."
		],
		[
			"Ouviu aquele trovão?",
			"Sim! Ainda bem que estamos aqui."
		]
	],
	"snow": [
		[
			"Está bem frio hoje.",
			"Uma bebida quente cairia bem."
		],
		[
			"A neve muda tanto a paisagem.",
			"Parece até outro lugar."
		]
	],
	"sun": [
		[
			"Que bom ter um dia de sol!",
			"Dá vontade de aproveitar lá fora."
		],
		[
			"Um pouco de sol faz bem.",
			"É ótimo poder sair um pouco."
		]
	],
	"spring": [
		[
			"A primavera deixa tudo mais colorido.",
			"É bonito ver as plantas crescendo."
		],
		[
			"Gosto dessa época de flores.",
			"A vila ganha outra cor."
		]
	],
	"summer": [
		[
			"O verão tem dias tão compridos.",
			"Dá para aproveitar bastante."
		],
		[
			"É bom ter um lugar fresco no verão.",
			"Uma sombra faz diferença."
		]
	],
	"autumn": [
		[
			"As cores do outono são bonitas.",
			"Gosto dessa mudança na paisagem."
		],
		[
			"O outono tem um encanto próprio.",
			"Tem mesmo."
		]
	],
	"winter": [
		[
			"O inverno pede um pouco de aconchego.",
			"Nada como ficar no quentinho."
		],
		[
			"É uma época boa para ficar em casa.",
			"E aproveitar a companhia."
		]
	],
	"village": [
		[
			"É bom encontrar gente pela vila.",
			"Sempre aparece alguém conhecido."
		],
		[
			"A praça é um bom lugar para uma pausa.",
			"É bem agradável por aqui."
		]
	],
	"forest": [
		[
			"Gosto da tranquilidade da floresta.",
			"Aqui dá para ouvir a natureza."
		],
		[
			"Sempre há algo para observar por aqui.",
			"É verdade, basta prestar atenção."
		]
	],
	"lake": [
		[
			"A água do lago é tão tranquila.",
			"Dá vontade de ficar mais um pouco."
		],
		[
			"É bom parar um pouco perto do lago.",
			"Concordo, faz bem."
		]
	],
	"beach": [
		[
			"O som do mar é agradável.",
			"Dá para ficar ouvindo por horas."
		],
		[
			"Gosto de caminhar perto da água.",
			"A praia é um ótimo lugar para isso."
		]
	],
	"mountain": [
		[
			"A vista daqui é muito bonita.",
			"Vale a caminhada até aqui."
		],
		[
			"É bom ver a vila de longe.",
			"Tudo parece diferente daqui."
		]
	],
	"indoors": [
		[
			"É bom ter um lugar para descansar.",
			"Um pouco de sossego faz bem."
		],
		[
			"Gosto destes momentos de calma.",
			"Também estava precisando."
		]
	],
	"leisure": [
		[
			"Que bom poder caminhar sem pressa.",
			"Uma pausa na rotina é sempre boa."
		],
		[
			"Estou aproveitando o tempo livre.",
			"Faz bem sair da rotina."
		]
	],
	"home": [
		[
			"Um tempo em casa faz bem.",
			"É bom desacelerar um pouco."
		],
		[
			"Hoje quero aproveitar a tranquilidade.",
			"É uma boa ideia."
		]
	],
	"professional": [
		[
			"Sempre há algo para organizar.",
			"É melhor fazer uma coisa de cada vez."
		],
		[
			"O trabalho exige bastante atenção.",
			"Com certeza, cuidado faz diferença."
		]
	],
	"meal_morning": [
		[
			"Bom dia! Vamos comer?",
			"Bom apetite!",
			"É bom começar o dia juntos.",
			"Que todos tenham um ótimo dia!"
		],
		[
			"Gosto do nosso café em família.",
			"Também gosto.",
			"Vamos aproveitar.",
			"Depois temos nossos afazeres."
		]
	],
	"meal": [
		[
			"Bom apetite!",
			"Bom apetite para todos!",
			"Que bom estarmos juntos.",
			"Vamos aproveitar a refeição."
		],
		[
			"É bom fazer uma pausa para comer.",
			"E ter companhia.",
			"Faz diferença no dia.",
			"Concordo!"
		],
		[
			"Temos um tempinho para conversar.",
			"É bom sentar sem pressa.",
			"Vamos aproveitar.",
			"Com certeza."
		]
	],
	"meal_night": [
		[
			"Hora de descansar um pouco.",
			"O dia foi comprido.",
			"Que bom jantar juntos.",
			"É um bom jeito de terminar o dia."
		],
		[
			"Vamos aproveitar a noite em família.",
			"Boa ideia!",
			"Ainda temos tempo para conversar.",
			"É isso aí."
		]
	],
	"visit": [
		[
			"Que bom poder conversar com você!",
			"Também estava querendo um tempo assim."
		],
		[
			"Sempre é bom colocar o papo em dia.",
			"Temos muito para conversar!"
		],
		[
			"Gosto de ter esses momentos tranquilos.",
			"Eu também, faz bem."
		]
	],
	"fishing": [
		[
			"Alguma fisgada por aí?",
			"Ainda nada, mas estou esperando.",
			"Paciência faz parte da pescaria.",
			"Vamos tentar mais um pouco."
		],
		[
			"Vamos observar a água.",
			"É preciso prestar atenção.",
			"Nunca se sabe quando vão morder.",
			"É verdade."
		],
		[
			"O melhor é pescar sem pressa.",
			"Concordo!",
			"A companhia também ajuda.",
			"Vamos aproveitar."
		]
	],
	"fishing_rain": [
		[
			"Será que os peixes gostam dessa chuva?",
			"Vamos descobrir com paciência.",
			"O importante é ficar atento.",
			"Espero uma boa fisgada."
		],
		[
			"A chuva muda a pescaria.",
			"É bom observar a água.",
			"Vamos continuar um pouco.",
			"Combinado."
		]
	],
	"tavern": [
		[
			"Que bom reunir todo mundo!",
			"É bom sair um pouco da rotina.",
			"Vamos aproveitar a noite.",
			"Saúde!"
		],
		[
			"Como foi a semana de vocês?",
			"Muita coisa para fazer.",
			"Agora temos um tempo livre.",
			"Ainda bem!"
		],
		[
			"Uma pausa no fim do dia faz bem.",
			"E uma boa conversa também.",
			"É ótimo ter companhia.",
			"Concordo."
		]
	],
	"walk": [
		[
			"Gosto de passear com você.",
			"Também gosto desses momentos."
		],
		[
			"Vamos caminhar mais um pouco?",
			"Claro, não precisamos ter pressa."
		],
		[
			"É bom ter um tempo só nosso.",
			"Vamos aproveitar."
		]
	]
}
const PERSONAL := {
	"cece": [
		[
			"Gosto de cuidar das minhas flores.",
			"É bonito ter algo para cuidar."
		],
		[
			"As flores deixam tudo mais acolhedor.",
			"Elas fazem muita diferença."
		],
		[
			"Um lugar tranquilo me faz bem.",
			"É bom ter um cantinho assim."
		]
	],
	"julia": [
		[
			"Adoro encontrar pistas e fazer anotações.",
			"Você tem um olhar bem curioso."
		],
		[
			"Toda pergunta merece ser investigada.",
			"É bom não tirar conclusões depressa."
		],
		[
			"Gosto de juntar as peças de um mistério.",
			"Deve ser muito interessante!"
		]
	],
	"luna": [
		[
			"Quero aprender novas técnicas de forja.",
			"A prática vai fazer diferença."
		],
		[
			"Treinar com a espada exige disciplina.",
			"E bastante dedicação!"
		],
		[
			"Adoro explorar lugares diferentes.",
			"Sempre há algo novo para ver."
		]
	],
	"astrid": [
		[
			"Às vezes uma melodia surge do nada.",
			"Que bom poder guardar essas ideias."
		],
		[
			"Gosto de compor quando está tranquilo.",
			"O silêncio ajuda a pensar."
		],
		[
			"O céu à noite me inspira.",
			"Tem muita beleza lá em cima."
		]
	],
	"eduardo": [
		[
			"Na ferraria, cada detalhe importa.",
			"Trabalho cuidadoso faz diferença."
		],
		[
			"Uma boa ferramenta exige paciência.",
			"Vale a pena fazer bem feito."
		],
		[
			"Gosto de trabalhar sem apressar o metal.",
			"A experiência ensina isso."
		]
	],
	"patricia": [
		[
			"Gosto de escolher os tecidos com calma.",
			"As cores fazem muita diferença."
		],
		[
			"Bordar é um jeito de relaxar.",
			"Deve exigir bastante atenção."
		],
		[
			"Uma casa fica melhor com plantas.",
			"Elas dão vida ao ambiente."
		]
	],
	"luiz": [
		[
			"Manter a loja organizada dá trabalho.",
			"A organização ajuda bastante."
		],
		[
			"É bom conhecer as necessidades da vila.",
			"Isso faz diferença para os moradores."
		],
		[
			"Pescar é uma ótima forma de descansar.",
			"E de passar um tempo ao ar livre."
		]
	],
	"elizabeth": [
		[
			"Os animais precisam de cuidado diário.",
			"É uma grande responsabilidade."
		],
		[
			"Gosto de observar como os animais agem.",
			"Cada um tem seu próprio jeito."
		],
		[
			"Ter um tempo para a família é importante.",
			"É verdade, faz muita diferença."
		]
	],
	"rodrigo": [
		[
			"Uma boa pescaria começa com paciência.",
			"Não adianta ter pressa mesmo."
		],
		[
			"Gosto de passar um tempo perto do mar.",
			"É um lugar muito agradável."
		],
		[
			"Cada vara de pesca tem seu uso.",
			"Deve ser bom entender essas diferenças."
		]
	],
	"matheus": [
		[
			"Trabalhar com madeira me deixa tranquilo.",
			"É bom criar algo com as próprias mãos."
		],
		[
			"Uma construção começa com um bom plano.",
			"E cuidado com cada etapa."
		],
		[
			"Gosto de esculpir no tempo livre.",
			"Deve ser um ótimo jeito de relaxar."
		]
	],
	"liza": [
		[
			"Gosto de imaginar novos espaços.",
			"Um bom projeto muda muita coisa."
		],
		[
			"Desenhar um projeto exige atenção.",
			"Cada detalhe conta."
		],
		[
			"É bom quando um plano vira realidade.",
			"Deve dar muita satisfação."
		]
	],
	"matilda": [
		[
			"Gosto de ver a taverna cheia de amigos.",
			"É bom ter um ponto de encontro."
		],
		[
			"Uma boa conversa anima a noite.",
			"A companhia faz diferença."
		],
		[
			"Organizar a taverna exige dedicação.",
			"É bastante coisa para cuidar."
		]
	],
	"antonio": [
		[
			"É importante ouvir os moradores.",
			"Cada pessoa tem algo a contribuir."
		],
		[
			"Gosto de ver a vila bem cuidada.",
			"O esforço de todos faz diferença."
		],
		[
			"A leitura me ajuda a descansar.",
			"Um bom livro é ótima companhia."
		]
	]
}
const GREETINGS := {
	"morning": [
		[
			"Bom dia!",
			"Bom dia para você!"
		],
		[
			"Oi, bom dia!",
			"Olá!"
		]
	],
	"afternoon": [
		[
			"Boa tarde!",
			"Boa tarde!"
		],
		[
			"Olá, tudo bem?",
			"Tudo bem!"
		]
	],
	"night": [
		[
			"Boa noite!",
			"Boa noite!"
		],
		[
			"Oi, boa noite!",
			"Olá!"
		]
	],
	"close": [
		[
			"Oi! Que bom te ver!",
			"Que bom te encontrar!"
		],
		[
			"Oi, tudo bem?",
			"Tudo sim!"
		]
	],
	"formal": [
		[
			"Como vai?",
			"Tudo bem, e você?"
		],
		[
			"Olá!",
			"Olá, tudo bem?"
		]
	]
}
const LABELS := {
	"generic": "Cotidiano",
	"formal": "Cortesia",
	"close": "Amizade",
	"family": "Família",
	"morning": "Manhã",
	"afternoon": "Tarde",
	"night": "Noite",
	"rain": "Chuva",
	"storm": "Tempestade",
	"snow": "Neve",
	"sun": "Sol",
	"spring": "Primavera",
	"summer": "Verão",
	"autumn": "Outono",
	"winter": "Inverno",
	"village": "Vila",
	"forest": "Floresta",
	"lake": "Lago",
	"beach": "Praia",
	"mountain": "Montanha",
	"indoors": "Descanso em ambiente interno",
	"leisure": "Tempo livre",
	"home": "Tempo em casa",
	"professional": "Trabalho",
	"meal_morning": "Café da manhã",
	"meal": "Refeição",
	"meal_night": "Jantar",
	"visit": "Visita",
	"fishing": "Pescaria",
	"fishing_rain": "Pescaria na chuva",
	"tavern": "Taverna",
	"walk": "Passeio",
	"personal": "Interesses pessoais"
}

const WEATHER_TOPICS := {"Ensolarado": "sun", "Chuva": "rain", "Tempestade": "storm", "Neve": "snow"}
const SEASON_TOPICS := {"Primavera": "spring", "Verão": "summer", "Outono": "autumn", "Inverno": "winter"}
const OUTDOORS := ["village", "farm", "forest", "beach", "lake", "mountain", "path_village_lake"]
const MAP_TOPICS := {"village": "village", "forest": "forest", "beach": "beach", "lake": "lake", "mountain": "mountain", "tavern": "tavern"}

static func time_topic(ctx: Dictionary) -> String:
	var minute := int(ctx.get("minute", 720))
	if minute >= 1080: return "night"
	if minute < 720: return "morning"
	return "afternoon"

static func _add(options: Array[Dictionary], bank: Array, topic: String, prefix: String, count: int) -> void:
	for index in range(bank.size()):
		var source: Array = bank[index]
		if source.size() < count: continue
		var lines: Array[String] = []
		for i in range(count): lines.append(str(source[i]))
		options.append({"id": prefix + ":" + str(index), "topic": topic, "label": str(LABELS.get(topic, "Cotidiano")), "lines": lines})

static func _topic(options: Array[Dictionary], key: String, count: int) -> void:
	_add(options, BANKS.get(key, []), key, key, count)

## Order of ids is speaker order. Activity is the current agenda intent, not a new goal.
static func candidates(ids: Array[String], map_id: String, ctx: Dictionary, activities: Array[String], kind: String, casual: bool) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var count := ids.size()
	if count < 2 or count > 4: return options
	for id in ids:
		if not PERSONAL.has(id): return options
	var period := time_topic(ctx)
	var weather := str(ctx.get("weather", ""))
	var tier := AFFINITY.tier(ids[0], ids[1])
	if not kind.is_empty():
		match kind:
			"meal":
				if period == "morning": _topic(options, "meal_morning", count)
				elif period == "night": _topic(options, "meal_night", count)
				else: _topic(options, "meal", count)
			"fishing": _topic(options, "fishing_rain" if weather == "Chuva" else "fishing", count)
			"tavern_left", "tavern_right":
				_topic(options, "tavern", count)
				var personal_bank: Array = PERSONAL[ids[0]]
				for index in range(personal_bank.size()):
					var source: Array = personal_bank[index].duplicate()
					source.append("É um assunto interessante.")
					source.append("Gosto de ouvir ideias diferentes.")
					_add(options, [source], "personal", "tavern_personal_" + ids[0] + "_" + str(index), count)
			"visit", "walk": _topic(options, kind, count)
		return options
	if count != 2: return options
	if not casual:
		_add(options, GREETINGS[period], period, "greet_" + period, count)
		if tier in ["family", "close", "friend"]: _add(options, GREETINGS["close"], "close", "greet_close", count)
		elif tier == "professional": _add(options, GREETINGS["formal"], "formal", "greet_formal", count)
		return options
	# Chuva, neve e tempestade têm relevância especial; nenhuma fala supõe evento narrativo.
	# Sol e estação não são selecionados em tempestade; a localização é a do encontro.
	if weather in ["Chuva", "Tempestade", "Neve"]:
		_topic(options, str(WEATHER_TOPICS[weather]), count)
	elif weather == "Ensolarado" and map_id in OUTDOORS and period != "night":
		_topic(options, "sun", count)
		_topic(options, str(SEASON_TOPICS.get(str(ctx.get("season", "")), "")), count)
	if weather != "Tempestade": _topic(options, str(MAP_TOPICS.get(map_id, "indoors" if not map_id in OUTDOORS else "")), count)
	_topic(options, period, count)
	_topic(options, "generic", count)
	if "leisure" in activities or "commute_leisure" in activities: _topic(options, "leisure", count)
	if ("home" in activities or "rest" in activities) and not map_id in OUTDOORS: _topic(options, "home", count)
	if tier == "family": _topic(options, "family", count)
	elif tier in ["close", "friend"]: _topic(options, "close", count)
	elif tier == "professional": _topic(options, "professional", count)
	else: _topic(options, "formal", count)
	_add(options, PERSONAL[ids[0]], "personal", "personal_" + ids[0], count)
	return options

## Evita repetir a última fala da dupla/grupo, sem alterar aleatoriedade de encontros.
static func choose(options: Array[Dictionary], seed_value: int, previous: String = "") -> Dictionary:
	if options.is_empty(): return {}
	var eligible: Array[Dictionary] = []
	for option in options:
		if str(option["id"]) != previous: eligible.append(option)
	if eligible.is_empty(): eligible = options
	return eligible[posmod(seed_value, eligible.size())].duplicate(true)
