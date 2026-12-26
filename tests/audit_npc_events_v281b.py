"""Auditoria estrutural V2.8.1B. Não compila GDScript nem executa o Godot."""
from pathlib import Path
root = Path(__file__).resolve().parents[1]
read = lambda p: (root/p).read_text(encoding="utf8")
controller = read('scripts/npcs/NPCController.gd')
director = read('scripts/npcs/events/NPCEventDirector.gd')
panel = read('scripts/npcs/NPCDialoguePanel.gd')
maps = read('scripts/maps/MapManager.gd')
clock = read('scripts/world/TimeSystem.gd')
player = read('scripts/player/player.gd')
saves = read('autoload/SaveManager.gd')
manager = read('autoload/NPCManager.gd')
rules = read('scripts/npcs/NPCRelationshipEvents.gd')
assert 'func event_walk_to_point(' in controller
assert 'func begin_event_control(' in controller
assert 'func end_event_control(' in controller
assert 'func _event_physics(' in controller
assert 'if _event_controlled:' in controller
assert 'signal event_walk_finished(' in controller
for name in ('begin', 'cancel', 'play_intro', 'play_outro', 'play_steps', '_restore_camera', '_on_world_changed'):
    assert f'func {name}(' in director, name
assert 'npc_event_active' in director
assert 'NPCManager.begin_relationship_event(' in panel
assert 'NPCManager.finish_relationship_event(' in panel
assert 'NPCManager.cancel_relationship_event(' in panel
assert '_finish_event_with_outro' in panel
assert 'for i in range(4):' in panel
assert 'func try_start_npc_event(' in maps and 'func _check_location_events(' in maps
assert 'trigger_point' in maps and 'auto_start' in maps
assert 'npc_event_active' in clock and 'npc_event_active' in player
assert 'npc_event_active' in maps and 'npc_event_active' in saves
assert 'if get_tree().get_first_node_in_group("npc_event_active") != null: return ERR_BUSY' in saves
assert 'return ERR_BUSY' in saves[saves.index('func save_current()'):]
assert 'var _event_session = EVENT_SESSION.new()' in manager
assert 'if options.size() < 1 or options.size() > 4:' in rules
assert 'history[event_id] = {"choice": choice_id, "day": int(ctx["absolute_day"])}' in rules
assert 'const EVENTS_BY_NPC := {}' in read('scripts/npcs/events/NPCEventCatalog.gd')
# Map scenes, official art and global project must stay byte-identical to the V2.8.1A working base.
print('V2.8.1B: estrutura do diretor, grupos, preservação de regras e barreira de save: OK')
print('Atenção: isto não executou scripts GDScript nem simulação do Godot.')
