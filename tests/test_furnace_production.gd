extends SceneTree
# Executar em um projeto importado: godot --headless --path . --script res://tests/test_furnace_production.gd
const Production = preload("res://scripts/crafting/FurnaceProduction.gd")

class FakeCore extends RefCounted:
	func get_recipe(_id: String) -> Dictionary:
		return {"id": "barra_cobre", "station": "furnace", "mode": "timed", "min_station_tier": 1, "output": {"id": "barra_cobre", "quantity": 1}}
	func get_cost(_id: String, _batches: int = 1) -> Dictionary:
		return {"minerio_cobre": 5, "carvao": 1}

func _initialize() -> void:
	var core := FakeCore.new()
	var state := Production.make_order(core.get_recipe("barra_cobre"), core.get_cost("barra_cobre"), 20, 5)
	assert(Production.valid(state, 1, core))
	assert(Production.capacity(1) == 20 and Production.capacity(2) == 50)
	assert(Production.advance(state, 0.25))
	assert(is_equal_approx(float(state["remaining"]), 19.75))
	assert(Production.valid(state, 1, core))
	assert(Production.advance(state, 9.75))
	assert(state["remaining"] == 10 and state["ready"] == 0)
	assert(Production.advance(state, 30))
	assert(state["pending"] == 3 and state["ready"] == 2 and state["remaining"] == 20)
	state["ready"] = 0 # coleta das duas concluídas
	assert(Production.valid(state, 1, core))
	state["pending"] = 1 # cancelamento das duas ainda na espera
	state["total"] = int(state["completed"]) + 1
	assert(Production.valid(state, 1, core))
	var restored: Dictionary = JSON.parse_string(JSON.stringify(state))
	assert(Production.valid(restored, 1, core))
	assert(Production.advance(restored, 20.0)) # segundos reais, sem salto pelo sono
	assert(restored["ready"] == 1 and restored["pending"] == 0 and restored["remaining"] == 0)
	assert(Production.valid(restored, 1, core))
	assert(not Production.advance(restored, 10))
	assert(not Production.valid({"pending": 50}, 1, core))
	print("FurnaceProduction: testes concluídos.")
	quit()
