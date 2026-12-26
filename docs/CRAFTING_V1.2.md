# Crafting V1.2 — posicionamento e remoção

Requer a V1.1.3 instalada. Extraia na pasta que contém project.godot.
- Selecione a bancada, tocha ou caminho de pedra na hotbar. Aponte o mouse para uma célula próxima do personagem. Verde = permitido; vermelho = bloqueado. Clique esquerdo para colocar. Shift + clique direito sobre o objeto para recolher. Cada operação movimenta uma unidade.
- Bancada ocupa 2×1 tiles de 16 px (escala do Ground preservada), possui colisão. Tocha e caminho ocupam 1×1, sem colisão. Todos impedem sobreposição e plantio. Sprites de mundo provisórios usam os ícones existentes.
- Alcance inicial: 112 unidades de mundo (3,5 tiles no mapa de teste). Não permite sobre água, solo arado, mudas, recursos, construções, colisões ou jogador.
- Salvamento por mapa em `placed_object_maps`, com ID individual, posição em células e estado reservado para estações futuras. Segue o fluxo de save manual/autosave existente, sem gravar continuamente em disco. Saves anteriores sem a chave são aceitos; F6 sem save mantém objetos apenas na sessão.
- Remoção bloqueada se inventário cheio ou estado da estação não vazio. Não existe ainda interface da estação, iluminação da tocha, rotação ou sprites finais de mundo.

## Testes manuais no Godot
1. Carregar save anterior; fabricar e mover as três receitas para a hotbar.
2. Posicionar cada uma em terra livre; conferir consumo de uma unidade e alinhamento à grade.
3. Tentar sobre água, construção, árvore, plantação, objeto já colocado, jogador ou longe demais.
4. Caminhar sobre piso e tocha; bancada deve bloquear passagem. Tentar arar/plantar onde há objetos.
5. Shift + clique direito para recolher; testar inventário cheio, mudança de slot e abrir inventário/pausa.
6. Salvar, sair e carregar; conferir posição, quantidade e colisões. Recolher, salvar e recarregar novamente.
7. Verificar agricultura, mineração e demais ações anteriores.
