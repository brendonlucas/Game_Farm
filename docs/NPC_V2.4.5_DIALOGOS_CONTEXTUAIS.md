# V2.4.5 — Diálogos contextuais entre NPCs

Base: V2.4.4. Extrair o ZIP incremental na raiz do projeto. Sem exclusões.

- NPCSocialDialogue.gd: banco de falas em português, seleção pura por ordem dos interlocutores, período, clima, estação, mapa, atividade da agenda e afinidade. O assunto pessoal pertence ao primeiro falante; as respostas são escritas para combinar com a abertura. Nos grupos, refeições variam entre café, almoço e jantar; pescaria tem variante de chuva; taverna pode incluir assuntos pessoais. Visitas e passeios têm falas próprias.
- NPCSocialEncounters.gd: usa o contexto recebido do relógio já existente; guarda a última sequência por conjunto de participantes durante a sessão. Não altera probabilidades, cooldowns, movimentação, duração ou rotinas. Limpa histórico ao reiniciar o sistema. A seleção ocorre apenas ao iniciar o encontro.
- DeveloperMenu.gd: mostra o assunto no diagnóstico F9 durante conversa ativa.

As falas são propostas de ambientação, não acontecimentos canônicos. Não revelam segredos, não modificam relações nem concedem amizade. As falas pessoais são independentes das conversas interativas do jogador (etapa futura). As opções válidas são sorteadas; nem toda conversa menciona o clima ou o lugar. O controle de repetição evita a sequência imediatamente anterior do mesmo conjunto, não toda repetição durante o dia. Mantida a duração dos balões anteriores.

## Testes

- `python tests/audit_npc_contextual_v245.py`: valida conteúdo e integração textual.
- `python tests/audit_npc_groups_v244.py`: reexecuta auditoria de agendas e de grupos.
- `godot --headless --path . --script res://tests/test_npc_contextual_v245.gd`
- `godot --headless --path . --script res://tests/test_npc_groups_v244.gd`
- `godot --headless --path . --script res://tests/test_npc_social_v241.gd`

Testar F9 > NPCs com conversas espontâneas e grupos ativados; vila ao fim da tarde, casa Miranda às 07h30 e taverna às 19h de sexta. Alternar clima e acompanhar os balões; conversar com um NPC e trocar de mapa durante a interação. O novo texto não deve impedir a retomada da caminhada.

Auditorias Python executadas neste ambiente. Godot indisponível; compilação e testes em execução pendentes. Sprites e mapas locais não são substituídos.
