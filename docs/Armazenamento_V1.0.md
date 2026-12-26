# FazendaRPG — Armazenamento V1.0
Base: V1.10.3. Não instalar a V1.10.4 de moldura descartada.

## Instalação
Extrair na raiz onde está project.godot, mantendo as pastas. Fazer backup antes.

## Escopo
- Estado independente por objeto posicionado, no snapshot `placed_object_maps` existente.
- Baú de madeira: 24 slots; reforçado: 48 slots. Sem limite de peso.
- Migração de baús antigos com state vazio ao carregar o mapa; gravação no próximo commit do mapa.
- Campos de nome/cor preparados (nome até 40 caracteres, oito opções de cor incluindo original).
- Transferência parcial simulada, respeitando empilhamento e propriedades dos itens.
- Retirada automática: pilhas existentes, hotbar livre, mochila livre.
- Remoção de baús contendo itens bloqueada. Nome/cor são propriedades da instância colocada e não seguem o baú recolhido nesta versão.
- Estados de baú inválidos bloqueiam alterações de objetos no mapa, seguindo a política anterior de preservação de saves.
- Sem interface ou interação de abertura nesta etapa. Crafting não acessa baús.

## API
`PlaceableManager.chest_at(point)` identifica o baú.
`chest_status(id, ui)` verifica instância, alcance, mundo, inventário e retorna cópia do estado.
`chest_transfer(id, ui, from_player, source_index, quantity, target_index = -1)` transfere até a quantidade possível; índices começam em 0. Índice -1 no destino seleciona automaticamente; destino específico incompatível é rejeitado, sem troca. Não altera inventários se não houver espaço. O chamador deve atualizar a futura UI do baú após a operação.

## Teste
Após importar o projeto, rodar:
`godot --headless --path . --script res://tests/test_storage_core.gd`
Testes escritos para capacidade, migração, isolamento, transferência, pilhas parciais, hotbar, regadores, rejeição de estados inválidos e snapshot JSON. Não executados neste ambiente, sem Godot instalado.

## Próximo
V1.1 — interação dos baús e contexto de abertura. V1.2 — interface dupla. Demais funcionalidades conforme planejamento. Integração com crafting adiada.
