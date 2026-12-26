# V2.6.5 — Serviços da Elizabeth e carpintaria

Instale sobre a V2.6.4. Apenas arquivos novos/modificados. Nenhuma exclusão.

- Loja de animais > Animais vivos > Cuidados. Selecione uma galinha, vaca ou filhote. O orçamento mostra saúde antes/depois, comida, água e amizade. Recupera até 30 de saúde (máximo 100) imediatamente. Mão de obra de 60 G para aves ou 140 G para bovinos, com desconto da Elizabeth; soma a valorização de revenda causada pelo tratamento para evitar arbitragem. Não altera idade, amizade, reprodução, alimentação, hidratação ou produção. Companheiros não participam (não usam o mesmo sistema de saúde). Preços de compra/venda intactos. Não exige amizade mínima.
- Carpintaria > Construções e melhorias > Fornecer materiais faltantes. Com 4 corações com Liza, pode contratar a obra usando os materiais disponíveis no inventário e pagando os restantes ao preço base dos itens. Materiais fornecidos são consumidos diretamente na obra, não entram no inventário. Sem desconto no contrato, sem alterar prazo, capacidade ou posicionamento pela bancada da fazenda. Opção desligada ao abrir.
- Ambos os serviços reaproveitam o fluxo de atendimento da loja e o save atual. F9 continua sendo ferramenta de teste. Preços e requisitos provisórios. Nenhum novo mapa/sprite ou mudança de estrutura do save.
- Teste manual: selecione animal ferido e confira saldo/saúde, tente tratar animal com saúde 100; verifique obra com materiais parciais, 0 e 4 corações, saldo insuficiente e posicionamento após contratação. Salve e recarregue.
- Auditoria estática: `python tests/audit_farm_services_v265.py`. Teste de regressão Godot: `godot --headless --path . --script res://tests/test_farm_services_v265.gd`. Godot indisponível no ambiente de edição; execução e aspecto visual ainda pendentes.
