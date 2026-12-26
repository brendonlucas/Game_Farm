"""Auditoria estática da fundação V2.8.1A (não substitui execução no Godot)."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
read = lambda path: (ROOT / path).read_text(encoding="utf-8")

rules = read("scripts/npcs/NPCRelationshipEvents.gd")
manager = read("autoload/NPCManager.gd")
database = read("scripts/npcs/NPCDatabase.gd")
panel = read("scripts/npcs/NPCDialoguePanel.gd")
session = read("scripts/npcs/events/NPCEventSession.gd")
catalog = read("scripts/npcs/events/NPCEventCatalog.gd")
test = read("tests/test_npc_relationship_events_v281a.gd")

for signature in (
    "static func eligible(", "static func event_by_id(",
    "static func offer(", "static func apply(", "static func valid_record(",
):
    assert signature in rules, signature
assert 'var event := event_by_id(definition, record, ctx, event_id, trigger)' in rules
assert 'var event := offer(definition, record, ctx)' not in rules
assert 'requires_story_flags' in rules and 'story_flags' in rules
assert 'const TRIGGERS := ["dialogue", "location", "story"]' in rules
assert 'var history: Dictionary = result.get("relationship_events", {})' in rules
assert 'history[event_id] = {"choice": choice_id, "day": int(ctx["absolute_day"])}' in rules
for name in (
    "relationship_event_offers", "relationship_event_by_id",
    "begin_relationship_event", "relationship_event_session",
    "finish_relationship_event", "cancel_relationship_event",
):
    assert f"func {name}(" in manager, name
assert '_event_session.reset()' in manager
assert 'result["events"] = EVENT_CATALOG.events_for(id, result.get("events", []))' in database
assert 'const EVENTS_BY_NPC := {}' in catalog
for sample in ("merchant_first_steps", "merchant_trust", "resident_quiet", "resident_future"):
    assert f'"id": "{sample}"' in database
assert 'NPCManager.begin_relationship_event(' in panel
assert 'NPCManager.finish_relationship_event(' in panel
assert 'NPCManager.cancel_relationship_event(' in panel
assert 'func reset() -> void:' in session
assert 'func matches(' in session
assert 'NPCManager.finish_relationship_event' in test
assert 'EVENTS.apply(definition, record, ctx(), "second", "ok")' in test
assert (ROOT / "project.godot").exists()
print("V2.8.1A: arquivos, APIs, catálogo vazio e integração estática: OK")
print("Limite: não analisa sintaxe GDScript, execução de cenas ou runtime Godot.")
