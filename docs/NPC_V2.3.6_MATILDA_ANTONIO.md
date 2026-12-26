# V2.3.6 — Matilda e Antônio

Base: V0.9 + patches em ordem até V2.3.5. Extraia na raiz. Sem exclusões, sem alterações nos tiles das regiões. Se editou `scenes/npcs/markers/village_npc_layout.tscn` ou `scenes/world/village/interiors/tavern.tscn`, faça merge dos novos nós, preservando as posições locais. Na taverna também é necessário importar a textura nova e ajustar `load_steps` caso faça merge manual.

## Rotinas
Matilda: segunda folga, terça–domingo 17:00–00:00; preparação antes do expediente. Chuva/neve mantêm expediente; tempestade fecha a taverna. Às sextas e sábados, após fechamento, Matilda e Antônio têm pontos distintos na sala do andar superior. São apenas agendas, sem evento narrativo, sem restrição de acesso privado implementada. Antônio: prefeitura seg–sex, 09:00–12:00 e 13:00–18:00 como base; terça visitas comerciais, quarta praça, quinta escritório privado; sexta/sábado visita à taverna, domingo jardinagem/descanso. Clima forte substitui saídas; horários exatos propostos para esta implementação.

## Cenas e pontos
- Vila: `antonio_house_door`, `town_hall_door`, pontos de visita e lazer. Ajuste posições quando houver construções definitivas.
- `tavern.tscn`: `matilda_stairs` (528,144), `matilda_prep`, `antonio_tavern`. Pressione F perto da escada para subir; saia pela área inferior do andar superior para voltar à taverna, perto da escada. Saída inferior da taverna volta à vila.
- `matilda_house.tscn`, `antonio_house.tscn`, `town_hall.tscn`: interiores 576x384, mobiliário independente, colisões, navegação e câmera.
- F9: `matilda_house/matilda_home`, `town_hall/antonio_office`, `antonio_house/antonio_private_office`, `tavern/tavern_counter`.

## Testes manuais
- Terça 16:50–17:10: Matilda deve chegar ao balcão e habilitar comércio às 17h quando presente. À meia-noite o comércio fecha. Segunda e tempestade fechados.
- Suba/desça a escada; confirme que o NPC não é duplicado e que a viagem continua. Salve no andar superior e recarregue. Sair da taverna retorna ao ponto externo.
- Force Antônio da prefeitura à residência da Matilda no F9; confira o trajeto intermediário pela vila e pela taverna.
- Verifique os pontos externos no seu mapa; são provisórios.
- Teste automatizado incluído: `godot --headless --path . -s res://tests/test_npc_matilda_antonio_v236.gd` após importar o projeto. Não executado neste ambiente (Godot indisponível).

Validação estática: 6776 combinações de dia/clima/minuto para os dois NPCs; destinos, três pares de transições, referências dos novos recursos e conectividade aproximada dos novos pontos internos usando raio de 12 px e grade de 4 px. Não substitui teste físico no Godot.
