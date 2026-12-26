# V2.3.4 — Astrid e Patrícia Almeida

Base: V2.3.3 Macedo, com os patches anteriores aplicados. Extraia na raiz. Sem exclusões.

## Marcadores editáveis
- `scenes/npcs/markers/village_npc_layout.tscn`: `almeida_house_door`, `atelier_door`, `astrid_square`, `patricia_square`.
- `scenes/world/regions/forest.tscn`: `forest_mountain` (NPCPoints).
- `scenes/world/regions/mountain.tscn`: `NPCNavigationArea`, `mountain_forest`, `astrid_lookout` (NPCPoints).
- `scenes/world/village/interiors/tavern.tscn`: `astrid_tavern`.
Se modificou localmente essas cenas, NÃO substitua seus mapas: importe as novas instâncias/marcadores e os respectivos ExtResources; preserve IDs e conexões. O terreno e as passagens do jogador não foram alterados.

## F9
- Astrid: `atelier / astrid_work`, `mountain / astrid_lookout`, `tavern / astrid_tavern`, `almeida_house / astrid_music`.
- Patrícia: `atelier / atelier_counter`, `almeida_house / patricia_guest`.
- Elizabeth: `almeida_house / elizabeth_guest`.

Dias 2, 4 e 6 (terça, quinta e sábado) às 17h: Astrid inicia deslocamento ao mirante; 21h30 começa retorno. Sexta 19h: taverna. Quinta 14h e sábado 10h: encontro de Patrícia e Elizabeth na casa das Almeida, sem obrigar chegada simultânea. Domingo: atividades compartilhadas. Chuva/neve substituem lazer externo; tempestade mantém ambas em casa. Visitas da Elizabeth no sol/chuva foram redirecionadas à casa; a agenda de neve existente foi preservada.

Os horários são escolhas de implementação. Mirante provisório no mapa da montanha existente, sem decoração externa. Ateliê acessível pelo F e com postos de costura; ainda não existe catálogo de roupas nem sistema de vendas para ele. Atividades usam idle quando não há animação dedicada. Os IDs antigos de início e visita foram mantidos para saves existentes.

Teste headless (quando Godot estiver disponível): `godot --headless --path . --script res://tests/test_npc_almeida_v234.gd`. Verificações estáticas realizadas: 6.776 combinações de dia, clima e horário; três pares de transições; acessibilidade aproximada dos 19 marcadores internos com raio 12 px. Não houve execução no Godot neste ambiente.
