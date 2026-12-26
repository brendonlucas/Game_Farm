# V1.10.2 — Ficha dos relacionamentos

A aba Relacionamentos usa as entradas de `Saves.current["relationships_preview"]` quando existem; caso contrário, usa a lista demonstrativa atual. Cada cartão abre a ficha da própria entrada. O botão Voltar restaura a rolagem da lista. Não há alteração no save nem implantação de afinidade, presentes ou diálogos reais nesta atualização.

Campos já usados: `name` (texto), `hearts` (0–10), `gifts` (0–2).

Campos opcionais que podem ser preenchidos quando o sistema de NPCs for desenvolvido:
- `portrait`: caminho `res://` para uma textura de retrato.
- `marital_status`: texto do estado civil.
- `birthday`: texto do aniversário, incluindo estação se aplicável.
- `favorite_gifts`: lista de IDs de itens favoritos (do banco `data/items/items_database.json`).
- `liked_gifts`: lista de IDs de itens de que gosta.
- `quote`: texto de uma frase ou diálogo para exibir.

Campos ausentes têm indicação de dados não registrados. Retratos não definidos mantêm a inicial do NPC. IDs de itens não cadastrados exibem um ponto de interrogação. As preferências são somente informativas; não alteram o inventário nem concedem afinidade.

Instalação: substituir `scripts/inventory/PlayerInventoryUI.gd` na raiz do projeto. Base: V1.10.1 com as atualizações anteriores. Testar no Godot: abrir a aba, rolar, clicar em diferentes NPCs, voltar, verificar posição da lista, trocar de aba e reabrir o inventário.
