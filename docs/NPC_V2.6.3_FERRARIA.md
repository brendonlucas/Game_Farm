# V2.6.3 — Encomendas da ferraria
Base: V2.6.1/2. Extraia na raiz, substituindo os arquivos. Nenhuma exclusão.

Entre na ferraria durante atendimento, abra a loja e clique em **Melhorar ferramentas**. Selecione uma ferramenta na mochila ou barra de atalhos. O serviço consome a ferramenta, três barras do próximo material e a taxa de mão de obra. Uma encomenda por mundo. Desconto da V2.6 aplicado apenas à mão de obra, baseado na amizade com Eduardo. Luna atende quando o sistema comercial existente autorizar a substituição. A fabricação nas bancadas permanece independente.

| Melhoria | Taxa base | Viradas de dia | Corações |
|---|---:|---:|---:|
| Cobre → ferro | 150 G | 1 | 0 |
| Ferro → ouro | 350 G | 2 | 4 |
| Ouro → mithril | 650 G | 2 | 6 |
| Mithril → diamante | 1200 G | 3 | 8 |

São parâmetros iniciais. Prazo avança em viradas reais do calendário do jogo (incluindo dormir e avançar dia pelo F9), não ao abrir a loja ou editar a data diretamente. Dias de folga também contam; retirada durante atendimento. O regador é devolvido cheio, usando capacidade existente do nível. Não há cancelamento nem taxa de retirada. A encomenda pronta permanece guardada se o inventário estiver cheio. Saves antigos sem encomenda continuam válidos. Salve normalmente após contratar/retirar. Não é necessário criar novo mundo.

Testes: encomenda com material insuficiente; ferramenta na hotbar; desconto; salvar/carregar; avançar dia; retirar com inventário cheio; tentar retirar duas vezes. Auditoria estática: `python tests/audit_tool_upgrade_v263.py`. Teste Godot: `godot --headless --path . -s res://tests/test_tool_upgrade_v263.gd` (não executado neste ambiente).
