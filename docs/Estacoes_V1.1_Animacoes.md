# FazendaRPG — Estações V1.1

Instalação: extrair na raiz do projeto sobre Estações V1.0.2 (e Armazenamento V2.0.2). Deixe a engine importar os novos atlas. A arte simplificada original, dimensões, colisões, inventário e formato do save permanecem inalterados.

- 12 atlas com 8 quadros (0,11 s por quadro), em resolução nativa. Os quadros foram derivados da arte aprovada, com alterações locais. Os efeitos não movimentam a base física.
- Fornalhas: animação enquanto `pending > 0`; indicador quando `ready > 0`, independentemente de ainda existir produção. A fornalha II tem fumaça adicional. Ao parar, volta à sprite inativa. A apresentação é reconstruída a partir do estado existente ao carregar o mapa.
- Bancada, ferreiros, carpintaria e culinária: uma sequência de 0,88 s após fabricação instantânea bem-sucedida, sem mudar o tempo real do craft. O som de confirmação existente é mantido. Não há novos sons nesta versão.
- As cinco máquinas ainda não processam materiais. A API `set_processor_visual(id, active, ready)` apenas altera a apresentação; será chamada pelo futuro sistema de processamento. Nenhum item ou estado de produção é criado por esta API.
- Sombras nos dois baús: reutiliza a textura e o cálculo de sombra de contato existentes, sem mudar a geometria ou cores.
- Os atlas não alteram ícones de inventário nem arquivos de saves.

## Testes
Após importar os arquivos no Godot, execute `godot --headless --path . --script res://tests/test_station_visuals.gd` e `godot --headless --path . --script res://tests/test_station_shadows.gd`. Os scripts foram incluídos, mas não executados no ambiente de criação (engine indisponível).

Verifique no jogo: fabricar em uma bancada, iniciar e cancelar produção na fornalha, recolher barras, salvar e carregar durante a produção, pausar e retornar, abrir/fechar baús com diferentes cores. As sombras devem permanecer imóveis; as máquinas ainda ficam estáticas no jogo até a integração do processamento. A prévia GIF mostra os quadros ativos das 12 estações, inclusive os processadores futuros.
