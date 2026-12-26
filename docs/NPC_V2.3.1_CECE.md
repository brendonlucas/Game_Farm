# V2.3.1 — Cece Rosa

Base V2.2.4. Instalar na raiz do projeto. Nenhuma exclusão. A agenda usa os mecanismos existentes de percurso, pausa por interação e save; não migra ou reseta NPCs existentes. Novas partidas registram a casa da Cece como residência; saves antigos conservam a última posição e passam a seguir a nova meta.

- Seg–qui: 06h em casa, 07h flores, 08h saída para loja, 09h trabalho, 17h saída para praça, 17h30 lazer, 19h casa, 22h dormir.
- Sexta: igual, mas 17h rumo aos lírios e 17h30 cuidado das flores.
- Sáb–dom: 06h casa, 08h flores, 10h praça, 12h almoço, 14h lírios, 17h praça, 19h casa, 22h dormir.
- Chuva: conserva a agenda. Tempestade: atividades dentro de casa. Neve: seg–sex retorna às 18h; fim de semana praça até 10h30 e lírios até 15h, restante em casa.

Os horários indicam metas, não teleporte. A ida às 08h não conta como trabalho antes das 09h; trabalho exige chegar ao ponto. Se chegar cedo, aguarda no ponto de trabalho. O gerenciador exibe a agenda prevista, inclusive quando há uma meta de teste ou atraso. O campo da última atividade no save representa a última chegada; a depuração mostra caminhada/conversa separadamente. Guardachuva, dormir deitado e outras animações não foram incluídos; o ponto de dormir é ao lado da cama, com idle. Usa `cece_bedside` e `cece_house_flowers` já existentes. O ponto de rotina `lake/cece_flowers` fica agora na região do lago; o antigo ponto da vila é mantido somente como âncora para saves anteriores e alterações de editor. Ver NPC_V2.3.1.1_LAGO.md. O jogador pode reposicionar os marcadores, preservando IDs.

Teste: F9 > horário/data/clima. Dia 1 = segunda-feira; dia 5 = sexta-feira; dia 6/7 = fim de semana. Fechar F9 para o tempo andar. Na aba NPCs, limpar destino de teste se houver. Verifique saída às 08h, trabalho às 09h ou ao chegar, saída às 17h, mudanças de mapa sem teleporte, tempestade e neve. O restante dos NPCs permanece provisório.

Teste automatizado (requer Godot 4 e recursos do projeto): `godot --headless --path . --script res://tests/test_npc_cece_routine_v231.gd`. Não executado nesta entrega.
