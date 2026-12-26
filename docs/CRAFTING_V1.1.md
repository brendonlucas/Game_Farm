# Crafting V1.1 — criação manual

Base: FazendaRPG v0.3 + V1.0. Instale na pasta que contém project.godot, aceitando substituir os arquivos. O núcleo V1.0 está incluído.

A aba Criação mostra apenas as cinco receitas manuais. Controles −, +, MAX selecionam execuções da receita (graveto rende 3 e tocha rende 2 por execução). O inventário e a hotbar são atualizados, e o snapshot é atualizado em Saves.current; a persistência em disco segue o salvamento normal do jogo. XP ainda não é aplicado. Posicionamento não implementado. Ícones provisórios reaproveitados: tocha e caminho da interface antiga, bancada usa a tábua. Preços e pesos dos novos itens provisórios.

## Testes no Godot
- Abra um mundo e a aba Criação. Confira cinco receitas.
- Fabrique corda (5 fibras), graveto (1 madeira => 3), tocha (1 madeira + 1 carvão => 2), bancada (30 madeira + 10 pedra), caminho (2 pedra).
- Teste MAX, inventário cheio, ingredientes insuficientes, itens na hotbar e troca de receita.
- Salve, volte ao menu, carregue e confira os itens.
- Sem ingredientes, o botão deve ficar desativado; nenhum consumo parcial.

Validação estática apenas: Godot indisponível no ambiente.
