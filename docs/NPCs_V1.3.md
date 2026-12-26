# FazendaRPG — NPCs V1.3 / Movimentação e navegação

Requer V1.1 e V1.2. Extraia na raiz. Nenhuma alteração em project.godot, mapas, tilesets, lojas ou saves anteriores. Nenhuma exclusão.

## Teste isolado (F6)
Abra `scenes/tests/npc_navigation_demo.tscn`.
- 1: dois NPCs caminham até a praça/jardim, contornando obstáculos.
- 2: retornar às casas.
- 3: tentar alcançar marcador bloqueado (deve falhar sem teleporte).
- Espaço: parar no local atual.
- R: mostrar/ocultar linhas das rotas.
A cena usa `preview_only = true`, não grava dados do mundo. As cenas anteriores continuam disponíveis.

## Como usar no mapa manual
1. Adicione um Node2D chamado NavigationNPC e anexe `scripts/npcs/NPCNavigationArea.gd`.
2. Configure `map_id` (ex.: village) e `bounds` (retângulo em coordenadas locais cobrindo a área caminhável). O nó e seus ancestrais devem ter escala 1 e rotação 0. Uma área ativa por map_id.
3. Configure `obstacle_mask` (padrão camada 1) e `cell_size` (16 px por padrão; 8 px permite passagens mais estreitas, mas aumenta o custo). Limite de 32768 células por área. Só a área realmente caminhável deve ser incluída; lugares inacessíveis precisam de colisão. As colisões dos TileMapLayers, StaticBody2D etc. nessa máscara são amostradas ao pedir a primeira rota.
4. Adicione Marker2D com `scripts/npcs/NPCLocation.gd`; preencha `map_id` e `point_id` como antes. Pontos devem ficar livres de colisões e afastados de paredes. A grade é conservadora: com célula de 16 px e raio dos pés de 8 px, pode ser necessário aumentar a distância ou reduzir a célula. Não há ajuste automático para um ponto vizinho.
5. Instancie `scenes/npcs/npc_actor.tscn` sob um Node2D com y_sort_enabled, configure `npc_id`, `map_id`, `world_mask` igual a obstacle_mask e `walk_speed`. Deixe `preview_only` desmarcado no mapa real. NPCs antigos que receberam o script diretamente em um Node2D devem passar a usar CharacterBody2D (ou substituir pela cena pronta); a demo antiga já foi migrada.
6. O ator aparece no ponto lógico atual, se o marcador estiver carregado. Para teste, F9 > NPCs > Caminhar à praça. Feche o menu para o tempo/física continuarem. O botão lógico anterior continua para depuração.

## API
`NPCManager.request_walk(id, map_id, point_id, activity)` solicita deslocamento no mesmo mapa. true significa pedido aceito, não chegada confirmada. `navigation_status(id)` consulta estado. `active_actor(id)` devolve ator ativo único ou null. `walk_finished(point_id, success, reason)` sinaliza conclusão ou falha. `cancel_walk()` interrompe sem mudar o destino persistido. O `set_location` anterior continua sendo reposicionamento lógico imediato, não caminhada. A posição persistida é a do último destino alcançado; se salvar no meio de uma caminhada, o NPC retorna ao último destino salvo ao recarregar. Não há alteração no formato do save. Uma troca de mundo interrompe a caminhada.

Rotas AStarGrid2D ortogonais e compartilhadas; primeira consulta constrói a grade por colisões e reutiliza depois. `invalidate()` permite atualizar após mudanças de cenário. Colisão física do pé de raio 8 px com a máscara do mapa. Personagens móveis CharacterBody2D não entram na grade; podem bloquear temporariamente a caminhada física. NPCs estão na camada 0 nesta fase, logo não bloqueiam o jogador nem uns aos outros. Se não houver caminho ou houver bloqueio, tentam recalcular até 3 vezes e falham sem teleporte. Não há simulação entre mapas nem rotinas de calendário nesta versão. A grade não deve ser usada em áreas enormes sem ajustar a extensão/resolução; o primeiro cálculo síncrono pode custar um frame.

## Teste automatizado (não executado no ambiente de criação)
`godot --headless --path . --script res://tests/test_npc_navigation_v1_3.gd`
Verifica dois trajetos, destino bloqueado, persistência só na chegada, isolamento de preview e troca de mundo. Testar no Godot após extrair.
