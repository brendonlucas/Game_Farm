extends RefCounted
## V2.8.1C: inspeção somente leitura da infraestrutura de eventos.
## Não inicia, conclui, cancela, salva ou altera a simulação.
const EVENTS = preload("res://scripts/npcs/NPCRelationshipEvents.gd")

static func _live_nodes(tree: SceneTree, group_name: String) -> Array[Node]:
	var result: Array[Node] = []
	if not is_instance_valid(tree): return result
	for node in tree.get_nodes_in_group(group_name):
		if is_instance_valid(node) and not node.is_queued_for_deletion(): result.append(node)
	return result

static func _property(node: Node, property_name: String, fallback: Variant = null) -> Variant:
	if not is_instance_valid(node): return fallback
	for entry in node.get_property_list():
		if str(entry.get("name", "")) == property_name:
			return node.get(property_name)
	return fallback

static func _event_counts(tree: SceneTree) -> Dictionary:
	var manager := tree.root.get_node_or_null("NPCManager") if is_instance_valid(tree) else null
	var result := {"definitions": 0, "official_events": 0, "test_events": 0, "invalid": []}
	if not is_instance_valid(manager) or not manager.has_method("ids"): return result
	for id in manager.call("ids"):
		var definition: Dictionary = manager.call("definition", str(id))
		result["definitions"] = int(result["definitions"]) + 1
		var errors: PackedStringArray = EVENTS.validate(definition)
		for error in errors: result["invalid"].append(str(id) + ": " + str(error))
		for event in definition.get("events", []):
			if str(id).begins_with("test_"): result["test_events"] = int(result["test_events"]) + 1
			else: result["official_events"] = int(result["official_events"]) + 1
	return result

static func snapshot(tree: SceneTree, selected_id: String = "") -> Dictionary:
	var directors := _live_nodes(tree, "npc_event_director")
	var active_nodes := _live_nodes(tree, "npc_event_active")
	var interactions := _live_nodes(tree, "npc_interaction_active")
	var transitions := _live_nodes(tree, "map_transition_active")
	var result := {
		"director_count": directors.size(),
		"active_count": active_nodes.size(),
		"interaction_count": interactions.size(),
		"transition_count": transitions.size(),
		"director_name": "—",
		"director_active": false,
		"event_id": "—",
		"selected_id": selected_id,
		"save_guarded": not active_nodes.is_empty(),
		"catalog": _event_counts(tree),
		"issues": PackedStringArray()
	}
	if not directors.is_empty():
		var director: Node = directors[0]
		result["director_name"] = director.name
		result["director_active"] = bool(_property(director, "active", _property(director, "event_active", false)))
		result["event_id"] = str(_property(director, "event_id", _property(director, "current_event_id", "—")))
	var issues: PackedStringArray = result["issues"]
	if directors.size() > 1: issues.append("Mais de um NPCEventDirector está ativo.")
	if active_nodes.size() > 1: issues.append("Mais de uma sessão está marcada como npc_event_active.")
	if not active_nodes.is_empty() and directors.is_empty(): issues.append("Sessão ativa sem NPCEventDirector.")
	if not directors.is_empty() and active_nodes.is_empty() and bool(result["director_active"]): issues.append("Diretor ativo sem o grupo npc_event_active.")
	if not active_nodes.is_empty() and interactions.is_empty(): issues.append("Evento ativo sem bloqueio de interação do jogador.")
	if not active_nodes.is_empty() and not transitions.is_empty(): issues.append("Evento ativo simultaneamente com transição de mapa.")
	if not str(selected_id).is_empty():
		var manager := tree.root.get_node_or_null("NPCManager")
		if is_instance_valid(manager) and manager.has_method("state") and manager.call("state", selected_id).is_empty(): issues.append("NPC selecionado sem registro no mundo atual.")
	result["issues"] = issues
	return result

static func format_report(tree: SceneTree, selected_id: String = "") -> String:
	var data := snapshot(tree, selected_id)
	var catalog: Dictionary = data["catalog"]
	var lines := PackedStringArray([
		"INFRAESTRUTURA DE EVENTOS • V2.8.1C",
		"Diretores: %d • sessões ativas: %d • interações: %d" % [data["director_count"], data["active_count"], data["interaction_count"]],
		"Transições: %d • save: %s" % [data["transition_count"], "protegido durante evento" if data["save_guarded"] else "livre"],
		"Diretor: %s • ativo: %s • evento: %s" % [data["director_name"], "sim" if data["director_active"] else "não", data["event_id"]],
		"Catálogo: %d NPCs • %d eventos oficiais • %d de teste • %d inválidos" % [catalog["definitions"], catalog["official_events"], catalog["test_events"], catalog["invalid"].size()]
	])
	var issues: PackedStringArray = data["issues"]
	lines.append("\nResultado: OK" if issues.is_empty() else "\nAlertas:")
	for issue in issues: lines.append("• " + issue)
	if not catalog["invalid"].is_empty():
		lines.append("\nCatálogo inválido:")
		for error in catalog["invalid"]: lines.append("• " + str(error))
	return "\n".join(lines)

