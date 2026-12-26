# FazendaRPG — V2.8.1B: Execução de cenas (ZIP incremental)

**Base obrigatória:** projeto FazendaRPGv0.10.0 com o patch **V2.8.1A já aplicado**.
**Conteúdo narrativo:** nenhuma cena oficial de Cece/outro morador foi adicionada; catálogo permanece vazio e os eventos legados de demonstração continuam presentes.

## Entregue

1. `NPCEventDirector.gd` é uma instância **por sessão de mapa** criada no `MapManager.setup`. Gerencia somente estado transitório, pausa leve via grupo `npc_event_active`, câmera/atores e comandos de cena; **não** altera autoloads ou save.
2. Eventos podem declarar `intro_steps` e `outro_steps`, além de `outro_steps` específicos de uma escolha. As ações suportadas são:
   - `{"type":"face", "npc":"cece", "direction":"left"}`: orientar ator presente (direção `down`, `up`, `left`, `right`).
   - `{"type":"walk", "npc":"cece", "point":"id_de_marcador_existente"}`: caminhar com navegação/colisões já cadastradas; não altera destino lógico do save. Um passo que não encontre rota/ator **cancela** o evento, nunca teleporta.
   - `{"type":"camera_focus", "npc":"cece", "zoom":1.15, "duration":0.35}`: aproxima discretamente, dentro dos limites da câmera existente; `camera_reset` restaura o enquadramento.
   - `{"type":"wait", "seconds":0.5}`: pequena pausa visual. Tempos são limitados.
3. O painel de diálogo existente executa `intro_steps` antes das falas, permite **1 a 4 escolhas**, e executa `outro_steps` antes de registrar a conclusão. Os eventos de demonstração continuam com duas escolhas.
4. `TimeSystem`, `player.gd` e `MapManager` respeitam `npc_event_active`; o **relógio** fica congelado, mas o jogo não usa pausa global da árvore, permitindo animações e a navegação dirigida. `SaveManager.save_current()` devolve `ERR_BUSY` enquanto houver cena em execução, evitando salvar posições transitórias. **Não há fila de autosave ainda:** se a gravação falhar por cena ativa, ela precisa ser repetida depois.
5. `MapManager.try_start_npc_event(id, event_id, "story", story_flags)` é a entrada explícita para campanhas futuras; `"location"` também é suportado. **Não** é conectado a uma campanha ainda inexistente. Gatilhos automáticos por localização exigem explicitamente `"trigger":"location"`, `"auto_start":true`, `"trigger_point":"marcador"` e `"maps":["mapa"]`, além de requisitos de amizade, personagem presente e proximidade real ao marcador. Após cancelar a cena, é necessário sair e voltar à área para que ela seja oferecida automaticamente de novo. Quando vários eventos são elegíveis na mesma área, somente um é iniciado por entrada; as outras possibilidades não disparam automaticamente em sequência. Os marcadores **não são criados** por este patch.
6. Não são necessárias mudanças na raiz `project.godot`, cenas de mapa, sprites, retratos, `.uid`, IDs ou dados permanentes. O histórico continua usando `relationship_events[id] = {choice, day}` da V2.8.1A.

## Exemplo técnico de dados (não oficial)

O exemplo é apenas documentação de API, **não** deve ser incluído no catálogo oficial sem aprovação.

```gdscript
{
  "id": "example_event_2_hearts", "title": "Conversa ilustrativa", "hearts": 2,
  "trigger": "dialogue", "maps": ["lake"],
  "intro_steps": [{"type":"face", "direction":"left"}, {"type":"camera_focus", "duration":0.25}],
  "lines": ["Bom dia!"],
  "choices": [
    {"id":"smile", "text":"Bom dia!", "lines":["Como vai?"], "delta":10},
    {"id":"quiet", "text":"Gosto daqui.", "lines":["Também gosto."], "delta":0}
  ],
  "outro_steps": [{"type":"camera_reset", "duration":0.25}]
}
```

## Instalação e testes

1. Faça backup da cópia local e dos saves. Compare scripts alterados com sua cópia antes de sobrescrever (patch V2.8.1B foi gerado a partir da V2.8.1A, não de edições posteriores feitas pelo usuário).
2. Extraia o ZIP incremental na raiz, preservando caminhos. Não exclua recursos ausentes do ZIP.
3. Com **Godot 4.8**, execute em um terminal na raiz do projeto:

```sh
godot --headless --path . --script res://tests/test_npc_relationship_events_v281a.gd
godot --headless --path . --script res://tests/test_npc_event_director_v281b.gd
godot --headless --path . --script res://tests/test_npc_romance_v1_11.gd
godot --headless --path . --script res://tests/test_npc_marriage_v1_13.gd
```

4. Teste manual: carregar um save **de teste** em mapa com NPC de demonstração e realizar um evento antigo. Iniciar, fechar antes da última fala (não conclui), reiniciar, escolher opção, concluir, salvar e recarregar para comprovar registro único. Enquanto um evento está ativo, verificar relógio parado, controles bloqueados e retorno da câmera/rotina após sair.
5. Para caminhar com eventos usando `walk`, é preciso haver `NPCNavigationArea` e o marcador de destino existente no mesmo mapa. Sem configuração de navegação, a cena é cancelada por segurança.
6. Teste de localização automática somente quando houver evento aprovado com marcador já colocado por você. Nenhuma localização foi inventada no patch.

### Testes executados neste ambiente

- 17/17 **auditorias Python** da pasta `tests/` aprovadas, incluindo V2.8.1A e V2.8.1B.
- Teste GDScript da V2.8.1B **escrito, mas não executado**, pois não foi encontrado executável do Godot neste ambiente. Não há confirmação de compilação, física ou interface em tempo real.
- Nenhum arquivo foi excluído. Nenhuma cena de mapa, item, sprite, retrato, arquivo de save, `project.godot` ou `.uid` foi alterado.

## Próximo passo previsto (V2.8.1C)

Testes de integração reais no Godot, recuperação frente a descarregamento de atores/câmera, feedback para salvamentos adiados, depuração F9 e regressões; somente depois os eventos individuais da Cece V2.8.2.

## Verificação de arquivos editados manualmente

Hashes SHA-256 esperados **antes** de aplicar a V2.8.1B (base com V2.8.1A instalada):

| Caminho | SHA-256 anterior |
|---|---|
| `autoload/SaveManager.gd` | `40988a390dbc27c77af1614b131a5f06f2083b1c856984fb49e5350320408380` |
| `scripts/maps/MapManager.gd` | `1239441b3b532387b2fd65673a4fc92bea256049fbed50aed1ea93408a5cd822` |
| `scripts/npcs/NPCController.gd` | `ab2a2590529d3762330853c0e030dfdc0299c1fcbc406afdd6c6a3d2a5cda35c` |
| `scripts/npcs/NPCDialoguePanel.gd` | `ef90e81adf9759787104f9a5c7d31f019a18220ffedfe64fd484e310eff1d673` |
| `scripts/npcs/NPCRelationshipEvents.gd` | `34025324dc99314ea97fc1717c6be506c489c8a0bd0750e4fff03c015a12aa91` |
| `scripts/player/player.gd` | `5ad6d9ddfe98ca2f3a79089dbaf36332a4c2f311a4c54879ac3c9331bdc12c0a` |
| `scripts/world/TimeSystem.gd` | `98ff521e5cdf584a2c2fe6ecdea7692ee712ac2a5d387688be344ff536454fc6` |

Se um hash não coincidir, **não sobrescreva automaticamente**: reveja e mescle suas alterações locais. Isto também permite identificar um patch anterior não instalado.
