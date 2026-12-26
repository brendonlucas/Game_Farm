# NPC V2.2.3B — população e transições

Base obrigatória: V0.9 + patches até V2.2.3A. Instale este ZIP depois do A, sem apagar arquivos.
Não substitui a vila, as cenas individuais dos 13 NPCs, seus sprites ou retratos.

## Partida normal (F5)
O MapManager informa qual mapa está ativo. O NPCManager cria a cena individual do NPC somente nesse mapa, quando existe um ponto lógico válido, e descarta suas próprias instâncias ao sair dele. Não há cópias automáticas em cada mapa. O estado social continua no save existente. Ao caminhar em um mapa carregado, o NPC precisa chegar ao marcador de saída para mudar de mapa. Em mapas não ativos o deslocamento é lógico e imediato (sem tempo de viagem simulado ainda). Se a próxima região for a que o jogador está visitando, o NPC aparece na chegada e caminha até o destino.

Os marcadores azuis V2.2.3A são as ligações dirigidas. `Map ID` e `Point ID` identificam a saída; `Target Map ID` e `Target Point ID` identificam a chegada. A busca de rotas usa ligações declaradas carregadas e as seis conexões de vila já cadastradas. Marcadores vistos ficam disponíveis durante a sessão para consultas entre mapas não carregados. Conexões duplicadas são rejeitadas. Mapas customizados ainda precisam dos pares de marcadores, das áreas de navegação e da integração de carregamento do MapManager; a praia/floresta e suas rotinas não são finalizadas aqui.

## Posições de teste (não definitivas)
- Cece: casa (`cece_house / cece_home`), loja geral em dias úteis das 09h às 17h (`general_store / cece_work`). Horário experimental; será substituído na V2.3.
- Luiz: loja geral, balcão.
- Elizabeth: loja de animais, balcão.
- Eduardo e Luna: ferraria, em dois pontos distintos.
- Matilda: taverna, balcão.
- Matheus e Liza: carpintaria, em dois pontos distintos.
- Júlia, Astrid, Patrícia, Antônio e Rodrigo: seus marcadores `*_start` na vila, até criar seus locais definitivos. Rodrigo continua com loja de pesca planejada na praia.
Os comerciantes permanecem disponíveis provisoriamente enquanto estiverem nos balcões, sem definir horários de expediente definitivos. O atendimento de teste antigo é preservado nas demos.

## Testar transições
1. F5, vá à vila ou à casa da Cece. Acesse F9 > NPCs e escolha Cece.
2. Em Map ID / Point ID, informe `village` / `cece_flowers` ou `general_store` / `cece_work`. Clique em **Caminhar até destino (entre mapas)** e feche F9. Acompanhe a saída, entrada e caminhada. Se um mapa não estiver aberto, a passagem é simulada.
3. Interaja com a NPC durante o percurso, encerre e confirme que ela retoma a caminhada.
4. **Retornar à rotina provisória** limpa o comando de teste. O comando é mantido somente durante a sessão; as chegadas lógicas usam o save normal. Use um save de teste.

## Modo manual preservado
Na fazenda, os NPCs colocados para teste continuam como antes. A cópia de demonstração da Cece que já existia na vila é ignorada na instância carregada durante a partida (não é removida do arquivo da cena). Para manter um NPC manual na vila/interior, ative `Keep Manual In Managed Maps` na instância ou preencha `Manual Test Destination`. A instância manual tem prioridade sobre a automática naquele mapa. `Manual Test Destination` permanece um teste local. Para deslocamento entre mapas, use o comando F9 acima, com um NPC gerenciado. NPCs de teste manuais na fazenda podem coexistir fora da tela com a população automática em outros mapas; retire-os do mapa quando terminar os testes, se desejar uma partida definitiva.

## Verificação
Revisão estática, verificação dos pares de marcadores e ZIP. Incluído `tests/test_npc_population_v223b.gd` para execução em Godot, além dos testes das versões anteriores. Godot não disponível neste ambiente; sprites/retratos originais também não vieram no ZIP de análise. Teste a execução e reposicione os pontos provisórios da vila conforme os seus edifícios.
