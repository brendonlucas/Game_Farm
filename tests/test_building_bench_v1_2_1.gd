extends SceneTree
# Após importar: godot --headless --path . --script res://tests/test_building_bench_v1_2_1.gd
const Buildings = preload("res://scripts/buildings/BuildingManager.gd")
const PanelScript = preload("res://scripts/buildings/BuildingPanel.gd")
const Animals = preload("res://scripts/animals/AnimalManager.gd")
const Placeables = preload("res://scripts/world/PlaceableManager.gd")
const Craft = preload("res://scripts/crafting/CraftingManager.gd")
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var original := Saves.current.duplicate(true)
	Saves.current = {"id": "bench_test"}
	var recipe_core := Craft.new()
	assert(recipe_core.load_database())
	var recipe := recipe_core.get_recipe("bancada_construcoes")
	assert(recipe["station"] == "manual" and recipe["ingredients"]["madeira"] == 20)
	assert(Placeables.DEFINITIONS["bancada_construcoes"]["station"] == "building_management")
	assert(ResourceLoader.exists("res://assets/world/placeables/stations/bancada_construcoes.png"))
	var before := Saves.current.duplicate(true)
	assert(PanelScript.view_data()["coop"]["status"] == "unowned")
	assert(Saves.current == before)
	assert(Buildings.register_contract("coop")["ok"])
	assert(PanelScript.view_data()["coop"]["status"] == "purchased")
	assert(Buildings.begin_construction("coop", Vector2i(8, 9))["ok"])
	Buildings.advance_day()
	var item: Dictionary = PanelScript.view_data()["coop"]
	assert(item["progress"] == 33 and item["days_remaining"] == 2)
	assert(item["location_text"].contains("provisória"))
	Buildings.advance_day()
	Buildings.advance_day()
	assert(Animals.create_animal("chicken", "Lola")["ok"])
	before = Saves.current.duplicate(true)
	item = PanelScript.view_data()["coop"]
	assert(item["capacity"] == 4 and item["occupancy"] == 1 and item["status"] == "ready")
	assert(Saves.current == before)
	Saves.current = original
	print("Bancada V1.2.1: OK")
	quit()
