# Crafting V1.7 — Culinária
Atualização incremental sobre V1.6. Extraia na pasta que contém project.godot.
- Habilita a estação cooking, com 28 receitas instantâneas e custos originais.
- Cadastra 27 alimentos com ícones individuais RGBA 32×32; preserva pão.
- Consumo usa a ação Usar do inventário existente. Valores de recuperação, preços e pesos provisórios. Sem buffs temporários ou XP ativo nesta etapa.
- Ajusta a altura da área de ingredientes na culinária para quatro linhas. Tooltip das receitas informa recuperação. As outras bancadas preservam layout e comportamento.
- Tempo do mundo continua com estações físicas abertas; fornalhas mantêm segundos reais.
- Verificação estática: catálogo completo, referências de ingredientes e produtos, imagens transparentes sem cortes. Engine não disponível para teste.
## Testes manuais
Abra a estação; confirme 28 receitas; fabrique pão, omelete e bolo (quatro ingredientes); teste MAX e inventário cheio; consuma um alimento com atributos parcialmente vazios; confirme que com atributos relevantes cheios o item não é gasto; salve/recarregue; teste relógio e fornalha em paralelo.
