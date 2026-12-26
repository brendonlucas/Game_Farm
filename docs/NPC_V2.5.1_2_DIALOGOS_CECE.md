# V2.5.1 + V2.5.2 — Diálogos com o jogador

Base: V2.4.6. Extraia o ZIP na raiz. Nenhuma exclusão. Nenhum mapa ou sprite é alterado.

## Banco da Cece

`res://scripts/npcs/dialogues/CeceDialogues.gd`: 118 sequências, 128 falas; 1 apresentação, 58 sequências de amizade/solteira, 30 de namoro, 11 de noivado e 18 de casamento. As ações de declarar, terminar, propor casamento, cancelar noivado e cerimônia têm textos próprios em NPCDatabase.gd, fora dessa contagem. Todas as falas diárias possuem expressão correspondente. As cinco imagens existentes continuam sendo utilizadas com fallback do painel.

As regras respeitam `romance_status` (single/dating/engaged/married), amizade (250 pontos/coração), mapa da interação, atividade registrada, minuto, clima, estação, aniversário e dias desde a última conversa. O aniversário só aparece na primeira conversa do dia (depois da apresentação). Ausência requer um dia anterior registrado e não causa perda de pontos. Para namoro, as falas mais íntimas exigem 3000 pontos (12 corações). O sistema não presume que a casa conjugal na fazenda esteja integrada. Não altera requisitos, pontos de amizade, horários ou eventos do romance.

A seleção é determinística: apresentação/aniversário primeiro, depois prioridade de contexto entre falas fora do histórico; caso todas sejam recentes, escolhe a menos recente. Não utiliza RNG. O registro `dialogue_history` guarda até 8 IDs concluídos (incluindo assuntos legados); saves antigos funcionam com o ID anterior, sem migração. Fechar sem concluir não grava. A validação de conclusão continua usando a seleção normal e o contexto da abertura. Os demais NPCs conservam seus diálogos atuais; serão migrados individualmente depois.

## Teste manual

- Conhecer a Cece e conversar várias vezes no mesmo dia; depois no dia seguinte.
- Conversar na loja durante o trabalho e no lago durante o lazer, em climas diferentes.
- Conferir que 10 corações sem declaração não mostram falas de namoro.
- Usar o namoro existente ao alcançar os requisitos; falar com ela e verificar a mudança de tom. Noivado e casamento seguem os requisitos existentes, não foram antecipados.
- Após término, conferir que falas de namoro deixam de aparecer.
- Salvar/carregar e verificar o histórico. A amizade diária mantém o limite existente.

## Validação

Executados no Python: `tests/audit_npc_player_dialogue_v251.py` (86.016 seleções modeladas, mais teste de repetição); `tests/audit_npc_v237.py`; `tests/audit_npc_groups_v244.py`; `tests/audit_npc_contextual_v245.py`.

Incluído teste Godot `tests/test_npc_player_dialogue_v251.gd` (não executado neste ambiente): `godot --headless --path . --script res://tests/test_npc_player_dialogue_v251.gd`. A auditoria Python não substitui compilação, testes de interface ou execução de GDScript.
