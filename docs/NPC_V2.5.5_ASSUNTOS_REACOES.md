# V2.5.5 — Assuntos e reações

Base: V0.9 + patches incrementais V2.2.1 até V2.5.4, em ordem (sem a correção V2.5.2.1 dispensada pelo usuário). Instalar na raiz, substituindo apenas os arquivos listados no ZIP. Não há exclusões. Nenhum terreno, cena, sprite, rotina ou banco de diálogos cotidianos foi alterado.

## Uso
- Após completar a apresentação, abra o menu de interação de qualquer um dos 13 moradores e escolha **Assuntos** (ou Q).
- O submenu funciona tanto no menu flutuante quanto no clássico. Selecione diretamente o assunto desejado; Voltar, Q ou Esc retornam ao menu de ações.
- Fazenda, passatempos, ocupação e fofocas: após apresentação; família: 2 corações; sonhos e planos: 4; vida pessoal: 6; Nós dois: namoro/noivado/casamento oficial das quatro candidatas. Os assuntos bloqueados ficam ocultos.
- Escolher um assunto abre a respectiva fala; Esc cancela sem registrar amizade/histórico. Concluir registra o ID e aplica as regras de amizade já existentes (uma tentativa de diálogo pontuada por NPC por dia, incluindo conversa normal). Afinidade varia conforme o personagem; assunto indesejado pode reduzir amizade na tentativa diária. Resposta de ocupado não concede pontos.
- Em expediente, determinados temas pessoais e conversas repetidas recebem uma resposta de ocupado. O histórico compartilhado de oito diálogos evita repetição imediata das variantes disponíveis, exceto se só houver uma resposta elegível (por exemplo, ocupado).
- O assunto Nós dois seleciona falas diferentes por namoro, noivado e casamento. Sem romance enquanto solteiro ou com NPC não romanceável. Não inicia eventos, beijos, abraços ou novos relacionamentos.
- NPCs de teste conservam o seletor anterior.

## Testes
- `python tests/audit_npc_topics_v255.py`: 219 falas únicas, 44.928 combinações modeladas.
- `python tests/audit_npc_player_dialogue_v254.py`: 827 falas anteriores, 48.000 seleções modeladas.
- `python tests/audit_npc_v237.py`: 352.352 resoluções de agenda e conectividade textual.
- `python tests/audit_npc_groups_v244.py` e `python tests/audit_npc_contextual_v245.py`: grupos e conversas sociais preservados.
- `godot --headless --path . --script res://tests/test_npc_topics_v255.gd`: teste de integração preparado, não executado (Godot indisponível no ambiente de criação). O teste usa save temporário em memória. Validar manualmente no jogo os dois estilos de menu, conclusão, cancelamento e desbloqueios.

Não há migração de save: usa campos de amizade, estado amoroso e histórico existentes. Os novos textos são ambientação e não revelam segredos narrativos. Afinidades dos assuntos e limiares são parâmetros de balanceamento iniciais.
