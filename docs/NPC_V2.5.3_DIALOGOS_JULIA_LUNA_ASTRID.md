# NPC V2.5.3 — Júlia, Luna e Astrid

## Instalação
Aplicar sobre V2.5.1 + V2.5.2 (com V2.4.6 já instalado). O patch corretivo V2.5.2.1 é dispensável se a sequência anterior já estiver correta. Extraia na raiz do projeto. Não há exclusões de arquivos.

## Conteúdo
- JuliaDialogues.gd: 99 sequências / 100 falas.
- LunaDialogues.gd: 100 sequências / 101 falas.
- AstridDialogues.gd: 100 sequências / 101 falas.
- NPCDialogueDatabase.gd: encaminha as quatro candidatas aos bancos individuais e valida os quatro bancos. Os demais NPCs permanecem no banco legado.
- NPCDatabase.gd: respostas individuais de declaração, término, pedido de casamento, cerimônia e cancelamento do noivado; preserva todos os outros campos.
- 302 falas cotidianas novas (299 sequências), sem contar as respostas de ações românticas.

A amizade e o romance são independentes: solteiro, namorando, noivo e casado possuem bancos exclusivos. Falas de namoro mais profundas exigem 3000 pontos (12 corações). O seletor anterior já guarda as últimas oito conversas concluídas; não há mudança de regras de pontuação, eventos ou salvamento. As falas contextuais usam os IDs dos mapas e atividades atuais. Júlia tem aniversário em 22 de Inverno; Luna e Astrid não possuem datas cadastradas na base, por isso seus diálogos especiais de aniversário ficam para depois. As falas não desbloqueiam eventos por si mesmas, não criam ações físicas (abraço/beijo) e não pressupõem filhos.

## Testes
- `python tests/audit_npc_player_dialogue_v253.py`: auditoria textual de dados e 130.560 seleções modeladas, incluindo histórico, estados, amizade, horário, clima e aniversário.
- `python tests/audit_npc_player_dialogue_v251.py`: regressão da Cece (86.016 seleções modeladas).
- `godot --headless --path . --script tests/test_npc_player_dialogue_v253.gd`: teste de integração incluído, não executado neste ambiente por falta do Godot.

Teste no jogo: fale com cada candidata antes de iniciar o namoro; depois teste com 10 e 12 corações em namoro, noivado e casamento, em locais e climas distintos. As expressões usam os retratos existentes e seu fallback. O roteiro de romance e as cenas de casamento não foram modificados.
