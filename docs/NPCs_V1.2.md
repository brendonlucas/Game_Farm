# NPCs V1.2 — Sprites e animações

Pré-requisito: NPCs V1.1. Extraia o ZIP na raiz do projeto. Nenhum mapa, autoload, save ou script do jogador é substituído. Não há exclusões.

- `scenes/tests/npc_animation_demo.tscn` (F6): exibe os dois NPCs nas quatro direções simultaneamente. Espaço alterna idle/caminhada; 1–4 selecionam baixo/esquerda/cima/direita para todos; 0 restaura a comparação. As animações de caminhada são exibidas no lugar, sem navegação real.
- `scenes/tests/npc_foundation_demo.tscn` (F6): agora usa os sprites e os nomes de depuração nos mesmos pontos da V1.1.
- `tests/test_npc_visual_v1_2.gd`: teste automatizado para rodar com `godot --headless --path . --script res://tests/test_npc_visual_v1_2.gd`.

## Convenção de arte
Atlas RGBA 128x128, quatro linhas (baixo, esquerda, cima, direita) e quatro colunas (neutro, passo A, neutro, passo B), células 32x32. Cada idle usa um frame estático, a caminhada tem quatro frames (8 fps). O renderizador amplia 2x sem filtragem, ancorado na base do frame (offset -16,-32). Os personagens de teste são provisórios: comerciante desenhado em pixels para este patch; moradora adaptada de `assets/sprites/player/p_M_M.png` do projeto. Não há camadas modulares de cabelo e roupa nesta entrega. Verifique a licença da arte base antes de publicar o jogo.

## API
`NPCDatabase.DEFINITIONS[id].sprite` aponta para um recurso SpriteFrames com idle_down/left/up/right e walk_down/left/up/right. Novos personagens podem usar outros atlas na mesma convenção sem modificar o renderizador. `NPCVisual.configure(path)` valida as oito animações e carrega o recurso. `NPCController.set_facing(direction)` muda a direção; `set_motion(velocity)` seleciona a caminhada pela componente dominante e retorna ao idle preservando a última direção quando a velocidade zera. A navegação física será implementada na V1.3; não movemos o nó nesta versão.

Para inserir um NPC de teste no mapa manual, use os marcadores da V1.1 e um Node2D com NPCController.gd sob um pai com Y-sort habilitado. O marcador representa o pé. Deixe preview_only falso e show_debug_marker falso para exibir somente o sprite. O controlador fica oculto quando o mapa/destino lógico não corresponde ou quando o ponto está ausente/duplicado. Os nomes de depuração são opcionais.

Validação em ambiente de produção do patch: dimensões, transparência, contagem de quadros, caminhos de recursos e integridade ZIP. Godot não disponível; testes de execução pendentes.
