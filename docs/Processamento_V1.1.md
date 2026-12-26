# Processamento V1.1 — Produtos e luz das fornalhas
Instale sobre Processamento V1.0. Não substitui ProcessorCore.gd nem altera saves, fila, colisão, profissões, fumaça, fogo, ou interface.

- 11 ícones PNG individuais RGBA 32x32, em assets/items/processed/; banco atualizado com 11 itens novos. Todos os 40 pares de receita possuem entradas no banco. Fertilizante superior fica reservado; aplicação de fertilizantes no solo e efeitos de consumo dos alimentos ainda não implementados. Preços iniciais propostos (geleias 2,2x fruta; maionese 35; queijo 55; fertilizantes 8/24), sujeitos a balanceamento.
- Fornalhas I e II: luz localizada na abertura do fogo, com halo maior na II, oscilação suave, influência da iluminação ambiente e transição de ~0,31 s ao acender e ~0,45 s ao apagar. Luz depende de pending > 0, não de ready. Sem alteração da duração real ou de salvamento. Usa textura radial já instalada pela Decoração V1.1; segue mesma lógica de iluminação ambiente de tochas/luminárias.
- Testes (executar na raiz com Godot):
  `godot --headless --path . --script res://tests/test_processor_core.gd`
  `godot --headless --path . --script res://tests/test_furnace_light.gd`
- Testes manuais: colocar ambas as fornalhas, iniciar fundição durante noite/dia, observar luz e fumaça, aguardar fim sem recolher barras, salvar/carregar durante produção, remover fornalha vazia.
- Verificação estática realizada; execução no Godot ainda necessária. Hotbar, interface e animação de inserção das máquinas continuam pendentes.
