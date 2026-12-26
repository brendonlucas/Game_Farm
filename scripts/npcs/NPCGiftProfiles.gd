extends RefCounted
## Preferências das fichas V2.0; categorias propostas, IDs concretos.
const PROFILES := {
	"cece": {
		"items": {
			"minerio_diamante": "neutral",
			"barra_diamante": "neutral",
			"flores_campo": "like",
			"bolo_simples": "like",
			"maca_caramelizada": "like",
			"leite_mel": "like",
			"chocolate": "like",
			"torta_maca": "like",
			"torta_morango": "like",
			"geleia_maca": "like",
			"geleia_laranja": "like",
			"geleia_pera": "like",
			"geleia_banana": "like",
			"geleia_carambola": "like",
			"geleia_manga": "like",
			"geleia_coco": "like",
			"lirio_branco": "love",
			"espaguete": "love",
			"uvas": "neutral"
		},
		"categories": {
			"Minério": "hate",
			"Barra": "hate"
		},
		"replies": {
			"love": "Nossa... é lindo! Você lembrou do que eu gosto.",
			"like": "Ah, que carinho! Muito obrigada.",
			"neutral": "Obrigada por lembrar de mim.",
			"dislike": "Ah... obrigada, mas não é muito o meu jeito.",
			"hate": "Desculpa... eu não gosto nada disso."
		},
		"romantic": {
			"dating": "Amor, você lembrou de mim! Vem cá, quero te abraçar.",
			"engaged": "Você sempre me surpreende, amor. Que sorte a minha.",
			"married": "Obrigada, meu amor. Adoro esses pequenos carinhos."
		},
		"birthday": {
			"positive": "Você lembrou do meu aniversário! Que alegria.",
			"negative": "Você lembrou da data, mas esse presente não combina muito comigo."
		}
	},
	"julia": {
		"items": {
			"lirio_branco": "neutral",
			"flores_campo": "neutral",
			"leite": "neutral",
			"ovo": "neutral",
			"livro": "like",
			"livro_historia": "like",
			"livro_arquitetura": "like",
			"moeda_antiga": "like",
			"reliquia_antiga": "like",
			"minerio_mithril": "like",
			"minerio_ouro": "like",
			"peixe": "dislike",
			"peixe_carpa": "dislike",
			"peixe_tilapia": "dislike",
			"peixe_lambari": "dislike",
			"peixe_truta": "dislike",
			"peixe_perca": "dislike",
			"peixe_salmao": "dislike",
			"peixe_pacu": "dislike",
			"peixe_bagre": "dislike",
			"peixe_dourado": "dislike",
			"peixe_enguia": "dislike",
			"peixe_koi": "dislike",
			"peixe_esturjao": "dislike",
			"peixe_cristal": "dislike",
			"peixe_carpa_lunar": "dislike",
			"peixe_solar": "dislike",
			"madeira": "dislike",
			"tabua_madeira": "dislike",
			"pedra": "dislike",
			"bolo_simples": "love",
			"cerveja": "love",
			"minerio_diamante": "love"
		},
		"categories": {
			"Joia": "love",
			"Alimento": "like"
		},
		"replies": {
			"love": "Ahá! Você descobriu meu ponto fraco. Adorei!",
			"like": "Boa escolha! Vou aproveitar bastante.",
			"neutral": "Valeu! Foi gentil da sua parte.",
			"dislike": "Hm... não é exatamente uma descoberta empolgante.",
			"hate": "Nem com uma boa teoria consigo gostar disso."
		},
		"romantic": {
			"dating": "Amor, tenho uma conclusão: você me conhece bem demais. Vem cá.",
			"engaged": "Meu futuro cônjuge acertou em cheio!",
			"married": "Amor, obrigada! Você ainda consegue me surpreender."
		},
		"birthday": {
			"positive": "Você anotou a data? Adorei!",
			"negative": "Você lembrou da data, mas esse presente não combina muito comigo."
		}
	},
	"luna": {
		"items": {
			"lirio_branco": "neutral",
			"flores_campo": "neutral",
			"leite": "neutral",
			"ovo": "neutral",
			"peixe": "neutral",
			"peixe_carpa": "neutral",
			"peixe_tilapia": "neutral",
			"peixe_lambari": "neutral",
			"peixe_truta": "neutral",
			"peixe_perca": "neutral",
			"peixe_salmao": "neutral",
			"peixe_pacu": "neutral",
			"peixe_bagre": "neutral",
			"peixe_dourado": "neutral",
			"peixe_enguia": "neutral",
			"peixe_koi": "neutral",
			"peixe_esturjao": "neutral",
			"peixe_cristal": "neutral",
			"peixe_carpa_lunar": "neutral",
			"peixe_solar": "neutral",
			"carvao": "like",
			"cafe": "like",
			"pimenta": "like",
			"feijao_temperado": "like",
			"carne": "dislike",
			"carne_de_galinha": "dislike",
			"bolo_simples": "dislike",
			"maca_caramelizada": "dislike",
			"leite_mel": "dislike",
			"chocolate": "dislike",
			"torta_maca": "dislike",
			"torta_morango": "dislike",
			"geleia_maca": "dislike",
			"geleia_laranja": "dislike",
			"geleia_pera": "dislike",
			"geleia_banana": "dislike",
			"geleia_carambola": "dislike",
			"geleia_manga": "dislike",
			"geleia_coco": "dislike",
			"opala": "love",
			"minerio_mithril": "love",
			"barra_mithril": "love",
			"carne_assada": "love",
			"uvas": "neutral",
			"isca_premium": "neutral"
		},
		"categories": {
			"Minério": "like",
			"Barra": "like",
			"Joia": "like",
			"Semente": "dislike"
		},
		"replies": {
			"love": "Aí sim! Isso é um presente de respeito!",
			"like": "Boa! Gostei mesmo.",
			"neutral": "Valeu por lembrar de mim.",
			"dislike": "Ah, não é muito a minha praia, mas valeu.",
			"hate": "Ei, isso não! Prefiro que não traga de novo."
		},
		"romantic": {
			"dating": "Amor, você acertou em cheio! Vem ganhar um beijo.",
			"engaged": "Assim você me deixa ainda mais ansiosa pelo casamento!",
			"married": "Adorei, amor! Depois vou te dar um abraço daqueles."
		},
		"birthday": {
			"positive": "Presente de aniversário? Aí sim!",
			"negative": "Você lembrou da data, mas esse presente não combina muito comigo."
		}
	},
	"astrid": {
		"items": {
			"lirio_branco": "neutral",
			"flores_campo": "neutral",
			"leite": "neutral",
			"ovo": "neutral",
			"tecido": "like",
			"tecido_fino": "like",
			"la": "like",
			"chocolate": "like",
			"cafe": "like",
			"livro": "like",
			"livro_historia": "like",
			"livro_arquitetura": "like",
			"peixe": "dislike",
			"peixe_carpa": "dislike",
			"peixe_tilapia": "dislike",
			"peixe_lambari": "dislike",
			"peixe_truta": "dislike",
			"peixe_perca": "dislike",
			"peixe_salmao": "dislike",
			"peixe_pacu": "dislike",
			"peixe_bagre": "dislike",
			"peixe_dourado": "dislike",
			"peixe_enguia": "dislike",
			"peixe_koi": "dislike",
			"peixe_esturjao": "dislike",
			"peixe_cristal": "dislike",
			"peixe_carpa_lunar": "dislike",
			"peixe_solar": "dislike",
			"carvao": "dislike",
			"rubi": "love",
			"torta_maca": "love",
			"partitura": "love",
			"instrumento_musical": "love",
			"uvas": "neutral"
		},
		"categories": {
			"Joia": "like",
			"Minério": "dislike",
			"Barra": "dislike"
		},
		"replies": {
			"love": "Ah... que presente bonito. Você prestou atenção.",
			"like": "Gostei muito. Obrigada, de verdade.",
			"neutral": "Obrigada por ter pensado em mim.",
			"dislike": "Não é algo que eu usaria muito, mas obrigada.",
			"hate": "Prefiro que não me dê isso de novo."
		},
		"romantic": {
			"dating": "Amor... você me conhece tão bem. Posso te abraçar?",
			"engaged": "Que bonito você lembrar dessas coisas. Te amo.",
			"married": "Obrigada, amor. É tão bom dividir a vida com você."
		},
		"birthday": {
			"positive": "Que bom que lembrou de hoje.",
			"negative": "Você lembrou da data, mas esse presente não combina muito comigo."
		}
	},
	"eduardo": {
		"items": {
			"lirio_branco": "neutral",
			"flores_campo": "neutral",
			"leite": "neutral",
			"ovo": "neutral",
			"peixe": "like",
			"peixe_carpa": "like",
			"peixe_tilapia": "like",
			"peixe_lambari": "like",
			"peixe_truta": "like",
			"peixe_perca": "like",
			"peixe_salmao": "like",
			"peixe_pacu": "like",
			"peixe_bagre": "like",
			"peixe_dourado": "like",
			"peixe_enguia": "like",
			"peixe_koi": "like",
			"peixe_esturjao": "like",
			"peixe_cristal": "like",
			"peixe_carpa_lunar": "like",
			"peixe_solar": "like",
			"carvao": "like",
			"cerveja": "like",
			"cafe": "like",
			"bolo_simples": "dislike",
			"maca_caramelizada": "dislike",
			"leite_mel": "dislike",
			"chocolate": "dislike",
			"torta_maca": "dislike",
			"torta_morango": "dislike",
			"geleia_maca": "dislike",
			"geleia_laranja": "dislike",
			"geleia_pera": "dislike",
			"geleia_banana": "dislike",
			"geleia_carambola": "dislike",
			"geleia_manga": "dislike",
			"geleia_coco": "dislike",
			"minerio_mithril": "love",
			"barra_mithril": "love",
			"minerio_diamante": "love",
			"barra_diamante": "love",
			"carne_assada": "love",
			"uvas": "neutral"
		},
		"categories": {
			"Minério": "like",
			"Barra": "like",
			"Semente": "dislike"
		},
		"replies": {
			"love": "Ora, ora. Boa escolha. Obrigado!",
			"like": "Isso me será útil. Obrigado.",
			"neutral": "Agradeço a lembrança.",
			"dislike": "Não é muito do meu gosto, não.",
			"hate": "Isso não tem utilidade pra mim."
		},
		"birthday": {
			"positive": "Lembrou da data, hein?",
			"negative": "Você lembrou da data, mas esse presente não combina muito comigo."
		}
	},
	"patricia": {
		"items": {
			"ovo": "neutral",
			"peixe": "neutral",
			"peixe_carpa": "neutral",
			"peixe_tilapia": "neutral",
			"peixe_lambari": "neutral",
			"peixe_truta": "neutral",
			"peixe_perca": "neutral",
			"peixe_salmao": "neutral",
			"peixe_pacu": "neutral",
			"peixe_bagre": "neutral",
			"peixe_dourado": "neutral",
			"peixe_enguia": "neutral",
			"peixe_koi": "neutral",
			"peixe_esturjao": "neutral",
			"peixe_cristal": "neutral",
			"peixe_carpa_lunar": "neutral",
			"peixe_solar": "neutral",
			"la": "like",
			"algodao": "like",
			"leite": "like",
			"cha": "like",
			"tecido": "like",
			"corda": "like",
			"tabua_madeira": "like",
			"uvas": "like",
			"carvao": "dislike",
			"pedra": "dislike",
			"perola": "love",
			"sopa_legumes": "love",
			"tecido_fino": "love",
			"lirio_branco": "love",
			"flores_campo": "love"
		},
		"categories": {
			"Fruta": "like",
			"Cultivo": "like",
			"Minério": "dislike"
		},
		"replies": {
			"love": "Que delicadeza! Você me deixou tão contente.",
			"like": "Ah, que mimo! Muito obrigada.",
			"neutral": "Obrigada, meu bem, pela lembrança.",
			"dislike": "Obrigada pela intenção, mas não vou aproveitar muito.",
			"hate": "Ah, meu bem, isso não dá pra aproveitar."
		},
		"birthday": {
			"positive": "Que carinho lembrar do meu dia!",
			"negative": "Você lembrou da data, mas esse presente não combina muito comigo."
		}
	},
	"luiz": {
		"items": {
			"lirio_branco": "neutral",
			"flores_campo": "neutral",
			"queijo": "like",
			"mel": "like",
			"cha": "like",
			"uvas": "like",
			"peixe": "dislike",
			"peixe_carpa": "dislike",
			"peixe_tilapia": "dislike",
			"peixe_lambari": "dislike",
			"peixe_truta": "dislike",
			"peixe_perca": "dislike",
			"peixe_salmao": "dislike",
			"peixe_pacu": "dislike",
			"peixe_bagre": "dislike",
			"peixe_dourado": "dislike",
			"peixe_enguia": "dislike",
			"peixe_koi": "dislike",
			"peixe_esturjao": "dislike",
			"peixe_cristal": "dislike",
			"peixe_carpa_lunar": "dislike",
			"peixe_solar": "dislike",
			"carvao": "dislike",
			"pedra": "dislike",
			"cafe": "love",
			"peixe_grelhado": "love",
			"moeda_antiga": "love",
			"cerveja": "love"
		},
		"categories": {
			"Fruta": "like",
			"Cultivo": "like",
			"Alimento": "like"
		},
		"replies": {
			"love": "Rapaz, você acertou! Até a Elizabeth vai querer saber de onde veio.",
			"like": "Muito bom! Obrigado pela gentileza.",
			"neutral": "Obrigado! Foi bom lembrar de mim.",
			"dislike": "Olha, não é bem o que eu costumo usar.",
			"hate": "Isso não, por favor. Nem dá pra aproveitar."
		},
		"birthday": {
			"positive": "Mais um ano, hein? Obrigado por lembrar!",
			"negative": "Você lembrou da data, mas esse presente não combina muito comigo."
		}
	},
	"elizabeth": {
		"items": {
			"tecido": "neutral",
			"tecido_fino": "neutral",
			"madeira": "neutral",
			"lirio_branco": "like",
			"leite": "like",
			"ovo": "like",
			"la": "like",
			"cha": "like",
			"uvas": "like",
			"peixe": "dislike",
			"peixe_carpa": "dislike",
			"peixe_tilapia": "dislike",
			"peixe_lambari": "dislike",
			"peixe_truta": "dislike",
			"peixe_perca": "dislike",
			"peixe_salmao": "dislike",
			"peixe_pacu": "dislike",
			"peixe_bagre": "dislike",
			"peixe_dourado": "dislike",
			"peixe_enguia": "dislike",
			"peixe_koi": "dislike",
			"peixe_esturjao": "dislike",
			"peixe_cristal": "dislike",
			"peixe_carpa_lunar": "dislike",
			"peixe_solar": "dislike",
			"carvao": "dislike",
			"pedra": "dislike",
			"mel": "love",
			"torta_morango": "love",
			"queijo": "love",
			"flores_campo": "love"
		},
		"categories": {
			"Fruta": "like",
			"Cultivo": "like",
			"Alimento": "like",
			"Minério": "dislike"
		},
		"replies": {
			"love": "Que maravilha! Você acertou no meu gosto.",
			"like": "Que carinho da sua parte. Obrigada!",
			"neutral": "Obrigada por lembrar de mim.",
			"dislike": "Ah, não é algo de que eu goste muito.",
			"hate": "Não me traga isso de novo, por favor."
		},
		"birthday": {
			"positive": "Que alegria receber uma visita no meu aniversário!",
			"negative": "Você lembrou da data, mas esse presente não combina muito comigo."
		}
	},
	"matilda": {
		"items": {
			"lirio_branco": "neutral",
			"flores_campo": "neutral",
			"tecido": "neutral",
			"tecido_fino": "neutral",
			"leite": "neutral",
			"ovo": "neutral",
			"cerveja": "like",
			"cafe": "like",
			"chocolate": "like",
			"uvas": "like",
			"peixe": "dislike",
			"peixe_carpa": "dislike",
			"peixe_tilapia": "dislike",
			"peixe_lambari": "dislike",
			"peixe_truta": "dislike",
			"peixe_perca": "dislike",
			"peixe_salmao": "dislike",
			"peixe_pacu": "dislike",
			"peixe_bagre": "dislike",
			"peixe_dourado": "dislike",
			"peixe_enguia": "dislike",
			"peixe_koi": "dislike",
			"peixe_esturjao": "dislike",
			"peixe_cristal": "dislike",
			"peixe_carpa_lunar": "dislike",
			"peixe_solar": "dislike",
			"pedra": "dislike",
			"madeira": "dislike",
			"carvao": "dislike",
			"safira": "love",
			"vinho": "love",
			"risoto_cogumelos": "love",
			"perfume": "love"
		},
		"categories": {
			"Joia": "like",
			"Alimento": "like",
			"Minério": "dislike"
		},
		"replies": {
			"love": "Ora, você tem muito bom gosto! Adorei.",
			"like": "Olha só! Gostei desse mimo.",
			"neutral": "Obrigada, querido. Foi gentil.",
			"dislike": "Vai precisar conhecer melhor meus gostos, hein?",
			"hate": "Nem me faça guardar isso no bar."
		},
		"birthday": {
			"positive": "Então você se lembrou do meu dia!",
			"negative": "Você lembrou da data, mas esse presente não combina muito comigo."
		}
	},
	"antonio": {
		"items": {
			"lirio_branco": "neutral",
			"flores_campo": "neutral",
			"leite": "neutral",
			"ovo": "neutral",
			"cafe": "like",
			"cha": "like",
			"moeda_antiga": "like",
			"queijo": "like",
			"peixe": "dislike",
			"peixe_carpa": "dislike",
			"peixe_tilapia": "dislike",
			"peixe_lambari": "dislike",
			"peixe_truta": "dislike",
			"peixe_perca": "dislike",
			"peixe_salmao": "dislike",
			"peixe_pacu": "dislike",
			"peixe_bagre": "dislike",
			"peixe_dourado": "dislike",
			"peixe_enguia": "dislike",
			"peixe_koi": "dislike",
			"peixe_esturjao": "dislike",
			"peixe_cristal": "dislike",
			"peixe_carpa_lunar": "dislike",
			"peixe_solar": "dislike",
			"carvao": "dislike",
			"madeira": "dislike",
			"reliquia_antiga": "love",
			"vinho": "love",
			"ensopado_carne": "love",
			"livro_historia": "love",
			"uvas": "neutral"
		},
		"categories": {
			"Joia": "like",
			"Alimento": "like",
			"Minério": "dislike"
		},
		"replies": {
			"love": "Que escolha criteriosa. Agradeço sinceramente.",
			"like": "Muito atencioso da sua parte. Obrigado.",
			"neutral": "Agradeço a gentileza.",
			"dislike": "Recebo a intenção, mas não é de minha preferência.",
			"hate": "Creio que seria melhor não repetir esse presente."
		},
		"birthday": {
			"positive": "Agradeço por lembrar desta data.",
			"negative": "Você lembrou da data, mas esse presente não combina muito comigo."
		}
	},
	"rodrigo": {
		"items": {
			"lirio_branco": "neutral",
			"flores_campo": "neutral",
			"isca_simples": "like",
			"isca_premium": "love",
			"boia_precisao": "like",
			"anzol_firme": "like",
			"atrativo_tesouros": "like",
			"catalogo_pesca": "like",
			"cafe": "like",
			"uvas": "like",
			"carvao": "dislike",
			"pedra": "dislike",
			"cerveja": "love",
			"peixe_grelhado": "love",
			"peixe_bagre": "love",
			"peixe_dourado": "love",
			"peixe_enguia": "love",
			"peixe_koi": "love",
			"peixe_esturjao": "love",
			"peixe_cristal": "love",
			"peixe_carpa_lunar": "love",
			"peixe_solar": "love"
		},
		"categories": {
			"Fruta": "like",
			"Alimento": "like",
			"Semente": "dislike"
		},
		"replies": {
			"love": "Aí sim! Você sabe agradar um pescador!",
			"like": "Boa! Vou aproveitar isso.",
			"neutral": "Valeu, de verdade.",
			"dislike": "Ih, isso não faz muito meu estilo.",
			"hate": "Poxa, não me traz isso de novo, beleza?"
		},
		"birthday": {
			"positive": "Opa, presente de aniversário!",
			"negative": "Você lembrou da data, mas esse presente não combina muito comigo."
		}
	},
	"matheus": {
		"items": {
			"lirio_branco": "neutral",
			"flores_campo": "neutral",
			"madeira": "like",
			"tabua_madeira": "like",
			"cafe": "like",
			"bolo_simples": "dislike",
			"maca_caramelizada": "dislike",
			"leite_mel": "dislike",
			"chocolate": "dislike",
			"torta_maca": "dislike",
			"torta_morango": "dislike",
			"geleia_maca": "dislike",
			"geleia_laranja": "dislike",
			"geleia_pera": "dislike",
			"geleia_banana": "dislike",
			"geleia_carambola": "dislike",
			"geleia_manga": "dislike",
			"geleia_coco": "dislike",
			"madeira_lei": "love",
			"costela_assada": "love",
			"cerveja": "love",
			"uvas": "neutral"
		},
		"categories": {
			"Barra": "like",
			"Alimento": "like",
			"Semente": "dislike"
		},
		"replies": {
			"love": "Nossa, isso é bom demais! Valeu mesmo!",
			"like": "Excelente! Vou aproveitar bastante.",
			"neutral": "Valeu pela lembrança.",
			"dislike": "Não é muito meu gosto, mas tudo bem.",
			"hate": "Ixi, isso não serve pra mim."
		},
		"birthday": {
			"positive": "Que surpresa boa no meu aniversário!",
			"negative": "Você lembrou da data, mas esse presente não combina muito comigo."
		}
	},
	"liza": {
		"items": {
			"leite": "neutral",
			"ovo": "neutral",
			"lirio_branco": "like",
			"flores_campo": "like",
			"tecido": "like",
			"tecido_fino": "like",
			"tabua_madeira": "like",
			"cha": "like",
			"bolo_simples": "like",
			"maca_caramelizada": "like",
			"leite_mel": "like",
			"chocolate": "like",
			"torta_maca": "like",
			"torta_morango": "like",
			"geleia_maca": "like",
			"geleia_laranja": "like",
			"geleia_pera": "like",
			"geleia_banana": "like",
			"geleia_carambola": "like",
			"geleia_manga": "like",
			"geleia_coco": "like",
			"peixe": "dislike",
			"peixe_carpa": "dislike",
			"peixe_tilapia": "dislike",
			"peixe_lambari": "dislike",
			"peixe_truta": "dislike",
			"peixe_perca": "dislike",
			"peixe_salmao": "dislike",
			"peixe_pacu": "dislike",
			"peixe_bagre": "dislike",
			"peixe_dourado": "dislike",
			"peixe_enguia": "dislike",
			"peixe_koi": "dislike",
			"peixe_esturjao": "dislike",
			"peixe_cristal": "dislike",
			"peixe_carpa_lunar": "dislike",
			"peixe_solar": "dislike",
			"carvao": "dislike",
			"pedra": "dislike",
			"esmeralda": "love",
			"lasanha": "love",
			"livro_arquitetura": "love",
			"uvas": "neutral"
		},
		"categories": {
			"Joia": "like",
			"Minério": "dislike"
		},
		"replies": {
			"love": "Que escolha perfeita! Muito obrigada.",
			"like": "Gostei bastante. Foi bem pensado.",
			"neutral": "Obrigada pela gentileza.",
			"dislike": "A intenção foi boa, mas não é meu gosto.",
			"hate": "Prefiro que não me dê algo assim novamente."
		},
		"birthday": {
			"positive": "Que atencioso lembrar da data.",
			"negative": "Você lembrou da data, mas esse presente não combina muito comigo."
		}
	}
}
