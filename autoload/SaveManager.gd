extends Node
signal world_changed
signal profession_progressed(skill: String, xp: int, old_level: int, new_level: int)
const DEFAULT_MAP = "res://scenes/world/test_map.tscn"
const DIR = "user://worlds"
# Separado para permitir testes em uma pasta isolada, sem tocar nos mundos reais.
var storage_dir: String = DIR
var current: Dictionary = {}

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(storage_dir)

func create_world(data: Dictionary) -> Error:
	var id := str(Time.get_unix_time_from_system()).replace(".","_") + "_" + str(randi())
	current = data.duplicate(true)
	current.merge({"id":id,"level":1,"gold":0,"day":1,"season":"Primavera","year":1,"seconds":0.0,"map":DEFAULT_MAP,"position_saved":false},true)
	world_changed.emit()
	var result := save_current()
	if result != OK:
		current.clear()
		world_changed.emit()
	return result

func _valid_id(id: String) -> bool:
	return not id.is_empty() and id.is_valid_filename() and id != "." and id != ".."

func _valid_world(data: Variant, id: String) -> bool:
	return data is Dictionary and str(data.get("id", "")) == id and data.has("name") and data.has("farm")

func _read_candidate(path: String, id: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK: return {}
	var parsed: Variant = parser.data
	if not _valid_world(parsed, id): return {}
	return parsed

func _read_world(id: String) -> Dictionary:
	if not _valid_id(id): return {}
	var path := storage_dir + "/" + id + ".json"
	var data := _read_candidate(path, id)
	if not data.is_empty(): return data
	# .tmp não é um salvamento confirmado. Preferir o último backup válido.
	return _read_candidate(path + ".bak", id)

func save_current() -> Error:
	# V2.8.1B: nunca registrar posições temporárias de uma cena no mundo salvo.
	# O chamador recebe um erro explícito e poderá tentar novamente após a cena.
	if get_tree().get_first_node_in_group("npc_event_active") != null: return ERR_BUSY
	var id := str(current.get("id", ""))
	if not _valid_id(id) or not _valid_world(current, id): return ERR_INVALID_DATA
	var folder_error := DirAccess.make_dir_recursive_absolute(storage_dir)
	if folder_error != OK: return folder_error
	var path := storage_dir + "/" + id + ".json"
	var temp := path + ".tmp"
	var backup := path + ".bak"
	var npc_manager := get_node_or_null("/root/NPCManager")
	if is_instance_valid(npc_manager) and npc_manager.has_method("capture_population_travel"):
		npc_manager.call("capture_population_travel")
	var snapshot := current.duplicate(true)
	snapshot["updated"] = Time.get_unix_time_from_system()
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null: return FileAccess.get_open_error()
	file.store_string(JSON.stringify(snapshot))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK: return write_error
	if _read_candidate(temp, id).is_empty(): return ERR_FILE_CORRUPT
	if FileAccess.file_exists(path):
		if not _read_candidate(path, id).is_empty():
			# Rotação: o principal permanece intacto até o rename. Após ele,
			# o backup é suficiente para recuperar uma interrupção.
			if FileAccess.file_exists(backup):
				var removal := DirAccess.remove_absolute(backup)
				if removal != OK: return removal
			var rotation := DirAccess.rename_absolute(path, backup)
			if rotation != OK: return rotation
		else:
			# Não substituir um backup válido pelo principal corrompido.
			var removal := DirAccess.remove_absolute(path)
			if removal != OK: return removal
	var result := DirAccess.rename_absolute(temp, path)
	if result != OK:
		if not _read_candidate(backup, id).is_empty():
			DirAccess.copy_absolute(backup, path)
		return result
	current["updated"] = snapshot["updated"]
	return OK

func character_id(data: Dictionary) -> String:
	var old: Dictionary = data.get("appearance", {})
	var id := str(data.get("character_id", "female" if int(old.get("gender", 1)) == 1 else "male"))
	return "male" if id == "male" else "female"

func map_path() -> String:
	var path := str(current.get("map", DEFAULT_MAP))
	if path.begins_with("res://") and ResourceLoader.exists(path, "PackedScene"):
		return path
	return DEFAULT_MAP

func list_worlds() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var seen: Dictionary = {}
	for filename in DirAccess.get_files_at(storage_dir):
		var id := ""
		if filename.ends_with(".json.bak"): id = filename.trim_suffix(".json.bak")
		elif filename.ends_with(".json"): id = filename.trim_suffix(".json")
		else: continue
		if seen.has(id): continue
		seen[id] = true
		var data := _read_world(id)
		if not data.is_empty(): result.append(data)
	result.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return float(a.get("updated",0)) > float(b.get("updated",0)))
	return result

func load_world(id: String) -> bool:
	var data := _read_world(id)
	if data.is_empty(): return false
	if _read_candidate(storage_dir + "/" + id + ".json", id).is_empty():
		push_warning("Mundo recuperado do backup: " + id)
	current = data.duplicate(true)
	world_changed.emit()
	return true

func delete_world(id: String) -> Error:
	if not _valid_id(id) or _read_world(id).is_empty(): return ERR_DOES_NOT_EXIST
	var path := storage_dir + "/" + id + ".json"
	# Remover os auxiliares primeiro: um backup não pode ressuscitar um mundo excluído.
	for candidate in [path + ".tmp", path + ".bak", path]:
		if FileAccess.file_exists(candidate):
			var error := DirAccess.remove_absolute(candidate)
			if error != OK: return error
	if str(current.get("id", "")) == id:
		current.clear()
		world_changed.emit()
	return OK
