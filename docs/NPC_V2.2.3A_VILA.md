# NPC V2.2.3A — Vila preparada

Base: V0.9 + V2.2.1, V2.2.2, V2.2.2.1, V2.2.2.2, V2.2.2.3.

## Editor
Abra `scenes/world/regions/village.tscn` (a vila usada na partida, não a demonstração `scenes/world/village.tscn`). Expanda `NPCPoints/VillageNPCLayout`. Os filhos são editáveis (se necessário, clique direito na instância → Editable Children/Filhos editáveis). Reposicione cada marcador azul ao lado da porta, em chão caminhável. Os pontos provisórios de animais e carpintaria ainda precisam ser ajustados conforme os prédios definitivos. Os marcadores verdes são pontos iniciais; os amarelos, atividades. Não altere os IDs sem atualizar os pares de chegada e catálogo legado. A área de navegação é única por mapa.

Se você editou a vila depois da V0.9, **não substitua sua cena**: extraia os outros arquivos e arraste `scenes/npcs/markers/village_npc_layout.tscn` para o nó `NPCPoints` do seu mapa (uma única instância, posição 0,0).

## Interiores
`scenes/world/village/interiors/`: `cece_house`, `general_store`, `tavern`, `animal_shop`, `blacksmith`, `carpentry`. F6 abre uma prévia visual de cada interior; F5 inicia a partida. No mapa da vila, aproxime-se dos marcadores azuis e pressione a tecla de interação (F). Para sair, caminhe até a soleira inferior. A casa não tem loja. Os catálogos comerciais permanecem como estavam. Móveis são nós separados; as áreas de colisão usam a propriedade metadata/footprint existente, gerada no _ready da sala.

## NPCs
Esta entrega prepara o cenário, pontos e ligações diretas. Os marcadores são consumidos pelo sistema legado de rotinas quando existirem atores gerenciados. Não ativa rotinas definitivas, não cria cópias de NPCs nem altera cenas individuais. A criação/remoção automática de instâncias, teste manual entre mapas e simulação completa fora do mapa ficam para V2.2.3B. Não confundir a entrada do jogador com a travessia automática do NPC. Os campos de atividade e animação seguem preparatórios. A loja de pesca continua na praia, fora deste pacote.

## Verificação
Teste entrada/saída nos seis locais, teste de caminhada no mapa, interação e retomada de caminhada anteriores. Teste automatizado incluído para cenas e marcadores. Godot não executado neste ambiente.
