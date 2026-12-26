# NPCs V1.10 — Aniversários e calendário social

Requer V1.1–V1.9 aplicadas. Extraia na raiz do projeto. Não substitui cenas da vila, tilesets, MapManager ou project.godot.

## Regras
- Calendário do TimeSystem: quatro estações de 28 dias, ano de 112 dias. Datas de aniversário repetem a cada ano; o dia de jogo continua o mesmo até o início do próximo dia, inclusive após meia-noite.
- Comerciante: 12 de Primavera. Moradora: 8 de Verão. Datas provisórias já cadastradas.
- A aba Relacionamentos tem botão CALENDÁRIO SOCIAL. Setas alternam estações; borda verde = hoje; asterisco = aniversário conhecido. Desconhecidos não aparecem. A lista de aniversários é rolável.
- Fala especial uma vez no aniversário, após apresentação e antes das condições climáticas. Conversar pontua pelas regras V1.8; cancelar não consome a fala especial.
- Presentes de aniversário multiplicam por 3 o efeito base, positivo ou negativo, respeitando o limite de amizade. Continua uma unidade por dia, com confirmação e sem revelar preferência. Se já houver dois presentes na semana, permite o terceiro no aniversário. Se ainda não tiver atingido dois, o presente de aniversário conta normalmente. Não acumula bônus para outros dias.
- Saves anteriores continuam válidos (sem novos campos obrigatórios). gift_count aceita 3 para registrar a exceção; não se recomenda voltar à V1.9 após entregar três presentes.

## Teste
F6 em scenes/tests/npc_dialogue_demo.tscn. WASD mover, F conversar, G presente, J próximo aniversário, N próximo dia, I próxima estação, C clima, B amizade, R reset. Conheça o personagem antes de presentear. A tecla J avança a data de teste, não o relógio de uma partida real.
No jogo normal, abra o inventário > Relacionamentos > Calendário Social.

Teste automatizado (Godot 4, terminal na raiz):
`godot --headless --path . --script tests/test_npc_birthdays_v1_10.gd`
Os testes de V1.9 devem continuar funcionando em datas normais. Não executado no motor neste ambiente.

## Compatibilidade
Nenhuma exclusão. Se alterou os arquivos desta atualização manualmente, preserve suas mudanças e faça merge. Não altera rotinas de trabalho, idade, festas ou sistema de romance.
