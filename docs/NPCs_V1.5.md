# NPCs V1.5 — Diálogos

Requer os patches NPCs V1.1–V1.4 e Vila V1.9 (MapManager). Extraia na raiz do projeto. Nenhum arquivo de mapa, tileset, interior ou project.godot é alterado. Nenhuma exclusão.

IMPORTANTE: o MapManager.gd incluído parte da versão Vila V1.9. Se você o modificou para o seu mapa manual, faça backup e mescle apenas as alterações indicadas abaixo, em vez de substituir seu script. Os dados de diálogo são independentes do layout.

## Teste por F6
Abra `scenes/tests/npc_dialogue_demo.tscn` diretamente. O laboratório usa estado temporário em memória, sem gravar saves e sem precisar do mapa definitivo.
- WASD: mover o marcador do jogador até um NPC.
- F: conversar quando estiver dentro do raio de 56 px e sem parede entre os pés.
- Espaço, Enter, F (ou tecla configurada de interação) e botão da janela: revelar texto, avançar e concluir.
- Esc/Fechar: cancelar sem registrar a conversa.
- C: alternar clima; I: inverno/primavera; T: 10h/19h.
- B: alternar amizade de teste entre 0 e 300; R: restaurar NPCs de teste.

Conclua a apresentação inicial e altere o contexto para testar falas diferentes. A introdução tem prioridade máxima. Em situações especiais, a regra de maior prioridade continua sendo escolhida mesmo se você já conversou nesse dia. As falas de repetição diária só se aplicam quando não houver regra mais específica. A demo não executa agendas nem altera o relógio real.

## Partida normal
Instancie atores e marcadores de acordo com os guias V1.3 e V1.4 no mapa manual. O NPC precisa estar visível, não ser preview_only, corresponder ao mapa lógico e ser o único ator ativo de seu ID. A interação usa a ação remapeável `interact`. O MapManager mantém prioridade para balcões, portas e saídas. Interiores comerciais identificados pelo MapManager como `village_<id>` são convertidos para o ID lógico `<id>` usado no cadastro. Não há spawn automático no mapa que você está construindo; configure os atores e seus destinos ao terminar.

A conversa pausa a árvore e portanto o relógio, os deslocamentos e demais sistemas que obedecem à pausa. A interface continua processando; ao fechar ou descarregar, libera a pausa que adquiriu. O NPC olha para o jogador e fica em idle durante a conversa. Seu percurso não é cancelado. O jogador permanece parado. Nenhum ganho de amizade, presente, escolha ramificada ou evento narrativo é concedido nesta etapa. O F9 exibe o último diálogo concluído e o dia.

## Cadastro
`NPCDialogueDatabase.gd`: cada NPC tem regras com `id`, `priority` e `lines` (Array de falas). Filtros opcionais: `met`, `min_friendship`, `activities`, `weather`, `seasons`, `weekdays` (0 segunda, 6 domingo), `from_minute` inclusivo, `until_minute` exclusivo, `same_day`. Todos os filtros presentes precisam ser atendidos. A regra válida de maior prioridade vence; empates mantêm a primeira. Inclua uma regra sem filtros como fallback. Contexto inválido não seleciona filtros temporais/climáticos. Exemplo de prioridade: apresentação 100, clima 45–60, amizade 40, rotina/horário 20–30, repetição 10, fallback 0 (a prioridade exata é individual).

O retrato opcional fica em `NPCDatabase.gd` (`portrait`), com fallback para o frame frontal. Os dois retratos provisórios são recortes 24x24 dos sprites V1.2. O visual da caixa é construído em código com moldura marrom, painel bege e botões. A velocidade de revelação é 45 caracteres/s. Os textos ainda são provisórios.

`NPCManager.complete_dialogue()` atualiza somente `met`, `last_dialogue_id` e, se o calendário for válido, `last_dialogue_day`. Campos são opcionais, sem migração nem alteração da versão do save. Só registrar após a última fala concluída; cancelamento não altera registro. A gravação em disco ocorre no fluxo de save já existente. Relacionamento e localização ficam intactos.

## Mesclar MapManager personalizado
Compare com o arquivo fornecido: novos preloads `NPC_DIALOGUE` e `NPC_INTERACTION`, inclusão de NPC em `has_nearby_entrance()`, alternativa de prompt em `_process` após as portas, alternativa de ação em `_input`, e os métodos `_near_npc_dialogue()` e `_open_npc_dialogue()` no final. Preserve o restante do seu MapManager e adapte IDs de mapas se necessário. Os demais scripts novos não exigem novos autoloads.

## Teste automatizado
`godot --headless --path . --script res://tests/test_npc_dialogue_v1_5.gd`
Inclui seleção de regras, prioridade, repetição por dia, fallback sem relógio, proximidade, mapa diferente, obstrução por parede, cancelamento, conclusão, save em memória e liberação da pausa. O Godot não está disponível no ambiente de criação: a execução real da cena e dos testes ainda é necessária.
