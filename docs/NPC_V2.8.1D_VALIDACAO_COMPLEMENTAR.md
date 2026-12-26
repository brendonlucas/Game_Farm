# FazendaRPG — V2.8.1D: validação complementar da infraestrutura

**Estado desta entrega:** pacote incremental **somente com arquivos novos de testes e documentação**. Não altera scripts de produção, saves, cenários, arte, atalhos F9 ou projeto.godot.

## Fonte de verdade e escopo

- Base reconstruída nesta análise: `FazendaRPGv0.10.0.zip` → `FazendaRPG_PATCH_V2.8.1A.zip` → `FazendaRPG_PATCH_V2.8.1B.zip`, aplicados nessa ordem, em uma **cópia isolada**.
- A entrega V2.8.1C foi mencionada anteriormente como diagnóstico do F9, mas **seu ZIP não foi encontrado na sessão atual**. Por segurança, este patch **não tenta reconstruí-la, sobregravá-la ou garantir seu conteúdo**. Os arquivos novos da V2.8.1D podem ser colocados sobre sua cópia local após A/B/C sem substituir os arquivos anteriores.
- Nenhum evento oficial da Cece foi adicionado, e nenhuma regra narrativa nova foi aprovada por esta entrega.

## Arquivos novos

1. `tests/audit_npc_event_integration_v281d.py` — 34 verificações *estáticas* das interfaces entre eventos, diretor, atores, mapa, relógio, painéis, save e catálogo.
2. `tests/test_npc_event_integration_v281d.gd` — **teste Godot pendente de execução**: sequência de eventos, pré-requisitos, flags narrativas, estados românticos, registro único, reserva, câmera, controle de atores, bloqueio do save e troca de mundo.
3. `tests/run_event_validation_v281d.py` — executa todas as auditorias Python e, **somente quando um executável é fornecido**, as suítes GDScript selecionadas.
4. `docs/NPC_V2.8.1D_VALIDACAO_COMPLEMENTAR.md` — relatório, limitações e roteiro de testes.

## Evidências observadas na cópia isolada

- Integridade do ZIP da base, A e B: verificada (`ZipFile.testzip() == None`).
- Scripts de A e B: todos os arquivos dos patches correspondem byte a byte aos arquivos da cópia reconstruída, exceto arquivos de A intencionalmente substituídos por B.
- **18/18 auditorias Python passaram**, incluindo a nova auditoria de 34 verificações.
- A checagem da etapa C **não foi executada** nesta cópia; sua instalação/funcionalidade não pôde ser confirmada.
- **Nenhum teste GDScript foi executado** neste ambiente: o executável do Godot 4.8 não está disponível e não foi possível obtê-lo.
- Não foi executado jogo interativo, simulação de física, renderização de câmera, teste de UI, navegação real ou abertura do F9.

## Como usar (na cópia atual do usuário, com backup)

Extraia o ZIP na raiz do projeto, mantendo os caminhos. O patch V2.8.1D **não substitui** o V2.8.1C e não sobrescreve nenhuma alteração de produção.

### Auditorias Python

```sh
python tests/run_event_validation_v281d.py
```

A saída é a aprovação/reprovação das auditorias Python, **não** a validação do jogo.

### Testes GDScript — Godot 4.8

```sh
python tests/run_event_validation_v281d.py --godot "caminho/para/o/Godot_4.8"
```

Também é possível executar diretamente os arquivos `.gd` pelo terminal:

```sh
godot --headless --path . --script res://tests/test_npc_relationship_events_v281a.gd
godot --headless --path . --script res://tests/test_npc_event_director_v281b.gd
godot --headless --path . --script res://tests/test_npc_event_integration_v281d.gd
```

Se houver erro, registrar **primeira falha real**, stack trace, versão do motor e ordem dos patches, antes de alterar scripts.

### Cenários manuais indispensáveis

1. Fazer backup dos saves e iniciar **mundo de testes**. Usar um NPC de demonstração, não alterar o elenco oficial.
2. No F9, verificar se o diagnóstico V2.8.1C existe e apresenta informações sem alterar o save; **se não existir, o C não está instalado corretamente**.
3. Iniciar um evento permitido, fechar antes da conclusão e conferir que permanece disponível sem conceder pontos.
4. Iniciar novamente, concluir uma única vez, salvar, recarregar e conferir histórico e pontuação sem duplicação.
5. Durante evento ativo, tentar salvar: a V2.8.1B devolve `ERR_BUSY`. Confirmar que o mundo anterior permanece íntegro. **O reenvio automático de autosaves adiados ainda não foi implementado.**
6. Validar congelamento do relógio, bloqueio dos controles e ausência de outra conversa/loja/transição durante a cena.
7. Testar retorno da câmera e retomada da rotina do NPC após conclusão e cancelamento.
8. Testar caminhada de evento *somente com marcador e navegação existentes*; nunca reposicionar NPC ou colocar novos marcadores sem aprovação.
9. Testar troca de mundo e descarregamento de cena; conferir que a reserva temporária é liberada, sem duplicar atores.
10. Verificar que mapas, sprites, retratos, arquivos `.uid` e saves existentes permanecem preservados.

## Pontos que ainda exigem validação/correção

- Compatibilidade efetiva com o diagnóstico F9 da V2.8.1C, indisponível nesta sessão.
- Política para autosave retornando `ERR_BUSY`: ainda não há fila de gravação automática, conforme a própria documentação da V2.8.1B.
- Recuperação de espera por sinal `event_walk_finished` se um ator for descarregado antes de emitir o sinal: merece teste controlado no motor.
- Avaliar junto ao usuário os resultados dos testes GDScript e manuais **antes** de avançar a eventos oficiais da Cece.

**Exclusões:** nenhuma. **Arquivos de produção modificados:** nenhum.
