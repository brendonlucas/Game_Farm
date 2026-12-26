extends SceneTree
# godot --headless --path . --script res://tests/test_sales_report_v1_2.gd
const Clock = preload("res://scripts/world/TimeSystem.gd")
const Report = preload("res://scripts/economy/SalesReportPanel.gd")

class TestController extends Node:
	var _farm: Node

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	Saves.current = {"id": "report_test", "name": "Teste", "farm": "Teste", "player_stats": {"gold": 100}}
	Saves.world_changed.emit()
	Saves.current[Economy.SHIPPING_KEY] = [{"id": "ovo", "quantity": 2, "animal_quality": "Superior"}, {"id": "ovo", "quantity": 1, "animal_quality": "Excelente"}, {"id": "tomate", "quantity": 3}, {"id": "madeira", "quantity": 4}, {"id": "queijo", "quantity": 1}]
	var expected: int = int(Economy.shipping_snapshot()["total"])
	var controller := TestController.new()
	var clock := Clock.new()
	controller.add_child(clock)
	clock._world_id = "report_test"
	clock.debug_set_date(28, 0, 1)
	assert(Economy.balance() == 100 and Economy.shipping_snapshot()["total"] == expected)
	var ended := clock.absolute_day()
	var paid := clock.advance_day()
	assert(paid == expected and Economy.balance() == 100 + expected)
	assert(clock.day == 1 and clock.season_index == 1)
	assert(Economy.shipping_snapshot()["total"] == 0)
	var report := Economy.shipping_report(ended, paid)
	assert(report["day"] == ended and report["quantity"] == 11 and report["total"] == paid)
	assert(report["categories"]["Criação de animais"]["total"] == 240)
	assert(report["categories"]["Agricultura"]["quantity"] == 3)
	assert(report["categories"]["Outros"]["quantity"] == 4)
	assert(report["categories"]["Produtos processados"]["quantity"] == 1)
	assert(report["rows"][0]["quality"] == "Superior" and report["rows"][0]["unit_price"] == 75)
	var summed := 0
	for group in report["categories"].values(): summed += int(group["total"])
	assert(summed == paid)
	# A janela e sua filtragem não mexem na carteira ou nos itens.
	var host := Control.new()
	root.add_child(host)
	host.size = Vector2(1280, 720)
	var panel := Report.new()
	host.add_child(panel)
	panel.setup(report, "Dia 28 de Primavera · Ano 1", "Jogo salvo!")
	panel._select_category(1)
	assert(panel._details.get_root().get_child_count() > 0)
	assert(Economy.balance() == 100 + expected)
	host.free()
	# O comprovante permanece no save; noite seguinte vazia não o reabre.
	Saves.current = JSON.parse_string(JSON.stringify(Saves.current))
	Saves.world_changed.emit()
	assert(Economy.shipping_report(ended, paid) == report)
	assert(Economy.shipping_report(ended, 0).is_empty())
	assert(Economy.shipping_report(ended + 1, paid).is_empty())
	assert(clock.advance_day() == 0 and Economy.balance() == 100 + expected)
	assert(Economy.shipping_report(clock.absolute_day() - 1, 0).is_empty())
	# Uma venda nova substitui o comprovante sem duplicar pagamento.
	Saves.current[Economy.SHIPPING_KEY] = [{"id": "leite", "quantity": 1}]
	ended = clock.absolute_day()
	paid = clock.advance_day()
	assert(paid == 100 and Economy.shipping_report(ended, paid)["quantity"] == 1)
	assert(Economy.balance() == 200 + expected)
	controller.free()
	Saves.current = original
	Saves.world_changed.emit()
	print("Relatório de vendas V1.2: OK")
	quit()
