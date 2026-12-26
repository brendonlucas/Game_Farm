# Armazenamento V1.3 — Transferências
Instalar sobre V1.2, mantendo os caminhos relativos. O painel é alinhado à esquerda com escala adaptativa e reserva de espaço para a hotbar.

- Arrastar com botão esquerdo: pilha inteira, para slot escolhido do baú, mochila ou hotbar. Dentro do mesmo inventário também é possível mover/empilhar. Pilhas distintas trocam de lugar somente quando a origem é inteira; pilhas compatíveis completam até o limite. A sobra fica na origem.
- Shift + clique esquerdo: transferência automática para o outro inventário. Retirada automática usa pilhas existentes e depois hotbar/mochila.
- Clique direito: escolha a quantidade e Transferir (automático), Mover quantidade (ícone acompanha cursor, clique no destino), ou Dropar no chão. ESC ou clique direito cancela arraste; ESC fecha primeiro o menu de contexto.
- Soltar sobre o mundo: lançamento lateral usando o sistema de drops persistentes. Se não houver destino válido, a pilha permanece na origem. Soltar em área vazia da interface cancela.
- Conteúdo de origem é validado novamente imediatamente antes de qualquer operação. Os dois inventários são simulados em cópias e registrados no snapshot do mundo. Nenhuma mudança no formato de save. Não há consumo de materiais de baús pelo crafting.

Testes de núcleo: `godot --headless --path . --script res://tests/test_storage_moves.gd` e `res://tests/test_storage_core.gd`. Não executados neste ambiente (sem engine Godot). Testar no jogo: arraste, troca, Shift, divisão, capacidade, hotbar, rolagem, ESC, drop parcial e inteiro, salvar/recarregar, regadores e relógio em movimento. Botões de gerenciamento em lote e personalização são etapas posteriores.
