# FazendaRPG — V2.8.1C: diagnóstico da infraestrutura de eventos

## Escopo

Esta entrega é incremental sobre a fundação e a execução de cenas da V2.8.1A/B.
Ela acrescenta uma inspeção somente leitura ao menu de desenvolvedor F9. A
inspeção não dispara eventos, não conclui escolhas, não cancela sessões e não
escreve no save.

## O que o diagnóstico verifica

- quantidade de `NPCEventDirector` vivos;
- sessões no grupo `npc_event_active`;
- bloqueio de interação do jogador;
- coincidência indevida com transições de mapa;
- estado resumido do diretor, quando as propriedades estiverem disponíveis;
- validade dos catálogos de eventos pelo validador da versão instalada;
- quantidade de eventos oficiais e de teste;
- NPC selecionado sem registro no mundo atual.

Alertas não corrigem automaticamente o estado. Isso é intencional: se uma cena
ficar interrompida, o diagnóstico registra a inconsistência sem destruir o
save ou reposicionar personagens.

## Uso

1. Execute uma build de desenvolvimento.
2. Abra o F9 e selecione a aba `NPCs`.
3. Clique em `Diagnosticar eventos`.
4. Leia o bloco `INFRAESTRUTURA DE EVENTOS • V2.8.1C`.

O relatório é atualizado junto com as informações da aba. Para observar uma
sessão ativa, feche o F9 antes de iniciar o evento; o F9 continua sendo um
menu de pausa e não deve disputar input com a cena.

## Conteúdo preservado

Nenhum evento narrativo oficial foi criado nesta etapa. Cece, Júlia, Luna e
Astrid continuam sem catálogo oficial de eventos na base analisada. Os eventos
de `test_merchant` e `test_resident` permanecem dados de teste.

## Validação

- `tests/audit_npc_events_v281c.py`: auditoria estática desta entrega.
- Auditorias Python históricas da base: executadas em conjunto.
- O parse e a execução do motor Godot devem ser confirmados no projeto
  atualizado que contenha os patches A/B, pois esta cópia de análise não possui
  esses patches intermediários.

## Arquivos

- `scripts/npcs/events/NPCEventDiagnostics.gd` — arquivo novo.
- `scripts/ui/DeveloperMenu.gd` — integração do relatório no F9.
- `tests/audit_npc_events_v281c.py` — auditoria nova.
- `docs/NPC_V2.8.1C_DIAGNOSTICO_E_SEGURANCA.md` — documentação nova.

Não houve exclusões, alterações em mapas, cenas, sprites, retratos, saves ou
`project.godot`.
