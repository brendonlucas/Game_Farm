# V2.4.4 — Conversas em grupo e atividades compartilhadas

Base: V0.9 + patches até V2.4.3. Extraia somente sobre essa versão cumulativa. Nenhuma exclusão, nenhum mapa ou recurso visual alterado. Não altera save, horários ou pontos; FPS da V2.4.3 mantido.

## Funcionamento

- Encontros de 2 a 4 participantes nos pontos de atividades já programados. Os participantes devem ter chegado ao marcador físico (tolerância 2 px), no mapa atualmente visitado, com agenda correspondente, sem caminhada, sem interação com jogador e afastados das portas.
- Refeições dos Miranda, Macedo, Almeida e Carvalho; visita Elizabeth/Patrícia; pesca de Luiz/Rodrigo/Matheus; dois setores da taverna; passeio Matheus/Liza.
- Grupos usam distância entre pés de 24 a 136 px entre todos os membros. Exige segmento livre para atividades externas e sociais; nas refeições aceita o obstáculo da mesa somente entre os assentos explicitamente cadastrados da mesma residência. Não move os personagens para formar grupos.
- Uma conversa por vez no mapa visitado; 2,4 s por fala (4,8 a 9,6 s), chance inicial 55% por verificação de grupo elegível; 45 s de intervalo individual, intervalos por dupla da V2.4.3 mantidos. A cada 0,65 s avalia grupos e, se nenhum iniciar, encontros em duplas anteriores. Não altera as afinidades.
- Atores voltam à orientação/estado prévios ao final; cancelamento completo caso qualquer participante interaja com jogador, saia do mapa ou mude de rotina, ou se o sistema for desativado. Mantém relógio e prioridades de agenda do sistema anterior.
- Falas curtas e neutras por atividade, sem introduzir informações narrativas ou eventos privados. Não há novas animações de sentar/pescar/jogar cartas.
- F9 > NPCs > Conversas em grupo e atividades compartilhadas (ativado por padrão; independente das duplas, mas sujeito à opção geral de conversas). O painel pode mostrar o encontro ativo; pausas que encerram encontros podem fazer o diagnóstico ficar vazio. A visualização ao vivo continua indicando socializing.

## Testes manuais

1. Dia útil, 07:30, dentro da casa dos Miranda: aguarde chegarem aos assentos. Em dias e horários em que os quatro estão em refeição, pode surgir um grupo de quatro. Observe o rodízio de balões e orientação dos ouvintes. Se chegarem em horários diferentes, um grupo menor pode começar primeiro; não há espera obrigatória.
2. Domingo ensolarado, 09:00–12:00, praia: observe Luiz e Rodrigo (Matheus nos domingos alternados da agenda). Aguarde a chegada. Teste falar com um deles durante uma conversa; os demais devem retomar as atividades.
3. Sexta, a partir de 19h, taverna: observe os grupos próximos dos marcadores dos clientes. Matilda deve continuar atendendo. Saia e volte durante a conversa; os balões devem sumir e nenhuma agenda deve ser alterada.
4. Desative grupos no F9, feche o menu e confira que os encontros em duplas continuam se a opção geral estiver ativa.
5. Confira o contador em Configurações > Interface, que não foi alterado nesta entrega.

## Validação

`python tests/audit_npc_groups_v244.py` executa auditoria V2.3.7 e confere os 25 vínculos em 9 contextos, os marcadores e sobreposição temporal/geometria aproximada. Não valida colisões ou execução.

`godot --headless --path . --script res://tests/test_npc_groups_v244.gd` testa elegibilidade, turnos, intervalos, falha parcial de pausa e cancelamentos. Executar também `tests/test_npc_social_v241.gd` e `tests/test_npc_affinity_fps_v243.gd`. Testes GDScript incluídos, mas não executados na sessão de desenvolvimento (Godot indisponível).
