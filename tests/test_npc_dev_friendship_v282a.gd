extends SceneTree
## Teste da ferramenta F9; executar em build debug com os autoloads do projeto.

const FRIENDSHIP = preload("res://scripts/npcs/NPCFriendship.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var previous := Saves.current.duplicate(true)
	Saves.current = {"id": "v282a_dev_friendship", "name": "Teste", "farm": {}}
	Saves.world_changed.emit()
	var before: Dictionary = NPCManager.state("cece")
	assert(not before.is_empty())
	var initial := int(before["friendship"])
	assert(NPCManager.debug_adjust_friendship("cece", 500))
	var raised: Dictionary = NPCManager.state("cece")
	assert(int(raised["friendship"]) == mini(initial + 500, int(FRIENDSHIP.max_points(raised))))
	assert(NPCManager.debug_adjust_friendship("cece", 1000))
	assert(int(NPCManager.state("cece")["friendship"]) >= int(raised["friendship"]))
	assert(not NPCManager.debug_adjust_friendship("cece", 5001))
	assert(not NPCManager.debug_adjust_friendship("unknown_npc", 500))
	Saves.current = previous
	Saves.world_changed.emit()
	print("NPC V2.8.2A: ajuste de amizade pelo F9 OK")
	quit()
