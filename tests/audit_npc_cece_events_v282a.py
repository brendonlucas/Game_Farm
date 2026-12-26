"""Auditoria estática dos eventos oficiais da Cece V2.8.2A."""
from pathlib import Path
import sys


def fail(message: str) -> None:
    raise AssertionError(message)


def main() -> None:
    root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]
    catalog_path = root / "scripts/npcs/events/NPCEventCatalog.gd"
    database_path = root / "scripts/npcs/NPCDatabase.gd"
    for path in (catalog_path, database_path):
        if not path.is_file(): fail(f"arquivo ausente: {path}")
    catalog = catalog_path.read_text(encoding="utf-8")
    database = database_path.read_text(encoding="utf-8")

    for event_id in ("cece_flowers_store_2", "cece_small_dream_4"):
        if f'"id": "{event_id}"' not in catalog: fail(f"evento ausente: {event_id}")
    if '"events": []' not in database[database.find('"cece"'):database.find('"julia"')]:
        fail("o catálogo legado da Cece foi alterado")
    if '"julia": [' in catalog or '"luna": [' in catalog or '"astrid": [' in catalog:
        fail("V2.8.2A cadastrou eventos de outra candidata")
    if '"requires": ["cece_flowers_store_2"]' not in catalog:
        fail("o evento de 4 corações não exige o primeiro evento")
    if '"trigger": "dialogue"' not in catalog:
        fail("gatilho de diálogo ausente")
    if '"maps": ["general_store"]' not in catalog or '"maps": ["village", "general_store"]' not in catalog:
        fail("restrições de mapa ausentes ou alteradas")
    if '"romance"' in catalog or 'requires_story_flags' in catalog:
        fail("V2.8.2A introduziu romance ou flags narrativas não aprovadas")
    if 'const EVENTS_BY_NPC' not in catalog or 'static func events_for' not in catalog:
        fail("integração do catálogo separado ausente")
    for choice_id in ("encourage_beauty", "focus_work", "start_her_way", "wait_for_certainty"):
        if f'"id": "{choice_id}"' not in catalog: fail(f"escolha ausente: {choice_id}")
    print("V2.8.2A: catálogo da Cece, pré-requisito, escolhas e preservação: PASS")


if __name__ == "__main__":
    main()
