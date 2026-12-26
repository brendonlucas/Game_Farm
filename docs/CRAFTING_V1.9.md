# Crafting V1.9 — integração e revisão

Aplicar sobre a V1.8, com as atualizações anteriores instaladas. Faça uma cópia do projeto e dos mundos antes de testar. O diretório de saves continua `user://worlds`.

## Alterações
- Salvamento: grava um snapshot em `.json.tmp`, verifica o JSON e a identificação do mundo, preserva o último principal válido em `.json.bak` e só então promove o temporário. Se o principal não existir ou estiver ilegível, lista e carrega o backup válido. O temporário não é considerado um save confirmado. Um principal corrompido não substitui o backup. A exclusão remove também arquivos auxiliares.
- Fornalhas: conserva a fração de segundo imediatamente anterior à pausa geral, sem contabilizar tempo pausado. O progresso, os itens reservados, as barras e o XP continuam no mesmo snapshot do mundo.
- Banco de itens: corrige o caminho do ícone de pena para o PNG que já existe no projeto.
- `project.godot`: referência explícita de PlayerManager por caminho, sem depender da resolução do UID pelo cache de importação. Caso tenha personalizado as configurações, preserve seu arquivo e altere apenas a linha `PlayerManager="*res://autoload/PlayerManager.gd"` na seção `[autoload]`.

## Validação
Auditoria Python executada com sucesso: 165 itens, 102 receitas, 65 básicas e 37 com requisito, todos os IDs de ingredientes e resultados válidos, todos os ícones cadastrados presentes e texturas dos objetos posicionáveis presentes. Verificação da curva de XP e dos tempos cadastrados. Nenhum custo, XP ou tempo alterado.

Testes preparados para Godot (não executados neste ambiente, que não tem a engine). Após importar o projeto, no terminal aberto na raiz do projeto, use o executável Godot que estiver instalado:

```sh
python tests/audit_crafting.py
godot --headless --path . --script res://tests/test_furnace_production.gd
godot --headless --path . --script res://tests/test_profession_progress.gd
godot --headless --path . --script res://tests/test_crafting_save_integration.gd
```

O último teste usa uma pasta `user://crafting_test_*` exclusiva e remove-a ao concluir; não altera arquivos dos mundos reais. Testa fabricação instantânea, falhas sem consumo/XP, avanço de fornalha pelo gerenciador real, round-trip de inventário/XP/reserva e recuperação por backup ausente/corrompido. Não substitui testes de interface, colisão e interação no jogo.

## Teste manual recomendado
1. Carregar mundo anterior e verificar níveis e inventário.
2. Abrir cada estação e verificar relógio avançando; fechar e abrir inventário comum para conferir pausa do calendário.
3. Iniciar 3 barras, coletar 1, cancelar as futuras e conferir minérios/carvão e XP.
4. Salvar com uma barra parcialmente pronta, retornar ao menu e recarregar. Confirmar o tempo e os itens preservados, sem avanço offline.
5. Repetir com duas fornalhas independentes e inventário cheio; tentar remover uma ocupada.
6. Subir profissão, verificar desbloqueios, salvar e carregar. Confirmar nível geral intacto.
7. Testar recuperação apenas em mundo descartável, renomeando o principal após dois saves confirmados; conferir se aparece na lista e abre o backup.

## Limites desta etapa
A recuperação usa o último backup legível; pode perder as mudanças posteriores a esse backup, e não é reparo de campos internos individualmente. O processamento continua limitado ao mapa carregado e não avança enquanto o jogo está fechado/pausado. Móveis decorativos, máquinas, aspersores e baús ainda não têm todas as interações específicas. A V1.9 não ativa esses sistemas, nem árvores, bônus passivos ou novas profissões. A compilação e os testes em execução no Godot ainda precisam ser validados.
