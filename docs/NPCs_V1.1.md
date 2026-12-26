# NPCs V1.1 — Fundação

Patch incremental baseado na Economia V1.11 e na Vila V1.11. Não modifica a cena da vila, TileSets, MapManager, PlayerManager ou regras de comércio. Os NPCs de teste não aparecem automaticamente na partida.

## Instalação
Extraia os arquivos na raiz do projeto. O `project.godot` incluído acrescenta apenas o autoload NPCManager ao arquivo conhecido do projeto. Se você alterou suas configurações desde então, **não substitua project.godot**: em Projeto > Configurações do Projeto > Globais/Autoload, adicione `res://autoload/NPCManager.gd` com nome `NPCManager`, habilitado, depois de `Saves`.

Se você também modificou DeveloperMenu.gd, preserve suas alterações ao integrar a nova aba NPCs. O patch inclui a versão baseada em Economia V1.10, a última alteração conhecida desse script.

## Testar
- F6 em `scenes/tests/npc_foundation_demo.tscn`: demonstração independente, dois marcadores de NPC. Não altera o save.
- Partida normal > F9 > NPCs: inspecione cadastro/estado, marque conhecido, mude o destino lógico para a praça ou restaure o NPC de teste. Salve normalmente para persistir as mudanças; nenhuma operação da aba grava o disco diretamente.
- Teste automatizado: `godot --headless --path . --script res://tests/test_npc_foundation_v1_1.gd`. Não grava mundos no disco.

## Preparar seu mapa manual (opcional)
Crie um Node2D chamado PontosNPC, adicione Marker2D e anexe `scripts/npcs/NPCLocation.gd`. No Inspector informe `map_id` e `point_id`. O nome do nó pode ser diferente do identificador. O par mapa/ponto deve ser único. O marcador indica o pé do NPC, e não o centro do sprite.

IDs provisórios:
- `village / merchant_home`
- `village / resident_home`
- `village / town_square`
- `general_store / merchant_counter`

Não é necessário adicionar esses marcadores agora. Outros IDs serão definidos quando o mapa e os NPCs definitivos forem escolhidos. O mapa lógico é independente do caminho do .tscn.

Para testar uma representação no seu mapa, coloque um Node2D com `NPCController.gd` sob uma camada Y-sort, preencha `npc_id` e `map_id` (e deixe `preview_only` falso). Ele exibe um marcador quando o NPC lógico está naquele mapa e o ponto é encontrado. Ainda não tem navegação, colisão ou sprite final. Atualize a representação com `refresh()` se mudar os pontos durante a execução; a movimentação, o gerenciamento de instâncias e os mapas ativos serão integrados posteriormente.

## Dados
`Saves.current.npc_system` guarda versão 1 e dicionário `characters` por ID. Os dados estáticos ficam no NPCDatabase, incluindo rotinas em minutos desde meia-noite. O manager inicializa registros ausentes de saves antigos, conserva IDs desconhecidos e rejeita versões incompatíveis. Os dados retornados são cópias. Não há ganho real de amizade, romance, diálogo, presentes, trabalho ou execução automática das rotinas nesta fase.
