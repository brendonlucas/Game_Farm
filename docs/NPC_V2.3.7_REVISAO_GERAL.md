# V2.3.7 — Revisão e integração geral dos NPCs
Base: V2.3.6 (V0.9 + patches cumulativos). Extraia na raiz, após V2.3.6. Nenhum arquivo a excluir.

## Correções
- Quando o horário de trabalho começa durante uma caminhada para o mesmo ponto, atualiza a atividade pendente sem cancelar ou reconstruir a rota. Preserva modos manual e interação.
- Evita uma segunda sincronização das instâncias no mesmo tick quando já realizada pelo gerenciador; mantém a sincronização com relógio pausado ou agendas desativadas.
- A transição automática exige a existência de um marcador de chegada conhecido, inclusive em mapas descarregados. Não muda o registro para um destino ausente. Não aceita mais a antiga lista provisória de IDs como prova de existência de pontos para o F9.
- Diagnóstico do F9 distingue bloqueio salvo, marcador de origem/destino ausente e caminhada fora do mapa. Um bloqueio permanece seguro até revalidação ao carregar o mapa; não força teletransporte.
- Nenhuma alteração de horários, perfis, sprites, mapas, colisões, formatos de save ou interiores.

## Auditoria realizada
`python tests/audit_npc_v237.py` executado na base reconstruída: 13 personagens, 136 variantes de agenda, 117 destinos de atividade, 184 marcadores declarados, 40 conexões direcionais fora da fazenda, 352.352 resoluções de agenda (inclui 02:00 como limite lógico), seis lojas com titular único. Nenhuma duplicidade de ID ou destino simultâneo nas agendas verificadas. A auditoria usa declarações textuais do pacote; não mede colisões, trajetos reais ou FPS.
A conexão antiga fazenda/vila não tem o marcador de fazenda na base e não representa o caminho intermediário atual. Não participa das 13 rotinas; será necessário integrá-la antes de visitas de NPCs à fazenda. Não foi alterada para preservar o mapa do usuário.

## Testes no Godot (pendentes)
`godot --headless --path . --script res://tests/test_npc_integration_v237.gd`
1. Começar antes de 09:00; observar um comerciante que chega depois da abertura; verificar atividade e atendimento.
2. Acompanhar Cece, Júlia e Astrid por diferentes mapas, entrando e saindo rapidamente de interiores.
3. Salvar durante uma caminhada, carregar e verificar retomada. Repetir com relógio pausado.
4. Testar sexta-feira à noite e fechamento da taverna à meia-noite; segunda fechada.
5. No F9, verificar avisos de destino ausente/bloqueado; não remover marcadores do mapa principal sem backup.
6. Testar tempestade e dois domingos consecutivos; confirmar rotinas e FPS com elenco ativo.

Os encontros são agendas com marcadores separados, ainda não diálogos sincronizados. A simulação de rotas nunca visitadas permanece uma estimativa. Não há execução de Godot disponível no ambiente de preparação.
