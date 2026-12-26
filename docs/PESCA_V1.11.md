# Pesca V1.11 — ajustes finais

- Inventário e perda de foco/ponteiro fora da janela suspendem somente a sessão de pesca, sem cancelar nem pausar o calendário. Fisgada, minigame, arremesso e apresentação preservam o progresso. A tela do minigame fica oculta durante a suspensão. Após voltar, solte os botões; se estava carregando, pressione novamente para continuar a carga existente.
- Clique, números e roda do mouse não alteram a seleção da hotbar durante a pesca. A vara em uso não pode ser movida, descartada ou substituída pelo inventário.
- Som de carga original, contínuo, com tom crescente, no canal SFX. Para ao lançar, suspender ou cancelar. Disponível no catálogo de áudio Dev.
- Dev (F9) > Jogador: selecione a árvore e use Redistribuir pontos (preserva nível e XP) ou Zerar árvore (Nv. 1, zera XP e pontos). Não altera a profissão nem as outras árvores.
- Cancelamentos intencionais e proteção de relançamento anteriores preservados. O menu de pausa real ainda encerra a sessão.

## Verificação manual no editor
1. Abra/feche o inventário durante carga, espera, mordida, minigame e apresentação. Confirme que a sessão continua ao fechar; o calendário não deve parar.
2. Durante uma carga, clique fora da janela e retorne. Solte o mouse e pressione de novo: a carga deve continuar. Repita durante espera e minigame.
3. Tente selecionar a hotbar com números, roda e clique; tente mover a vara usando arraste, Shift e menu de contexto. Confirme bloqueio da vara e funcionamento dos demais itens.
4. Ouça a carga, o lançamento e os cancelamentos; confira o volume de SFX e se a carga não continua após terminar.
5. No menu Dev, adicione XP, compre habilidades e teste as duas opções de reset, inclusive Pesca. Salve e recarregue o mundo.
6. Teste captura/falha e inventário cheio.

Teste automatizado adicionado: `tests/test_fishing_final.gd`. O executável Godot não estava disponível no ambiente de edição; teste automatizado e visual ainda não executados.
