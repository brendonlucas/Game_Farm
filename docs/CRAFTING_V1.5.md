# Crafting V1.5 — Fornalhas I e II

Instalar sobre V1.4. Mantém as receitas, os ícones, o posicionamento e a interface de crafting das versões anteriores.

## Operação
- Clique direito próximo da fornalha; escolha a receita e a quantidade, e inicie.
- Um pedido por vez, uma unidade em processamento. Capacidade I: 20; II: 50.
- Minérios e carvão são reservados de uma só vez. Cada unidade usa o custo previsto no banco de receitas.
- A produção segue o relógio do jogo (ticks de 10 min); fechar a interface para o tempo avançar. Dormir avança até 06:00. Editar a hora/data no menu debug não simula produção; avançar minutos/dia sim.
- O painel mostra a unidade, o tempo restante, a reserva e as barras disponíveis. A coleta pode ser parcial se o inventário não comportar tudo.
- Cancelar devolve apenas os materiais e combustível das unidades ainda na espera. A atual termina. Se faltar espaço para a devolução, nada é alterado e será necessário liberar espaço antes de tentar de novo.
- Para iniciar outro material, recolha as barras restantes. Não se pode recolher a própria estação enquanto houver produção ou barras armazenadas.
- Produção e inventário são registrados juntos no snapshot em memória e persistidos pelo fluxo de save manual/autosave já existente. O jogo fechado não produz. Esta versão avança as fornalhas do mapa carregado; integração entre mapas será necessária se forem adicionados outros mapas.
- XP de metalurgia e animações de fogo no mundo ficam para as próximas etapas. Se futuramente houver rebalanceamento dos custos, migrar pedidos em curso antes de alterar o banco (o restore valida os custos reservados).

## Verificação
Teste opcional: `godot --headless --path . --script res://tests/test_furnace_production.gd` após a importação. O teste cobre o núcleo de tempo e estados. A engine não estava disponível no ambiente de criação do patch; ainda é necessário compilar e testar no Godot, inclusive a UI, o save real e a devolução de itens.
