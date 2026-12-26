extends RefCounted
## Consulta visual. O tile do mouse NÃO substitui o alvo frontal das ferramentas.
static func resolve(farm: Node2D, point: Vector2, ui: Node, selected: Dictionary, data: Dictionary, slot_ok: bool) -> String:
	if not is_instance_valid(farm) or not is_instance_valid(farm.get("ground")): return ""
	var cell: Vector2i = farm.call("cell_at", point)
	var item_id: String = str(selected.get("id", ""))
	var category: String = str(data.get("category", ""))
	var action: String = str(data.get("subcategory", "")) if category == "Ferramenta" else ""
	var soil: Dictionary = farm.get("soil")
	var planted: bool = bool(farm.call("has_crop", cell))
	if item_id == "fertilizante_basico":
		return "fertilize" if slot_ok and bool(farm.call("valid", cell, "fertilizante")) else "blocked"
	if item_id == "fertilizante_superior": return "blocked"
	if action == "regador":
		if bool(farm.call("is_water_source", cell)):
			return "water" if int(ui.call("selected_water")) < int(ui.call("selected_water_capacity")) else "blocked"
		if soil.has(cell):
			return "water" if int(ui.call("selected_water")) > 0 and bool(farm.call("valid", cell, "regador")) else "blocked"
	if planted:
		if bool(farm.call("can_harvest", cell, false)): return "harvest"
		if bool(farm.call("can_harvest", cell, true)): return "scythe"
		return "blocked" if action in ["enxada", "picareta"] or category == "Semente" else ""
	if bool(farm.call("has_sapling", cell)):
		return "blocked" if category == "Semente" else "axe"
	if category == "Semente" or bool(farm.call("supports_seed", item_id)):
		return "plant" if slot_ok and bool(farm.call("can_plant", cell, item_id)) else "blocked"
	if action == "enxada":
		return "hoe" if bool(farm.call("valid", cell, action)) else "blocked"
	if action == "picareta" and soil.has(cell):
		return "pickaxe" if bool(farm.call("valid", cell, action)) else "blocked"
	if soil.has(cell) and not bool(soil[cell]) and bool(farm.call("valid", cell, "regador")): return "water"
	if soil.has(cell) and not planted: return "plant"
	return ""
