# FazendaRPG — V2.8.2A: Cece, eventos de 2 e 4 corações

## Escopo

Esta entrega inicia o conteúdo oficial da V2.8.2 com dois eventos de amizade
da Cece Rosa. O catálogo separado mantém os dados legados intactos e não cria
eventos para Júlia, Luna ou Astrid.

Também inclui uma ferramenta de desenvolvimento no menu F9 para acelerar a
validação dos eventos com qualquer NPC real cadastrado.

## Eventos cadastrados

### `cece_flowers_store_2` — Flores na loja

- 2 corações;
- gatilho de diálogo;
- mapa permitido: `general_store`;
- janela: 09:00–18:00;
- apresenta o interesse de Cece por flores;
- duas respostas: incentivo ao sonho ou foco no trabalho atual.

### `cece_small_dream_4` — Um pequeno sonho

- 4 corações;
- gatilho de diálogo;
- exige a conclusão de `cece_flowers_store_2`;
- mapas permitidos: `village` e `general_store`;
- janela: 09:00–18:00;
- desenvolve a ideia inicial da futura floricultura;
- duas respostas: começar no próprio ritmo ou esperar por mais segurança.

## Ferramenta de amizade no menu F9

Na aba **NPCs**, selecione o personagem e use os controles da seção
**Amizade do personagem selecionado (somente teste)**:

- `+250`, `+500` e `+1000` aumentam a amizade;
- `-250` reduz a amizade para repetir cenários;
- o status informa nome, pontos atuais, limite e corações.

O recurso aceita NPCs reais somente em build de desenvolvimento, respeita o
limite normal de amizade e marca o personagem como conhecido para facilitar o
teste no save. Ele utiliza o commit normal do `NPCManager`, mas não inicia
eventos, não cria romance e não altera a mecânica da versão final.

Use preferencialmente um save de desenvolvimento ou uma cópia do save antes
de validar os eventos.

## Limites narrativos preservados

- Os dois eventos são de amizade e não exigem namoro.
- Nenhum evento usa `requires_story_flags`.
- Nenhuma pista nova do mistério foi criada.
- A visita aos dois lírios e a participação da Cece na campanha principal
  continuam reservadas para a etapa narrativa correspondente.
- A floricultura continua sendo um sonho, não um negócio implementado.
- Nenhuma rotina, mapa, marcador, sprite, retrato ou save foi alterado.

## Arquivos do patch

- `scripts/npcs/events/NPCEventCatalog.gd` — catálogo dos eventos da Cece;
- `autoload/NPCManager.gd` — ajuste de amizade limitado à build debug;
- `scripts/ui/DeveloperMenu.gd` — controles e feedback visual do F9;
- `tests/audit_npc_cece_events_v282a.py` — auditoria estática do catálogo;
- `tests/test_npc_cece_catalog_load_v282a.gd` — teste de carregamento;
- `tests/test_npc_cece_events_v282a.gd` — teste das regras dos eventos;
- `tests/audit_npc_dev_friendship_v282a.py` — auditoria da ferramenta F9;
- `tests/test_npc_dev_friendship_v282a.gd` — teste de integração da amizade;
- este documento.

## Testes

- A auditoria estática dos eventos verifica NPCs, corações, mapas, horários,
  pré-requisito, escolhas e ausência de romance/flags não aprovadas.
- A auditoria da ferramenta verifica build debug, NPCs reais, limite de
  segurança, botões do F9 e preservação do commit normal.
- Os testes GDScript foram preparados para execução no Godot 4.8 com os
  autoloads e a infraestrutura V2.8.1 instalados.

## Exclusões

Nenhum arquivo foi excluído. O patch não contém mapas, sprites, retratos,
rotinas, receitas, itens, romance ou novas flags narrativas. A ferramenta F9
é exclusivamente de desenvolvimento e não deve ser usada como sistema final
de progressão do jogador.
