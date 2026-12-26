# NPCs V1.6 — Atendimento e horários comerciais

Requer NPCs V1.1–V1.5 e os sistemas de interiores/comércio da Vila V1.8–V1.9. Extraia na raiz, preservando a estrutura. Sem exclusões, novos autoloads, mudanças de save, preços, catálogo, estoque, tileset ou cena da vila. Faça backup se editou MapManager.gd ou DeveloperMenu.gd; veja a seção de integração abaixo.

## Regras
- Loja geral (`agriculture`): responsável provisório `test_merchant`, conforme cadastro V1.4. Segunda a sábado, 08:00 inclusive a 18:00 exclusivo; domingo e tempestade sem expediente. Chuva normal não fecha a loja.
- A agenda ativa é a única fonte de horários. Durante expediente, exige registro `work` no mapa e ponto do trabalho, ator ativo único, visível, parado e a até 2 px do marcador do balcão. A checagem da partida exige ator e marcador dentro do interior ativo. Não basta ter o estado lógico simulado no save.
- Antes de chegar ao balcão, exibe "Sem atendente"; fora do expediente, "Loja fechada". Pressionar F informa a razão e horários, sem abrir ShopPanel. A condição é reavaliada quando a ação deferida é executada, antes de adquirir a pausa.
- Dentro do expediente e com NPC presente, abre a interface comercial V1.9 existente; o jogo continua pausado durante a negociação. Portas ficam acessíveis fora do expediente para exploração e diálogo. F junto ao balcão continua priorizando comércio/informações. Converse com o NPC fora do raio do balcão, quando acessível.
- Carpintaria, ferraria, loja de animais e taverna permanecem com atendimento provisório até seus responsáveis serem cadastrados. A loja de pesca continua reservada para a praia; F9 Economia segue como ferramenta de depuração, sem restrição de expediente.

## Testes por F6
Abra `scenes/tests/npc_shop_demo.tscn`. Cena herdada do laboratório V1.4, usa estado temporário em memória sem gravar a partida. 1=06h, 2=08h, 3=10h, 4=18h, 5=21h; Espaço=rodar relógio, seta direita=+30 min, C=clima, D=domingo/segunda, I=estação. F testa a autorização do balcão sem transações reais. Ao pressionar 2, aguarde o comerciante caminhar e chegar ao balcão. Pressione 4, D ou selecione Tempestade em C para ver a recusa, mesmo antes que ele saia do local. A interface mostra o estado atual e a última tentativa. O teste de compra real deve ser feito na partida, junto ao balcão da loja geral.

## Integração com mapas
O adaptador `NPCShopSetup.gd` cria uma área de navegação de 8 px, dois marcadores (`store_entrance`, `merchant_counter`) e o ator `test_merchant` em tempo de execução dentro do interior provisório, a partir dos métodos `bounds`, `spawn_foot`, `merchant_point`, `valid_foot`. A cena não é gravada. Os pontos e o ator são filhos da sala e são descartados ao sair. Não cria NPCs na vila exterior. Quando não há configuração externa, a origem/destino descarregado continua sendo simulado pelo NPCManager V1.4. Para que o comerciante também caminhe na vila, configure a área, ator e marcadores `merchant_home`, `general_store_door`, `town_square` conforme os guias V1.3/V1.4; a configuração da moradora é independente. Se instalar qualquer ponto/ator/área NPC próprio no interior, o adaptador não adiciona nenhum recurso automaticamente: configure todos os três tipos manualmente para evitar duplicidades e rotas incompletas.

Para outro comércio, cadastre um NPC com `shop` igual ao ID do catálogo (`carpenter`, `blacksmith`, `animals`, `tavern`), `work` com mapa lógico/ponto de balcão, e pelo menos um slot `activity: work` da agenda nesse mesmo local. Configure marcadores, conexões e atores nas cenas conforme V1.4. Um responsável único por catálogo nesta versão. Se houver dois responsáveis com o mesmo ID de catálogo, a venda é bloqueada até corrigir o cadastro. Horários alternativos derivam de `schedule_rules`. Se nenhum responsável estiver cadastrado, conserva o balcão provisório.

## Mesclagem de scripts personalizados
No MapManager.gd da V1.5, acrescente os preloads `NPC_SHOP` e `NPC_SHOP_SETUP`; compare a alteração do bloco de prompt em `_process`, a chamada de `NPC_SHOP_SETUP.attach()` em `_enter_shop` após validar o spawn e posicionar a sala, o método `_counter_service` e a revalidação em `_open_counter_shop`. Não substitua suas próprias mudanças de mapa. Se usa outro ID de interior, adapte o cadastro e as conexões. No DeveloperMenu.gd, os dois preloads e a informação de comércio em `_refresh_npcs` são opcionais e não afetam as compras.

## Validação
`godot --headless --path . --script res://tests/test_npc_shop_v1_6.gd`
Teste de limites de horário, chuva, domingo, tempestade, contexto inválido, catálogo sem responsável, presença física, duplicação do adaptador, caminhada no interior real, posição incorreta e ocultação. O Godot não está disponível neste ambiente: execute a cena e o teste para confirmar o comportamento em runtime.
