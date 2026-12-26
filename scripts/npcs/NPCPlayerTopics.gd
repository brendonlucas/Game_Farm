extends RefCounted
## V2.5.5: assuntos voluntários, independentes do banco cotidiano.
## Seleção pura e determinística; o histórico só é alterado pelo NPCManager ao concluir.
const SELECTOR = preload("res://scripts/npcs/NPCPlayerDialogueSelector.gd")
const ROMANCE = preload("res://scripts/npcs/NPCRomance.gd")
const LABELS := {"farm": "Fazenda", "hobby": "Passatempos", "work": "Ocupação", "gossip": "Fofocas", "family": "Família", "dreams": "Sonhos e planos", "personal": "Vida pessoal", "relationship": "Nós dois"}
const MIN_POINTS := {"farm": 0, "hobby": 0, "work": 0, "gossip": 0, "family": 500, "dreams": 1000, "personal": 1500, "relationship": 0}
const PROFILES := {
	"cece": {
		"farm": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Você plantou alguma flor na fazenda? Se sobrar um cantinho, acho que ficaria lindo.",
				"Quando passo perto de um canteiro novo, dá vontade de parar e olhar cada brotinho."
			]
		},
		"hobby": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Eu gosto de cuidar dos vasos de manhã, antes de sair. É tão quietinho nessa hora.",
				"Às vezes troco as flores de lugar só pra ver qual delas gosta mais do sol."
			]
		},
		"work": {
			"affinity": 1,
			"expression": "serious",
			"lines": [
				"O Luiz teve muita paciência comigo quando comecei na loja. Hoje já consigo atender bem melhor.",
				"Ainda fico um pouco sem jeito quando a loja enche, mas tô aprendendo a lidar com isso."
			]
		},
		"family": {
			"affinity": 1,
			"expression": "happy",
			"lines": [
				"Minha avó e eu trocamos cartas. Fico toda contente quando chega uma dela.",
				"Quando sinto falta dos meus pais, gosto de ir ao lago. É um lugar especial pra mim."
			]
		},
		"dreams": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Queria ter uma floricultura, sabe? Com um jardinzinho nos fundos e espaço pra quem quiser sentar.",
				"Ainda não sei como vou juntar dinheiro pra minha loja, mas vou tentar. Devagarinho."
			]
		},
		"personal": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Às vezes fico com medo de incomodar alguém e acabo guardando tudo. Com você é um pouco mais fácil falar.",
				"Obrigada por me ouvir sem pressa. Demoro um pouco pra falar de certas coisas."
			]
		},
		"gossip": {
			"affinity": -1,
			"expression": "serious",
			"lines": [
				"Ah... prefiro não falar de alguém que nem tá aqui pra explicar.",
				"Eu fico meio desconfortável com fofoca. Podemos falar de outra coisa?"
			]
		},
		"busy": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Desculpa, tô com umas coisas pra organizar na loja. A gente conversa com mais calma depois?"
			]
		},
		"relationship": {
			"dating": {
				"affinity": 2,
				"expression": "shy",
				"lines": [
					"Amor, às vezes eu ainda fico sem jeito quando você pega minha mão. Mas por favor, não deixa de pegar.",
					"Gosto tanto quando você vem conversar comigo sem ter nada pra fazer. Parece que eu sou um pedacinho do seu dia."
				]
			},
			"engaged": {
				"affinity": 2,
				"expression": "shy",
				"lines": [
					"Quero que a nossa casa tenha um cantinho cheio de flores. Posso sonhar um pouco com isso com você?",
					"Fico nervosa com tanta coisa pra preparar, mas quando lembro que vou casar com você, dá vontade de sorrir."
				]
			},
			"married": {
				"affinity": 2,
				"expression": "shy",
				"lines": [
					"Amor, quer ficar comigo um pouquinho antes de voltar pro trabalho? Adoro esses momentos só nossos.",
					"Eu te amo. Até nas manhãs mais comuns, acordar sabendo que estamos juntos me deixa tão feliz."
				]
			}
		}
	},
	"julia": {
		"farm": {
			"affinity": 1,
			"expression": "happy",
			"lines": [
				"Se sua plantação crescer de um jeito estranho, me avisa. Por curiosidade científica, claro.",
				"Deve ter uma lógica ótima por trás da rotação de culturas. Quero aprender mais sobre isso."
			]
		},
		"hobby": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Eu adoro juntar pistas que parecem não ter nada a ver umas com as outras.",
				"Quando uma teoria não funciona, eu fico irritada por cinco minutos. Depois quero descobrir por quê."
			]
		},
		"work": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Não tenho um emprego formal. O que faço é investigar, ler e comparar informações. Dá trabalho, viu?",
				"Tenho umas anotações pra revisar. A parte de organizar tudo é bem menos divertida que descobrir."
			]
		},
		"family": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Meu pai conta uma história diferente toda vez que explica a mesma coisa. Um ótimo exercício de investigação.",
				"Rodrigo me irrita por esporte, mas sei que posso contar com ele."
			]
		},
		"dreams": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Quero descobrir coisas que façam diferença pra vila. Não só ter razão numa discussão. Embora isso também seja bom.",
				"Seria incrível escrever algo que ajudasse as pessoas a entender melhor a nossa região."
			]
		},
		"personal": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Eu gosto de ter respostas, mas tem coisa que nem eu consigo explicar. É difícil aceitar isso às vezes.",
				"Adoro conversar com você porque não preciso fingir que tenho tudo resolvido."
			]
		},
		"gossip": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Rumor não é prova. Mas às vezes é uma pista, desde que a gente confira.",
				"Se for só pra falar mal de alguém, não tem muita graça. Se tiver um fato curioso, aí muda de figura."
			]
		},
		"busy": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Me dá só um tempinho pra terminar isso? Senão vou acabar misturando tudo."
			]
		},
		"relationship": {
			"dating": {
				"affinity": 2,
				"expression": "happy",
				"lines": [
					"Tenho uma teoria: quanto mais tempo passo com você, mais vontade dá de te beijar. Precisamos de mais testes.",
					"Com você eu não preciso estar certa o tempo todo. Posso só ficar aqui e ser sua namorada."
				]
			},
			"engaged": {
				"affinity": 2,
				"expression": "happy",
				"lines": [
					"Vamos ter que discutir um assunto seríssimo: quem vai roubar o cobertor depois do casamento?",
					"Quero dividir a vida com você, inclusive as perguntas que ainda não sei responder."
				]
			},
			"married": {
				"affinity": 2,
				"expression": "happy",
				"lines": [
					"Amor, hoje eu queria uma noite sem investigações. Só nós dois, comida boa e um abraço demorado.",
					"Ainda fico toda feliz quando percebo que tenho com quem dividir minhas descobertas... e meus dias ruins."
				]
			}
		}
	},
	"luna": {
		"farm": {
			"affinity": 1,
			"expression": "happy",
			"lines": [
				"Se precisar arrancar um toco teimoso, me mostra. Quero ver se ele é tão resistente assim.",
				"Trabalhar com terra também exige braço, né? Respeito isso."
			]
		},
		"hobby": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Nada melhor que sair pra explorar sem saber exatamente o que vai encontrar. Com equipamento bom, claro.",
				"Gosto de fazer acessórios. É divertido transformar um pedacinho de metal em algo bonito."
			]
		},
		"work": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Meu pai pega no meu pé, mas aprendi muita coisa boa com ele na ferraria.",
				"Quando uma peça sai exatamente como eu imaginei, dá um orgulho danado."
			]
		},
		"family": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"O pai se preocupa demais comigo. Eu sei que é carinho, só queria que ele confiasse mais nas minhas escolhas.",
				"Tenho poucas lembranças da minha mãe, mas guardo todas com carinho."
			]
		},
		"dreams": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Quero ficar tão boa na forja que ninguém precise me apresentar como filha do ferreiro.",
				"Ainda quero explorar muito lugar. Não nasci pra passar a vida olhando a mesma parede."
			]
		},
		"personal": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Sou teimosa, eu sei. Às vezes preciso aprender a recuar sem achar que perdi.",
				"Tem dias em que nem eu sei o que tô fazendo. Só que não gosto muito de admitir."
			]
		},
		"gossip": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Se for algo engraçado, manda. Mas não quero virar assunto de briga dos outros.",
				"Prefiro ouvir a versão da própria pessoa. Já falaram bobagem suficiente de mim."
			]
		},
		"busy": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Segura essa conversa pra depois? Preciso acabar essa peça sem queimar os dedos."
			]
		},
		"relationship": {
			"dating": {
				"affinity": 2,
				"expression": "happy",
				"lines": [
					"Vem cá, amor. Quero te abraçar antes de inventar qualquer outra aventura pra nós dois.",
					"Não tenho vergonha de dizer que tô apaixonada por você. Só fico meio boba quando você diz de volta."
				]
			},
			"engaged": {
				"affinity": 2,
				"expression": "happy",
				"lines": [
					"Mal posso esperar pra chamar você de minha família. E nem vou tentar fingir que tô calma.",
					"A gente vai construir muita coisa juntos. Mas prometo que hoje não vou falar só de trabalho. Me dá um beijo?"
				]
			},
			"married": {
				"affinity": 2,
				"expression": "happy",
				"lines": [
					"Amor, bora reservar um tempo só nosso? A forja e a fazenda podem esperar um pouquinho.",
					"Gosto de voltar pra casa e encontrar você. Nunca pensei que uma coisa tão simples fosse me fazer tão feliz."
				]
			}
		}
	},
	"astrid": {
		"farm": {
			"affinity": 1,
			"expression": "happy",
			"lines": [
				"Gosto de passar por terrenos onde as plantas crescem livres. Imagino que cultivar também tenha seu próprio ritmo.",
				"Deve ser agradável ver uma plantação mudar um pouquinho a cada dia."
			]
		},
		"hobby": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Às vezes uma melodia aparece inteira na minha cabeça. Outras vezes passo horas procurando duas notas.",
				"Gosto de tocar violão quando a casa fica quieta. Parece que o som preenche tudo."
			]
		},
		"work": {
			"affinity": 1,
			"expression": "serious",
			"lines": [
				"Aprendi a costurar com a minha mãe. Gosto da calma que vem de fazer algo com as mãos.",
				"Escolher os tecidos é uma das partes que mais gosto no ateliê."
			]
		},
		"family": {
			"affinity": 1,
			"expression": "happy",
			"lines": [
				"Minha mãe sempre me apoiou quando quis fazer música. Espero poder retribuir isso de algum jeito.",
				"Gosto dos domingos tranquilos com ela. Não precisamos inventar nada especial."
			]
		},
		"dreams": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Queria tocar minhas músicas pra outras pessoas um dia. Preciso reunir um pouco de coragem primeiro.",
				"Se eu conseguir escrever uma canção que faça alguém se sentir compreendido, vou ficar feliz."
			]
		},
		"personal": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Às vezes tenho muita coisa pra dizer, mas não encontro as palavras. Com música é mais fácil.",
				"Gosto de conversar quando não existe aquela obrigação de preencher cada segundo de silêncio."
			]
		},
		"gossip": {
			"affinity": -1,
			"expression": "serious",
			"lines": [
				"Prefiro deixar as pessoas contarem suas próprias histórias.",
				"Não sei se deveria comentar sobre a vida de outra pessoa."
			]
		},
		"busy": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Posso te ouvir melhor quando terminar essa costura? Não queria responder sem prestar atenção."
			]
		},
		"relationship": {
			"dating": {
				"affinity": 2,
				"expression": "shy",
				"lines": [
					"Amor, posso encostar a cabeça no seu ombro? Tava com vontade de ficar perto de você.",
					"Às vezes componho uma melodia pensando em nós. Ainda não sei se tenho coragem de tocar pra você."
				]
			},
			"engaged": {
				"affinity": 2,
				"expression": "shy",
				"lines": [
					"Quero que nosso casamento seja do nosso jeito. Não precisa impressionar ninguém, só fazer sentido pra nós.",
					"Quando penso na vida que vamos dividir, sinto uma alegria tão calma. Vem me abraçar?"
				]
			},
			"married": {
				"affinity": 2,
				"expression": "shy",
				"lines": [
					"Gosto de ouvir você chegando em casa. Mesmo antes de te ver, já fico feliz.",
					"Amor, vamos sentar juntos um pouquinho? Hoje queria tocar uma música só pra você."
				]
			}
		}
	},
	"eduardo": {
		"farm": {
			"affinity": 1,
			"expression": "happy",
			"lines": [
				"Ferramenta boa e braço descansado rendem mais que pressa. Lembre disso na fazenda.",
				"Não deixa a enxada molhada encostada num canto. Ferrugem não perdoa ninguém."
			]
		},
		"hobby": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Gosto de pescar quando consigo folga. Peixe não fica pedindo encomenda.",
				"Tem ferramenta antiga que dá gosto de restaurar. Algumas ainda funcionam melhor que as novas."
			]
		},
		"work": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Uma boa têmpera exige atenção. Um segundo de descuido e você perde horas de trabalho.",
				"Aprendi o ofício com meu pai. O resto foi muito erro até acertar."
			]
		},
		"family": {
			"affinity": 1,
			"expression": "happy",
			"lines": [
				"A Luna herdou a determinação da mãe. Às vezes até demais.",
				"Criar uma filha sozinho me ensinou coisas que martelo nenhum ensina."
			]
		},
		"dreams": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Quero ver a Luna seguir o próprio caminho. E aprender a não querer escolher por ela.",
				"Se eu conseguir deixar ferramentas boas e ensinar o que sei, já fico satisfeito."
			]
		},
		"personal": {
			"affinity": 1,
			"expression": "serious",
			"lines": [
				"Sinto falta da Helena. Não é assunto que eu fale muito, mas gosto de lembrar dela.",
				"Tem coisa que a gente aprende a carregar. Não precisa esconder o peso de todo mundo."
			]
		},
		"gossip": {
			"affinity": -1,
			"expression": "serious",
			"lines": [
				"Se tiver problema com alguém, fale com a pessoa.",
				"Não tenho paciência pra conversa pelas costas."
			]
		},
		"busy": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Preciso prestar atenção no metal agora. Depois a gente fala."
			]
		}
	},
	"patricia": {
		"farm": {
			"affinity": 1,
			"expression": "happy",
			"lines": [
				"Você já pensou em plantar algumas flores perto de casa? Deixa a chegada mais agradável.",
				"Espero que esteja reservando um momento pra descansar entre uma tarefa e outra."
			]
		},
		"hobby": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Adoro escolher cores de linha. Às vezes uma combinação inesperada fica mais bonita que a planejada.",
				"Cuidar das plantas me ajuda a esquecer a pilha de coisas que tenho pra resolver."
			]
		},
		"work": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Uma roupa confortável vale mais que uma roupa bonita que ninguém consegue usar.",
				"Gosto quando alguém veste algo que fiz e se sente bem de verdade."
			]
		},
		"family": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"A Astrid cresceu tão rápido. Ainda me surpreendo com as músicas que ela inventa.",
				"A Elizabeth é uma ótima companhia. Às vezes uma conversa com ela resolve metade da minha semana."
			]
		},
		"dreams": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Quero que o ateliê continue sendo um lugar acolhedor. Não precisa virar um negócio enorme.",
				"Sonho em ver minha filha realizada com aquilo que escolheu pra vida dela."
			]
		},
		"personal": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Criar a Astrid me ensinou que a gente não precisa parecer forte o tempo todo.",
				"Demorei a aprender que aceitar ajuda também é uma forma de cuidar de mim."
			]
		},
		"gossip": {
			"affinity": -1,
			"expression": "serious",
			"lines": [
				"Não gosto de tirar conclusões sobre ninguém sem ouvir a história toda.",
				"Vamos deixar isso pra lá? Tem tanta coisa mais agradável pra conversar."
			]
		},
		"busy": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Só preciso terminar esta encomenda, querido. Depois a gente conversa com toda a calma."
			]
		}
	},
	"luiz": {
		"farm": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Anota o que você gasta com sementes. Quando vê a colheita dar lucro, é uma alegria.",
				"O seu avô entendia muito de plantação. Gostava de conversar com ele sobre as colheitas."
			]
		},
		"hobby": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Gosto de pescar com o Rodrigo. Ele pega mais peixe, mas eu conto as melhores histórias.",
				"Uma noite de conversa com os amigos é um ótimo jeito de esquecer o estoque."
			]
		},
		"work": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"O segredo da loja é lembrar que do outro lado do balcão tem uma pessoa, não só uma venda.",
				"Fornecedor acha que dinheiro nasce em árvore. Se nascesse, eu comprava umas mudas suas!"
			]
		},
		"family": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"A Elizabeth é quem me lembra que existe vida depois do expediente. Ainda bem.",
				"Meus filhos são bem diferentes um do outro. Não sei como os dois puxaram minha teimosia."
			]
		},
		"dreams": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Quero que a loja continue sendo útil pra vila, mesmo quando eu decidir desacelerar.",
				"Gostaria de deixar os meus filhos livres pra escolher o futuro deles, sem preocupação com dinheiro."
			]
		},
		"personal": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Já tive noites em que fiquei acordado fazendo conta de cabeça. Hoje tento lembrar que não preciso resolver tudo de uma vez.",
				"É bom conversar com alguém sem precisar pensar em troco, estoque ou conta a pagar."
			]
		},
		"gossip": {
			"affinity": 1,
			"expression": "serious",
			"lines": [
				"Se for novidade boa da vila, gosto de saber. Só não me peça pra espalhar segredo dos outros.",
				"Uma história engraçada eu escuto. Mas não vamos aumentar demais, que esse é o meu trabalho."
			]
		},
		"busy": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Dá só um instantinho? Tô tentando fechar uma conta antes que eu esqueça os números."
			]
		}
	},
	"elizabeth": {
		"farm": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Quando tiver animais, presta atenção no comportamento deles. Você aprende muito só observando.",
				"Não economize no conforto dos bichos. Eles dependem de você."
			]
		},
		"hobby": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Gosto de cuidar dos animais sem pressa. Cada um tem uma mania diferente.",
				"Conversar com a Patrícia e passar um tempo no jardim me faz muito bem."
			]
		},
		"work": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Antes de vender um animal, gosto de saber se a pessoa está preparada pra cuidar dele.",
				"Um bichinho assustado precisa de paciência, não de bronca."
			]
		},
		"family": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"O Luiz inventa umas piadas que só ele acha engraçadas. A pior parte é que eu acabo rindo.",
				"A Júlia e o Rodrigo já são adultos, mas continuo perguntando se levaram comida."
			]
		},
		"dreams": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Quero que meus filhos sejam felizes, mesmo que os sonhos deles sejam bem diferentes dos meus.",
				"Gostaria que cada animal que sai da minha loja fosse parar num lugar seguro."
			]
		},
		"personal": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Às vezes cuido tanto dos outros que esqueço de perguntar do que eu mesma preciso.",
				"Você não precisa provar que dá conta de tudo sozinho, viu?"
			]
		},
		"gossip": {
			"affinity": -1,
			"expression": "serious",
			"lines": [
				"Prefiro não alimentar conversa que possa magoar alguém.",
				"Se estiver preocupado com alguém, talvez seja melhor perguntar diretamente."
			]
		},
		"busy": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Vamos falar depois? Preciso terminar de cuidar dos animais primeiro."
			]
		}
	},
	"matilda": {
		"farm": {
			"affinity": 1,
			"expression": "happy",
			"lines": [
				"A fazenda deve deixar você com fome. Só não trabalhe até esquecer de jantar.",
				"Se tiver cogumelos bons, fiquei interessada. Gosto de um risoto bem feito."
			]
		},
		"hobby": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Um bom jogo de cartas revela mais sobre alguém do que meia hora de conversa.",
				"Adoro experimentar bebidas novas. Nem todas as misturas dão certo, mas faz parte."
			]
		},
		"work": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Aprendi cedo que administrar um bar exige mais do que saber servir bebidas.",
				"O melhor momento é quando o bar fica cheio de conversa boa. O pior é lavar os copos depois."
			]
		},
		"family": {
			"affinity": 0,
			"expression": "happy",
			"lines": [
				"Tenho minha casa aqui em cima. Gosto de poder fechar a porta e ter o meu espaço.",
				"A vila virou uma espécie de segunda casa pra mim. Foi uma escolha que valeu a pena."
			]
		},
		"dreams": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Quero que meu bar seja um lugar onde todo mundo se sinta à vontade. Desde que pague a conta.",
				"Gosto de poder escolher o que faço da minha vida. Quero manter isso."
			]
		},
		"personal": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Levei tempo pra aprender a não aceitar promessas que não combinam com atitudes.",
				"Eu sei ouvir os outros. Às vezes é bem mais difícil saber o que fazer com os meus próprios problemas."
			]
		},
		"gossip": {
			"affinity": 1,
			"expression": "serious",
			"lines": [
				"Ah, adoro uma boa história. Mas quem me conta em confiança pode ficar tranquilo.",
				"Uma coisa é conversar. Outra é transformar a vida dos outros em espetáculo."
			]
		},
		"busy": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Me deixa atender o pessoal primeiro, tá? Depois você me conta essa história direito."
			]
		}
	},
	"antonio": {
		"farm": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Ver a propriedade de seu avô voltar a ter vida é muito gratificante.",
				"Uma fazenda próspera faz bem a toda a comunidade."
			]
		},
		"hobby": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Gosto de xadrez. É um raro momento em que todas as regras estão claras desde o início.",
				"A jardinagem é um bom contraponto ao trabalho administrativo. As plantas não pedem reuniões."
			]
		},
		"work": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"A administração da vila exige ouvir opiniões muito diferentes. Nem sempre é simples.",
				"Prefiro resolver um problema pequeno antes que se transforme em um assunto para a vila inteira."
			]
		},
		"family": {
			"affinity": 1,
			"expression": "happy",
			"lines": [
				"Minha família vive aqui há muito tempo. Tenho grande carinho pela história desta região.",
				"Beatriz gostava muito dos dias tranquilos. Aprendi a valorizá-los com ela."
			]
		},
		"dreams": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Gostaria de deixar a vila em boas condições para quem vier depois de mim.",
				"Quero que as pessoas tenham motivos para construir o futuro delas aqui."
			]
		},
		"personal": {
			"affinity": 1,
			"expression": "serious",
			"lines": [
				"Depois que Beatriz faleceu, a casa ficou silenciosa. Aos poucos voltei a encontrar prazer nas pequenas coisas.",
				"Por vezes me pergunto se sou exigente demais comigo e com os outros."
			]
		},
		"gossip": {
			"affinity": -1,
			"expression": "serious",
			"lines": [
				"Prefiro não comentar assuntos particulares de outros moradores.",
				"É prudente distinguir o que sabemos do que apenas ouvimos dizer."
			]
		},
		"busy": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Perdoe-me, tenho alguns documentos para concluir. Podemos conversar em outra ocasião."
			]
		}
	},
	"rodrigo": {
		"farm": {
			"affinity": 1,
			"expression": "happy",
			"lines": [
				"Se a colheita der certo, você me ensina a plantar. Eu te ensino a pescar. Negócio fechado?",
				"Parece que sua rotina começa mais cedo que a minha. E olha que eu acordo pra pescar."
			]
		},
		"hobby": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"O melhor da pesca é aquele segundo em que você sente a linha puxar. Nunca enjoa.",
				"O Matheus e eu sempre disputamos quem pega o maior peixe. Nem sempre concordamos nas medidas."
			]
		},
		"work": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Uma vara boa ajuda, mas escolher o lugar e ter paciência fazem muita diferença.",
				"Na loja eu gosto de ajudar quem tá começando. Todo mundo já perdeu um peixe por afobação."
			]
		},
		"family": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"A Júlia é mais esperta do que eu gostaria de admitir. Não conta pra ela que eu disse isso.",
				"Meu pai sempre tem uma história de pescaria que supera a minha. Por pouco, mas supera."
			]
		},
		"dreams": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Um dia quero fisgar um peixe daqueles que fazem todo mundo duvidar da história.",
				"Seria ótimo morar pertinho do mar. Sair da cama e já sentir aquele cheiro de praia."
			]
		},
		"personal": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Tempestade no mar é uma coisa que eu respeito demais. Não vale arriscar por causa de um peixe.",
				"Faço muita piada, mas tem dias que só quero sentar e ouvir as ondas."
			]
		},
		"gossip": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Se for história de pescador, eu acredito em metade. Das outras histórias também.",
				"Não quero arrumar confusão. Prefiro falar de peixe."
			]
		},
		"busy": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Pera aí, preciso ajeitar essas linhas antes que virem um novelo."
			]
		}
	},
	"matheus": {
		"farm": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Se você for construir algo, pensa antes em quanto espaço precisa pra circular.",
				"Uma cerca bem feita economiza muita dor de cabeça quando os animais chegam."
			]
		},
		"hobby": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Gosto de esculpir sobras de madeira. É bom fazer alguma coisa sem a obrigação de entregar uma obra.",
				"Pescar com o Rodrigo é ótimo. Até ele começar a inventar o tamanho do peixe."
			]
		},
		"work": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Aprendi carpintaria com meu avô. Ainda lembro dele dizendo pra medir duas vezes.",
				"Quando uma estrutura fica firme e bonita, dá vontade de ficar olhando o trabalho pronto."
			]
		},
		"family": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"A Liza é a melhor parceira que eu podia ter. Ela lembra de tudo que eu esqueço.",
				"Conheci a Liza numa obra. Nunca imaginei que ia acabar tão feliz por causa daquele trabalho."
			]
		},
		"dreams": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Quero fazer construções que durem muito tempo. Que alguém olhe e diga que ficou bem feito.",
				"Sonho em ter uma vida tranquila com a Liza, com espaço pra trabalhar e descansar."
			]
		},
		"personal": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Tenho medo de altura. Engraçado pra um construtor, né? Faço o necessário, mas sem bancar o corajoso.",
				"Às vezes começo um projeto antes de pensar em tudo. Tô tentando escutar mais a Liza."
			]
		},
		"gossip": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Se for história engraçada, manda. Se for briga alheia, prefiro ficar fora.",
				"Eu mal consigo acompanhar as minhas próprias confusões. Imagina as dos outros."
			]
		},
		"busy": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Deixa eu terminar essa medida antes que eu corte a madeira errado de novo!"
			]
		}
	},
	"liza": {
		"farm": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Antes de colocar um galinheiro, pensa no caminho que vai fazer todo dia pra cuidar dele.",
				"Uma propriedade funcional não precisa ser cheia de construções. Precisa fazer sentido pra você."
			]
		},
		"hobby": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Adoro desenhar interiores. Um canto pequeno pode ficar ótimo com a disposição certa.",
				"Às vezes começo a desenhar uma casa só pra relaxar e acabo fazendo uma planta inteira."
			]
		},
		"work": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Gosto de calcular os materiais antes da obra começar. Economiza tempo e evita desperdício.",
				"O Matheus executa muito bem. Meu trabalho é garantir que a ideia caiba no espaço e no orçamento."
			]
		},
		"family": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"O Matheus me faz rir mesmo quando estou tentando ficar séria. É uma habilidade e tanto.",
				"Gosto de quando conseguimos jantar juntos sem falar de medidas ou encomendas."
			]
		},
		"dreams": {
			"affinity": 2,
			"expression": "happy",
			"lines": [
				"Quero que as pessoas reconheçam meus projetos pelo meu trabalho, não só pelo nome da carpintaria.",
				"Imagino uma casa onde cada espaço tenha sido pensado por nós dois, sem pressa."
			]
		},
		"personal": {
			"affinity": 2,
			"expression": "serious",
			"lines": [
				"Eu me cobro demais quando alguma coisa sai do plano. Tô tentando melhorar nisso.",
				"É difícil deixar um projeto nas mãos de outra pessoa, mas estou aprendendo a confiar."
			]
		},
		"gossip": {
			"affinity": -1,
			"expression": "serious",
			"lines": [
				"Prefiro gastar energia resolvendo um problema de verdade.",
				"Não gosto de comentar algo que não posso confirmar."
			]
		},
		"busy": {
			"affinity": 0,
			"expression": "serious",
			"lines": [
				"Só um instante, preciso terminar estes cálculos. Depois posso te ouvir direito."
			]
		}
	}
}

static func has_profile(id: String) -> bool:
	return PROFILES.has(id)

static func available_topics(id: String, record: Dictionary, definition: Dictionary) -> Array[String]:
	var result: Array[String] = []
	if not has_profile(id) or not bool(record.get("met", false)): return result
	var profile: Dictionary = PROFILES[id]
	for key in LABELS:
		if not profile.has(key) or int(record.get("friendship", 0)) < int(MIN_POINTS[key]): continue
		if key == "relationship" and (not ROMANCE.available(definition) or not ROMANCE.partnered(record)): continue
		result.append(str(key))
	return result

static func select(id: String, record: Dictionary, ctx: Dictionary, definition: Dictionary, topic: String) -> Dictionary:
	if topic not in available_topics(id, record, definition): return {}
	var profile: Dictionary = PROFILES[id]
	var entry: Dictionary = profile[topic]
	var suffix := topic
	var reaction := "positive" if int(entry.get("affinity", 0)) > 0 else ("negative" if int(entry.get("affinity", 0)) < 0 else "neutral")
	var day := int(ctx.get("absolute_day", -1))
	var same_day := day > 0 and int(record.get("last_dialogue_day", -2)) == day
	if topic == "relationship":
		var status := str(record.get("romance_status", "single"))
		entry = entry.get(status, {})
		if entry.is_empty(): return {}
		suffix += "_" + status
		reaction = "positive"
	# Falas pessoais mais longas ficam para a folga; rejeição explícita não é mascarada.
	if reaction != "negative" and topic != "work" and str(record.get("activity", "")) == "work" and (same_day or topic in ["personal", "dreams", "relationship"]):
		entry = profile["busy"]
		suffix = "busy_" + topic
		reaction = "busy"
	elif topic == "personal" and reaction == "positive":
		reaction = "close"
	var lines: Array = entry.get("lines", [])
	if lines.is_empty(): return {}
	var history := SELECTOR.recent(record)
	var prefix := "player_topic_" + topic + ":" + id + "_" + suffix + "_"
	var best_index := 0
	var oldest := 2147483647
	for index in range(lines.size()):
		var recent_index := history.find(prefix + str(index))
		if recent_index < 0:
			best_index = index
			break
		if recent_index < oldest:
			oldest = recent_index
			best_index = index
	return {"id": prefix + str(best_index), "topic": topic, "reaction": reaction, "affinity": int(entry.get("affinity", 0)), "lines": [str(lines[best_index])], "expressions": [str(entry.get("expression", "serious"))]}

static func validate() -> PackedStringArray:
	var errors := PackedStringArray()
	for id in PROFILES:
		var profile: Dictionary = PROFILES[id]
		for topic in LABELS:
			if topic == "relationship": continue
			if not profile.has(topic) or not _valid_entry(profile[topic]): errors.append(str(id) + ": " + str(topic))
		if not profile.has("busy") or not _valid_entry(profile["busy"]): errors.append(str(id) + ": busy")
		if profile.has("relationship"):
			for status in ["dating", "engaged", "married"]:
				if not profile["relationship"].has(status) or not _valid_entry(profile["relationship"][status]): errors.append(str(id) + ": " + str(status))
	return errors

static func _valid_entry(entry: Dictionary) -> bool:
	if int(entry.get("affinity", 99)) not in [-2, -1, 0, 1, 2]: return false
	if entry.get("expression", "") not in ["happy", "shy", "sad", "angry", "serious"]: return false
	var lines: Array = entry.get("lines", [])
	if lines.is_empty(): return false
	for line in lines:
		if not line is String or str(line).strip_edges().is_empty(): return false
	return true
