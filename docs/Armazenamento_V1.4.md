# Armazenamento V1.4 — gerenciamento

Aplicar sobre Armazenamento V1.3.1. A tela continua à esquerda e a hotbar é deslocada ao abrir. Foi acrescentada uma faixa de quatro botões entre as grades. A altura lógica passou de 660 para 700, mantendo o ajuste automático de escala.

- Depositar tudo: somente mochila, slots 0–29.
- Depositar similares: somente mochila, IDs que já estavam presentes no baú antes da operação.
- Recolher tudo: pilhas compatíveis existentes no jogador, depois slots vazios da hotbar e da mochila.
- Organizar: somente o baú, ordem por categoria e nome; agrupa pilhas de propriedades idênticas até o limite de empilhamento.

As operações são simuladas em cópias e registradas uma vez pelo fluxo existente de `PlaceableManager`. Restos permanecem na origem; nenhuma alteração no esquema do save. Os avisos informam o total transferido e o restante sem espaço. A integração com crafting permanece futura.

Teste automatizado para executar com Godot:
`godot --headless --path . --script res://tests/test_storage_management.gd`

A engine não está instalada no ambiente de preparação. Revisão estática realizada, testes GDScript ainda não executados.
