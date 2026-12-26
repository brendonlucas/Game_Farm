# FazendaRPG — V2.6.1 + V2.6.2
Base: V2.5.7 (aplicar depois de todos os patches anteriores). Extrair na raiz; nenhuma exclusão.

## Regras
- Amizade com o proprietário (Luiz, Eduardo, Rodrigo, Elizabeth, Liza, Matilda), não com o substituto. 250 pontos/coração. 0–3: 0%; 4–5: 5%; 6–7: 7%; 8–9: 10%; 10: 15%.
- Preço inteiro arredondado por unidade; não altera o preço de venda, os animais vivos, as construções, nem os preços gerais do banco de itens. Ovos e leite têm piso de preço vinculado ao preço normal de venda de maionese e queijo. Outros itens têm piso de revenda normal.
- Os 16 produtos especiais são IDs existentes. Não substituem os produtos iniciais; ficam no fim da lista enquanto bloqueados. Requisitos e limites diários em ShopDatabase.SPECIAL. Se a amizade diminuir, o produto pode bloquear novamente; compras já registradas não são apagadas. Estoque reposto na virada normal do dia.
- No comércio físico, a autorização existente (presença no balcão/expediente) permanece. O cabeçalho mostra o atendente e a amizade com o proprietário. Tooltip mostra nome, expediente/mensagem de atendimento e desconto máximo. A ficha mostra economia por unidade. F9 continua sendo acesso de desenvolvimento, não simula presença.
- A venda direta de varas de cobre e ferro é uma escolha provisória de balanceamento; aprimoramentos especiais ficam para V2.6.3/4. Não há novos itens, receitas, roupas, sementes ou arte nesta etapa.

## Testes
Modelo Python: `python tests/audit_shop_friendship_v261.py` (5 faixas, 73 IDs distintos, 143 rotas com qualidade normal). Teste de execução: `godot --headless --path . --script res://tests/test_shop_friendship_v261.gd`. Godot não está disponível no ambiente de criação; testes de execução não foram rodados. Auditoria não cobre produção agropecuária, receitas futuras nem lucro legítimo por produção.

Teste manual: aumentar amizade com Luiz de 3 a 4, 6, 8 e 10 corações em save de teste; abrir loja durante expediente; observar desbloqueios, preço por unidade, quantidade máxima e total; comprar até esgotar, reabrir, avançar dia e conferir reposição. Confirmar que amizade com Cece não altera preço de Luiz, e que preços de animais vivos e construções permanecem iguais.
