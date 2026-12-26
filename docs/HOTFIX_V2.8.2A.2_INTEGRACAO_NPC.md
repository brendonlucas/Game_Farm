# FazendaRPG — V2.8.2A.2 | Hotfix de integração

## Causa confirmada
O NPCManager.gd incluído na V2.8.2A para habilitar os botões F9 foi derivado
do script anterior à V2.8.1A. Ao sobrescrevê-lo, foram perdidos o preload
de NPCEventSession, a sessão de eventos, sua limpeza na troca de mundo
e as APIs de consulta/reserva/cancelamento/conclusão de eventos.
Reprodução em Godot 4.8: NPCDialoguePanel.gd:1003 falha ao inferir o tipo
de fresh, pois begin_relationship_event() não existe. MapManager e
ToolController falham na compilação de dependências. Isso explica os
erros de context() e new() em GDScripts não carregados corretamente.

## Correção
Mesclado NPCManager.gd da V2.8.1A com a função debug_adjust_friendship()
da V2.8.2A, sem apagar qualquer outra funcionalidade aprovada.
Nenhuma mudança no mapa, painel de diálogo, catálogo, diretor, F9 visual,
regras de amizade ou estrutura dos saves. Nenhuma exclusão.

## Instalação
Após os patches V2.8.1A/B/C/D, V2.8.2A e o hotfix V2.8.2A.1:
faça backup, feche o Godot e extraia na raiz do projeto.
O único arquivo de produção substituído é autoload/NPCManager.gd.
Caso tenha alterações manuais nele, não substitua cegamente: aplique a
diferença docs/NPCManager_V2.8.2A.2.patch sobre a versão V2.8.2A ou
mescle os trechos com a sua cópia.

## Testes executados
Godot 4.8.stable, headless, em cópia reconstruída com os patches
sequenciais e diretório user:// isolado.
- Antes: falha de compilação reproduzida no carregamento de test_map.tscn.
- Depois: test_map.tscn executado por 120 frames, saída 0, sem SCRIPT ERROR
  nem ERROR no log (aviso de UID de textura preexistente).
- test_npc_cece_catalog_load_v282a.gd: saída 0.
- test_npc_cece_events_v282a.gd: saída 0.
- test_npc_map_start_v282a2.tscn: verificações passaram e saída 0; mundo
  sintético, MapManager e diretor instanciados, leitura do contexto,
  consulta de gatilhos, transição para vila, painel Cece aberto, API F9,
  reserva/cancelamento/conclusão do evento 2, pré-requisito do evento 4,
  save sintético. Sem SCRIPT ERROR, mas há erros de recursos descritos abaixo.
- Integridade do ZIP e comparação estática: verificadas.

## Limitações e pendências
A base de trabalho não contém algumas artes originais (sprites de Júlia,
Luna, Astrid e Matilda; também falta male_movement.tres).
O teste integrado emitiu erros de carregamento desses recursos e avisos
de UID; não foram substituídos nem alterados. O teste não comprova
a presença desses arquivos no computador do jogador.
O menu F9 foi testado pela API de amizade, não por cliques visuais.
O evento de 4 corações foi validado por regras e elegibilidade; não foi
percorrido visualmente em uma partida.
A validação final é entrar na fazenda e vila e testar F9 e os eventos da
Cece no projeto real do usuário. Não iniciar V2.8.2B antes disso.
