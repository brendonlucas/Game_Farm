extends Node
## Dados da partida. Autoload: PlayerManager (depois de Saves).
signal stats_changed
signal level_up(new_level: int)
signal depleted(resource: String)

const BASE_ATTRIBUTES = {"strength": 5, "agility": 5, "vitality": 5, "intelligence": 5, "dexterity": 5, "luck": 5}
const POINTS_PER_LEVEL = 3
var _data: Dictionary = {}
var _world_id: String = ""

func _ready() -> void:
	Saves.world_changed.connect(_load_world)
	_load_world()

func _defaults() -> Dictionary:
	return {"level": 1, "xp": 0, "gold": 0, "attribute_points": 0, "attributes": BASE_ATTRIBUTES.duplicate(true), "hp": 100, "mp": 100, "energy": 100}

func _load_world() -> void:
	_world_id = str(Saves.current.get("id", ""))
	_data = _defaults()
	var saved: Variant = Saves.current.get("player_stats", {})
	if saved is Dictionary:
		for key in ["level", "xp", "gold", "attribute_points", "hp", "mp", "energy"]:
			_data[key] = maxi(0, int(saved.get(key, _data[key])))
		var attrs: Variant = saved.get("attributes", {})
		if attrs is Dictionary:
			for key in BASE_ATTRIBUTES:
				_data.attributes[key] = maxi(5, int(attrs.get(key, 5)))
	_data.level = maxi(1, int(_data.level))
	_data.xp = mini(int(_data.xp), xp_required() - 1)
	for resource in ["hp", "mp", "energy"]:
		_data[resource] = clampi(int(_data[resource]), 0, maximum(resource))
	_commit()

func _commit() -> void:
	if not _world_id.is_empty() and _world_id == str(Saves.current.get("id", "")):
		Saves.current["player_stats"] = _data.duplicate(true)
		# Existing menus use these root fields.
		Saves.current["level"] = int(_data.level)
		Saves.current["gold"] = int(_data.gold)
	stats_changed.emit()

func snapshot() -> Dictionary:
	var result := _data.duplicate(true)
	result["name"] = str(Saves.current.get("name", "Jogador"))
	result["character_id"] = Saves.character_id(Saves.current)
	result["max_hp"] = maximum("hp")
	result["max_mp"] = maximum("mp")
	result["max_energy"] = maximum("energy")
	result["xp_required"] = xp_required()
	return result

func maximum(resource: String) -> int:
	var level_bonus := (int(_data.level) - 1) * 5
	match resource:
		"hp": return 100 + level_bonus + (int(_data.attributes.vitality) - 5) * 10
		"mp": return 100 + level_bonus + (int(_data.attributes.intelligence) - 5) * 10
		"energy": return 100 + level_bonus + (int(_data.attributes.vitality) - 5) * 5
	return 0

func xp_required() -> int:
	return 100 + (int(_data.level) - 1) * 50

func add_xp(amount: int) -> void:
	if amount <= 0: return
	_data.xp = int(_data.xp) + amount
	var gained: Array[int] = []
	while int(_data.xp) >= xp_required():
		_data.xp = int(_data.xp) - xp_required()
		_data.level = int(_data.level) + 1
		_data.attribute_points = int(_data.attribute_points) + POINTS_PER_LEVEL
		gained.append(int(_data.level))
	_commit()
	for new_level in gained:
		level_up.emit(new_level)

func allocate_attribute(attribute: String, points: int = 1) -> bool:
	if not BASE_ATTRIBUTES.has(attribute) or points <= 0 or points > int(_data.attribute_points): return false
	_data.attributes[attribute] = int(_data.attributes[attribute]) + points
	_data.attribute_points = int(_data.attribute_points) - points
	_commit()
	return true

func restore(resource: String, amount: int) -> int:
	if resource not in ["hp", "mp", "energy"] or amount <= 0: return 0
	var old := int(_data[resource])
	_data[resource] = mini(maximum(resource), old + amount)
	_commit()
	return int(_data[resource]) - old

func spend(resource: String, amount: int) -> bool:
	if resource not in ["mp", "energy"] or amount < 0: return false
	if int(_data[resource]) < amount: return false
	_data[resource] = int(_data[resource]) - amount
	_commit()
	if amount > 0 and int(_data[resource]) == 0: depleted.emit(resource)
	return true

func take_damage(amount: int) -> int:
	if amount <= 0: return 0
	var old := int(_data.hp)
	_data.hp = maxi(0, old - amount)
	_commit()
	if old > 0 and int(_data.hp) == 0: depleted.emit("hp")
	return old - int(_data.hp)

func add_gold(amount: int) -> void:
	if amount <= 0: return
	_data.gold = int(_data.gold) + amount
	_commit()

func spend_gold(amount: int) -> bool:
	if amount < 0 or amount > int(_data.gold): return false
	_data.gold = int(_data.gold) - amount
	_commit()
	return true
