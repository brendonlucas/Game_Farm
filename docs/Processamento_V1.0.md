# Processamento V1.0 — núcleo universal
Base: Decoração V1.2.3. Instale preservando os diretórios. Não é uma atualização completa do jogo.

- Cinco máquinas, fila de até 20 materiais (inclui o lote atual e reservas incompletas).
- Composteira: cinco unidades do mesmo ingrediente por lote, 30 s fibra -> 1 fertilizante, 45 s vegetal -> 2 fertilizantes. Ingredientes diferentes têm reservas separadas. A fila de lotes completos é FIFO.
- Ovo -> maionese (40 s); leite -> queijo (60 s); sete frutas existentes -> geleia correspondente (60 s); 15 culturas existentes -> 2 ou 3 sementes (25 s, sorteio persistido na reserva).
- Relógio monotônico compartilhado com as fornalhas: tempo real, sem pausa geral ou jogo fechado; apenas no mapa carregado.
- `processor_at`, `processor_status`, `processor_enqueue`, `processor_collect`, `processor_cancel` são a API futura da interface/hotbar. `processor_enqueue` recebe quantidade de matéria-prima, não de lotes, e um slot opcional (-1 = todo inventário).
- Cancelar mantém lote em andamento; devolve reservas seguintes/incompletas. Se não couber tudo, não altera nada. Coleta aceita transferência parcial, prioriza pilhas existentes e depois espaços da hotbar. Limite defensivo de 10.000 produtos armazenados mais produtos reservados por máquina; recolher libera espaço.
- Estado do objeto e inventário são confirmados juntos no snapshot `Saves.current`; gravação em disco segue autosave/save manual existente. Saves antigos com estado {} continuam válidos. Dados inválidos bloqueiam alteração em vez de apagar itens.
- Animação de produção e indicador de coleta já recebem o estado real por StationVisual. Não há mudanças de profissão/XP.
- **Nesta versão não há comandos de jogador ligados à API.** Nenhum produto novo é cadastrado ainda; entradas cujo produto não existe no banco são rejeitadas sem consumo. Interface, hotbar, animação de inserção, ícones e fertilização real virão em etapas posteriores.

Teste incluído: `godot --headless --path . --script res://tests/test_processor_core.gd` (requer Godot e a instalação de todas as versões anteriores). Produtos novos são fixtures apenas em memória no teste. Não executado neste ambiente.
