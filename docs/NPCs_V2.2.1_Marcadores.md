# NPC V2.2.1 — Marcadores no editor

Base: FazendaRPGv0.9. Não modifica mapas, personagens, saves, rotinas, interfaces ou interação manual da V2.1.5.

## Uso no Godot

Abra o mapa desejado no editor e arraste as cenas de `res://scenes/npcs/markers/` do painel FileSystem para o cenário. Posicione os pontos no chão, onde os pés do NPC devem ficar. Não é necessário instanciar o NPC para configurar os marcadores.

| Cena | Cor no editor | Função |
|---|---|---|
| `npc_point.tscn` | Verde | Destino comum |
| `npc_activity.tscn` | Dourado | Destino com metadados de atividade |
| `npc_transition.tscn` | Azul | Destino com metadados de conexão |
| `npc_navigation_area.tscn` | Roxo | Área de navegação AStarGrid2D existente |

O desenho e os rótulos são exclusivos do editor. Não esconda o nó pelo ícone de olho: `NPCManager.find_point()` e a seleção de navegação exigem que os nós estejam visíveis em árvore durante a partida. Para esconder apenas o desenho, desligue `Show Editor Marker` ou `Show Editor Area`.

### Pontos

- `Map Id`: ID lógico do mapa (ex.: `farm`, `village`, `general_store`). Use o mesmo ID na área de navegação e nos pontos do mapa. Não é o nome visual do nó.
- `Point Id`: ID único dentro daquele mapa (ex.: `cece_start`, `lake_flowers`). O mesmo ID pode existir em mapas diferentes. Duplicatas no mesmo mapa não são resolvidas pelo gerenciador.
- `Marker Kind`: `point`, `activity` ou `transition`. As cenas já vêm com o tipo correto.
- `Activity Id`, `Facing`, `Activity Animation`, `Capacity`: configuração reservada para futuras rotinas; `keep` preservará a direção quando a integração for feita. A seta mostra a direção configurada no editor.
- `Target Map Id` e `Target Point Id`: descrevem a chegada de uma transição. Para criar a volta, posicione outro marcador no mapa de destino apontando para a origem.

### Área de navegação

Adicione uma única área por mapa lógico. Ajuste `Bounds` (posição e tamanho locais) para abranger a área caminhável, `Cell Size` (16 por padrão) e `Obstacle Mask` (camada física do cenário, 1 por padrão; deve coincidir com World Mask dos NPCs). Mantenha a escala 1 e rotação 0, inclusive nos pais. O sistema existente limita a grade a 32768 células. Não deixe pontos encostados em paredes ou fora da área. Ajustes avançados de navegação serão tratados na V2.2.2.

## Exemplo sem alterar os mapas atuais

No mapa de teste, configure um `NPCPoint` com Map Id `farm` e Point Id `test_npc_point`. Duplique e configure um `NPCActivity` com Point Id `test_flowers` e Activity Id `water_flowers`. Configure um `NPCNavigationArea` com Map Id `farm` e Bounds adequados ao terreno. Os nomes e cores devem aparecer no editor, mas não durante a partida.

A Cece posicionada manualmente continua interagindo sem depender desses pontos. Não ative Follow Schedule ainda só por ter criado os marcadores: os destinos da agenda ainda não foram definidos.

## Limites desta etapa

Os três tipos de ponto são `Marker2D` e entram no registro existente `npc_location_points` em execução. A área continua usando o mesmo algoritmo de navegação. Os campos extras são armazenados e expostos via `marker_data()`; ainda não executam atividades, orientam os personagens, reservam capacidade, tocam animações ou criam transições automáticas. Os vínculos de mapas antigos permanecem em `NPCDatabase.MAP_LINKS` até V2.2.3. Não há editor de horários nem depurador em jogo nesta entrega.

Teste adicional: `godot --headless --path . --script res://tests/test_npc_markers_v2_2_1.gd` (após importar os assets originais no Godot). O teste verifica registro, duplicatas, metadados, avisos e ausência de alteração do save. Validação visual dos desenhos deve ser feita pelo editor 2D.
