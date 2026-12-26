extends RefCounted
## V1.2 — Provedor somente visual para recursos e drops.
## Nunca chama métodos de coleta, dano ou uso de ferramenta.
const TOOL_CURSORS := {
	"machado": "axe", "picareta": "pickaxe", "foice": "scythe",
	"enxada": "hoe", "regador": "water", "espada": "sword",
}

static func tool_cursor(required: String, selected: Dictionary, minimum_tier: int, destructible: bool, pending: bool = false, fruit_ready: bool = false) -> String:
	if pending: return "pickup"
	var matching: bool = str(selected.get("category", "")) in ["Ferramenta", "Arma"] and str(selected.get("subcategory", "")) == required
	if fruit_ready and not matching: return "harvest"
	if not destructible: return "blocked"
	if matching and int(selected.get("tier", 0)) < minimum_tier: return "blocked"
	# Mostra a ferramenta necessária mesmo sem uma ferramenta selecionada.
	return str(TOOL_CURSORS.get(required, ""))

static func tree_rect(dims: Vector2) -> Rect2:
	return Rect2(Vector2(-dims.x * 0.5, -dims.y + 4.0), dims)

static func grass_rect(dims: Vector2, width_factor: float, height_factor: float) -> Rect2:
	var size: Vector2 = dims * Vector2(width_factor, height_factor)
	return Rect2(Vector2(-size.x * 0.5, dims.y * 0.5 - size.y), size)

static func _script_kind(resource: Node2D) -> String:
	var script: Script = resource.get_script() as Script
	return script.resource_path.get_file() if script != null else ""

static func contains(resource: Node2D, point: Vector2, kind: String) -> bool:
	if bool(resource.get("_broken")):
		return bool(resource.call("has_pending_reward")) and Rect2(-10, -12, 20, 17).has_point(resource.to_local(point))
	var local: Vector2 = resource.to_local(point)
	# Árvores são desenhadas em camadas acima da base, não como o tronco de colisão.
	if kind in ["TreeResource.gd", "PalmResource.gd"]:
		if bool(resource.get("_falling")): return false
		var upper: Texture2D = resource.get("upper_texture") as Texture2D
		if upper != null:
			return tree_rect(upper.get_size() * float(resource.get("texture_scale"))).has_point(local)
	if kind == "BushResource.gd":
		if bool(resource.get("walk_through")):
			var dims: Vector2 = resource.get("_grass_dims")
			return grass_rect(dims, float(resource.get("grass_width_factor")), float(resource.get("grass_height_factor"))).has_point(local)
		var tex: Texture2D = resource.get("custom_texture") as Texture2D
		var alternate: Texture2D = resource.get("alternate_texture") as Texture2D
		if bool(resource.get("use_alternate")) and alternate != null: tex = alternate
		if tex != null:
			var size: Vector2 = tex.get_size() * float(resource.get("texture_scale"))
			return Rect2(-size * 0.5, size).has_point(local)
	return bool(resource.call("contains_world_point", point))

static func resolve(owner: Node2D, point: Vector2, selected: Dictionary) -> String:
	var best: Node2D = null
	var best_kind: String = ""
	var tree: SceneTree = owner.get_tree()
	for candidate in tree.get_nodes_in_group("tool_resources"):
		var resource: Node2D = candidate as Node2D
		if not is_instance_valid(resource) or resource.is_queued_for_deletion() or not resource.is_visible_in_tree(): continue
		if resource.get_viewport() != owner.get_viewport() or not resource.has_method("contains_world_point"): continue
		var kind: String = _script_kind(resource)
		if not contains(resource, point, kind): continue
		# Recursos desenhados à frente têm prioridade sobre os que estão atrás.
		if best == null or resource.global_position.y > best.global_position.y or (resource.global_position.y == best.global_position.y and resource.get_instance_id() > best.get_instance_id()):
			best = resource
			best_kind = kind
	if is_instance_valid(best):
		var fruit_ready: bool = best_kind == "PalmResource.gd" and bool(best.get("_fruit_ready"))
		return tool_cursor(str(best.get("required_tool")), selected, int(best.get("minimum_tier")), bool(best.get("destructible")), bool(best.call("has_pending_reward")), fruit_ready)
	return ""

# Independente de ferramenta, seleção da hotbar, bancada e terreno.
# O ponto padrão vem do próprio canvas de cada drop, como no nome flutuante.
static func drop_cursor(viewport: Viewport, world_point: Variant = null) -> String:
	if not is_instance_valid(viewport) or not viewport.is_inside_tree(): return ""
	for candidate in viewport.get_tree().get_nodes_in_group("ground_item_hover_targets"):
		var drop: Node2D = candidate as Node2D
		if not is_instance_valid(drop) or drop.is_queued_for_deletion() or not drop.is_visible_in_tree(): continue
		if drop.get_viewport() != viewport or not drop.has_method("_hover_distance_squared"): continue
		var point: Vector2 = world_point if world_point is Vector2 else drop.get_global_mouse_position()
		# Só consulta a interface se o mouse realmente estiver no drop.
		if float(drop.call("_hover_distance_squared", point)) == INF: continue
		if world_point == null and drop.has_method("can_hover_drop") and not bool(drop.call("can_hover_drop")): continue
		return "pickup"
	return ""
