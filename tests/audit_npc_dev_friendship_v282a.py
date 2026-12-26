"""Auditoria estática da ferramenta de amizade do menu F9 V2.8.2A."""
from pathlib import Path
import sys

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]
manager = (root / "autoload/NPCManager.gd").read_text(encoding="utf-8")
menu = (root / "scripts/ui/DeveloperMenu.gd").read_text(encoding="utf-8")

def fail(message: str) -> None:
    raise SystemExit(f"FAIL: {message}")

for token in ("func debug_adjust_friendship", "OS.is_debug_build()", "DB.DEFINITIONS.has(id)", "abs(delta) > 5000", "return _commit(id, record)"):
    if token not in manager:
        fail(f"NPCManager.gd não contém: {token}")
if 'if not id.begins_with("test_"): return false' in manager:
    fail("a ferramenta continua limitada a IDs test_")
for token in ('Amizade do personagem selecionado', 'bind(250)', 'bind(500)', 'bind(1000)', 'bind(-250)', 'func _npc_add_friendship', 'NPCManager.debug_adjust_friendship'):
    if token not in menu:
        fail(f"DeveloperMenu.gd não contém: {token}")
print("V2.8.2A: amizade de NPCs no F9, build debug e limites: PASS")
