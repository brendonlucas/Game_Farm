# V2.5.7 — Revisão dos diálogos
Base: V2.5.6 (V0.9 + patches anteriores, sem o corretivo opcional V2.5.2.1).

- F9: prévia sem mutação, expressão, assuntos realmente disponíveis, pontuação teórica e histórico recente. Prévia usa o mapa/atividade registrados; a conversa real usa o mapa físico do ator quando disponível.
- NPCs do elenco principal exigem contexto válido para abertura e conclusão. Os NPCs legados mantêm a compatibilidade anterior.
- Normalização compartilhada dos IDs de interiores (village_*).
- Não registra uma conversa comum se o painel for fechado antes de terminar a última fala. Ações de presente, romance e casamento já confirmadas mantêm sua regra própria.
- Espaço/Enter não fecham o submenu de assuntos; Esc/Q continuam permitindo voltar.
- Retrato alternativo usa o nó visual existente, sem consultar propriedade inexistente de ator de teste.
- Nenhuma alteração nas falas, agendas, molduras, mapas, sprites, dados de save ou regras de pontuação.

Validação executada em Python: audit_npc_v237.py (352352 resoluções), audit_npc_groups_v244.py (25 vínculos, 9 contextos), audit_npc_contextual_v245.py (268 falas), audit_npc_player_dialogue_v254.py (827 falas, 48000 seleções modeladas), audit_npc_topics_v255.py (219 falas, 44928 combinações). Não executam GDScript.
Teste de regressão adicional: godot --headless --path . --script res://tests/test_npc_dialogue_integration_v257.gd. Godot não disponível no ambiente de entrega; compilação e teste visual pendentes.

Instalação: extrair na raiz sobre V2.5.6. Nenhuma exclusão. Se tiver editado localmente NPCManager.gd, NPCDialoguePanel.gd ou DeveloperMenu.gd, fazer backup antes.
