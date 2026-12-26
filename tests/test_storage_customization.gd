extends SceneTree
# godot --headless --path . --script res://tests/test_storage_customization.gd
const Storage = preload("res://scripts/storage/StorageCore.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var inv := Inventory.new()
	inv._load_database()
	for item_id in ["bau_madeira", "bau_reforcado"]:
		var state := Storage.make_state(item_id)
		state["slots"][0] = {"id": "madeira", "quantity": 12}
		state["slots"][1] = {"id": "regador_cobre", "quantity": 1, "water": 7}
		var original := state.duplicate(true)
		for color in Storage.COLORS:
			var result := Storage.customize(state, item_id, inv, "  Minérios  ", color)
			assert(result.get("ok", false), str(result))
			var customized: Dictionary = result["state"]
			assert(customized["name"] == "Minérios" and customized["color"] == color)
			assert(customized["slots"] == original["slots"] and state == original)
			assert(Storage.valid(customized, item_id, inv))
			var roundtrip: Variant = JSON.parse_string(JSON.stringify(customized))
			assert(Storage.valid(roundtrip, item_id, inv))
			assert(roundtrip == customized)
		assert(not Storage.customize(state, item_id, inv, "Inválido", "#123456")["ok"])
		assert(not Storage.customize(state, item_id, inv, "a\nb", "original")["ok"])
		assert(not Storage.customize(state, item_id, inv, "x".repeat(41), "original")["ok"])
		assert(Storage.customize(state, item_id, inv, "  ", "original")["state"]["name"] == Storage.NAMES[item_id])
		assert(state == original)
	print("StorageCustomization: testes concluídos.")
	quit()
