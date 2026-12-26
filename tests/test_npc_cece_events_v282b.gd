extends SceneTree
const E = preload("res://scripts/npcs/NPCRelationshipEvents.gd")
const C = preload("res://scripts/npcs/events/NPCEventCatalog.gd")
func _initialize() -> void:
	var d := {"events": C.events_for("cece", [])}
	assert(E.validate(d).is_empty())
	var bad := d.duplicate(true)
	bad["events"][2]["line_steps"]["999"] = [{"type": "wait"}]
	assert(not E.validate(bad).is_empty())
	var r := {"met": true, "friendship": 1499, "map": "cece_house", "point": "cece_home", "romance_status": "single", "relationship_events": {"cece_flowers_store_2": {"choice":"encourage_beauty","day":1}, "cece_small_dream_4":{"choice":"start_her_way","day":2}}}
	var c := {"absolute_day": 6, "minute": 750, "season": "Primavera", "weather": "Ensolarado", "player_map": "cece_house", "npc_point": "cece_home"}
	assert(E.offer(d,r,c).is_empty())
	r.friendship = 1500
	assert(E.offer(d,r,c).id == "cece_letters_home_6")
	var invalid := c.duplicate()
	invalid["minute"] = 840
	assert(E.offer(d,r,invalid).is_empty())
	invalid = c.duplicate()
	invalid["absolute_day"] = 4
	assert(E.offer(d,r,invalid).is_empty())
	invalid = c.duplicate()
	invalid["npc_point"] = "cece_bedside"
	assert(E.offer(d,r,invalid).is_empty())
	var no_pre := r.duplicate(true)
	no_pre.relationship_events.erase("cece_small_dream_4")
	assert(E.offer(d,no_pre,c).is_empty())
	for opt in d.events[2].choices:
		var done := E.apply(d,r,c,"cece_letters_home_6",opt.id)
		assert(done.friendship == 1500 + opt.delta)
		assert(E.offer(d,done,c).is_empty())
		assert(done.romance_status == "single")
		assert(d.events[2].lines.size()+opt.lines.size() == 62)
	var six := E.apply(d,r,c,"cece_letters_home_6","validate_both")
	var lake := {"absolute_day":6,"minute":900,"season":"Primavera","weather":"Ensolarado","player_map":"lake","npc_point":"cece_flowers"}
	six.friendship = 1999
	assert(E.offer(d,six,lake).is_empty())
	six.friendship = 2000
	assert(E.offer(d,six,lake).id == "cece_two_lilies_8")
	invalid = lake.duplicate()
	invalid.weather = "Tempestade"
	assert(E.offer(d,six,invalid).is_empty())
	invalid = lake.duplicate()
	invalid.weather = "Neve"
	assert(E.offer(d,six,invalid).is_empty())
	invalid = lake.duplicate()
	invalid.absolute_day = 3
	assert(E.offer(d,six,invalid).is_empty())
	for opt in d.events[3].choices:
		var done := E.apply(d,six,lake,"cece_two_lilies_8",opt.id)
		assert(done.friendship == 2000 + opt.delta)
		assert(done.romance_status == "single")
		assert(E.offer(d,done,lake).is_empty())
		assert(d.events[3].lines.size()+opt.lines.size() == 83)
	print("PASS: catálogo 4 eventos, validação de ações, limiares, pré-requisitos, local, dia, hora, clima, escolhas, amizade e execução única")
	quit()
