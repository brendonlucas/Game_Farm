# Decoração V1.2 — Profundidade das cercas e portões animados

Instalar sobre Decoração V1.1. Manter a estrutura de pastas do ZIP.

- A origem de Y-Sort de cercas e portões passa a coincidir com o centro da linha de colisão. A posição mundial da arte e as células reservadas são mantidas.
- Portões: 7 quadros por orientação (32×48), abertura e fechamento reversíveis em aproximadamente 0,27 s. O estado lógico de abertura é salvo imediatamente; a animação é transitória, e a colisão acompanha esse estado lógico.
- Fechamento verifica a caixa de colisão dos pés do personagem, em vez de apenas o ponto central.
- Prévia usa a mesma regra de orientação que o portão instalado.
- Atualização das conexões recalcula cada célula afetada uma vez.
- Nenhuma alteração em camas, luzes, pisos, caminhos, bancadas, baús ou formato dos saves.

## Testes manuais no Godot
1. Caminhar em ambos os lados de uma cerca horizontal: o corpo do jogador deve aparecer integralmente à frente quando os pés estão abaixo da cerca; atrás quando se aproxima por cima.
2. Repetir junto a uma cerca vertical, canto, junção e cerca reforçada.
3. Abrir/fechar o portão horizontal e vertical; conferir a passagem e a animação em ambos os sentidos.
4. Tentar fechar enquanto os pés ocupam a área de colisão; o portão deve permanecer aberto.
5. Alternar rapidamente o portão, remover uma peça vizinha e verificar as conexões.
6. Salvar, sair e carregar: as posições e os estados aberto/fechado devem ser preservados.
7. Conferir que luzes, camas e estações mantêm seu comportamento.

O teste de geometria em tests/test_decor_geometry.gd foi ampliado. A engine não está disponível no ambiente de criação do patch; executar no projeto completo após importar a textura.
