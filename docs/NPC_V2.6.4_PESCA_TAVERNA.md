# V2.6.4 — Pesca e taverna
Aplicar após V2.6.3. Não há arquivos para excluir.

- Rodrigo: varas de ouro (8 corações), mithril e diamante (10), uma unidade por dia de cada. Atributos e preços-base existentes; desconto padrão. Guia de equipamentos no catálogo, sem mudar equipagem, minigame ou receitas anteriores.
- Matilda: prato do dia adicional, marcado por estrela. Rotação de sete pratos conforme o dia absoluto, cinco unidades por dia. Catálogo fixo intacto. Sem desconto adicional além da amizade.
- Aulas: sete receitas já cadastradas de nível 3 ou 5, com taxa descontada por amizade. A aula desbloqueia permanentemente a receita na estação de culinária; não entrega o prato nem ignora ingredientes. Aprender pelo nível continua gratuito. Não cobrar por receita já conhecida. Usa learned_recipes no save existente.
- Os serviços são abertos pelo catálogo habitual; o F9 continua permitindo a prévia de comércio como antes.

Testes: abra loja de pesca, confira varas e guia; abra taverna, compre prato do dia e avance um dia real; selecione uma aula com nível de culinária abaixo do requerido, amizade suficiente e ouro; confira desbloqueio na bancada e após salvar/recarregar. Esc volta ao catálogo. Confira que não é possível pagar a mesma aula duas vezes.

Auditoria Python: tests/audit_fishing_tavern_v264.py e tests/audit_shop_friendship_v261.py. Regressão Godot (pendente de execução): godot --headless --path . --script res://tests/test_fishing_tavern_v264.gd
