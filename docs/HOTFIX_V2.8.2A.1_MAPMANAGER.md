# FazendaRPG — Hotfix V2.8.2A.1

## Correção
Arquivo: scripts/maps/MapManager.gd
Função: try_start_npc_event
Linha na base V2.8.1B: 968

Antes:
    var selected := NPCManager.relationship_event_by_id(id, ctx, event_id, trigger)
Depois:
    var selected: Dictionary = NPCManager.relationship_event_by_id(id, ctx, event_id, trigger)

## Base
MapManager.gd extraído da cópia da V2.8.1B, com correção de uma linha.
Aplique após V2.8.1B (e os patches posteriores, desde que não tenham modificado esse arquivo).

## Cuidados
Se você alterou MapManager.gd manualmente, NÃO sobrescreva o arquivo inteiro.
Aplique apenas a alteração da linha indicada (ou compare a diferença no arquivo docs/MapManager_V2.8.2A.1.patch).
Faça backup antes. O hotfix não exclui arquivos e não altera cenas, mapas .tscn, sprites ou saves.

## Testes realmente executados
- Verificação estática: presença da linha corrigida e substituição única: APROVADO.
- Comparação: somente uma linha de código alterada: APROVADO.
- ZIP: teste de integridade CRC: APROVADO.
- Godot 4.8: NÃO EXECUTADO (executável indisponível neste ambiente).

## Limitações
O erro de inferência mostrado na linha 968 foi corrigido no texto fonte. Se houver erros anteriores de compilação no NPCManager ou dependências, eles exigirão diagnóstico separado.
