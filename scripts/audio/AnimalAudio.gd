extends RefCounted
## Efeitos locais no pool central de áudio, sem criar um player por animal.
static func play(context: Node, id: String, point: Vector2) -> bool:
	if not is_instance_valid(context) or not context.is_inside_tree(): return false
	var sound := context.get_tree().get_first_node_in_group("world_sound_manager")
	return is_instance_valid(sound) and bool(sound.call("play_at", id, point))

static func voice_id(species: String, adult: bool) -> String:
	match species:
		"chicken": return "animal_chicken" if adult else "animal_chick"
		"cow": return "animal_cow" if adult else "animal_calf"
		"dog": return "animal_dog"
		"horse": return "animal_horse"
	return ""
