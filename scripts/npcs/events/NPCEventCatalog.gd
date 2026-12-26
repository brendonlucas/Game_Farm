extends RefCounted
## V2.8.2B: quatro eventos oficiais da Cece (2, 4, 6 e 8 corações).
## Conteúdo de amizade; não altera romance, campanha principal ou rotina.
## Os eventos legados do NPCDatabase continuam preservados.
const EVENTS_BY_NPC := {
	"cece": [
		{
			"id": "cece_flowers_store_2",
			"title": "Flores na loja",
			"hearts": 2,
			"trigger": "dialogue",
			"maps": ["general_store"],
			"cinematic": true,
			"auto_on_map_enter": true,
			"intro_steps": [
				{"type": "player_walk", "point": "general_store_customer"},
				{"type": "npc_approach", "distance": 36.0},
				{"type": "face_pair"},
				{"type": "camera_focus", "zoom": 1.12, "duration": 0.6},
				{"type": "wait", "seconds": 0.35}
			],
			"outro_steps": [
				{"type": "npc_return"},
				{"type": "camera_reset", "duration": 0.45}
			],
			"start_minute": 540,
			"end_minute": 1080,
			"expressions": ["shy", "shy", "serious"],
			"lines": [
				"Às vezes, quando a loja fica tranquila, eu separo as flores e tento imaginar como ficariam em um lugar só delas.",
				"Eu gosto muito de cuidar delas. Talvez pareça um sonho bobo, mas eu gostaria de trabalhar com flores de verdade algum dia.",
				"Você acha que elas combinariam com a vila?"
			],
			"choices": [
				{
					"id": "encourage_beauty",
					"text": "Acho que a vila ficaria ainda mais bonita.",
					"delta": 25,
					"response_steps": [{"type": "face", "direction": "left"}, {"type": "wait", "seconds": 0.35}, {"type": "face_pair"}],
					"lines": [
						"Sério? Eu... fico muito feliz que você pense assim.",
						"Talvez eu pudesse começar com um pequeno jardim, sem precisar ter tudo pronto de uma vez."
					],
					"expressions": ["shy", "happy"]
				},
				{
					"id": "focus_work",
					"text": "É melhor se concentrar no trabalho que você já tem.",
					"delta": 5,
					"response_steps": [{"type": "face", "direction": "down"}, {"type": "wait", "seconds": 0.45}, {"type": "face_pair"}],
					"lines": [
						"Sim... você tem razão. Não quero parecer ingrata pelo emprego que o Luiz me deu.",
						"Mas ainda gosto de imaginar como seria. Talvez um dia eu encontre um jeito."
					],
					"expressions": ["serious", "shy"]
				}
			]
		},
		{
			"id": "cece_small_dream_4",
			"title": "Um pequeno sonho",
			"hearts": 4,
			"trigger": "dialogue",
			"requires": ["cece_flowers_store_2"],
			"maps": ["village", "general_store"],
			"cinematic": true,
			"auto_on_map_enter": true,
			"intro_steps": [
				{"type": "player_walk", "point": "general_store_customer", "map": "general_store"},
				{"type": "player_approach", "distance": 62.0, "map": "village"},
				{"type": "npc_approach", "distance": 36.0},
				{"type": "face_pair"},
				{"type": "camera_focus", "zoom": 1.12, "duration": 0.6},
				{"type": "wait", "seconds": 0.35}
			],
			"outro_steps": [
				{"type": "npc_return"},
				{"type": "camera_reset", "duration": 0.45}
			],
			"start_minute": 540,
			"end_minute": 1080,
			"expressions": ["happy", "shy", "serious", "shy"],
			"lines": [
				"Depois da nossa conversa, comecei a anotar algumas ideias.",
				"Não é uma floricultura ainda, claro... é só um caderno.",
				"Mas talvez eu pudesse começar pequeno: algumas flores, sementes e um espaço para cuidar delas.",
				"Tenho medo de tentar e descobrir que não sou capaz."
			],
			"choices": [
				{
					"id": "start_her_way",
					"text": "Você pode começar do seu jeito, sem precisar fazer tudo de uma vez.",
					"delta": 35,
					"response_steps": [{"type": "face", "direction": "left"}, {"type": "wait", "seconds": 0.35}, {"type": "face_pair"}],
					"lines": [
						"Do meu jeito... eu gostei disso.",
						"Obrigada por não fazer parecer que eu preciso ter todas as respostas agora."
					],
					"expressions": ["happy", "shy"]
				},
				{
					"id": "wait_for_certainty",
					"text": "Talvez seja melhor esperar até ter certeza.",
					"delta": 10,
					"response_steps": [{"type": "face", "direction": "down"}, {"type": "wait", "seconds": 0.45}, {"type": "face_pair"}],
					"lines": [
						"Talvez... eu realmente não saiba se estou pronta.",
						"Ainda assim, vou continuar escrevendo as ideias. Só para não deixar esse sonho desaparecer."
					],
					"expressions": ["serious", "shy"]
				}
			]
		},
		{
			"id": "cece_letters_home_6",
			"title": "Cartas de casa",
			"hearts": 6,
			"trigger": "dialogue",
			"requires": [
				"cece_small_dream_4"
			],
			"maps": [
				"cece_house"
			],
			"weekdays": [
				5,
				6
			],
			"points": [
				"cece_home",
				"cece_reading"
			],
			"weather": [
				"Ensolarado",
				"Chuva",
				"Neve"
			],
			"start_minute": 720,
			"end_minute": 839,
			"cinematic": true,
			"auto_on_map_enter": true,
			"intro_steps": [
				{
					"type": "player_approach",
					"distance": 62.0
				},
				{
					"type": "npc_approach",
					"distance": 40.0
				},
				{
					"type": "face_pair"
				},
				{
					"type": "camera_focus",
					"zoom": 1.1,
					"duration": 0.65
				},
				{
					"type": "wait",
					"seconds": 0.4
				}
			],
			"outro_steps": [
				{
					"type": "npc_return"
				},
				{
					"type": "camera_reset",
					"duration": 0.45
				}
			],
			"lines": [
				"Ah! É você. Desculpa, eu estava tão distraída que nem ouvi a porta.",
				"Pode chegar mais perto. Só estou tentando terminar uma carta.",
				"Você: Para alguém da sua família?",
				"Para a minha avó. Ela ainda mora na cidade. A gente escreve uma para a outra desde que eu vim para cá.",
				"Eu devia ter respondido antes. Ela sempre pergunta se estou me alimentando direito.",
				"E se a janela da cozinha fecha bem quando venta. Acho engraçado o tipo de coisa que ela lembra.",
				"Você: Você sente falta dela?",
				"Todos os dias. Só não gosto de dizer isso na carta.",
				"Ela já fez tanto por mim que não quero que fique preocupada agora.",
				"Eu começo escrevendo que tudo está bem... e quando percebo, já ocupei metade da página sem contar nada.",
				"Você: Talvez ela queira saber como você está de verdade.",
				"Eu sei. É que durante muito tempo era ela quem precisava me convencer de que tudo ia ficar bem.",
				"Eu tinha dez anos quando perdi meus pais. Foi um acidente de carro.",
				"Existia uma rotina antes daquele dia. Escola, almoço, minha mãe perguntando o que eu tinha feito na aula.",
				"Depois, a casa da minha avó virou a minha casa também.",
				"No começo eu guardava minhas coisas na mala. Achava estranho ocupar o armário de outra pessoa.",
				"Ela nunca me pediu para esquecer nada. Nem para parar de falar dos meus pais.",
				"Só foi colocando mais um prato na mesa, deixando espaço para minhas coisas...",
				"Até que um dia eu percebi que não precisava mais pedir licença para abrir a geladeira.",
				"Você: Ela parece ter cuidado muito bem de você.",
				"Cuidou. E eu dava trabalho. Tinha uma fase em que queria plantar sementes em qualquer pote que encontrava.",
				"Até numa xícara que ela gostava. A terra vazava pelo pires quando eu regava demais.",
				"Ela reclamava, mas depois aparecia com um pratinho velho para pôr por baixo.",
				"Foi assim que comecei a gostar de ter alguma coisa esperando que eu cuidasse dela.",
				"Quando fiquei mais velha, eu ainda sentia que estava ocupando um lugar emprestado na minha própria vida.",
				"Você: Foi por isso que veio para a vila?",
				"Em parte. Eu queria descobrir o que conseguiria fazer por mim mesma.",
				"A cidade não era ruim. Só era difícil imaginar um futuro sem fazer sempre as mesmas coisas.",
				"Quando contei que pensava em vir para cá, minha avó ficou preocupada. Eu também estava morrendo de medo.",
				"Mesmo assim, ela me ajudou a arrumar a mala. Dobrou minhas roupas como quando eu era pequena.",
				"No primeiro dia aqui, o silêncio da casa me assustou. Eu tinha escolhido morar sozinha, mas não sabia como seria.",
				"Você: E como foram esses primeiros dias?",
				"Eu quase voltei. Não tinha coragem nem de perguntar na loja se precisavam de ajuda.",
				"O Luiz conversou comigo como se aquilo fosse a coisa mais normal do mundo.",
				"Ele me deu trabalho. Depois, Júlia e Luna começaram a me chamar para sair.",
				"A Elizabeth me convidou para comer com a família. Eu levei flores, porque não sabia o que mais poderia oferecer.",
				"Ainda fico sem graça quando alguém me convida. Fico pensando se a pessoa só está sendo educada.",
				"Você: Mas você também pode escolher convidar as pessoas.",
				"É verdade. Só que pedir companhia parece muito mais difícil do que aceitar um convite.",
				"Às vezes passo uma tarde inteira pensando em mandar uma mensagem ou procurar alguém. Acabo não fazendo nada.",
				"E quando ninguém aparece, eu fico triste, mesmo sabendo que ninguém tinha como adivinhar.",
				"Não é justo esperar que os outros entendam tudo o que eu não digo.",
				"Você acha que é estranho sentir falta de casa e, ao mesmo tempo, querer continuar aqui?"
			],
			"expressions": [
				"shy",
				"happy",
				"serious",
				"happy",
				"serious",
				"happy",
				"serious",
				"sad",
				"serious",
				"shy",
				"serious",
				"serious",
				"sad",
				"sad",
				"serious",
				"sad",
				"serious",
				"happy",
				"happy",
				"serious",
				"happy",
				"happy",
				"shy",
				"serious",
				"sad",
				"serious",
				"serious",
				"shy",
				"serious",
				"happy",
				"sad",
				"serious",
				"shy",
				"happy",
				"serious",
				"happy",
				"shy",
				"serious",
				"serious",
				"sad",
				"shy",
				"serious",
				"shy"
			],
			"line_steps": {
				"5": [
					{
						"type": "face",
						"direction": "left"
					},
					{
						"type": "wait",
						"seconds": 0.65
					},
					{
						"type": "face_pair"
					}
				],
				"12": [
					{
						"type": "face",
						"direction": "down"
					},
					{
						"type": "wait",
						"seconds": 1
					},
					{
						"type": "camera_focus",
						"zoom": 1.17,
						"duration": 0.65
					}
				],
				"23": [
					{
						"type": "face_pair"
					},
					{
						"type": "camera_focus",
						"zoom": 1.1,
						"duration": 0.65
					}
				],
				"30": [
					{
						"type": "face",
						"direction": "right"
					},
					{
						"type": "wait",
						"seconds": 0.65
					},
					{
						"type": "face_pair"
					}
				],
				"39": [
					{
						"type": "face",
						"direction": "down"
					},
					{
						"type": "wait",
						"seconds": 0.8
					},
					{
						"type": "face_pair"
					}
				]
			},
			"choices": [
				{
					"id": "validate_both",
					"text": "Você pode amar os dois lugares. Não precisa escolher.",
					"delta": 40,
					"response_steps": [
						{
							"type": "face",
							"direction": "down"
						},
						{
							"type": "wait",
							"seconds": 0.65
						},
						{
							"type": "face_pair"
						}
					],
					"lines": [
						"Gostei de ouvir isso. Eu sempre tento achar uma resposta certa para tudo.",
						"Talvez a saudade não signifique que eu escolhi o lugar errado.",
						"Você: E morar longe não diminui o carinho que sente pela sua avó.",
						"Eu devia dizer isso a ela, em vez de esconder quando sinto falta.",
						"Acho que ela vai entender.",
						"Tem outra coisa que eu ainda não escrevi para ela.",
						"Você: O quê?",
						"Que eu comecei a desenhar uma floricultura. Não é nada bonito. As janelas ficaram tortas.",
						"Eu queria que tivesse uma bancada grande, para quem entrasse poder escolher as próprias flores.",
						"E uma plaquinha dizendo o nome de cada uma. Às vezes as pessoas não sabem nem o que estão levando para casa.",
						"A vovó iria corrigir minhas contas antes mesmo de eu terminar a primeira página.",
						"Você: Parece que ela torce bastante por você.",
						"Mais do que eu mesma, às vezes.",
						"Eu ainda tenho muito que aprender. Sobre dinheiro, sobre plantas, sobre pedir ajuda...",
						"Mas hoje acho que consigo escrever uma coisa diferente naquela carta.",
						"Você: Qual?",
						"Que estou construindo uma vida aqui. Não só passando o tempo.",
						"E que tenho alguém com quem conversar sem precisar ensaiar tudo antes.",
						"Obrigada pela visita. De verdade. Foi bom contar isso para alguém."
					],
					"expressions": [
						"happy",
						"serious",
						"serious",
						"shy",
						"happy",
						"shy",
						"serious",
						"happy",
						"shy",
						"serious",
						"happy",
						"serious",
						"happy",
						"serious",
						"shy",
						"serious",
						"happy",
						"shy",
						"happy"
					],
					"line_steps": {
						"3": [
							{
								"type": "face",
								"direction": "left"
							},
							{
								"type": "wait",
								"seconds": 0.65
							},
							{
								"type": "face_pair"
							}
						],
						"11": [
							{
								"type": "camera_focus",
								"zoom": 1.15,
								"duration": 0.65
							},
							{
								"type": "wait",
								"seconds": 0.5
							}
						]
					}
				},
				{
					"id": "write_honestly",
					"text": "Que tal começar contando isso na próxima carta?",
					"delta": 25,
					"response_steps": [
						{
							"type": "face",
							"direction": "down"
						},
						{
							"type": "wait",
							"seconds": 0.65
						},
						{
							"type": "face_pair"
						}
					],
					"lines": [
						"Escrever que estou feliz aqui, mas sinto falta dela?",
						"Você: Sim. Sem precisar fingir que tudo está resolvido.",
						"Ela provavelmente vai me responder com quatro páginas de conselhos.",
						"E perguntar se estou usando casaco, mesmo no verão.",
						"Mas acho que seria bom deixar que ela conheça essa parte da minha vida também.",
						"Tem outra coisa que eu ainda não escrevi para ela.",
						"Você: O quê?",
						"Que eu comecei a desenhar uma floricultura. Não é nada bonito. As janelas ficaram tortas.",
						"Eu queria que tivesse uma bancada grande, para quem entrasse poder escolher as próprias flores.",
						"E uma plaquinha dizendo o nome de cada uma. Às vezes as pessoas não sabem nem o que estão levando para casa.",
						"A vovó iria corrigir minhas contas antes mesmo de eu terminar a primeira página.",
						"Você: Parece que ela torce bastante por você.",
						"Mais do que eu mesma, às vezes.",
						"Eu ainda tenho muito que aprender. Sobre dinheiro, sobre plantas, sobre pedir ajuda...",
						"Mas hoje acho que consigo escrever uma coisa diferente naquela carta.",
						"Você: Qual?",
						"Que estou construindo uma vida aqui. Não só passando o tempo.",
						"E que tenho alguém com quem conversar sem precisar ensaiar tudo antes.",
						"Obrigada pela visita. De verdade. Foi bom contar isso para alguém."
					],
					"expressions": [
						"serious",
						"serious",
						"shy",
						"happy",
						"serious",
						"shy",
						"serious",
						"happy",
						"shy",
						"serious",
						"happy",
						"serious",
						"happy",
						"serious",
						"shy",
						"serious",
						"happy",
						"shy",
						"happy"
					],
					"line_steps": {
						"5": [
							{
								"type": "face",
								"direction": "right"
							},
							{
								"type": "wait",
								"seconds": 0.65
							},
							{
								"type": "face_pair"
							}
						],
						"11": [
							{
								"type": "camera_focus",
								"zoom": 1.15,
								"duration": 0.65
							},
							{
								"type": "wait",
								"seconds": 0.5
							}
						]
					}
				}
			]
		},
		{
			"id": "cece_two_lilies_8",
			"title": "Os dois lírios",
			"hearts": 8,
			"trigger": "dialogue",
			"requires": [
				"cece_letters_home_6"
			],
			"maps": [
				"lake"
			],
			"weekdays": [
				4,
				5,
				6
			],
			"points": [
				"cece_flowers"
			],
			"weather": [
				"Ensolarado",
				"Chuva"
			],
			"start_minute": 840,
			"end_minute": 1139,
			"cinematic": true,
			"auto_on_map_enter": true,
			"auto_nearby": true,
			"intro_steps": [
				{
					"type": "player_approach",
					"distance": 62.0
				},
				{
					"type": "npc_approach",
					"distance": 40.0
				},
				{
					"type": "face_pair"
				},
				{
					"type": "camera_focus",
					"zoom": 1.1,
					"duration": 0.65
				},
				{
					"type": "wait",
					"seconds": 0.4
				}
			],
			"outro_steps": [
				{
					"type": "npc_return"
				},
				{
					"type": "camera_reset",
					"duration": 0.45
				}
			],
			"lines": [
				"Oi! Que bom que você veio.",
				"Eu estava prestando atenção nas flores e não percebi você chegando.",
				"Você: Você costuma vir aqui com frequência?",
				"Sempre que consigo. O lago fica tão diferente dependendo da luz.",
				"Nos primeiros meses eu vinha só para ficar longe do barulho. Até hoje gosto de ouvir a água.",
				"Quer ficar um pouco? Tem uma coisa que eu queria mostrar.",
				"Você: Claro.",
				"Olha esses dois lírios. Eu plantei os dois quando vim morar na vila.",
				"Não deixo que ninguém arranque. Sei que são apenas flores, mas tenho um carinho enorme por eles.",
				"Você se lembra do que eu contei na minha casa?",
				"Você: Sobre seus pais e a sua avó?",
				"Isso. Aqueles lírios são por causa deles. Um para cada um dos meus pais.",
				"Eu não consegui trazer muita coisa da cidade. E não queria que minhas lembranças ficassem guardadas só numa caixa.",
				"Então escolhi um lugar onde pudesse vir sem precisar estar triste.",
				"Você: Por que lírios brancos?",
				"Minha mãe adorava flores brancas. Ela sabia fazer um vaso simples parecer a coisa mais bonita da casa.",
				"Ela dizia que eu escolhia as flores pela cor e esquecia de olhar se estavam saudáveis.",
				"Eu jurava que uma flor vermelha sempre era melhor do que uma amarela.",
				"E ela me deixava escolher mesmo assim.",
				"Você: Você aprendeu a cuidar das plantas com ela?",
				"Aprendi a gostar delas com ela. Cuidar de verdade foi mais tarde, com a minha avó.",
				"Meu pai não entendia quase nada de plantas. Ele ficava inventando nomes para elas.",
				"Uma vez chamou uma flor de pirulito de jardim. Eu passei semanas dizendo que era o nome certo.",
				"Minha mãe ria até ficar com dor na barriga. É uma das minhas lembranças favoritas.",
				"Você: Que lembrança bonita.",
				"É... eu consigo ouvir a risada dela quando penso nisso.",
				"Quando perdi os dois, eu achava que lembrar das coisas boas ia doer para sempre.",
				"Durante muito tempo eu evitava até passar perto de uma floricultura.",
				"Parecia que gostar das mesmas coisas sem eles era uma espécie de traição.",
				"Você: E quando isso mudou?",
				"Aos poucos. Minha avó nunca me deu uma data para ficar bem.",
				"Ela só deixava espaço para mim no jardim, mesmo nos dias em que eu não queria sair.",
				"Quando uma muda cresceu, chamei ela para olhar. Foi a primeira vez em muito tempo que eu fiquei animada com alguma coisa.",
				"Eu queria poder chamar minha mãe também. Queria que ela soubesse.",
				"Mas a minha avó disse que eu podia guardar aquela alegria comigo.",
				"Hoje eu entendo um pouco melhor. É por isso que escolhi plantar aqui.",
				"Você: Então este lugar também guarda lembranças felizes.",
				"Sim. Não quero que seja apenas um lugar de despedida.",
				"Quando venho aqui, posso lembrar de quem eu era antes daquele acidente.",
				"E posso pensar em quem quero me tornar agora.",
				"Só que ainda tem uma coisa difícil.",
				"Você: Pode falar, se quiser.",
				"Quando alguém começa a fazer parte da minha vida, fico com medo de perder essa pessoa também.",
				"Às vezes interpreto uma visita que não aconteceu, uma resposta mais curta... como se significasse algo enorme.",
				"Eu sei que é um pensamento meu. E que as pessoas têm direito à vida delas.",
				"Por isso tento esconder. Mas esconder não resolve. Acabo me afastando quando queria era estar perto.",
				"Você: Já conversou sobre isso com suas amigas?",
				"Um pouquinho com a Júlia. Ela me ouviu. A Luna também me chama para sair quando percebe que estou quieta.",
				"Mesmo assim, fico com vergonha de incomodar.",
				"Tenho medo de pedir companhia e descobrir que a pessoa só estava sendo gentil.",
				"É estranho. Eu quero estar perto dos outros, mas às vezes dificulto as coisas.",
				"Com você é bem mais fácil conversar. Hoje eu consegui falar sem inventar uma desculpa para mudar de assunto.",
				"Você: Fico feliz por você confiar em mim.",
				"Você acha que eu consigo aprender a não ter tanto medo de ficar sozinha?"
			],
			"expressions": [
				"happy",
				"shy",
				"serious",
				"happy",
				"serious",
				"shy",
				"serious",
				"happy",
				"serious",
				"shy",
				"serious",
				"serious",
				"sad",
				"serious",
				"serious",
				"happy",
				"happy",
				"shy",
				"happy",
				"serious",
				"serious",
				"happy",
				"happy",
				"shy",
				"serious",
				"happy",
				"sad",
				"serious",
				"sad",
				"serious",
				"serious",
				"happy",
				"serious",
				"sad",
				"serious",
				"happy",
				"serious",
				"happy",
				"shy",
				"serious",
				"sad",
				"serious",
				"serious",
				"shy",
				"sad",
				"serious",
				"serious",
				"shy",
				"serious",
				"sad",
				"serious",
				"shy",
				"serious",
				"sad"
			],
			"line_steps": {
				"5": [
					{
						"type": "face",
						"direction": "left"
					},
					{
						"type": "wait",
						"seconds": 0.65
					},
					{
						"type": "face_pair"
					}
				],
				"11": [
					{
						"type": "face",
						"direction": "up"
					},
					{
						"type": "camera_focus",
						"zoom": 1.16,
						"duration": 0.65
					},
					{
						"type": "wait",
						"seconds": 1
					}
				],
				"18": [
					{
						"type": "face_pair"
					},
					{
						"type": "camera_focus",
						"zoom": 1.1,
						"duration": 0.65
					}
				],
				"27": [
					{
						"type": "face",
						"direction": "down"
					},
					{
						"type": "wait",
						"seconds": 1
					}
				],
				"35": [
					{
						"type": "face_pair"
					},
					{
						"type": "camera_focus",
						"zoom": 1.15,
						"duration": 0.65
					}
				],
				"41": [
					{
						"type": "face",
						"direction": "right"
					},
					{
						"type": "wait",
						"seconds": 0.65
					},
					{
						"type": "face_pair"
					}
				],
				"48": [
					{
						"type": "face",
						"direction": "down"
					},
					{
						"type": "wait",
						"seconds": 0.9
					},
					{
						"type": "face_pair"
					}
				]
			},
			"choices": [
				{
					"id": "trust_without_fear",
					"text": "Aos poucos. Você não precisa provar nada a ninguém.",
					"delta": 50,
					"response_steps": [
						{
							"type": "face",
							"direction": "down"
						},
						{
							"type": "wait",
							"seconds": 0.65
						},
						{
							"type": "face_pair"
						}
					],
					"lines": [
						"Aos poucos... eu precisava ouvir isso.",
						"Você: Você pode contar com as pessoas sem deixar de construir sua própria vida.",
						"Eu queria conseguir perguntar quando tenho dúvida, em vez de achar que já sei o que estão pensando.",
						"Talvez eu possa começar fazendo exatamente isso.",
						"E aceitar que uma pessoa pode gostar de mim mesmo quando está ocupada.",
						"Você: Você merece essas amizades e também merece seu próprio espaço.",
						"Obrigada. Isso me deixa um pouco mais tranquila.",
						"Tem dias em que venho aqui e não estou triste. Só quero contar alguma coisa boa.",
						"Quando consegui meu emprego, quando conheci as meninas, quando uma flor nova abriu no meu jardim...",
						"É um hábito meu. Não sei explicar, mas me faz bem.",
						"Você: Você não precisa explicar tudo.",
						"Eu queria que meus pais pudessem conhecer a pessoa que estou me tornando.",
						"Acho que meu pai faria alguma piada sobre a floricultura ter tempo para flores, mas não para parentes.",
						"E minha mãe perguntaria se eu ainda acredito naquelas histórias que ela me contava.",
						"Você: E acredita?",
						"Um pouco. Só que hoje entendo que um final feliz não chega pronto.",
						"Quero ter minha própria vida, abrir minha loja, talvez ter uma família quando estiver preparada.",
						"Quero poder escolher isso sem sentir que preciso correr atrás de um sonho antes que desapareça.",
						"Você: Parece um bom começo.",
						"Eu também quero aprender a dizer quando estou chateada. E a confiar sem achar que tudo vai acabar.",
						"Não é algo que eu consiga mudar só porque decidi. Mas quero tentar.",
						"Acho bonito pensar que ainda tenho tanto para descobrir.",
						"Você sabe, eu nunca tinha falado tanto sobre eles desde que cheguei aqui.",
						"Obrigada por me escutar. E por não tentar transformar a conversa numa coisa triste o tempo todo.",
						"Você: Gostei de conhecer mais um pouco de você.",
						"Então... pode vir me ver aqui outras vezes, se quiser.",
						"Não precisa ser uma ocasião especial. Às vezes eu só gosto de olhar a água.",
						"Vou ficar mais um pouquinho com as flores.",
						"Espero que você tenha um dia bonito também."
					],
					"expressions": [
						"shy",
						"serious",
						"serious",
						"happy",
						"shy",
						"serious",
						"happy",
						"serious",
						"happy",
						"shy",
						"serious",
						"serious",
						"happy",
						"happy",
						"serious",
						"shy",
						"serious",
						"happy",
						"serious",
						"shy",
						"serious",
						"happy",
						"shy",
						"happy",
						"serious",
						"shy",
						"happy",
						"serious",
						"happy"
					],
					"line_steps": {
						"4": [
							{
								"type": "face_pair"
							},
							{
								"type": "wait",
								"seconds": 0.6
							}
						],
						"10": [
							{
								"type": "face",
								"direction": "up"
							},
							{
								"type": "wait",
								"seconds": 0.7
							},
							{
								"type": "face_pair"
							}
						],
						"20": [
							{
								"type": "camera_focus",
								"zoom": 1.1,
								"duration": 0.65
							}
						]
					}
				},
				{
					"id": "keep_her_roots",
					"text": "Lembre de quem está ao seu lado, sem esquecer de cuidar de si.",
					"delta": 30,
					"response_steps": [
						{
							"type": "face",
							"direction": "down"
						},
						{
							"type": "wait",
							"seconds": 0.65
						},
						{
							"type": "face_pair"
						}
					],
					"lines": [
						"É verdade. Eu tenho minha avó, as meninas, pessoas que me acolheram aqui...",
						"Você: E também tem você mesma.",
						"Eu esqueço dessa parte. Fico tão preocupada se os outros estão bem que não percebo como estou me sentindo.",
						"Talvez eu possa fazer mais coisas porque gosto delas, não para receber a aprovação de alguém.",
						"Como cuidar de flores. Ou convidar uma amiga para tomar alguma coisa.",
						"Você: É um começo, e pode ser no seu ritmo.",
						"Gostei disso.",
						"Tem dias em que venho aqui e não estou triste. Só quero contar alguma coisa boa.",
						"Quando consegui meu emprego, quando conheci as meninas, quando uma flor nova abriu no meu jardim...",
						"É um hábito meu. Não sei explicar, mas me faz bem.",
						"Você: Você não precisa explicar tudo.",
						"Eu queria que meus pais pudessem conhecer a pessoa que estou me tornando.",
						"Acho que meu pai faria alguma piada sobre a floricultura ter tempo para flores, mas não para parentes.",
						"E minha mãe perguntaria se eu ainda acredito naquelas histórias que ela me contava.",
						"Você: E acredita?",
						"Um pouco. Só que hoje entendo que um final feliz não chega pronto.",
						"Quero ter minha própria vida, abrir minha loja, talvez ter uma família quando estiver preparada.",
						"Quero poder escolher isso sem sentir que preciso correr atrás de um sonho antes que desapareça.",
						"Você: Parece um bom começo.",
						"Eu também quero aprender a dizer quando estou chateada. E a confiar sem achar que tudo vai acabar.",
						"Não é algo que eu consiga mudar só porque decidi. Mas quero tentar.",
						"Acho bonito pensar que ainda tenho tanto para descobrir.",
						"Você sabe, eu nunca tinha falado tanto sobre eles desde que cheguei aqui.",
						"Obrigada por me escutar. E por não tentar transformar a conversa numa coisa triste o tempo todo.",
						"Você: Gostei de conhecer mais um pouco de você.",
						"Então... pode vir me ver aqui outras vezes, se quiser.",
						"Não precisa ser uma ocasião especial. Às vezes eu só gosto de olhar a água.",
						"Vou ficar mais um pouquinho com as flores.",
						"Espero que você tenha um dia bonito também."
					],
					"expressions": [
						"serious",
						"serious",
						"shy",
						"serious",
						"happy",
						"serious",
						"happy",
						"serious",
						"happy",
						"shy",
						"serious",
						"serious",
						"happy",
						"happy",
						"serious",
						"shy",
						"serious",
						"happy",
						"serious",
						"shy",
						"serious",
						"happy",
						"shy",
						"happy",
						"serious",
						"shy",
						"happy",
						"serious",
						"happy"
					],
					"line_steps": {
						"4": [
							{
								"type": "face_pair"
							},
							{
								"type": "wait",
								"seconds": 0.6
							}
						],
						"10": [
							{
								"type": "face",
								"direction": "up"
							},
							{
								"type": "wait",
								"seconds": 0.7
							},
							{
								"type": "face_pair"
							}
						],
						"20": [
							{
								"type": "camera_focus",
								"zoom": 1.1,
								"duration": 0.65
							}
						]
					}
				}
			]
		}
	]
}

static func events_for(npc_id: String, legacy: Array) -> Array:
	var result := legacy.duplicate(true)
	for event in EVENTS_BY_NPC.get(npc_id, []):
		result.append(event.duplicate(true))
	return result
