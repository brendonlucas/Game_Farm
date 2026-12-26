# FazendaRPG — Armazenamento V1.9 (revisão final)

## Instalação
Faça um backup do projeto e dos saves. Extraia na raiz do projeto (onde está project.godot), substituindo os arquivos nas respectivas pastas. Este pacote consolida as versões de armazenamento V1.0–V1.8.6 e requer a base do jogo atualizada até V1.10.3. Não inclui a alteração cancelada V1.10.4. Não é um projeto completo.

## Correções
- Comparação estrutural das propriedades das pilhas, compartilhada entre inventário e baús. Pilhas de mesmo ID com propriedades distintas não são combinadas.
- Organização da mochila preserva propriedades; Shift + clique não troca acidentalmente pilhas incompatíveis; coleta de drops preserva todas as propriedades, inclusive água. Itens novos continuam priorizando pilhas compatíveis, depois hotbar, depois mochila.
- Divisão verifica índice, inventário e mundo ativo.
- Posicionamento e retirada de objetos registram o inventário e os objetos no mesmo snapshot em memória, revertendo a operação se o commit falhar.
- Caminhos de instalação padronizados; interface V1.8.6 preservada.
- Sem mudança de formato de save ou integração de crafting com baús.

## Validação
Conferência estática: 31 referências literais preload encontradas no conjunto de arquivos da base e atualizações anteriores; dimensões das grades de armazenamento (318 x 210 e 318 x 264) conferidas. Não foi possível executar o Godot neste ambiente; não há confirmação de compilação, de execução dos testes GDScript, nem medição de desempenho com muitos baús. Os 7 scripts de testes abaixo são fornecidos para execução local, em uma cópia do projeto.

Execute cada teste no terminal, a partir da raiz do projeto, após importar os recursos:

    godot --headless --path . --script res://tests/test_storage_core.gd
    godot --headless --path . --script res://tests/test_storage_moves.gd
    godot --headless --path . --script res://tests/test_storage_management.gd
    godot --headless --path . --script res://tests/test_storage_customization.gd
    godot --headless --path . --script res://tests/test_storage_persistence.gd
    godot --headless --path . --script res://tests/test_chest_visual.gd
    godot --headless --path . --script res://tests/test_storage_regression.gd

No Windows, substitua godot pelo caminho do executável Godot (preferencialmente a versão console). Use uma cópia de teste e faça backup de saves antes da execução.

## Checklist manual
- Abrir baú de madeira e reforçado, verificar 24/48 slots, rolagem, botão X, relógio e hotbar.
- Testar drag and drop, Ctrl, Shift, menu de quantidade, depósitos automáticos e organização; conferir inventários cheios e drops.
- Renomear, alterar todas as cores, fechar, reabrir, salvar e carregar.
- Tentar recolher baú ocupado, esvaziar e recolher; conferir inventário cheio.
- Verificar hover, animações, sons, múltiplos baús independentes e distância.
- Testar mundo anterior à etapa de armazenamento, fornalhas e crafting; avaliar desempenho em mapa com muitos baús.
