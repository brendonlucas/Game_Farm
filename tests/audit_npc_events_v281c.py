"""Auditoria estática da infraestrutura de diagnóstico V2.8.1C.

Não substitui parse ou execução no Godot. O alvo pode ser a raiz do projeto
ou uma cópia extraída para análise.
"""
from pathlib import Path
import sys


def fail(message: str) -> None:
    raise AssertionError(message)


def main() -> None:
    root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]
    diagnostics = root / "scripts/npcs/events/NPCEventDiagnostics.gd"
    developer = root / "scripts/ui/DeveloperMenu.gd"
    database_path = root / "scripts/npcs/NPCDatabase.gd"
    for path in (diagnostics, developer, database_path):
        if not path.is_file():
            fail(f"arquivo ausente: {path}")

    source = diagnostics.read_text(encoding="utf-8")
    required = (
        'group_name: String',
        'npc_event_director',
        'npc_event_active',
        'npc_interaction_active',
        'map_transition_active',
        'static func snapshot',
        'static func format_report',
        'EVENTS.validate',
    )
    for token in required:
        if token not in source:
            fail(f"diagnóstico sem contrato: {token}")
    if any(token in source for token in ("save_current(", "complete_relationship_event", "cancel_relationship_event")):
        fail("diagnóstico não pode alterar save ou ciclo do evento")

    menu = developer.read_text(encoding="utf-8")
    for token in (
        'NPC_EVENT_DIAGNOSTICS = preload',
        '_npc_event_diagnostics',
        'Diagnosticar eventos',
        'NPC_EVENT_DIAGNOSTICS.format_report',
    ):
        if token not in menu:
            fail(f"menu F9 sem integração: {token}")

    database = database_path.read_text(encoding="utf-8")
    # A C não deve introduzir conteúdo narrativo oficial. Os eventos existentes
    # nesta base são apenas os dois personagens explicitamente marcados como teste.
    for npc_id in ("cece", "julia", "luna", "astrid"):
        marker = f'"{npc_id}"'
        start = database.find(marker)
        if start < 0:
            fail(f"NPC oficial não localizado: {npc_id}")
        window = database[start : start + 5000]
        if '"events": []' not in window:
            fail(f"V2.8.1C alterou catálogo oficial de {npc_id}")

    print("audit_npc_events_v281c: PASS")


if __name__ == "__main__":
    main()
