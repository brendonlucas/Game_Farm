# NPCs V1.11 — Romance e namoro

Requer o projeto com os patches anteriores até V1.10. Extraia na raiz. Nenhuma cena de mapa, economia, sprites ou calendário alterada; somente a cena de demonstração F6 recebe novo título.

## Regras provisórias
- Apenas NPC adulto com `romanceable: true` e conhecido pode receber uma declaração. A moradora de teste (25 anos) permite romance; o comerciante não.
- Declaração com 2500 pontos (10 corações), sem item obrigatório. Confirmação explícita antes de gravar. A resposta é escrita no cadastro `romance_lines` (`declare`, `dating`, `break_up`), com fallback na declaração/término. A aceitação é determinada pelas regras, sem sorteio.
- Um namoro por mundo; impede a declaração enquanto outro NPC estiver namorando. Namoro libera 3500 pontos / 14 corações; não concede pontos automaticamente. Ganhos e perdas de conversas e presentes continuam sujeitos aos limites existentes. Não existe término automático ao perder amizade.
- Término confirmado volta ao teto de 2500, sem outra penalidade. Nova declaração ao mesmo NPC não é permitida no mesmo dia. Cancelar antes da confirmação não modifica dados; após confirmação o estado já está salvo em memória mesmo se fechar a caixa de resposta.
- Campos opcionais `romance_status` (`single`/`dating`) e `romance_day` (dia absoluto da última transição) no registro por mundo. Saves anteriores sem esses campos são tratados como solteiros; versão do save mantida. Não há casamento nem eventos de namoro ainda.
- Falas românticas têm prioridade acima da amizade comum e abaixo dos aniversários e condições climáticas existentes. A ficha social e as notificações passam a respeitar o limite do relacionamento.

## Teste manual
Abra `scenes/tests/npc_dialogue_demo.tscn` com F6. Aproxime-se da moradora (WASD), pressione F, conclua a apresentação. L no mundo temporário eleva a amizade da moradora ao teto atual. F, Declarar sentimentos, Confirmar declaração. Feche a resposta, converse novamente ou entregue um presente. F e Terminar namoro solicitam confirmação. N avança um dia, R restaura os NPCs. O menu F9 na partida normal exibe estado do romance e mantém ajuste de amizade exclusivo para NPCs de teste.

## Testes
`godot --headless --path . --script res://tests/test_npc_romance_v1_11.gd`

Teste de execução pendente: não havia binário Godot no ambiente de criação do patch. O mapa manual continua intocado. Se você editou os scripts de inventário ou DeveloperMenu, faça merge em vez de sobrescrever suas alterações.
