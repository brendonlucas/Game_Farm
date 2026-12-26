# FazendaRPG — NPC V2.5.4

Base: V2.5.3 aplicada sobre V2.5.1/2 e V2.4.6. Extraia na raiz do projeto. Nenhuma exclusão, alteração de mapas, sprites ou formato de save.

- Nove bancos novos com 42 sequências e 43 falas cada (387 falas).
- Luna e Astrid: cinco novas falas cada (aniversário solteira, amizade próxima, namoro, noivado e casamento). Total: 397 falas novas; 805 sequências e 827 falas do elenco principal.
- Seletor mantém histórico de oito IDs concluídos. NPCs não romanceáveis usam apenas estado single, inclusive se o registro estiver inconsistente.
- Apresentação tem prioridade sobre aniversário; fala especial não se repete no mesmo dia. NPCs de teste conservam banco legado. Nenhum segredo narrativo desbloqueado. Presentes, tópicos e eventos não alterados.

## Aniversários
Referência: registro de continuidade e fichas v2.0 (FazendaRPG_Contexto_Integral.txt).

| Estação | Dia | NPC |
|---|---:|---|
| Primavera | 8 | Luna |
| Primavera | 12 | Patrícia |
| Primavera | 25 | Elizabeth |
| Verão | 6 | Luiz |
| Verão | 14 | Cece |
| Verão | 16 | Rodrigo |
| Verão | 27 | Matilda |
| Outono | 11 | Matheus |
| Outono | 18 | Eduardo |
| Outono | 19 | Astrid |
| Inverno | 7 | Liza |
| Inverno | 9 | Antônio |
| Inverno | 22 | Júlia |

## Testes
- python tests/audit_npc_player_dialogue_v254.py: 48.000 resoluções modeladas em Python.
- python tests/audit_npc_player_dialogue_v253.py: 195.840 resoluções modeladas.
- python tests/audit_npc_player_dialogue_v251.py: 86.016 resoluções modeladas.
- Auditorias V2.3.7, V2.4.4 e V2.4.5 também passaram.
- No Godot: godot --headless --path . --script tests/test_npc_player_dialogue_v254.gd (ou godot4).
- Teste manual: converse com os moradores; use F9 para mudar data, clima e amizade; teste Luna dia 8 da primavera e Astrid dia 19 do outono nas fases de relacionamento. Confira a fala especial, retorno às falas normais e aniversários na interface após conhecer os NPCs.

Limite: auditorias Python reproduzem seleção e inspecionam dados, não comprovam compilação nem execução no Godot. Novas falas são ambientação, não eventos ou mudanças de relacionamento.
