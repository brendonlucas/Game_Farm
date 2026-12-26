# NPC V2.6.6 — Ateliê e prefeitura

Base: V2.6.5. Copie o conteúdo do ZIP para a raiz do projeto. Nenhuma exclusão. Nenhuma cena, sprite ou arquivo de economia anterior é substituído.

## Ateliê

Aproxime-se do ponto `atelier_customer` no centro da sala (288, 180) e pressione F (ou a tecla de interação configurada). O serviço exige Patrícia no ponto de trabalho; Astrid pode substituí-la quando a titular está em expediente e ainda não chegou. Os horários, folgas, almoço e clima são derivados das agendas existentes.

O serviço é um tingimento da calça azul da sprite original compatível: Terracota e Verde oliva (90 G), Ameixa (140 G, 4 corações), Grafite (160 G, 6 corações). Desconto da titular igual ao das demais lojas. A prévia é gratuita; somente confirmar a primeira liberação cobra. Trocas entre cores liberadas e original são gratuitas. Cores e desbloqueios ficam no snapshot do save, persistidos no salvamento normal. A interface não altera a sprite até confirmar.

As sprites originais são compostas, sem camadas modulares de roupas. O shader só atua nas quatro folhas conhecidas da base (`player_idle`, `player_moves`, `player_axe`, `player_regador` na pasta player_masc), selecionando os tons de tecido azul. Ações com folhas diferentes mantêm o visual original. Se idle/walk forem de outras folhas ou houver material personalizado, o serviço de tingimento fica indisponível e não cobra. Não modifica retratos, equipamento, gênero, escala ou animações. Se você substituiu o conteúdo das folhas originais mantendo os nomes, confira a prévia antes de comprar.

## Prefeitura

Aproxime-se do ponto `town_hall_visitor` (288, 232) em frente ao escritório e pressione F. Antônio precisa estar trabalhando no escritório, não em visita externa ou intervalo. Consulte a agenda atual de oito estabelecimentos, titular e períodos de atendimento. Os horários mudam com clima/dia/rotina, mas são previstos: não garantem a chegada física.

Cadastro gratuito da fazenda: nome do jogador, propriedade, data da última atualização, situação real de galinheiro e estábulo, obras/melhorias e quantidade de animais. A atualização grava somente um registro administrativo no save, não altera recursos, contratos, progresso narrativo ou acesso à propriedade. Nenhuma taxa, imposto ou licença obrigatória foi criada. Projetos comunitários e catálogo completo de roupas permanecem para etapas futuras.

## Validação

`python tests/audit_civic_services_v266.py` — auditoria textual e modelos, não executa o GDScript.
`godot --headless --path . --script res://tests/test_civic_services_v266.gd` — teste de regressão para executar com Godot. O motor não está disponível neste ambiente. Teste também a abertura/fechamento das janelas, troca de cores, salvamento e recarga e a visita à prefeitura em diferentes horários.
