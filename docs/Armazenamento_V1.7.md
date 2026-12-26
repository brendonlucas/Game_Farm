# Armazenamento V1.7 — Apresentação no mapa
Base: V1.6. Apenas apresentação e ligação ao ciclo de abertura/fechamento da interface.
- 5 quadros (fechado + 4 intermediários/aberto), 0,22 s por transição, com base e colisões fixas.
- Quadros calculados a partir do sprite recolorido e armazenados em cache; sem alterar sprites de inventário.
- Hover dentro do alcance, mesmo critério de seleção do clique direito. Nome acima do baú e contorno de silhueta da cor personalizada (dourado na original). Sem hover em menus ou pausa.
- Sons sintetizados provisórios, registrados no SoundManager (SFX). Fallback aos sons de UI existentes se não importados.
- Fecha visualmente com ESC/I/X, afastamento e pausa. Estado da animação não é persistido: todos os baús começam fechados após carregar.
- Crafting com baús próximos permanece fora do escopo.

## Validação manual
1. Abrir/fechar cada tipo de baú; trocar cor com baú aberto; verificar tampa e base.
2. Nomear dois baús, selecionar cores distintas; passar o mouse sobre cada um, afastar-se e voltar.
3. Abrir/fechar rapidamente, pausar com baú aberto, remover um baú vazio, carregar save.
4. Conferir volume SFX, desativar SFX e verificar ausência de som.
5. Verificar transferências, relógio, nomes e cores após salvar.
Teste headless: `godot --headless --path . --script res://tests/test_chest_visual.gd`.
