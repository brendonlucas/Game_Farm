"""V2.8.1D: auditoria estática complementar, SEM executar o motor Godot.

Executar na raiz do projeto: python tests/audit_npc_event_integration_v281d.py
Não modifica arquivos, saves, mapas ou NPCs.
"""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
read = lambda rel: (ROOT / rel).read_text(encoding='utf-8')
checks = 0

def require(label: str, condition: bool) -> None:
    global checks
    checks += 1
    if not condition:
        raise AssertionError(label)

project = read('project.godot')
manager = read('autoload/NPCManager.gd')
rules = read('scripts/npcs/NPCRelationshipEvents.gd')
session = read('scripts/npcs/events/NPCEventSession.gd')
director = read('scripts/npcs/events/NPCEventDirector.gd')
map_script = read('scripts/maps/MapManager.gd')
controller = read('scripts/npcs/NPCController.gd')
panel = read('scripts/npcs/NPCDialoguePanel.gd')
saves = read('autoload/SaveManager.gd')
clock = read('scripts/world/TimeSystem.gd')
player = read('scripts/player/player.gd')
catalog = read('scripts/npcs/events/NPCEventCatalog.gd')

for key in ['Settings', 'Saves', 'NPCManager', 'MenuAudio', 'PlayerManager', 'Economy', 'CursorManager']:
    require('Autoload ausente: ' + key, re.search(r'^' + key + r'=\"\*res://', project, flags=re.MULTILINE) is not None)
require('Cena inicial alterada', 'run/main_scene="res://scenes/menus/MainMenu.tscn"' in project)
require('Catálogo separado não encontrado', 'static func events_for(' in catalog)
require('Seleção por ID ausente', 'static func event_by_id(' in rules and 'func relationship_event_by_id(' in manager)
require('Seleção de eventos múltiplos ausente', 'static func eligible(' in rules and 'func relationship_event_offers(' in manager)
require('Eventos não são concluídos pelo primeiro elegível', 'var event := event_by_id(definition, record, ctx, event_id, trigger)' in rules)
require('Registro de conclusão no formato histórico alterado', 'history[event_id] = {"choice": choice_id, "day": int(ctx["absolute_day"])}' in rules)
require('Reserva temporária não encontrada', 'func matches(' in session and 'func reset()' in session)
require('Sessão reiniciada na mudança de mundo', '_event_session.reset()' in manager)
require('Diretor sem captura de mapa', 'func begin(npc_id:' in director and '_world_id' in director)
require('Diretor sem saída por troca de mundo', 'Saves.world_changed.connect(_on_world_changed)' in director and 'cancel("world_changed")' in director)
require('Diretor sem saída por descarregamento', 'func _exit_tree()' in director and 'cancel("scene_unloaded")' in director)
require('Liberação de atores ausente', 'actor.call("end_event_control")' in director)
require('Câmera não restaurada', '_restore_camera()' in director and '_camera_before' in director)
require('Sem grupo de cena ativa', 'ACTIVE_GROUP := "npc_event_active"' in director and 'add_to_group(ACTIVE_GROUP)' in director)
require('Controle de NPC ausente', 'func begin_event_control()' in controller and 'func end_event_control()' in controller)
require('Caminhada dedicada não encontrada', 'func event_walk_to_point(' in controller and 'signal event_walk_finished(' in controller)
require('Diretor não conectado à sessão do mapa', '_npc_event_director = NPC_EVENT_DIRECTOR.new()' in map_script and '_npc_event_director.call("setup"' in map_script)
require('Mapa sem checagem de evento ativo', 'get_first_node_in_group("npc_event_active")' in map_script)
require('Gatilhos de área sem confirmação explícita', 'auto_start' in map_script and 'trigger_point' in map_script)
require('Gatilhos narrativos não explicitados', 'func try_start_npc_event(' in map_script)
require('Painel sem reserva de evento', 'NPCManager.begin_relationship_event(' in panel)
require('Painel sem fechamento exclusivo', 'NPCManager.finish_relationship_event(' in panel and 'NPCManager.cancel_relationship_event(' in panel)
require('Painel sem proteção do desfecho', '_finish_event_with_outro()' in panel and '_event_outro_done' in panel)
require('Save sem barreira para cena transitória', 'if get_tree().get_first_node_in_group("npc_event_active") != null: return ERR_BUSY' in saves)
require('Relógio não respeita cena', 'get_first_node_in_group("npc_event_active")' in clock)
require('Jogador não respeita cena', 'get_first_node_in_group("npc_event_active")' in player)
require('Teste de integração ausente', (ROOT / 'tests/test_npc_event_integration_v281d.gd').is_file())
print('V2.8.1D: %d verificações estáticas aprovadas (base A+B).' % checks)
print('AVISO: não compila GDScript, não prova cena executada no Godot e não valida o patch C não disponível nesta cópia.')
