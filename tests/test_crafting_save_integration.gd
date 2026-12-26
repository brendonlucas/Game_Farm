extends SceneTree
# Executar após importar: godot --headless --path . --script res://tests/test_crafting_save_integration.gd
const SaveScript = preload("res://autoload/SaveManager.gd")
const Core = preload("res://scripts/crafting/CraftingManager.gd")
const Inventory = preload("res://scripts/inventory/InventoryManager.gd")
const Progress = preload("res://scripts/crafting/ProfessionProgress.gd")
const Furnace = preload("res://scripts/crafting/FurnaceProduction.gd")
const Placeables = preload("res://scripts/world/PlaceableManager.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var original: Dictionary = Saves.current.duplicate(true)
	var disk := SaveScript.new()
	disk.storage_dir = "user://crafting_test_%d_%d" % [Time.get_ticks_usec(), randi()]
	Saves.current = {"id": "test", "name": "Teste", "farm": "Teste", "level": 7}
	var core := Core.new()
	assert(core.load_database())
	var inv := Inventory.new()
	inv.initialize("res://data/items/items_database.json", false)
	assert(inv.add_item("madeira", 10) == 0)
	assert(inv.add_item("fibra", 10) == 0)
	var craft := core.craft_instant(inv, "graveto", 2)
	assert(craft.get("ok", false))
	assert(craft["output_count"] == 6)
	assert(Progress.total_for("fabricacao") == 2)
	var after := inv.inventory.duplicate(true)
	assert(not core.craft_instant(inv, "graveto", 999).get("ok", false))
	assert(inv.inventory == after and Progress.total_for("fabricacao") == 2)
	assert(not core.craft_instant(inv, "aspersor_3", 1, "workbench").get("ok", false))
	assert(inv.inventory == after and Progress.total_for("fabricacao") == 2)
	var state := Furnace.make_order(core.get_recipe("barra_cobre"), core.get_cost("barra_cobre"), 20, 3)
	# Usa a implementação real do avanço e commit, sem instanciar o mapa gráfico.
	var stations := Placeables.new()
	stations.world_id = "test"
	stations.map_id = "res://scenes/world/test_map.tscn"
	stations.next_id = 2
	assert(stations.furnace_core.load_database())
	stations.records["1"] = {"id": "1", "item_id": "fornalha_1", "x": 4, "y": 4, "state": state}
	stations.advance_furnaces(25.0)
	assert(Progress.total_for("metalurgia") == 5)
	stations.free()
	disk.current = Saves.current.duplicate(true)
	assert(disk.save_current() == OK)
	var path := disk.storage_dir + "/test.json"
	assert(disk.load_world("test"))
	var restored: Dictionary = disk.current["placed_object_maps"]["res://scenes/world/test_map.tscn"]["objects"][0]["state"]
	assert(Furnace.valid(restored, 1, core))
	assert(restored["remaining"] == 15 and restored["ready"] == 1 and restored["pending"] == 2)
	assert(disk.current["profession_xp"]["metalurgia"] == 5 and disk.current["level"] == 7)
	assert(disk.current["inventory"] == Saves.current["inventory"])
	# Segundo save: o primeiro torna-se backup. Recuperar se o principal sumir.
	disk.current["profession_xp"]["metalurgia"] = 10
	assert(disk.save_current() == OK)
	assert(DirAccess.remove_absolute(path) == OK)
	assert(disk.list_worlds().size() == 1 and disk.load_world("test"))
	assert(disk.current["profession_xp"]["metalurgia"] == 5)
	# Um principal corrompido não pode sobrescrever o backup válido.
	var corrupt := FileAccess.open(path, FileAccess.WRITE)
	assert(corrupt != null)
	corrupt.store_string("{incompleto")
	corrupt.close()
	assert(disk.load_world("test"))
	assert(disk.save_current() == OK)
	assert(disk.list_worlds().size() == 1)
	assert(disk.delete_world("test") == OK)
	assert(disk.list_worlds().is_empty() and not disk.load_world("test"))
	assert(not FileAccess.file_exists(path + ".bak"))
	assert(DirAccess.remove_absolute(disk.storage_dir) == OK)
	disk.free()
	Saves.current = original
	print("CraftingSaveIntegration: testes concluídos.")
	quit()
