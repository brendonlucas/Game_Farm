# FazendaRPG — V2.8.1A: Fundação dos eventos (patch incremental)

Base de aplicação: FazendaRPGv0.10.0.zip, referência técnica NPC V2.7.3A.

## Entregue

- `NPCRelationshipEvents.gd`: catálogo consultável por lista completa ou ID, determinístico pela ordem de cadastro, conclusão pelo ID realmente escolhido (não mais o primeiro disponível), filtro de gatilhos `dialogue` (padrão legado), `location` e `story`, e filtro opcional `requires_story_flags`. `story_flags` deve ser informado explicitamente pelo contexto; flags ausentes não satisfazem requisitos.
- `NPCEventCatalog.gd`: ponto separado e vazio para inclusão futura dos eventos individuais aprovados; nenhum evento narrativo novo é criado neste patch. Os quatro eventos antigos de teste continuam no banco original.
- `NPCEventSession.gd`: reserva única e transitória de um evento em execução; não é persistida. Cancela mediante identificação do mundo/NPC/evento e se limpa ao trocar de mundo.
- `NPCManager.gd`: APIs `relationship_event_offers`, `relationship_event_by_id`, `begin_relationship_event`, `relationship_event_session`, `finish_relationship_event`, `cancel_relationship_event`; preserva o contrato de `relationship_event_offer` e `complete_relationship_event` para testes e fluxos antigos. Uma conclusão de evento diferente é rejeitada enquanto há reserva.
- `NPCDialoguePanel.gd`: inicia e conclui o evento reservado; cancela ao fechar antecipadamente ou ao ser destruído. Não modifica a aparência ou as duas opções existentes do painel.
- Teste GDScript `test_npc_relationship_events_v281a.gd`: cobre múltiplos elegíveis, escolha por ID, pré-requisitos, flags, gatilhos, reservas, cancelamentos, conclusão única e compatibilidade de registro.

## Limites deliberados (V2.8.1B / C)

- `location` e `story` são filtros **disponíveis na API**, mas **não são gatilhos automáticos conectados a mapas ou missões** nesta etapa. Precisam de um provedor de localização/história confirmado e integração com cenas.
- Ainda não existem direção de atores, câmera, congelamento especial do relógio, nova UI de múltiplos eventos ou escolhas variáveis. O painel legado exige duas opções; o validador mantém essa restrição para não aceitar dados que a interface não sabe mostrar.
- Não há novos eventos da Cece ou de outro morador oficial nesta entrega. Não criar automaticamente cenas ou alterar marcadores/mapas.
- Uma reserva de evento nunca é gravada. Não salvar posições/efeitos transitórios de futuras cenas: o tratamento completo de salvamento durante cinematics será realizado na V2.8.1C.

## Testes recomendados no Godot 4.8

Na raiz do projeto, com o executável Godot disponível:

```sh
godot --headless --path . --script res://tests/test_npc_relationship_events_v281a.gd
godot --headless --path . --script res://tests/test_npc_marriage_v1_13.gd
godot --headless --path . --script res://tests/test_npc_romance_v1_11.gd
```

Executar também o fluxo manual: abrir um evento no NPC de demonstração, sair antes do último diálogo (sem registrar), repetir e concluir, mudar de mapa/mundo e verificar persistência. Não tratar auditoria Python como compilação do Godot.

## Preservação

- Não altera `project.godot`, `.uid`, arquivos de salvamento, cenas de mapas, terrenos, sprites nem retratos.
- Não remove arquivos. Patches posteriores devem preservar IDs de eventos e registros em `relationship_events` (`choice`, `day`).

## Verificação da base antes da aplicação

Antes de sobrescrever scripts que possam ter sido editados manualmente, compare os SHA-256 da cópia local com estes valores da base recebida:

| Arquivo | SHA-256 esperado antes do patch |
|---|---|
| `autoload/NPCManager.gd` | `266b1de268ba5755b1ca9da4f1e89e6e16aef1b2e4d7eaa94a9a7aaeb859de33` |
| `scripts/npcs/NPCDatabase.gd` | `1a83a3c62ef748f04b52f4692b98561fff870fa567c85cc5a12f7107fa29848a` |
| `scripts/npcs/NPCDialoguePanel.gd` | `28a3ab90f0577acf455633ad928dd47d89ccf772a853dd8e6dea0310a60a4fe0` |
| `scripts/npcs/NPCRelationshipEvents.gd` | `3f8f86213166dc374916d1c94fb5df0fe54d017f6a1816d09eab0af5a163a610` |

Se qualquer hash não coincidir, **não substitua automaticamente** o arquivo: revise/mescle as alterações locais antes de aplicar o patch. Faça backup do projeto e dos saves.
