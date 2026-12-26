# V2.4.6 — Revisão de integração social

Base: V0.9 com patches até V2.4.5. Extraia na raiz após V2.4.5. Não há exclusões. Nenhuma cena, mapa, asset, agenda, banco de falas, afinidade ou configuração de FPS foi alterado. Se o MapManager.gd, DeveloperMenu.gd ou scripts de NPC tiverem alterações locais posteriores, faça a mesclagem em vez de sobrescrever.

## Mudanças
- A agenda é atualizada antes da avaliação social nos ciclos de agenda; novos compromissos interrompem o encontro. Ausência de compromisso e substituição por instância manual também encerram o encontro.
- O sinal de troca de mapa encerra o encontro imediatamente; não depende de permanecer no outro mapa por um frame. O progresso da caminhada continua a ser gerenciado pelo sistema anterior.
- O painel de diálogo e o menu de ações encerram a conversa do NPC selecionado ao abrir. Enquanto há interação com o jogador, não há novas conversas sociais e as demais são encerradas no próximo ciclo social. As rotinas dos demais NPCs não são pausadas.
- A direção de viagem capturada durante o save/unload é a direção anterior à conversa, não a orientação temporária do diálogo.
- Antes de procurar portas, marcadores e possíveis pares, filtra NPCs reais, disponíveis, do mapa visitado. Menos de dois candidatos dispensa essa busca. Não houve mudança nas probabilidades, distância, cooldown ou limite de um encontro simultâneo.
- F9 > NPCs: tempo restante da conversa, último resultado do personagem, intervalo individual e contadores globais da sessão/mundo. Dados apenas em memória, reiniciados ao trocar mundo.

## Validação
Executados com Python (auditorias textuais):
- `python tests/audit_npc_v237.py`: 13 NPCs, 136 agendas, 117 destinos, 184 marcadores, 40 conexões direcionais, 352352 resoluções, 6 lojas.
- `python tests/audit_npc_groups_v244.py`: 25 vínculos a marcadores, 9 contextos.
- `python tests/audit_npc_contextual_v245.py`: 119 sequências, 268 falas, 32 bancos contextuais.

Godot indisponível no ambiente de preparação; não houve compilação ou benchmark de FPS. Teste incluído, ainda não executado:
`godot --headless --path . --script res://tests/test_npc_social_integration_v246.gd`
Também execute os testes anteriores `test_npc_social_v241.gd`, `test_npc_groups_v244.gd`, `test_npc_affinity_fps_v243.gd`, `test_npc_contextual_v245.gd`.

## Teste manual
1. Sexta às 19h na taverna: aguarde uma conversa, confira falas alternadas e F9 (assunto, tempo restante, último resultado e contadores).
2. Interaja com participante durante uma fala; o encontro deve terminar e os demais retomar a rotina. Feche a interface e confirme a retomada do NPC selecionado.
3. Entre/saia rapidamente do mapa durante um encontro; não deve sobrar balão, pausa social ou teleporte.
4. Force uma mudança de horário/destino; confirme a prioridade da rotina. Salve/carregue durante conversa, verifique localização e caminho.
5. Ative o contador de FPS em Configurações > Interface; compare mesma região, câmera e horário com conversas ligadas e desligadas no F9. Não há meta de ganho de FPS verificada.

Escopo: conversas continuam locais ao mapa visitado, sem alteração de relacionamentos ou salvamento de sessões sociais. Ligação antiga com a fazenda ainda fora desta etapa. V2.5 tratará dos diálogos entre jogador e NPC.
