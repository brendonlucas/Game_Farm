# V2.6.7 — Revisão dos serviços comerciais
Base: V2.6.6 + correção V2.6.6.1. Instalar após ambas. Nenhuma exclusão.

- Rotação dos sete pratos em dias de atendimento (terça a domingo). Segunda sem prato adicional; a cada sete semanas cada prato passa uma vez por cada dia aberto. Tempestade continua fechando a taverna; o prato não é adiado pelo clima.
- Compras/vendas validam o total exibido antes de modificar dinheiro, estoque ou inventário. Chamadas legadas e prévias F9 continuam compatíveis.
- As janelas físicas revalidam distância e disponibilidade do atendimento, inclusive serviços subordinados. A prévia F9 permanece independente do balcão. O relógio continua pausado durante atendimento, como antes.
- Atualização da auditoria de fabricação para os 204 itens/103 receitas já existentes. Nenhuma mudança no banco de preços, receitas ou estoques.
- Testes Python executados: 13 auditorias, incluindo economia (83 IDs, 143 rotas de fabricação/processamento em qualidade normal, cinco descontos), rotinas, diálogos, receitas, serviços e fabricação. Testes GDScript incluídos/atualizados, mas não executados: Godot indisponível no ambiente.

## Teste no jogo
1. Loja de animais: comprar/vender um item, comparar o saldo antes/depois com o total mostrado.
2. Taverna: terça da primeira semana oferece omelete; segunda está fechada. Conferir rotação em semanas seguintes.
3. Abrir serviços da ferraria, pesca, taverna, animais e carpintaria, voltar ao catálogo e fechar a loja. Confirmar que o mundo volta a avançar normalmente.
4. Abrir ateliê e prefeitura, verificar que a correção de compilação continua instalada.
5. Conferir o catálogo F9, que não exige proximidade por ser ferramenta de desenvolvimento.

Não há medição de FPS ou compilação Godot nesta auditoria. As proteções econômicas de processamento verificadas se limitam aos produtos comprados de qualidade normal; não representam simulação completa da economia agrícola.
