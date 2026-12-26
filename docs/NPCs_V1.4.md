# NPCs V1.4 — Rotinas e horários

Requer V1.1, V1.2, V1.3 e o relógio já existente. Extraia na raiz do projeto. Não substitui mapas, tilesets, interiores, project.godot ou formato do save. Nenhuma exclusão.

## Teste visual independente
Abra `scenes/tests/npc_schedule_demo.tscn` por F6 (sem partida ativa). A demonstração cria um estado temporário apenas em memória, com duas áreas lado a lado: vila e loja geral. Não grava arquivos de save. Usa o mesmo executor e os mesmos NPCs do jogo, com relógio simulado. Aguarde a caminhada terminar para observar a chegada.
- 1–5: 06:00, 08:00, 10:00, 18:00 e 21:00.
- Espaço: iniciar/pausar relógio simulado; →: avançar 30 minutos.
- C: alternar clima (ensolarado, chuva, tempestade, neve).
- D: alternar domingo/segunda; I: alternar inverno/primavera.

No jogo, F9 > NPCs mostra a agenda base, a agenda ativa, a meta e o estado da caminhada. Comandos manuais de movimento/reset pausam as rotinas de todos os NPCs até o botão Ativar / pausar rotinas ser acionado novamente. A pausa é temporária, não é gravada no save. O relógio da partida não é alterado pelo sistema de NPCs.

## Cadastro e regras
`NPCDatabase.gd`: `schedule` contém entradas em ordem crescente, começando às 06:00 (360 minutos). O horário de 00:00–02:00 continua no dia anterior (1440–1560). `schedule_rules` pode substituir a agenda inteira por regras com `id`, `priority`, `weekdays` (0=segunda, 6=domingo), `seasons`, `weather` e `schedule`. Filtros não fornecidos ou vazios valem para todos; filtros diferentes são combinados por E. Ganha a regra aplicável de maior prioridade; em empate, a primeira da lista. A agenda é resolvida pelo horário atual, sem repetir todas as atividades que passaram durante o sono ou salto de relógio.

Comerciante: casa 06:00, loja 08:00, praça 18:00, casa 21:00. Domingo: casa 06:00, praça 10:00, casa 20:00. Tempestade: casa o dia todo. Moradora: casa 06:00, praça 10:00, casa 20:00; inverno ensolarado: praça 12:00, casa 18:00. Chuva, tempestade ou neve: casa o dia todo. São exemplos provisórios, não horário oficial das lojas.

## Integração no mapa manual
1. Configure navegação e marcadores como no guia V1.3. IDs de mapa são independentes de caminhos de cenas. Neste exemplo usamos `village` e `general_store` (não o ID `village_general_store` do MapManager). O ID deve ser idêntico no cadastro, área de navegação, marcadores e atores.
2. Vila: `merchant_home`, `resident_home`, `town_square`, `general_store_door`. Loja geral: `store_entrance`, `merchant_counter`.
3. Instancie um `npc_actor.tscn` para `test_merchant` na vila e outro na loja, cada qual com seu map_id. Para `test_resident`, apenas na vila. Deixe preview_only desmarcado. O estado salvo garante que só o ator do mapa lógico atual apareça. Se mover os marcadores, os NPCs usam as novas posições.
4. Configure `MAP_LINKS` no cadastro para definir pares de mapas diretamente conectados, com marcador de saída e chegada. Não é necessário alterar MapManager. Um mapa é considerado carregado para rotinas se tem marcadores ou área de navegação visíveis na árvore. Se seu jogo mantém um mapa distante carregado e visível, as caminhadas podem continuar nele; não depende da câmera.

## Comportamento e limitações
`NPCManager` consulta o único TimeSystem do mundo ativo a cada 0,25 s, respeitando a pausa e `is_clock_stopped()`. Se o destino muda, a caminhada antiga é cancelada. Em mapa carregado, o NPC anda fisicamente via V1.3; a localização persistida muda só após chegada. Se o ponto/ator/rota falta, espera e tenta novamente (intervalo mínimo de 5 s por pedido). Se origem carregada e destino em outro mapa, caminha até a saída; depois troca o mapa lógico. Se destino carregado, aparece no marcador de chegada e caminha até a meta. Se ambos os mapas estiverem descarregados, simula diretamente o destino da agenda, sem custo de navegação, sem simular minutos exatos de viagem. Conexões físicas apenas diretas nesta versão, sem grafo de rotas multi-mapa. Nenhum NPC carrega um mapa por conta própria. Salvar no meio do percurso conserva o último ponto alcançado, como na V1.3. Amizade e outros campos do registro são preservados.

Ainda não há diálogo, controle de expediente comercial, festivais, rotinas por eventos narrativos ou ocupação exclusiva dos pontos. O mapa real não foi alterado; configure os marcadores e atores quando estiver pronto.

## Testes
`godot --headless --path . --script res://tests/test_npc_schedule_v1_4.gd`
Inclui limites de horário, após meia-noite, domingo, inverno, prioridade de clima, simulação descarregada, pausa, ida e volta pela porta e preservação dos dados. Godot indisponível no ambiente de criação: teste não executado; verificar no editor.
