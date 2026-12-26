extends SceneTree
const REGIONS = preload("res://scripts/maps/RegionRegistry.gd")
const FARM = preload("res://scenes/world/regions/farm_transitions.tscn")

func _initialize() -> void:
	var links: Dictionary = {}
	var errors: Array[String] = []
	var count: int = 0
	for raw_id in REGIONS.REGIONS:
		var id: String = str(raw_id)
		var packed: PackedScene = FARM if id == "farm" else load(REGIONS.scene_path(id)) as PackedScene
		if packed == null:
			errors.append("Cena ausente: " + id)
			continue
		var scene := packed.instantiate() as Node2D
		var points := scene.get_node_or_null("MapTransitions") as Node2D
		var destinations: Array[String] = []
		if points == null:
			errors.append("Sem MapTransitions: " + id)
		else:
			for child in points.get_children():
				var marker := child as Marker2D
				if marker == null: continue
				var target: String = str(marker.get_meta("target_map", ""))
				var arrival := marker.get_node_or_null("Arrival") as Marker2D
				if target == id or not REGIONS.REGIONS.has(target) or destinations.has(target) or arrival == null:
					errors.append("Marcador inválido: " + id + " -> " + target)
					continue
				destinations.append(target)
				count += 1
				if id != "farm" and not bool(scene.call("valid_foot", points.transform * (marker.transform * arrival.position))):
					errors.append("Chegada fora do mapa: " + id + " -> " + target)
		links[id] = destinations
		scene.free()
	for raw_id in links:
		var id: String = str(raw_id)
		for target in links[id]:
			if not links.has(target) or not links[target].has(id): errors.append("Sem volta: " + id + " -> " + str(target))
	if links.size() != 10 or count != 26: errors.append("Quantidade inesperada de regiões/saídas")
	if errors.is_empty():
		print("OK: 10 regiões, 26 saídas recíprocas.")
		quit(0)
	else:
		for error in errors: push_error(error)
		quit(1)
