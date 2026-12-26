extends RefCounted
const GIFT_PROFILES = preload("res://scripts/npcs/NPCGiftProfiles.gd")
const CALENDAR = preload("res://scripts/npcs/NPCSocialCalendar.gd")
const EVENTS = preload("res://scripts/npcs/NPCRelationshipEvents.gd")
const EVENT_CATALOG = preload("res://scripts/npcs/events/NPCEventCatalog.gd")
const PERSONALITY = preload("res://scripts/npcs/NPCPersonality.gd")
const CECE_ROUTINE = preload("res://scripts/npcs/routines/CeceRoutine.gd")
const JULIA_ROUTINE = preload("res://scripts/npcs/routines/JuliaRoutine.gd")
const LUIZ_ROUTINE = preload("res://scripts/npcs/routines/LuizRoutine.gd")
const ELIZABETH_ROUTINE = preload("res://scripts/npcs/routines/ElizabethRoutine.gd")
const RODRIGO_ROUTINE = preload("res://scripts/npcs/routines/RodrigoRoutine.gd")
const LUNA_ROUTINE = preload("res://scripts/npcs/routines/LunaRoutine.gd")
const EDUARDO_ROUTINE = preload("res://scripts/npcs/routines/EduardoRoutine.gd")
const ASTRID_ROUTINE = preload("res://scripts/npcs/routines/AstridRoutine.gd")
const PATRICIA_ROUTINE = preload("res://scripts/npcs/routines/PatriciaRoutine.gd")
const MATHEUS_ROUTINE = preload("res://scripts/npcs/routines/MatheusRoutine.gd")
const LIZA_ROUTINE = preload("res://scripts/npcs/routines/LizaRoutine.gd")
const MATILDA_ROUTINE = preload("res://scripts/npcs/routines/MatildaRoutine.gd")
const ANTONIO_ROUTINE = preload("res://scripts/npcs/routines/AntonioRoutine.gd")
## Cadastro provisório. IDs persistentes; destinos lógicos, nunca coordenadas.
# Conexões diretas: IDs dos marcadores em cada mapa, não coordenadas.
const MAP_LINKS := {
	"matilda_house": {"tavern": {"exit": "matilda_entry", "arrival": "matilda_stairs"}},
	"antonio_house": {"village": {"exit": "antonio_entry", "arrival": "antonio_house_door"}},
	"town_hall": {"village": {"exit": "town_hall_entry", "arrival": "town_hall_door"}},
	"carvalho_house": {"village": {"exit": "carvalho_entry", "arrival": "carvalho_house_door"}},
	"almeida_house": {"village": {"exit": "almeida_entry", "arrival": "almeida_house_door"}},
	"atelier": {"village": {"exit": "atelier_entry", "arrival": "atelier_door"}},
	"mountain": {"forest": {"exit": "mountain_forest", "arrival": "forest_mountain"}},
	"macedo_house": {"village": {"exit": "macedo_entry", "arrival": "macedo_house_door"}},
	"fishing_shop": {"beach": {"exit": "fishing_shop_entry", "arrival": "fishing_shop_door"}},
	"miranda_house": {"village": {"exit": "miranda_entry", "arrival": "miranda_house_door"}},
	"beach": {"village": {"exit": "beach_village", "arrival": "village_beach"}, "fishing_shop": {"exit": "fishing_shop_door", "arrival": "fishing_shop_entry"}},
	"forest": {"village": {"exit": "forest_village", "arrival": "village_forest"}, "mountain": {"exit": "forest_mountain", "arrival": "mountain_forest"}},
	"village": {"antonio_house": {"exit": "antonio_house_door", "arrival": "antonio_entry"}, "town_hall": {"exit": "town_hall_door", "arrival": "town_hall_entry"}, "carvalho_house": {"exit": "carvalho_house_door", "arrival": "carvalho_entry"}, "almeida_house": {"exit": "almeida_house_door", "arrival": "almeida_entry"}, "atelier": {"exit": "atelier_door", "arrival": "atelier_entry"}, "macedo_house": {"exit": "macedo_house_door", "arrival": "macedo_entry"}, "path_village_lake": {"exit": "village_lake_path", "arrival": "path_village_entry"}, "farm": {"exit": "farm_gate", "arrival": "village_gate"}, "cece_house": {"exit": "cece_house_door", "arrival": "house_entry"}, "general_store": {"exit": "general_store_door", "arrival": "store_entrance"}, "tavern": {"exit": "tavern_door", "arrival": "tavern_entry"}, "animal_shop": {"exit": "animal_shop_door", "arrival": "animal_shop_entry"}, "blacksmith": {"exit": "blacksmith_door", "arrival": "blacksmith_entry"}, "carpentry": {"exit": "carpentry_door", "arrival": "carpentry_entry"}, "miranda_house": {"exit": "miranda_house_door", "arrival": "miranda_entry"}, "forest": {"exit": "village_forest", "arrival": "forest_village"}, "beach": {"exit": "village_beach", "arrival": "beach_village"}},
	"path_village_lake": {"village": {"exit": "path_village_entry", "arrival": "village_lake_path"}, "lake": {"exit": "path_lake_entry", "arrival": "lake_village_path"}},
	"lake": {"path_village_lake": {"exit": "lake_village_path", "arrival": "path_lake_entry"}},
	"farm": {"village": {"exit": "village_gate", "arrival": "farm_gate"}},
	"cece_house": {"village": {"exit": "house_entry", "arrival": "cece_house_door"}},
	"general_store": {"village": {"exit": "store_entrance", "arrival": "general_store_door"}},
	"tavern": {"village": {"exit": "tavern_entry", "arrival": "tavern_door"}, "matilda_house": {"exit": "matilda_stairs", "arrival": "matilda_entry"}},
	"animal_shop": {"village": {"exit": "animal_shop_entry", "arrival": "animal_shop_door"}},
	"blacksmith": {"village": {"exit": "blacksmith_entry", "arrival": "blacksmith_door"}},
	"carpentry": {"village": {"exit": "carpentry_entry", "arrival": "carpentry_door"}}
}
const DEFINITIONS := {
	"cece": {"name": "Cece Rosa", "age": 20, "occupation": "Funcionária da loja geral", "residence": "Casa de Cece", "birthday": {"season": "Verão", "day": 14}, "profile_pending": true, "romanceable": true, "romance_lines": {"declare": ["V-você tá falando sério? Eu... eu também gosto muito de você.", "Quero namorar com você, sim! Ai, meu rosto deve estar todo vermelho agora."], "break_up": ["Ah... entendi. Eu queria que fosse diferente, mas respeito sua decisão.", "Só preciso de um tempinho pra ficar bem, tá?"], "dating": ["Oi, amor! Que bom que veio me ver."]}, "marriage_lines": {"propose": ["Você quer mesmo se casar comigo? Eu... nem sei o que dizer.", "Sim! Quero muito construir uma vida ao seu lado."], "ceremony": ["Eu te amo. Quero cuidar do nosso amor com o mesmo carinho com que cuido das minhas flores.", "Obrigada por escolher dividir a vida comigo."], "married": ["Que bom te ver, amor. Como foi seu dia?"], "cancel_engagement": ["Tudo bem. Não precisamos apressar nada.", "O importante é que a gente converse e esteja bem."]}, "sprite": "res://resources/npcs/cece_movement.tres", "portrait": "res://assets/sprites/npcs/portraits/cece/serious.png", "portraits": {"happy": "res://assets/sprites/npcs/portraits/cece/happy.png", "angry": "res://assets/sprites/npcs/portraits/cece/angry.png", "sad": "res://assets/sprites/npcs/portraits/cece/sad.png", "serious": "res://assets/sprites/npcs/portraits/cece/serious.png", "shy": "res://assets/sprites/npcs/portraits/cece/shy.png"}, "home": {"map": "cece_house", "point": "cece_home"}, "work": {"map": "general_store", "point": "cece_work"}, "shop": "", "schedule": CECE_ROUTINE.WEEKDAY, "schedule_rules": CECE_ROUTINE.RULES, "gifts": {}, "events": []},
	"julia": {"name": "Júlia Miranda", "age": 23, "occupation": "Investigadora independente", "residence": "Família Miranda", "birthday": {"season": "Inverno", "day": 22}, "profile_pending": true, "romanceable": true, "romance_lines": {"declare": ["Pera... você tá falando sério? Eu tava tentando descobrir se você sentia o mesmo.", "Quero namorar com você, sim. Vem cá, antes que eu comece a falar demais."], "break_up": ["Eu não esperava por isso. Vai doer um pouco.", "Mas não vou tentar te convencer a ficar. Preciso de um tempo."], "dating": ["Oi, amor! Vem cá, me conta como foi seu dia."]}, "marriage_lines": {"propose": ["Você quer mesmo... nossa, dessa vez eu fiquei sem palavras.", "Sim! Quero muito dividir minha vida com você."], "ceremony": ["Nem toda pergunta precisa ter uma resposta agora. Mas esta eu sei responder.", "Eu te amo e quero descobrir o resto da vida do seu lado."], "married": ["Oi, amor. Que bom que você tá aqui."], "cancel_engagement": ["Não vou fingir que não fiquei triste. Mas prefiro que a gente seja sincero sobre o que sente."]}, "sprite": "res://resources/npcs/julia_movement.tres", "portrait": "res://assets/sprites/npcs/portraits/julia/serious.png", "portraits": {"happy": "res://assets/sprites/npcs/portraits/julia/happy.png", "angry": "res://assets/sprites/npcs/portraits/julia/angry.png", "sad": "res://assets/sprites/npcs/portraits/julia/sad.png", "serious": "res://assets/sprites/npcs/portraits/julia/serious.png", "shy": "res://assets/sprites/npcs/portraits/julia/shy.png"}, "home": {"map": "miranda_house", "point": "julia_home"}, "work": {}, "shop": "", "schedule": JULIA_ROUTINE.WEEKDAY, "schedule_rules": JULIA_ROUTINE.RULES, "gifts": {}, "events": []},
	"luna": {"name": "Luna Macedo", "age": 22, "occupation": "Aprendiz de ferreira", "residence": "Casa dos Macedo", "birthday": {"season": "Primavera", "day": 8}, "profile_pending": true, "romanceable": true, "romance_lines": {"declare": ["Você gosta de mim? Ainda bem que falou, porque eu também gosto de você.", "Então é oficial? Quero namorar com você, sim!"], "break_up": ["Poxa... eu não queria que acabasse assim.", "Mas vou respeitar sua decisão. Só preciso de um tempo pra lidar com isso."], "dating": ["Oi, amor! Vem cá, me dá um abraço."]}, "marriage_lines": {"propose": ["Pera aí... você quer casar comigo? Nossa, meu coração tá disparado.", "Sim! Quero viver um monte de aventuras do seu lado."], "ceremony": ["Eu prometo te apoiar e continuar sendo sincera com você, até quando for difícil.", "Eu te amo. Que venham todos os nossos próximos caminhos, juntos."], "married": ["Oi, amor! Que bom te ver."], "cancel_engagement": ["Não era o que eu esperava, mas prefiro que a gente vá com calma e converse de verdade."]}, "sprite": "res://resources/npcs/luna_movement.tres", "portrait": "res://assets/sprites/npcs/portraits/luna/serious.png", "portraits": {"happy": "res://assets/sprites/npcs/portraits/luna/happy.png", "angry": "res://assets/sprites/npcs/portraits/luna/angry.png", "sad": "res://assets/sprites/npcs/portraits/luna/sad.png", "serious": "res://assets/sprites/npcs/portraits/luna/serious.png", "shy": "res://assets/sprites/npcs/portraits/luna/shy.png"}, "home": {"map": "macedo_house", "point": "luna_home"}, "work": {"map": "blacksmith", "point": "luna_work"}, "shop": "blacksmith", "shop_assistant": true, "schedule": LUNA_ROUTINE.WEEKDAY, "schedule_rules": LUNA_ROUTINE.RULES, "gifts": {}, "events": []},
	"astrid": {"name": "Astrid Almeida", "age": 24, "occupation": "Costureira e musicista", "residence": "Casa das Almeida", "birthday": {"season": "Outono", "day": 19}, "profile_pending": true, "romanceable": true, "romance_lines": {"declare": ["Eu... não sabia se você sentia o mesmo. Que bom que me contou.", "Quero namorar com você. Quero muito."], "break_up": ["Entendo. É difícil ouvir isso, mas agradeço por ser sincero comigo.", "Vou precisar de um pouco de silêncio e tempo."], "dating": ["Oi, amor. Que bom que você veio."]}, "marriage_lines": {"propose": ["Você quer dividir a vida comigo? Eu tô tão emocionada...", "Sim, quero me casar com você."], "ceremony": ["Quero estar ao seu lado nos dias cheios de música e nos dias em que só houver silêncio.", "Eu te amo. Obrigada por me escolher, e por me deixar escolher você."], "married": ["Oi, meu amor. Vem ficar comigo um pouquinho."], "cancel_engagement": ["Fiquei triste, mas não quero que a gente dê esse passo sem estar de acordo. Vamos conversar com calma."]}, "sprite": "res://resources/npcs/astrid_movement.tres", "portrait": "res://assets/sprites/npcs/portraits/astrid/serious.png", "portraits": {"happy": "res://assets/sprites/npcs/portraits/astrid/happy.png", "angry": "res://assets/sprites/npcs/portraits/astrid/angry.png", "sad": "res://assets/sprites/npcs/portraits/astrid/sad.png", "serious": "res://assets/sprites/npcs/portraits/astrid/serious.png", "shy": "res://assets/sprites/npcs/portraits/astrid/shy.png"}, "home": {"map": "almeida_house", "point": "astrid_home"}, "work": {"map": "atelier", "point": "astrid_work"}, "shop": "", "schedule": ASTRID_ROUTINE.WEEKDAY, "schedule_rules": ASTRID_ROUTINE.RULES, "gifts": {}, "events": []},
	"eduardo": {"name": "Eduardo Macedo", "age": 48, "occupation": "Proprietário da ferraria", "residence": "Casa dos Macedo", "birthday": {"season": "Outono", "day": 18}, "profile_pending": true, "romanceable": false, "sprite": "res://resources/npcs/eduardo_movement.tres", "portrait": "res://assets/sprites/npcs/portraits/eduardo/serious.png", "portraits": {"happy": "res://assets/sprites/npcs/portraits/eduardo/happy.png", "angry": "res://assets/sprites/npcs/portraits/eduardo/angry.png", "sad": "res://assets/sprites/npcs/portraits/eduardo/sad.png", "serious": "res://assets/sprites/npcs/portraits/eduardo/serious.png", "shy": "res://assets/sprites/npcs/portraits/eduardo/shy.png"}, "home": {"map": "macedo_house", "point": "eduardo_home"}, "work": {"map": "blacksmith", "point": "blacksmith_counter"}, "shop": "blacksmith", "schedule": EDUARDO_ROUTINE.WEEKDAY, "schedule_rules": EDUARDO_ROUTINE.RULES, "gifts": {}, "events": []},
	"patricia": {"name": "Patrícia Almeida", "age": 46, "occupation": "Proprietária do ateliê", "residence": "Casa das Almeida", "birthday": {"season": "Primavera", "day": 12}, "profile_pending": true, "romanceable": false, "sprite": "res://resources/npcs/patricia_movement.tres", "portrait": "res://assets/sprites/npcs/portraits/patricia/serious.png", "portraits": {"happy": "res://assets/sprites/npcs/portraits/patricia/happy.png", "angry": "res://assets/sprites/npcs/portraits/patricia/angry.png", "sad": "res://assets/sprites/npcs/portraits/patricia/sad.png", "serious": "res://assets/sprites/npcs/portraits/patricia/serious.png", "shy": "res://assets/sprites/npcs/portraits/patricia/shy.png"}, "home": {"map": "almeida_house", "point": "patricia_home"}, "work": {"map": "atelier", "point": "atelier_counter"}, "shop": "", "schedule": PATRICIA_ROUTINE.WEEKDAY, "schedule_rules": PATRICIA_ROUTINE.RULES, "gifts": {}, "events": []},
	"luiz": {"name": "Luiz Miranda", "age": 49, "occupation": "Proprietário da loja geral", "residence": "Família Miranda", "birthday": {"season": "Verão", "day": 6}, "profile_pending": true, "romanceable": false, "sprite": "res://resources/npcs/luiz_movement.tres", "portrait": "res://assets/sprites/npcs/portraits/luiz/serious.png", "portraits": {"happy": "res://assets/sprites/npcs/portraits/luiz/happy.png", "angry": "res://assets/sprites/npcs/portraits/luiz/angry.png", "sad": "res://assets/sprites/npcs/portraits/luiz/sad.png", "serious": "res://assets/sprites/npcs/portraits/luiz/serious.png", "shy": "res://assets/sprites/npcs/portraits/luiz/shy.png"}, "home": {"map": "miranda_house", "point": "luiz_home"}, "work": {"map": "general_store", "point": "general_store_counter"}, "shop": "agriculture", "schedule": LUIZ_ROUTINE.WEEKDAY, "schedule_rules": LUIZ_ROUTINE.RULES, "gifts": {}, "events": []},
	"elizabeth": {"name": "Elizabeth Miranda", "age": 47, "occupation": "Proprietária da loja de animais", "residence": "Família Miranda", "birthday": {"season": "Primavera", "day": 25}, "profile_pending": true, "romanceable": false, "sprite": "res://resources/npcs/elizabeth_movement.tres", "portrait": "res://assets/sprites/npcs/portraits/elizabeth/serious.png", "portraits": {"happy": "res://assets/sprites/npcs/portraits/elizabeth/happy.png", "angry": "res://assets/sprites/npcs/portraits/elizabeth/angry.png", "sad": "res://assets/sprites/npcs/portraits/elizabeth/sad.png", "serious": "res://assets/sprites/npcs/portraits/elizabeth/serious.png", "shy": "res://assets/sprites/npcs/portraits/elizabeth/shy.png"}, "home": {"map": "miranda_house", "point": "elizabeth_home"}, "work": {"map": "animal_shop", "point": "animal_shop_counter"}, "shop": "animals", "schedule": ELIZABETH_ROUTINE.WEEKDAY, "schedule_rules": ELIZABETH_ROUTINE.RULES, "gifts": {}, "events": []},
	"matilda": {"name": "Matilda Montenegro", "age": 38, "occupation": "Proprietária do bar", "residence": "Acima do bar", "birthday": {"season": "Verão", "day": 27}, "profile_pending": true, "romanceable": false, "sprite": "res://resources/npcs/matilda_movement.tres", "portrait": "res://assets/sprites/npcs/portraits/matilda/serious.png", "portraits": {"happy": "res://assets/sprites/npcs/portraits/matilda/happy.png", "angry": "res://assets/sprites/npcs/portraits/matilda/angry.png", "sad": "res://assets/sprites/npcs/portraits/matilda/sad.png", "serious": "res://assets/sprites/npcs/portraits/matilda/serious.png", "shy": "res://assets/sprites/npcs/portraits/matilda/shy.png"}, "home": {"map": "matilda_house", "point": "matilda_home"}, "work": {"map": "tavern", "point": "tavern_counter"}, "shop": "tavern", "schedule": MATILDA_ROUTINE.WEEKDAY, "schedule_rules": MATILDA_ROUTINE.RULES, "gifts": {}, "events": []},
	"antonio": {"name": "Antônio Machado", "age": 54, "occupation": "Prefeito", "residence": "Casa do prefeito", "birthday": {"season": "Inverno", "day": 9}, "profile_pending": true, "romanceable": false, "sprite": "res://resources/npcs/antonio_movement.tres", "portrait": "res://assets/sprites/npcs/portraits/antonio/serious.png", "portraits": {"happy": "res://assets/sprites/npcs/portraits/antonio/happy.png", "angry": "res://assets/sprites/npcs/portraits/antonio/angry.png", "sad": "res://assets/sprites/npcs/portraits/antonio/sad.png", "serious": "res://assets/sprites/npcs/portraits/antonio/serious.png", "shy": "res://assets/sprites/npcs/portraits/antonio/shy.png"}, "home": {"map": "antonio_house", "point": "antonio_home"}, "work": {"map": "town_hall", "point": "antonio_office"}, "shop": "", "schedule": ANTONIO_ROUTINE.WEEKDAY, "schedule_rules": ANTONIO_ROUTINE.RULES, "gifts": {}, "events": []},
	"rodrigo": {"name": "Rodrigo Miranda", "age": 25, "occupation": "Proprietário da loja de pesca", "residence": "Família Miranda", "birthday": {"season": "Verão", "day": 16}, "profile_pending": true, "romanceable": false, "sprite": "res://resources/npcs/rodrigo_movement.tres", "portrait": "res://assets/sprites/npcs/portraits/rodrigo/serious.png", "portraits": {"happy": "res://assets/sprites/npcs/portraits/rodrigo/happy.png", "angry": "res://assets/sprites/npcs/portraits/rodrigo/angry.png", "sad": "res://assets/sprites/npcs/portraits/rodrigo/sad.png", "serious": "res://assets/sprites/npcs/portraits/rodrigo/serious.png", "shy": "res://assets/sprites/npcs/portraits/rodrigo/shy.png"}, "home": {"map": "miranda_house", "point": "rodrigo_home"}, "work": {"map": "fishing_shop", "point": "fishing_shop_counter"}, "shop": "fishing", "schedule": RODRIGO_ROUTINE.WEEKDAY, "schedule_rules": RODRIGO_ROUTINE.RULES, "gifts": {}, "events": []},
	"matheus": {"name": "Matheus Carvalho", "age": 29, "occupation": "Construtor", "residence": "Casa do casal", "birthday": {"season": "Outono", "day": 11}, "profile_pending": true, "romanceable": false, "sprite": "res://resources/npcs/matheus_movement.tres", "portrait": "res://assets/sprites/npcs/portraits/matheus/serious.png", "portraits": {"happy": "res://assets/sprites/npcs/portraits/matheus/happy.png", "angry": "res://assets/sprites/npcs/portraits/matheus/angry.png", "sad": "res://assets/sprites/npcs/portraits/matheus/sad.png", "serious": "res://assets/sprites/npcs/portraits/matheus/serious.png", "shy": "res://assets/sprites/npcs/portraits/matheus/shy.png"}, "home": {"map": "carvalho_house", "point": "matheus_home"}, "work": {"map": "carpentry", "point": "matheus_workbench"}, "shop": "carpenter", "shop_assistant": true, "schedule": MATHEUS_ROUTINE.WEEKDAY, "schedule_rules": MATHEUS_ROUTINE.RULES, "gifts": {}, "events": []},
	"liza": {"name": "Liza Fernandes", "age": 28, "occupation": "Projetos e gestão de construções", "residence": "Casa do casal", "birthday": {"season": "Inverno", "day": 7}, "profile_pending": true, "romanceable": false, "sprite": "res://resources/npcs/liza_movement.tres", "portrait": "res://assets/sprites/npcs/portraits/liza/serious.png", "portraits": {"happy": "res://assets/sprites/npcs/portraits/liza/happy.png", "angry": "res://assets/sprites/npcs/portraits/liza/angry.png", "sad": "res://assets/sprites/npcs/portraits/liza/sad.png", "serious": "res://assets/sprites/npcs/portraits/liza/serious.png", "shy": "res://assets/sprites/npcs/portraits/liza/shy.png"}, "home": {"map": "carvalho_house", "point": "liza_home"}, "work": {"map": "carpentry", "point": "carpentry_counter"}, "shop": "carpenter", "schedule": LIZA_ROUTINE.WEEKDAY, "schedule_rules": LIZA_ROUTINE.RULES, "gifts": {}, "events": []},

	"test_merchant": {
		"name": "Comerciante (teste)", "age": 32, "birthday": {"season": "Primavera", "day": 12},
		"birthday_lines": ["Hoje é meu aniversário! Mais um ano de histórias para contar.", "É bom ter gente querida por perto em um dia como este."],
		"personality": "receptivo",
		"personality_profile": {
			"traits": {"sociability": 85, "patience": 80},
			"topics": {
				"farm": {"affinity": 2, "lines": ["Adoro ouvir sobre as plantações! Cada fazenda tem seus próprios segredos.", "O que você pretende cultivar nesta estação?"]},
				"nature": {"affinity": 1, "lines": ["Uma caminhada pela vila sempre ajuda a espairecer depois do trabalho."]},
				"trade": {"affinity": 2, "lines": ["Ah, comércio! Gosto de descobrir quais produtos fazem falta na vila.", "Uma loja boa precisa conhecer seus clientes."]},
				"gossip": {"affinity": -1, "lines": ["Prefiro que cada pessoa conte a própria história. Vamos falar de outra coisa?"]},
				"personal": {"affinity": 1, "lines": ["Gosto de conhecer gente nova. Foi uma boa decisão abrir minha loja aqui."]}
			},
			"replies": {"busy": ["Desculpe, preciso terminar o serviço. Podemos conversar melhor depois."], "reserved": ["É uma história longa. Talvez em outro momento."], "brief": ["Foi bom conversar! Até mais tarde."], "close": ["No início tive medo de abrir a loja. Hoje, ter amigos por aqui faz tudo valer a pena."]}
		},
		"romanceable": false, "sprite": "res://resources/npcs/test_merchant_movement.tres",
		"portrait": "res://assets/sprites/npcs/portraits/test_merchant.png",
		"home": {"map": "village", "point": "merchant_home"},
		"work": {"map": "general_store", "point": "merchant_counter"},
		"shop": "agriculture", "gifts": {
			"items": {"maca": "love", "mel": "love", "pao": "like", "tomate": "like", "pedra": "dislike", "carvao": "hate"},
			"categories": {"Cultivo": "like", "Fruta": "like", "Semente": "like", "Minério": "dislike"},
			"replies": {"love": "Que presente maravilhoso! Você acertou em cheio!", "like": "Muito obrigado! Vou aproveitar bastante.", "neutral": "Obrigado por lembrar de mim.", "dislike": "Agradeço a intenção, mas não é muito meu gosto.", "hate": "Ah... prefiro que não me traga isso novamente."}
		}, "dialogues": [], "events": [
			{"id": "merchant_first_steps", "title": "Os primeiros passos", "hearts": 2, "lines": ["Quando abri a loja, não sabia se alguém viria comprar.", "Você também sentiu medo quando começou a trabalhar na fazenda?"], "choices": [{"id": "support", "text": "Sim, mas cada pequeno avanço vale a pena.", "delta": 40, "lines": ["É verdade. Às vezes a gente esquece de olhar para o caminho que já percorreu."]}, {"id": "practical", "text": "Prefiro pensar no próximo trabalho.", "delta": 0, "lines": ["Entendo. Cada pessoa tem sua maneira de seguir em frente."]}], "maps": ["village", "general_store"]},
			{"id": "merchant_trust", "title": "Uma boa amizade", "hearts": 6, "lines": ["A loja se tornou parte da minha vida. Mas fazer amigos foi o que realmente me fez sentir em casa."], "choices": [{"id": "thank", "text": "Fico feliz por fazer parte dessa história.", "delta": 50, "lines": ["Obrigado. É bom saber que posso contar com você."]}, {"id": "neutral", "text": "A vila tem muita gente gentil.", "delta": 10, "lines": ["Tem mesmo. Tenho muita sorte de morar aqui."]}], "requires": ["merchant_first_steps"]}
		],
		"schedule": [
			{"minute": 360, "map": "village", "point": "merchant_home", "activity": "home"},
			{"minute": 480, "map": "general_store", "point": "merchant_counter", "activity": "work"},
			{"minute": 1080, "map": "village", "point": "town_square", "activity": "leisure"},
			{"minute": 1260, "map": "village", "point": "merchant_home", "activity": "home"}
		],
		"schedule_rules": [
			{"id": "domingo", "priority": 10, "weekdays": [6], "schedule": [
				{"minute": 360, "map": "village", "point": "merchant_home", "activity": "home"},
				{"minute": 600, "map": "village", "point": "town_square", "activity": "leisure"},
				{"minute": 1200, "map": "village", "point": "merchant_home", "activity": "home"}]},
			{"id": "tempestade", "priority": 30, "weather": ["Tempestade"], "schedule": [
				{"minute": 360, "map": "village", "point": "merchant_home", "activity": "home"}]}
		]
	},
	"test_resident": {
		"name": "Moradora (teste)", "age": 25, "birthday": {"season": "Verão", "day": 8},
		"birthday_lines": ["Hoje é meu aniversário. Gosto de passar esse dia sem muita agitação.", "Obrigada por vir conversar comigo."],
		"personality": "tranquila",
		"personality_profile": {
			"traits": {"sociability": 35, "patience": 45},
			"topics": {
				"farm": {"affinity": 1, "lines": ["Deve ser bom observar uma semente crescendo aos poucos."]},
				"nature": {"affinity": 2, "lines": ["Gosto muito de observar as flores e ouvir os pássaros.", "Conheço alguns lugares tranquilos perto da praça."]},
				"trade": {"affinity": 0, "lines": ["Não entendo muito de comércio, mas é bom ter uma loja por perto."]},
				"gossip": {"affinity": -2, "lines": ["Não gosto de falar dos outros pelas costas. Prefiro mudar de assunto."]},
				"personal": {"affinity": 1, "lines": ["Gosto de dias tranquilos e de ter um pouco de tempo só para mim."]}
			},
			"replies": {"busy": ["Estou um pouco ocupada agora. Podemos conversar depois?"], "reserved": ["Ainda não nos conhecemos tão bem. Prefiro falar de outra coisa por enquanto."], "brief": ["Foi bom conversar, mas agora queria aproveitar um pouco do silêncio."], "close": ["Com você eu me sinto à vontade para conversar. Nem sempre consigo isso com outras pessoas."]}
		},
		"romanceable": true, "sprite": "res://resources/npcs/test_resident_movement.tres",
		"romance_lines": {"declare": ["Eu também gosto muito de você. Quero tentar algo além da amizade.", "Vamos aproveitar cada momento juntos, sem pressa."], "break_up": ["Entendo. Obrigada por conversar comigo com sinceridade.", "Espero que possamos continuar nos respeitando."], "dating": ["Que bom que veio me ver! Estar com você deixa meus dias mais leves."]},
		"marriage_requires": ["resident_future"],
		"marriage_lines": {"propose": ["Sim! Quero dividir meus dias com você.", "Vamos preparar nossa cerimônia com carinho."], "ceremony": ["Hoje começamos uma nova história juntos.", "Prometo respeitar você e cuidar do que construirmos."], "married": ["Que bom ter você comigo. Como está o seu dia na fazenda?"], "cancel_engagement": ["Entendo. Podemos continuar juntos e decidir isso com calma."]},
		"portrait": "res://assets/sprites/npcs/portraits/test_resident.png",
		"home": {"map": "village", "point": "resident_home"}, "work": {},
		"shop": "", "gifts": {
			"items": {"mel": "love", "salada_frutas": "love", "maca": "like", "pera": "like", "pao": "neutral", "carvao": "hate", "carne": "dislike", "pedra": "dislike"},
			"categories": {"Fruta": "like", "Alimento": "like", "Minério": "dislike", "Barra": "dislike", "Pesca": "neutral"},
			"replies": {"love": "É lindo você ter lembrado de algo assim. Adorei!", "like": "Que gentil... gostei muito.", "neutral": "Obrigada por pensar em mim.", "dislike": "Não é algo que eu costumo gostar, mas obrigada.", "hate": "Desculpe, eu realmente não gosto disso."}
		}, "dialogues": [], "events": [
			{"id": "resident_quiet", "title": "Um momento de silêncio", "hearts": 4, "lines": ["Gosto de ouvir os pássaros quando a vila está tranquila.", "Às vezes, tudo que preciso é de alguém que respeite esse silêncio."], "choices": [{"id": "listen", "text": "Posso ficar aqui com você, sem pressa.", "delta": 50, "lines": ["Obrigada. Com você, o silêncio não parece desconfortável."]}, {"id": "rush", "text": "Não entendo por que perder tempo assim.", "delta": -20, "lines": ["Tudo bem. Acho que gostamos de coisas diferentes."]}], "maps": ["village"], "weather": ["Ensolarado"], "start_minute": 360, "end_minute": 1080},
			{"id": "resident_future", "title": "Planos para o futuro", "hearts": 12, "lines": ["Tenho pensado muito em nós ultimamente.", "Quero construir boas lembranças ao seu lado. O que você acha?"], "choices": [{"id": "together", "text": "Quero construir essas lembranças com você.", "delta": 70, "lines": ["Isso me deixa muito feliz. Vamos aproveitar cada dia juntos."]}, {"id": "slow", "text": "Quero ir com calma, um dia de cada vez.", "delta": 20, "lines": ["Claro. O importante é estarmos confortáveis com o nosso caminho."]}], "requires": ["resident_quiet"], "romance": "dating"}
		],
		"schedule": [
			{"minute": 360, "map": "village", "point": "resident_home", "activity": "home"},
			{"minute": 600, "map": "village", "point": "town_square", "activity": "leisure"},
			{"minute": 1200, "map": "village", "point": "resident_home", "activity": "home"}
		],
		"schedule_rules": [
			{"id": "inverno", "priority": 10, "seasons": ["Inverno"], "schedule": [
				{"minute": 360, "map": "village", "point": "resident_home", "activity": "home"},
				{"minute": 720, "map": "village", "point": "town_square", "activity": "leisure"},
				{"minute": 1080, "map": "village", "point": "resident_home", "activity": "home"}]},
			{"id": "mau_tempo", "priority": 20, "weather": ["Chuva", "Tempestade", "Neve"], "schedule": [
				{"minute": 360, "map": "village", "point": "resident_home", "activity": "home"}]}
		]
	}
}

static func ids() -> Array[String]:
	var result: Array[String] = []
	for id in DEFINITIONS: result.append(str(id))
	return result

static func info(id: String) -> Dictionary:
	var data: Dictionary = DEFINITIONS.get(id, {})
	var result := data.duplicate(true)
	result["events"] = EVENT_CATALOG.events_for(id, result.get("events", []))
	if GIFT_PROFILES.PROFILES.has(id): result["gifts"] = GIFT_PROFILES.PROFILES[id].duplicate(true)
	return result

static func initial_state(id: String) -> Dictionary:
	var data := info(id)
	if data.is_empty(): return {}
	var home: Dictionary = data["home"]
	return {"map": home["map"], "point": home["point"], "activity": "home", "met": false, "friendship": 0}

static func valid_destination(map_id: String, point_id: String) -> bool:
	return not map_id.strip_edges().is_empty() and not point_id.strip_edges().is_empty() and map_id.length() <= 96 and point_id.length() <= 96

static func map_link(from_map: String, to_map: String) -> Dictionary:
	var links: Dictionary = MAP_LINKS.get(from_map, {})
	return links.get(to_map, {}).duplicate(true)

static func validate() -> PackedStringArray:
	var errors := PackedStringArray()
	for id in ids():
		var data := info(id)
		if not (bool(data.get("profile_pending", false)) and data.get("birthday", {}).is_empty()) and not CALENDAR.valid_birthday(data.get("birthday", {})): errors.append(id + ": aniversário inválido")
		for error in PERSONALITY.validate(data): errors.append(id + ": " + error)
		for error in EVENTS.validate(data): errors.append(id + ": " + error)
		var home: Dictionary = data["home"]
		if not valid_destination(str(home.get("map", "")), str(home.get("point", ""))): errors.append(id + ": residência inválida")
		if bool(data.get("profile_pending", false)) and data.get("schedule", []).is_empty(): continue
		var schedules: Array = [data["schedule"]]
		for rule in data.get("schedule_rules", []): schedules.append(rule["schedule"])
		for schedule in schedules:
			var last := -1
			if schedule.is_empty() or int(schedule[0].get("minute", -1)) != 360: errors.append(id + ": agenda deve iniciar às 06:00")
			for slot in schedule:
				var minute := int(slot.get("minute", -1))
				if minute < 360 or minute >= 1560 or minute <= last or not valid_destination(str(slot.get("map", "")), str(slot.get("point", ""))) or str(slot.get("activity", "")).is_empty():
					errors.append(id + ": rotina inválida")
				last = minute
	return errors
