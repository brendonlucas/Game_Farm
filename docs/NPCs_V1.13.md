# NPCs V1.13 — Casamento e convivência

Requer todos os patches anteriores de NPCs até V1.12. Extraia na raiz do projeto. Nenhuma cena da vila/fazenda, preço, inventário ou formato de save foi substituído. Os campos novos são opcionais em saves antigos. Não há arquivos a remover.

## Regras provisórias
- NPC adulto romanceável, namoro exclusivo, 14 corações (3500 pontos), evento romântico requerido no cadastro `marriage_requires` (moradora: `resident_future`, que exige `resident_quiet`). Pedido a partir do dia seguinte ao início do namoro.
- Pedido confirmado registra noivado e dia absoluto da cerimônia = hoje + 3. Cancelar o noivado volta ao namoro, mantendo afinidade. Novo pedido só no dia seguinte.
- A cerimônia é uma sequência de falas iniciada por conversa, disponível a partir da data marcada, sem perda se o jogador não comparecer no primeiro dia. Só finalizar todas as falas registra casamento; Esc mantém noivado. Não há cobrança, item de aliança, festa visual, filhos ou divórcio nesta etapa.
- Noivado e casamento mantêm 14 corações, presentes e conversas. Nenhuma recompensa automática de afinidade pelo casamento. Estado e datas persistem por mundo. F9 exibe o estado e o diagnóstico da residência.

## Demo isolada
Abra `scenes/tests/npc_marriage_demo.tscn` com F6, sem jogo ativo. WASD, aproxime-se da moradora, F. L prepara 10 corações, declare sentimentos e confirme. Feche a conversa, N avança um dia, K eleva a 14 corações e conclui os eventos de pré-requisito quando elegíveis (tempo limpo, 10h, moradora na vila). F, pedir em casamento e confirmar. N três vezes, F e Realizar cerimônia (confirmar e concluir todas as falas). H ativa rotinas. A moradora caminha da vila até o marcador de saída e reaparece na fazenda de teste; T alterna 10h/19h, C altera clima. R restaura personagens. A demo não escreve em disco. Se K não concluir eventos, retorne ao tempo limpo e 10h e pressione novamente antes de ativar as rotinas.

## Integração manual no mapa real
O sistema não cria uma casa ou posição arbitrária no mapa atual. Até a instalação da configuração abaixo, o casamento é salvo e o NPC conserva a agenda antiga. O mapa farm precisa permanecer carregado na sessão, como no MapManager atual.

1. Crie três Marker2D com `scripts/npcs/NPCLocation.gd`, `map_id = farm`, `point_id` respectivamente `spouse_home`, `spouse_yard` e `village_gate`. Use posições transitáveis para os pés. O primeiro é o local de repouso (externo provisório, não um interior); o segundo é o local de lazer no quintal; o terceiro é a saída para a vila.
2. Adicione um Node2D com `NPCNavigationArea.gd`, `map_id = farm`, bounds cobrindo a região navegável, cell_size 16 (ou maior conforme mapa), obstacle_mask compatível com o ator. Evite sobrepor paredes aos marcadores. A grade tem limite de 32768 células.
3. Instancie `scenes/npcs/npc_actor.tscn` sob um nó Y-sort da fazenda, `npc_id = test_resident`, `map_id = farm`. Um ator por NPC e mapa, sem preview_only. Ele aparece apenas quando o registro lógico estiver na fazenda. Repita a configuração para futuros NPCs romanceáveis.
4. Na vila manual, configure o marcador `farm_gate` (map_id = village) e sua área de navegação; mantenha os marcadores da agenda original e o ator da moradora no mapa. `NPCDatabase.MAP_LINKS` já liga farm/village nos dois sentidos. O ator da fazenda deve ficar na região farm, nunca com map_id village. Os atores ocultos são filtrados pelo controlador.
5. A agenda conjugal preserva trabalho original; lazer diurno no quintal, passeio entre 12h e 17h quando a agenda original prevê lazer e o tempo está limpo, repouso pela manhã/noite e no mau tempo. Não muda nem pausa máquinas. Não há ajuda automática nas plantações. F9 indica se os marcadores, área e ator foram encontrados.

Teste `tests/test_npc_marriage_v1_13.gd` com Godot 4 (mesma versão do projeto): `godot --headless --path . --script res://tests/test_npc_marriage_v1_13.gd`. Inclui regras, cancelamento de modal, cerimônia atrasada, mudança de estação, cap, rotina e isolamento de mundos. Não executado neste ambiente (Godot indisponível). Testar também navegação física no F6 e os testes V1.11/V1.12.
