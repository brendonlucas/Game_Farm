# NPCs V1.9 — Presentes e preferências
Requer V1.1–V1.8 aplicadas. Extraia na raiz do projeto; nenhum mapa foi alterado.

Na partida, selecione um item na hotbar, conheça o NPC e abra outra conversa com F. Antes de avançar o texto, clique em Presentear e confirme. A entrega consome um item imediatamente; fechar a reação não desfaz a entrega. Não consome o limite de conversa diária. A interação existente dá prioridade aos balcões/portas: presenteie fora dessa área, próximo ao NPC. A qualidade não muda os pontos nesta versão. Aniversários serão tratados na próxima etapa.

Limite: 1 presente por NPC por dia, 2 por semana (segunda a domingo, dia absoluto 1 = segunda). Adora +80, gosta +45, neutro +15, não gosta −20, detesta −40. Valores provisórios. Ferramentas, armas, objetos e itens fora das categorias permitidas não são aceitos. O item é entregue mesmo se o NPC não gostar ou estiver no máximo de amizade. As cinco categorias só mostram itens efetivamente entregues na aba Relacionamentos. Preferências específicas de item prevalecem sobre categoria.

O save mantém a versão anterior; campos opcionais gift_day, gift_week, gift_count, gift_discovered ficam no registro de cada NPC. Saves antigos começam com histórico vazio. Não edite manualmente esses campos.

## Teste F6
Abra scenes/tests/npc_dialogue_demo.tscn. WASD, F, G (escolhe maçã/mel/carvão), N (avança dia). Conheça os NPCs primeiro; selecione Presentear e confirme. O inventário de demonstração usa 8 unidades de cada item em memória, sem gravação. R restaura NPCs, não repõe os itens; reinicie F6 para recomeçar.
Teste automatizado: godot --headless --path . --script res://tests/test_npc_gifts_v1_9.gd
Validação estática apenas, Godot não disponível no ambiente de preparação.
