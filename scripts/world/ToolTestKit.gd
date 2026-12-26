extends Node
## F6 no mapa de testes. Não modifica o inventário inicial do save.
const TEST_ITEMS := ["machado_cobre", "picareta_cobre", "picareta_ferro", "picareta_ouro", "picareta_mithril", "picareta_diamante", "machado_ferro", "enxada_diamante", "regador_diamante", "foice_diamante"]
const TEST_SEEDS := ["semente_tomate", "semente_cenoura", "semente_trigo"]

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or event.keycode != KEY_F6 or get_tree().paused:
		return
	var ui := get_tree().get_first_node_in_group("player_inventory_ui")
	if ui == null or bool(ui.get("inventory_visible")) or bool(ui.get("dragging")):
		return
	var inventory: Array = ui.get("inventory")
	var missing: int = 0
	for item_id in TEST_ITEMS + TEST_SEEDS:
		var desired: int = 10 if item_id in TEST_SEEDS else 1
		var owned: int = 0
		for item in inventory:
			if str(item.get("id", "")) == item_id:
				owned += int(item.get("quantity", 0))
		if owned < desired:
			missing += int(ui.call("add_item", item_id, desired - owned))
	print("Kit de teste: pronto. Itens não adicionados (sem espaço): %d" % missing)
	get_viewport().set_input_as_handled()
