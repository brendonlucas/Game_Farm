# Armazenamento V1.1 — Interação e capacidade
Requer Armazenamento V1.0 sobre FazendaRPG V1.10.3. Não aplicar a V1.10.4 descartada.

## Instalação
Extrair na raiz de project.godot, mantendo os caminhos. Backup recomendado.

## Escopo
- Clique direito sobre um baú existente abre uma inspeção de leitura, usando o mesmo contexto validado da V1.0. A interação tem prioridade sobre plantio e sobre uso de ferramentas; não abre por cima de outros menus.
- Nome atual, ícone, quantidade de slots ocupados, conteúdo e capacidade por instância. 6 colunas, quatro linhas visíveis; baú reforçado possui oito linhas totais. A UI é provisória e não transfere itens.
- ESC, tecla de inventário e botão de fechar encerram o contexto. Validação a cada 0,2 s fecha a interface se o baú, alcance, mundo ou inventário deixarem de ser válidos. O jogador permanece parado enquanto a interface está aberta, como nas estações físicas atuais.
- O calendário continua avançando com baús abertos. Inventário comum continua pausando o calendário; produção das fornalhas permanece independente.
- Shift + clique direito continua recolhendo um baú vazio, com proteção do núcleo para baús ocupados.
- Nenhuma alteração no estado ou formato de save do baú. Nenhuma integração com crafting.

## Teste manual no Godot
1. Fabricar e posicionar um baú de madeira e um reforçado, abrir cada um com clique direito, inclusive com semente selecionada. Confirmar 24/48 slots e rolagem do reforçado.
2. Confirmar que abrir fora do alcance retorna aviso, sem plantar ou abrir outra interface.
3. Aguardar pelo menos um passo do relógio com o baú aberto; fechar com X, ESC e tecla do inventário em tentativas separadas.
4. Verificar que mochila, hotbar, abas e crafting continuam funcionais após fechar. O baú não deve aceitar alterações de itens nesta versão.
5. Recolher um baú vazio com Shift + clique direito. Em teste com baú preenchido pelo núcleo, confirmar bloqueio de remoção. Salvar e carregar.
6. Em teste com reposicionamento externo do jogador, verificar fechamento automático fora do alcance.
7. Abrir uma bancada e uma fornalha para confirmar que ambas continuam funcionando.

Validação: revisão estática e integridade do pacote. Engine Godot indisponível neste ambiente; não houve execução dos testes.

Próximo: V1.2 interface de inventário duplo; V1.3 transferências. Personalização, hover, animações e acabamento nas etapas planejadas.
