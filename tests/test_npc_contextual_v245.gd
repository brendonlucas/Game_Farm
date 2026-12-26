extends SceneTree
## godot --headless --path . --script res://tests/test_npc_contextual_v245.gd
const D = preload("res://scripts/npcs/NPCSocialDialogue.gd")
const A = preload("res://scripts/npcs/NPCSocialAffinity.gd")

func _topics(options: Array[Dictionary]) -> Array[String]:
	var result: Array[String] = []
	for entry in options: result.append(str(entry["topic"]))
	return result

func _initialize() -> void:
	var pair: Array[String] = ["cece", "julia"]
	var activities: Array[String] = ["leisure", "leisure"]
	var ctx := {"minute": 480, "absolute_day": 1, "season": "Primavera", "weather": "Ensolarado"}
	var options := D.candidates(pair, "village", ctx, activities, "", true)
	var topics := _topics(options)
	for key in ["morning", "spring", "sun", "village", "close", "personal", "leisure"]: assert(key in topics)
	var first := D.choose(options, 0)
	var second := D.choose(options, 0, str(first["id"]))
	assert(first["id"] != second["id"])
	assert(first["lines"].size() == 2)
	first["lines"][0] = "mutado"
	assert(D.choose(options, 0)["lines"][0] != "mutado")
	ctx["weather"] = "Chuva"
	topics = _topics(D.candidates(pair, "lake", ctx, activities, "", true))
	assert("rain" in topics and "lake" in topics and not "sun" in topics)
	ctx["weather"] = "Tempestade"
	topics = _topics(D.candidates(pair, "miranda_house", ctx, activities, "", true))
	assert("storm" in topics and not "sun" in topics)
	ctx["minute"] = 1500
	ctx["weather"] = "Ensolarado"
	topics = _topics(D.candidates(pair, "village", ctx, activities, "", true))
	assert("night" in topics and not "sun" in topics)
	assert("night" in _topics(D.candidates(pair, "village", ctx, activities, "", false)))
	var family: Array[String] = ["luiz", "elizabeth", "julia", "rodrigo"]
	ctx["minute"] = 450
	var meal := D.candidates(family, "miranda_house", ctx, activities, "meal", true)
	assert(not meal.is_empty())
	for entry in meal: assert(entry["topic"] == "meal_morning" and entry["lines"].size() == 4)
	ctx["minute"] = 1140
	for entry in D.candidates(family, "miranda_house", ctx, activities, "meal", true): assert(entry["topic"] == "meal_night")
	var fishermen: Array[String] = ["luiz", "rodrigo", "matheus"]
	ctx["weather"] = "Chuva"
	for entry in D.candidates(fishermen, "beach", ctx, activities, "fishing", true): assert(entry["topic"] == "fishing_rain" and entry["lines"].size() == 3)
	var empty: Array[String] = []
	for id in A.NPC_IDS:
		var other := "cece" if id != "cece" else "julia"
		var ids: Array[String] = [id, other]
		var entries := D.candidates(ids, "village", ctx, empty, "", true)
		var personal_count := 0
		for entry in entries:
			if entry["topic"] == "personal":
				assert(str(entry["id"]).begins_with("personal_" + id + ":"))
				personal_count += 1
		assert(personal_count == 3)
	var tavern := D.candidates(family, "tavern", ctx, activities, "tavern_left", true)
	assert("personal" in _topics(tavern))
	for entry in tavern: assert(entry["lines"].size() == 4)
	print("V2.4.5: contexto, personalidade, grupo e antirrepetição OK")
	quit()
