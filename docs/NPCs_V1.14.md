# NPCs V1.14 — revisão e otimização

Requer V1.1–V1.13.2. Extrair na raiz do projeto. Não sobrescreve project.godot, MapManager, mapas, tilesets ou saves.

- A rota intermediária (ex.: loja → vila → fazenda) preserva a meta final no estado de rotina, evitando cancelamento a cada atualização de 0,25 s.
- Reconstrução da grade por falha de percurso limitada a uma a cada 3 s por área; `invalidate()` continua disponível para alterações reais de cenário.
- F9 não atualiza a ficha de NPC enquanto fechado; sinais de mudança são agrupados até a próxima chamada diferida. Atualização ao abrir.
- Diagnóstico no F9: marcadores ausentes/duplicados, áreas de navegação ausentes/duplicadas e instâncias de ator ausentes/duplicadas do NPC selecionado. Mapas descarregados são identificados como simulação lógica. Não testa todas as rotas, nem garante que colisões estejam corretas.
- Agendas consultam diretamente a definição somente leitura e evitam copiar a ficha inteira a cada tick.

## Testar
Abra F9 > NPCs > Atualizar informações. Use as cenas de teste anteriores (navegação, rotinas, diálogos e casamento). Para o teste novo, com o Godot no PATH e o projeto importado:

`godot --headless --path . --script res://tests/test_npc_polish_v1_14.gd`

Teste de regressão incluso; não executado nesta entrega. Faça backup de seu projeto e preserve alterações próprias em DeveloperMenu.gd caso existam. O diagnóstico é leitura do estado carregado, não altera os dados do personagem. As cenas e os NPCs definitivos dependem dos marcadores no mapa manual.
