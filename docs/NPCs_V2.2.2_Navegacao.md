# NPC V2.2.2 — Navegação nos mapas personalizados

Base: FazendaRPGv0.9 + patch V2.2.1. Não substitui cenas dos personagens, mapas, interfaces ou assets.

## Teste rápido pelo editor

1. Abra o mapa de teste (`farm`). Se já tiver uma área de navegação nesse mapa, use a existente; caso contrário, adicione `res://scenes/npcs/markers/npc_navigation_area.tscn`.
2. Configure Map Id como `farm`, Bounds para cobrir o chão e Cell Size como 16 (ou 8 para corredores menores, respeitando o limite de 32768 células). Obstacle Mask deve coincidir com World Mask do NPC, normalmente camada 1.
3. Agent Radius deve cobrir a colisão física dos pés. Para CircleShape2D, use pelo menos o Radius da forma multiplicado pela escala global da colisão; por exemplo, raio 8 e escala 1 → 8. Para retângulo/cápsula, cubra a distância até o canto mais distante do retângulo envolvente. O padrão 8 preserva o comportamento dos atores antigos. Se a forma for maior, ajuste a área; não é necessário alterar a colisão.
4. Adicione `npc_point.tscn` ou `npc_activity.tscn` ao chão, distante de obstáculos. Map Id `farm`, Point Id `cece_test`. Em um marcador de atividade, Facing `up` ou outra direção (keep mantém a última direção).
5. Na instância da Cece no mapa (nó principal), mantenha Use Scene Spawn ligado e Follow Schedule desligado. Preencha Manual Test Destination com `cece_test`.
6. Execute o jogo e observe a caminhada. O NPC tenta uma vez iniciar o caminho após a inicialização, contorna colisões do cenário e para com os pés no marcador. Pode conversar com ele após a chegada; abrir a interação no meio cancela a caminhada, conforme comportamento existente. Para repetir, reabra o mapa ou reinicie o teste.
7. Esvazie Manual Test Destination ao terminar. Com o campo vazio, o NPC manual continua parado onde foi colocado, como antes.

O teste manual não altera a posição lógica, amizade, presentes ou rotinas no save. O mapa físico é obtido pelo sistema da V2.1.5; o Map Id original da cena individual pode continuar `village` quando ela é colocada na fazenda.

## Implementação

A grade AStarGrid2D existente continua compartilhada por mapa, usando colisões físicas reais, sem exigir desenho de caminhos. O raio de segurança é configurável por área; o algoritmo permanece conservador (considera a célula inteira), sem diagonais. Os atores caminham a partir do centro de CollisionShape2D e alinham os pés ao destino; o corpo, a sprite e o deslocamento da colisão não são redimensionados. Chegadas de agenda, balcão e alcance de diálogo usam a mesma referência dos pés. A grade é invalidada se sua transformação mudar. Obstáculos dinâmicos ainda dependem do mecanismo de nova tentativa/invalidação existente.

## Diagnóstico

Propriedade `navigation_status` no Inspector remoto / saída de depuração:

- `missing_or_duplicate_point`: o Point Id não existe ou está duplicado naquele mapa.
- `missing_or_duplicate_navigation`: falta uma área ativa ou há duas áreas com o mesmo Map Id.
- `obstacle_mask_mismatch`: Obstacle Mask não coincide com World Mask.
- `agent_radius_too_small`: a área precisa de um Agent Radius maior para a colisão física do NPC.
- `no_path`: destino bloqueado, fora dos Bounds ou caminho não encontrado pela grade. Verifique também o tamanho das células e a distância dos obstáculos.
- `blocked`: movimento impedido por colisão após as novas tentativas.
- `arrived`: destino atingido.

Ainda não implementa troca de mapas por marcadores, animações de atividades, capacidade, editor de rotinas ou depurador interativo. A grade é construída sob demanda de forma síncrona, portanto áreas enormes podem ter custo inicial. Mantenha uma área por mapa e configure apenas os limites necessários. Nenhuma cena individual foi alterada.

## Testes disponíveis

Após importar os assets originais no Godot, execute a partir da raiz do projeto:

```
godot --headless --path . --script res://tests/test_npc_custom_navigation_v2_2_2.gd
godot --headless --path . --script res://tests/test_npc_navigation_v1_3.gd
godot --headless --path . --script res://tests/test_npc_manual_placement_v2_1_1.gd
```

O teste novo verifica desvio de parede, deslocamento da colisão, raio insuficiente, destinos ausentes/duplicados, orientação final, interação manual e preservação do registro social. Não foi executado neste ambiente por ausência do Godot e dos assets definitivos.
