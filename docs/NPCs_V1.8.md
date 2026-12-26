# NPCs V1.8 — Amizade e relacionamentos

Aplicar sobre V1.7 e patches anteriores. Extrair na raiz do projeto. Não excluir arquivos. O PlayerInventoryUI.gd parte da última versão disponível (Vila V1.7); se você modificou esse script, mescle somente a constante NPC_FRIENDSHIP, as funções _relationship_entries, _make_relationship_row, _show_relationship_detail, _refresh_relationships e a linha do resumo em _build_relationships_page. Nenhuma cena da vila, tileset, project.godot ou regra econômica foi alterada.

## Regras provisórias
- 250 pontos por coração, máximo de 2.500 (10 corações). Romance será adicionado depois.
- Primeira apresentação registra conhecido, sem pontos e sem consumir o limite.
- Uma conversa concluída com possibilidade de pontuação por NPC/dia, independentemente do assunto. Se essa primeira conversa após a apresentação der zero (ocupado, reservado ou limite atingido), também consome o limite. Repetições não alteram amizade. Cancelar não registra nada.
- Conversa normal +15; assunto adorado +30; gosta +20; neutro +10; não gosta -10; detesta -20. Reação ocupada/reservada 0, breve +5, próxima +25. Notificação mostra a variação efetiva.
- Não há perda automática por ausência, presentes ou romance nesta etapa.
- friendship_dialogue_day é campo opcional no registro existente em Saves.current.npc_system.characters. Mantém schema 1, sem migrar a antiga lista fictícia relationships_preview. Limite usa o dia absoluto e persiste no save. Valores legados acima de 2.500 não são reduzidos automaticamente.
- NPCManager.friendship_changed(id, delta, old_points, new_points) é emitido quando a conversa muda os pontos. F9 ajusta apenas NPCs test_.

## Interface
A aba Relacionamentos mostra somente NPCs conhecidos, com retrato, corações, pontos, classificação e aniversário. Contagem usa o cadastro real e a lista é ordenada por pontos. Presentes permanecem sem preferências registradas. Notificação aparece no canto inferior direito após a conversa.

## Teste manual
F6 em scenes/tests/npc_dialogue_demo.tscn. WASD: mover; F: conversar; Q: mudar assunto; Espaço/Enter: revelar e concluir; Esc: cancelar; N: avançar dia; R: restaurar NPCs; B: alternar amizade de teste. C/I/T: clima, estação, horário. Laboratório temporário em memória, sem gravação em disco. Na partida normal, F9 permite consultar e ajustar em +/-250 pontos os NPCs de teste. A lista do inventário é atualizada ao entrar na aba.

## Testes automatizados (pendentes de execução no Godot)
godot --headless --path . --script res://tests/test_npc_friendship_v1_8.gd

Inclui apresentação, repetição, mudança de dia, perda, limites, corações, cancelamento, separação entre mundos, persistência JSON e ordenação. Teste anterior de personalidade V1.7 atualizado para esperar 30 pontos. Godot não disponível no ambiente de preparação: testes de engine não executados.
