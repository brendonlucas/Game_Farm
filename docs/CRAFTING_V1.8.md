# Crafting V1.8 — Profissões

Atualização incremental sobre V1.7. Extraia na raiz de `project.godot`, substituindo os arquivos. Recomenda-se backup do projeto e dos mundos.

- Fabricação (manual/bancada), Metalurgia (fornalhas), Ferraria, Carpintaria e Culinária têm XP independente. Níveis 1–20; 100 XP para nível 2, +50 por nível seguinte; total de 10.450 XP até o máximo.
- XP fixo por execução bem-sucedida da receita (não por quantidade de produtos de uma execução). Lotes multiplicam o XP pelo número de execuções. Ao atingir o máximo, não há ganho adicional.
- Fornalhas concedem XP pela diferença de unidades concluídas em cada avanço, após registrar o estado. Coleta/cancelamento não concedem XP. Pedidos anteriores continuam válidos; unidades concluídas antes desta versão não recebem XP retroativo.
- O banco das 102 receitas conserva ingredientes, produtos, duração e estações da V1.7; apenas XP e requisitos foram modificados. São 37 receitas com requisito de profissão e 65 básicas. Os valores específicos dentro das faixas aprovadas são propostas iniciais de balanceamento.
- Habilidades > Profissões: selecione uma profissão para consultar nível, XP, receitas desbloqueadas e próximos requisitos. O tooltip apresenta a lista completa se houver mais de três receitas no próximo nível. As árvores demonstrativas permanecem intactas.
- Bancadas mostram nível e XP previsto para a quantidade escolhida; receitas bloqueadas por nível ficam acinzentadas no fim da lista, selecionáveis para consultar requisitos. O filtro Disponíveis as oculta. A fornalha ativa mostra nível/XP de metalurgia e mantém o contador em tempo real.
- Notificação de XP e nível com agrupamento de ganhos próximos; som de confirmação já existente ao subir de nível.
- `profession_xp` guarda XP total no mesmo snapshot do mundo que inventário e objetos. Níveis são derivados do total. Mundos anteriores iniciam no nível 1. O save continua sendo realizado pelo mecanismo existente (manual/autosave). No teste isolado F6 sem mundo salvo, a progressão persistente não é concedida; teste em um mundo criado/carregado.
- Não inclui XP geral, especializações, bônus passivos nem aquisição de projetos/livros. O suporte a receitas aprendidas permanece preparado.

## Testes
- Criar/carregar mundo e verificar as cinco profissões no nível 1.
- Fabricar 100 execuções de graveto (3 gravetos por execução, 1 XP por execução) ou combinações de receitas suficientes para subir de nível. Conferir que o nível geral não muda.
- Verificar requisitos de aspersores, barras e equipamentos avançados, cerca/baú reforçados, refeições elaboradas e bolo. Conferir ordenação e filtro.
- Iniciar várias fornalhas; observar XP ao concluir cada barra mesmo sem recolher. Coletar, cancelar e salvar/carregar um pedido parcial, conferindo que XP não é duplicado.
- Verificar que abrir bancadas não pausa o mundo e que o tempo de fabricação continua real.
- Testar a UI com receitas de quatro ingredientes e diferentes resoluções.
- Em projeto importado, executar `godot --headless --path . --script res://tests/test_profession_progress.gd` e o teste anterior `test_furnace_production.gd`.

Validação realizada nesta entrega: comparação estrutural do banco com V1.7, IDs e recursos, curva de XP e revisão estática dos pontos de integração. Godot não disponível no ambiente; compilação, layout e testes GDScript não foram executados.
