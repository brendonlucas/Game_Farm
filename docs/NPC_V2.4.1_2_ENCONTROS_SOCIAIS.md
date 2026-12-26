# V2.4.1 + V2.4.2 — encontros sociais espontâneos

Instale na raiz da V0.9 com os patches até V2.3.7. Nenhuma exclusão. Não altera mapas, cenas de personagens, sprites, agendas, dados de amizade ou save.

## Comportamento
- Um par de NPCs gerenciados da partida pode conversar quando estiver no mapa que o jogador está visitando. Demos e instâncias manuais não participam.
- Verificação a cada 0,65 s; distância entre os pés de 26 a 76 pixels de mundo; afastamento mínimo de 44 px de marcadores de transição. O teste físico do segmento impede encontros através de obstáculos. Apenas um par por vez; 25 s de intervalo por NPC e 65 s por par, em tempo de simulação.
- Cumprimentos de 2,2 s ou conversas de 4,4 s. Falas genéricas provisórias, alternadas; balão em coordenadas de mundo com borda, sombra e entrada suave. As sprites e escalas originais não são modificadas.
- Só inicia em atividades livres (idle, home, leisure, rest, socialize, commute_leisure). Trabalho, ida ao trabalho, sono, atividades profissionais e destinos forçados pelo F9 não são elegíveis. Tempestade impede encontros externos.
- Cada participante olha para o outro. A pausa social preserva o caminho, índice e destino. Ao terminar, revalida o segmento e retoma. Um novo compromisso cancela a conversa. Diálogo com o jogador tem prioridade; mudança de mapa, desaparecimento de ator, desativação de rotinas ou pausa do relógio encerram o encontro quando o gerenciador processa novamente. Não há simulação social em mapas descarregados.
- As conversas não criam entradas no save nem mudam a hora; usam o relógio e a pausa existentes. A probabilidade e os intervalos são provisórios e iguais para todos os pares; afinidade, grupos, temas específicos e eventos narrativos ficam para as próximas versões.

## Teste manual
1. Abra o jogo e entre na vila. F9 → NPCs → mantenha **Conversas espontâneas entre NPCs** ligado (padrão). Feche F9 e deixe o relógio avançar.
2. Em um dia ensolarado, observe NPCs em lazer na praça, especialmente no fim da tarde. Se estiverem próximos e fora de portas, poderão conversar; como há sorteio e cooldown, não ocorre sempre. Não use destinos forçados para testar o sorteio social; retorne à rotina normal.
3. Observe o balão alternado e o retorno à caminhada. Use a visualização de rota/estado existente para verificar o estado socializing.
4. Interaja durante uma conversa, depois feche a interface; confira que ambos retomam suas atividades. Entre e saia de um interior durante outra conversa. Verifique que não há balão órfão, teleporte ou rota presa.
5. Confira uma loja durante o expediente e um NPC a caminho do trabalho: não devem parar para bate-papo. Desative a opção de conversas em F9 e confirme que não iniciam mais encontros.

## Verificação
- Auditoria textual anterior: `python tests/audit_npc_v237.py` — executada, OK (352352 resoluções de agenda, 13 NPCs, 117 destinos, 40 conexões direcionais, 6 titulares).
- Novo teste Godot: `godot --headless --path . --script res://tests/test_npc_social_v241.gd` — incluído; requer o Godot e recursos do projeto. Não executado no ambiente de geração do patch.
- A aparência do balão, a frequência real de encontros e a execução da física precisam ser confirmadas na partida.
