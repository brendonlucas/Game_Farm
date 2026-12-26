extends RefCounted
## Catálogos provisórios. buy = itens que a loja vende; sell = itens que aceita do jogador.
## Estoques diários; horários e NPCs serão integrados em etapas posteriores.
const SeasonRules = preload("res://scripts/world/SeasonRules.gd")

# V2.6: extras não substituem nem bloqueiam produtos antigos.
const OWNERS := {"agriculture": "luiz", "blacksmith": "eduardo", "fishing": "rodrigo", "animals": "elizabeth", "carpenter": "liza", "tavern": "matilda"}
# [corações, limite diário]. Todos os IDs já existem no banco de itens.
const SPECIAL := {
	"agriculture": {"espantalho": [4, 2], "composteira": [6, 1], "gerador_sementes": [8, 1]},
	"blacksmith": {"barra_cobre": [4, 5], "barra_ferro": [6, 3]},
	"fishing": {"vara_pesca_cobre": [4, 1], "vara_pesca_ferro": [8, 1], "vara_pesca_ouro": [8, 1], "vara_pesca_mithril": [10, 1], "vara_pesca_diamante": [10, 1]},
	"animals": {"mel": [4, 5]},
	"carpenter": {"banco_madeira": [4, 3], "estante": [4, 2], "armario": [6, 2], "bau_reforcado": [8, 1]},
	"tavern": {"carne_assada": [4, 5], "peixe_grelhado": [4, 5], "sopa_peixe": [6, 4], "bolo_simples": [8, 2]}
}

# Pratos adicionais: um por dia do calendário, sem remover o catálogo fixo.
const DAILY_DISHES := ["omelete", "milho_cozido", "sopa_abobora", "ensopado_carne", "salada_frutas", "frango_assado", "vitamina_banana"]
const DAILY_DISH_LIMIT := 5
# [amizade com Matilda, taxa base, nível de culinária que já libera a receita]
const RECIPE_LESSONS := {
	"salada_completa": [4, 140, 3], "sopa_legumes": [4, 120, 3],
	"sopa_abobora": [4, 150, 3], "ensopado_carne": [6, 180, 3],
	"sopa_peixe": [6, 170, 3], "salada_frutas": [4, 120, 3],
	"bolo_simples": [8, 350, 5],
	"espaguete": [4, 100, 2],
	"torta_maca": [4, 150, 3],
	"torta_morango": [6, 180, 4],
	"costela_assada": [4, 150, 3],
	"lasanha": [8, 240, 5],
	"risoto_cogumelos": [6, 200, 4]
}

static func daily_dish(day: int) -> String:
	# Segunda-feira não tem atendimento. Rotação de sete pratos em seis dias úteis
	# por semana: nenhum prato fica permanentemente reservado ao dia de folga.
	if day <= 0: return ""
	var weekday := posmod(day - 1, 7)
	if weekday == 0: return ""
	var open_index := floori(float(day - 1) / 7.0) * 6 + weekday - 1
	return str(DAILY_DISHES[posmod(open_index, DAILY_DISHES.size())])

static func special_rule(shop_id: String, id: String) -> Array:
	var rules: Dictionary = SPECIAL.get(shop_id, {})
	return rules.get(id, [])

static func discount(hearts: int) -> int:
	if hearts >= 10: return 15
	if hearts >= 8: return 10
	if hearts >= 6: return 7
	if hearts >= 4: return 5
	return 0

# Limites por unidade, não por pilha. Ajustes iniciais de balanceamento.
static func daily_limit(shop_id: String, id: String, data: Dictionary) -> int:
	var category := str(data.get("category", ""))
	if int(data.get("max_stack", 1)) <= 1: return 1
	if category == "Semente": return 30
	if category == "Objeto": return 3
	if id.begins_with("fertilizante_"): return 20
	if id.begins_with("isca_"): return 30
	if id in ["madeira", "pedra", "carvao", "minerio_cobre", "minerio_ferro", "tabua_madeira", "corda"]: return 50
	if shop_id == "animals" and id == "trigo": return 30
	return 10

static func in_season(id: String, season: int) -> bool:
	return SeasonRules.allows(id, season)

static func season_text(id: String) -> String:
	var text := SeasonRules.seed_season_text(id)
	return "Todas as estações" if text.is_empty() else text

const SHOPS := {
	"agriculture": {
		"name": "Loja de agricultura",
		"buy": [
			"lirio_branco",
			"flores_campo",
			"tecido",
			"tecido_fino",
			"algodao",
			"partitura",
			"livro",
			"livro_historia",
			"livro_arquitetura",
			"moeda_antiga",
			"reliquia_antiga",
			"perfume",
			"instrumento_musical",
			"uvas",
			"semente_milho",
			"semente_tomate",
			"semente_abobora",
			"semente_repolho",
			"semente_alface",
			"semente_batata",
			"semente_cebola",
			"semente_cenoura",
			"semente_beterraba",
			"semente_pimenta",
			"semente_berinjela",
			"semente_feijao",
			"semente_alho",
			"semente_trigo",
			"semente_cana_de_acucar",
			"semente_arvore",
			"semente_pinheiro",
			"semente_coqueiro",
			"semente_silvestre",
			"fertilizante_basico",
			"fertilizante_superior",
			"semente_lirio_branco",
			"semente_flores_campo",
			"semente_uvas",
			"semente_algodao",
			"semente_morango",
			"semente_grao_cafe",
			"semente_folha_cha",
			"semente_arroz",
			"morango",
			"grao_cafe",
			"folha_cha",
			"arroz",
			"cogumelo"
		],
		"sell": [
			"maca",
			"laranja",
			"pera",
			"banana",
			"carambola",
			"manga",
			"coco",
			"milho",
			"semente_milho",
			"tomate",
			"semente_tomate",
			"abobora",
			"semente_abobora",
			"repolho",
			"semente_repolho",
			"alface",
			"semente_alface",
			"batata",
			"semente_batata",
			"cebola",
			"semente_cebola",
			"cenoura",
			"semente_cenoura",
			"beterraba",
			"semente_beterraba",
			"pimenta",
			"semente_pimenta",
			"berinjela",
			"semente_berinjela",
			"feijao",
			"semente_feijao",
			"alho",
			"semente_alho",
			"trigo",
			"semente_trigo",
			"cana_de_acucar",
			"semente_cana_de_acucar",
			"semente_arvore",
			"semente_pinheiro",
			"semente_coqueiro",
			"semente_silvestre",
			"fibra",
			"lirio_branco",
			"flores_campo",
			"uvas",
			"algodao",
			"morango",
			"grao_cafe",
			"folha_cha",
			"arroz",
			"semente_lirio_branco",
			"semente_flores_campo",
			"semente_uvas",
			"semente_algodao",
			"semente_morango",
			"semente_grao_cafe",
			"semente_folha_cha",
			"semente_arroz",
			"cogumelo",
			"tecido",
			"tecido_fino",
			"moeda_antiga",
			"reliquia_antiga"
		]
	},
	"blacksmith": {
		"name": "Ferreiro",
		"buy": [
			"carvao",
			"minerio_cobre",
			"minerio_ferro",
			"machado_cobre",
			"enxada_cobre",
			"picareta_cobre",
			"foice_cobre",
			"regador_cobre",
			"espada_cobre"
		],
		"sell": [
			"minerio_cobre",
			"barra_cobre",
			"minerio_ferro",
			"barra_ferro",
			"minerio_ouro",
			"barra_ouro",
			"minerio_mithril",
			"barra_mithril",
			"minerio_diamante",
			"barra_diamante",
			"safira",
			"rubi",
			"cristal",
			"esmeralda",
			"opala",
			"carvao"
		]
	},
	"fishing": {
		"name": "Loja de pesca",
		"buy": [
			"perola",
			"vara_pesca_basica",
			"isca_simples",
			"isca_premium",
			"boia_precisao",
			"anzol_firme",
			"atrativo_tesouros",
			"catalogo_pesca"
		],
		"sell": [
			"peixe",
			"peixe_carpa",
			"peixe_tilapia",
			"peixe_lambari",
			"peixe_truta",
			"peixe_perca",
			"peixe_salmao",
			"peixe_pacu",
			"peixe_bagre",
			"peixe_dourado",
			"peixe_enguia",
			"peixe_koi",
			"peixe_esturjao",
			"peixe_cristal",
			"peixe_carpa_lunar",
			"peixe_solar",
			"perola"
		]
	},
	"animals": {
		"name": "Loja de animais",
		"buy": [
			"la",
			"trigo",
			"ovo",
			"leite"
		],
		"sell": [
			"leite",
			"mel",
			"pena",
			"ovo",
			"carne",
			"carne_de_galinha",
			"maionese",
			"queijo"
		]
	},
	"carpenter": {
		"name": "Carpintaria",
		"buy": [
			"madeira_lei",
			"madeira",
			"tabua_madeira",
			"pedra",
			"corda",
			"bau_madeira",
			"cerca_madeira",
			"portao_madeira",
			"mesa_madeira",
			"cadeira_madeira",
			"cama_solteiro",
			"caixa_vendas"
		],
		"sell": [
			"madeira",
			"tabua_madeira",
			"graveto",
			"pedra",
			"fibra",
			"corda",
			"madeira_lei"
		]
	},
	"tavern": {
		"name": "Taverna",
		"buy": [
			"espaguete",
			"torta_maca",
			"torta_morango",
			"cafe",
			"cerveja",
			"vinho",
			"cha",
			"chocolate",
			"costela_assada",
			"lasanha",
			"risoto_cogumelos",
			"pao",
			"ovo_frito",
			"batata_assada",
			"salada_simples",
			"sopa_legumes",
			"suco_maca"
		],
		"sell": [
			"pao",
			"ovo_frito",
			"omelete",
			"batata_assada",
			"milho_cozido",
			"carne_assada",
			"frango_assado",
			"peixe_grelhado",
			"salada_simples",
			"salada_completa",
			"sopa_legumes",
			"sopa_abobora",
			"ensopado_carne",
			"sopa_peixe",
			"sanduiche",
			"salada_frutas",
			"feijao_temperado",
			"berinjela_assada",
			"suco_maca",
			"suco_laranja",
			"suco_manga",
			"suco_carambola",
			"suco_pera",
			"agua_coco",
			"vitamina_banana",
			"bolo_simples",
			"maca_caramelizada",
			"leite_mel",
			"maionese",
			"queijo",
			"geleia_maca",
			"geleia_laranja",
			"geleia_pera",
			"geleia_banana",
			"geleia_carambola",
			"geleia_manga",
			"geleia_coco",
			"espaguete",
			"torta_maca",
			"torta_morango",
			"cafe",
			"cha",
			"costela_assada",
			"lasanha",
			"risoto_cogumelos",
			"cerveja",
			"vinho",
			"chocolate"
		]
	}
}
