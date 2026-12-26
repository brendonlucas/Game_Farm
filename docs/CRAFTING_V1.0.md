# Crafting V1.0 — núcleo e catálogo

Base: FazendaRPG v0.3. Atualização aditiva: nenhum arquivo original substituído.

## Instalação
Extraia o ZIP na raiz do projeto, junto de `project.godot`. Não adicione autoload. A interface atual permanece inalterada nesta fase. O Godot deve reconhecer os arquivos ao importar. Para verificar sintaxe, abra `scripts/crafting/CraftingManager.gd` no editor.

## API
Instanciar com `preload("res://scripts/crafting/CraftingManager.gd").new()` e chamar `load_database()`; verificar retorno e `last_error`. Métodos: `list_recipes(station, station_tier)`, `get_recipe(id)`, `get_cost(id, batches)`, `duration_per_unit(id, tier)`, `is_unlocked(...)`, `preview_instant(...)`, `max_instant_batches(...)`, `craft_instant(...)`.

IDs das estações: manual, workbench, smith, furnace, carpentry, cooking. Níveis superiores herdam receitas inferiores. A futura interface deve fornecer uma estação realmente validada por interação; o núcleo não verifica presença física. O contexto de habilidades e receitas aprendidas deverá vir do sistema de progressão, não de entradas livres da interface.

`batches` representa execuções da receita; uma execução pode produzir mais de um item. Limite técnico provisório: 999 execuções por pedido instantâneo. O máximo considera ingredientes, pilhas e espaço liberado pelo consumo. `craft_instant` só altera o inventário após simular a operação inteira, preserva a instância do array de slots, registra o snapshot com `_save_inventory()` e retorna XP a conceder (ainda não aplicado). Não grava diretamente em disco, seguindo o SaveManager existente. Receitas temporizadas são rejeitadas pela fabricação instantânea; seus dados já existem, mas a fila de produção não está implementada.

## Catálogo
102 receitas: 5 manuais, 16 bancada, 5 fornalha, 30 ferreiro, 18 carpintaria, 28 culinária. 39 têm todos os IDs disponíveis no banco atual; 63 aguardam cadastro de itens e sprites. `status` é informativo e descreve o banco original; o núcleo verifica o banco vivo, não o campo status. Todos os ingredientes usam IDs existentes ou resultados previstos no catálogo. Fornalha II usa minério de ouro, evitando dependência circular. Aspersores e certas máquinas possuem níveis de fabricação provisórios. `learned` permite futuras receitas aprendidas por projeto/missão/exploração; não há receitas desse tipo definidas ainda. Custos, XP, tempos e níveis são dados ajustáveis. Para receitas sem XP previamente definido, foi usado 5 XP provisório (estações: 15 XP).

## Limites da etapa
Não cria itens no banco original, sprites, UI, estações no mapa, XP persistente, desbloqueios por eventos, fila, cancelamento, armazenamento ou salvamento de estações. A aba existente ainda é demonstrativa. Próxima fase: integração manual, cadastro dos 3 novos resultados manuais e controles de quantidade. Teste em Godot necessário: o ambiente de preparação não possui a engine.
