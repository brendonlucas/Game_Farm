"""Executa auditorias Python; opcionalmente testes Godot se --godot CAMINHO for fornecido.
Uso: python tests/run_event_validation_v281d.py [--godot caminho_do_executavel]
Não instala motor, não modifica arquivos do jogo e não cria eventos.
"""
from __future__ import annotations
import argparse
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
ENGINE_TESTS = [
    'test_npc_relationship_events_v281a.gd',
    'test_npc_event_director_v281b.gd',
    'test_npc_event_integration_v281d.gd',
    'test_npc_romance_v1_11.gd',
    'test_npc_marriage_v1_13.gd',
]

def run(cmd: list[str], timeout: int) -> tuple[bool, str]:
    try:
        result = subprocess.run(cmd, cwd=ROOT, text=True, capture_output=True, timeout=timeout)
        details = '\n'.join(x for x in [result.stdout.strip(), result.stderr.strip()] if x)
        return result.returncode == 0, details
    except (OSError, subprocess.TimeoutExpired) as exc:
        return False, str(exc)

def main() -> int:
    parser = argparse.ArgumentParser(description='Validação complementar V2.8.1D')
    parser.add_argument('--godot', metavar='EXE', help='Executável do Godot 4.8 para testes GDScript opcionais')
    args = parser.parse_args()
    audits = sorted((ROOT/'tests').glob('audit_*.py'))
    failed = []
    for audit in audits:
        ok, details = run([sys.executable, str(audit)], 60)
        print(('OK' if ok else 'FALHOU') + ': ' + audit.name)
        if not ok:
            failed.append(audit.name)
            print(details[-1500:])
    print(f'Auditorias Python: {len(audits) - len(failed)}/{len(audits)} aprovadas.')
    if not args.godot:
        print('Godot: NÃO EXECUTADO (forneça --godot EXE).')
    else:
        for test in ENGINE_TESTS:
            path = ROOT/'tests'/test
            if not path.exists():
                failed.append(test)
                print('AUSENTE:', test)
                continue
            ok, details = run([args.godot, '--headless', '--path', str(ROOT), '--script', 'res://tests/'+test], 90)
            print(('OK' if ok else 'FALHOU') + ': ' + test)
            if not ok:
                failed.append(test)
                print(details[-3000:])
        print('Não confundir testes headless com validação visual/manual de cena, F9 e navegação.')
    print('Resultado:', 'PENDÊNCIA/FALHA' if failed else 'AUDITORIAS EXECUTADAS APROVADAS')
    return 1 if failed else 0

if __name__ == '__main__':
    sys.exit(main())
