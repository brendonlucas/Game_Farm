# Armazenamento V1.2 — Inventário duplo

Instalação: aplicar sobre a V1.1, mantendo o caminho scripts/inventory/PlayerInventoryUI.gd. Não aplicar a V1.10.4 descartada.

- Painel dedicado de armazenamento, com o baú acima da mochila e a hotbar original centralizada abaixo.
- Grade do baú: seis colunas, slots de 48 unidades lógicas, espaçamento de 6. A janela de 210 unidades exibe quatro linhas; baú reforçado tem oito linhas totais e rolagem com fade.
- Mochila: todos os 30 slots em seis colunas e cinco linhas. Hotbar: dez slots reais, sem duplicação de dados.
- Título e ocupação do baú, ocupação da mochila, sombras, quantidades, indicadores de água e tooltip completo nos três espaços.
- Dados consultados pelo chest_status da V1.0; atualização a cada 0,2 s se houver mudanças, sem reconstruir a grade ou perder a rolagem. Não modifica os dados dos inventários.
- ESC/I/X, distância, pausa e funcionamento do relógio preservados da V1.1. O painel normal é ocultado enquanto o baú está aberto e retorna ao abrir o inventário novamente.
- O painel se ajusta à altura disponível acima da hotbar e do nome do item selecionado.
- Esta etapa é somente visual. Transferências, botões de gerenciamento, edição de nome/cor e animações do baú serão desenvolvidos nas próximas etapas. Integração com crafting adiada.

## Testes manuais no Godot
1. Abrir baú de madeira: 24 slots, seis colunas e quatro linhas sem scroll.
2. Abrir reforçado: 48 slots, quatro linhas visíveis, rolagem até a última linha.
3. Conferir 30 slots da mochila, dez na hotbar, quantidade, sombras e água dos regadores.
4. Passar mouse sobre itens reais nas três áreas; verificar tooltip, inclusive ao rolar.
5. Redimensionar janela e testar escala do inventário/hotbar; conferir ausência de sobreposição.
6. Confirmar que clicar ou arrastar não altera itens nesta versão.
7. Fechar por ESC/I/X, afastar-se e reabrir inventário comum. Verificar relógio e estações.

Validação realizada: inspeção estática da alteração e da estrutura do ZIP. Godot não disponível no ambiente; compilação e resultado visual ainda precisam ser testados.
