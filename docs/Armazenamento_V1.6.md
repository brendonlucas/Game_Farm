# Armazenamento V1.6 — Persistência e segurança

Aplicar sobre V1.5. Quantidades integrais validadas antes de converter números JSON; UI de slots e tooltips utiliza inteiros. Mantém nome, cor e conteúdo dos baús. Transferência, troca, split e gerenciamento conferem conservação de itens por identidade e propriedades, validam os dois inventários e registram os snapshots juntos no save em memória. O SaveManager anterior mantém o salvamento em disco manual/automático com backup; não há escrita de disco a cada clique. Se a transação não puder ser registrada, o estado do baú é restaurado; se o drop falhar, o mapa de objetos anterior é restaurado. Pilhas divididas e inventário recarregado preservam propriedades existentes.

Teste incluído: `godot --headless --path . --script res://tests/test_storage_persistence.gd` (usa pasta isolada). Requer engine e banco de itens atual. Conferir no jogo: salvar/reabrir dois baús personalizados, dividir 11 itens em 6/5, mover regador parcialmente cheio, tentar guardar em baú cheio, tentar remover baú ocupado, dropar e recolher, conferir ausência de decimais.

Integração com crafting permanece futura. Animações e identificação no mapa ficam para V1.7.
