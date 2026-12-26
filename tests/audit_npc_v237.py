"""Auditoria textual das cenas e agendas da partida. Python 3.9+.
Execute na raiz: python tests/audit_npc_v237.py
Não substitui importação, física ou execução do Godot.
"""
from pathlib import Path
from collections import defaultdict
from itertools import product
import json
import re

root = Path(__file__).resolve().parents[1]
climates = ('Ensolarado', 'Chuva', 'Tempestade', 'Neve')
seasons = ('Primavera', 'Verão', 'Outono', 'Inverno')
files = list((root / 'scenes/world/regions').glob('*.tscn')) + list((root / 'scenes/world/village/interiors').glob('*.tscn')) + [root / 'scenes/npcs/markers/village_npc_layout.tscn']
markers = {}
for f in files:
    for block in re.split(r'(?=^\[node )', f.read_text(encoding='utf-8'), flags=re.M):
        values = dict(re.findall(r'^(\w+) = "([^"\n]+)"', block, re.M))
        if 'map_id' not in values or 'point_id' not in values:
            continue
        key = values['map_id'], values['point_id']
        assert key not in markers, ('marcador duplicado', key)
        markers[key] = values
text = (root / 'scripts/npcs/NPCDatabase.gd').read_text(encoding='utf-8')
graph = json.loads(re.search(r'const MAP_LINKS := (\{.*?\n\})', text, re.S)[1])
schedules, rules, work, owners = {}, {}, {}, defaultdict(list)
for f in sorted((root / 'scripts/npcs/routines').glob('*Routine.gd')):
    npc = f.stem[:-7].lower()
    schedules[npc], rules[npc] = {}, []
    line = next(x for x in text.splitlines() if x.startswith('\t"' + npc + '":'))
    home = json.loads(re.search(r'"home": (\{[^}]*\})', line)[1])
    assert (home['map'], home['point']) in markers, (npc, home)
    work[npc] = json.loads(re.search(r'"work": (\{[^}]*\})', line)[1])
    shop = re.search(r'"shop": "([^"]*)"', line)[1]
    if shop and '"shop_assistant": true' not in line:
        owners[shop].append(npc)
    for name, body in re.findall(r'const (\w+) := \[\n(.*?)\n\]', f.read_text(encoding='utf-8'), re.S):
        rows = [row.strip().rstrip(',') for row in body.splitlines() if row.strip()]
        if name == 'RULES':
            rules[npc] = [json.loads(re.sub(r'"schedule": (\w+)', r'"schedule": "\1"', row)) for row in rows]
        else:
            schedules[npc][name] = [json.loads(row) for row in rows]
assert len(schedules) == 13
assert all(len(v) == 1 for v in owners.values()) and len(owners) == 6
used = set()
for npc, agendas in schedules.items():
    for name, slots in agendas.items():
        assert slots[0]['minute'] == 360
        assert all(360 <= slot['minute'] < 1560 for slot in slots)
        assert all(a['minute'] < b['minute'] for a, b in zip(slots, slots[1:]))
        for slot in slots:
            key = slot['map'], slot['point']
            assert key in markers, (npc, name, key)
            used.add(key)
            if any(npc in v for v in owners.values()) and slot['activity'] == 'work':
                assert key == (work[npc]['map'], work[npc]['point']), (npc, slot)

# As duas arestas legadas da fazenda não são usadas nas 13 agendas.
checked = 0
for source, links in graph.items():
    for target, edge in links.items():
        if 'farm' in (source, target):
            continue
        reverse = graph[target][source]
        assert reverse == {'exit': edge['arrival'], 'arrival': edge['exit']}, (source, target)
        origin = markers[source, edge['exit']]
        assert (target, edge['arrival']) in markers
        assert origin.get('target_map_id') == target and origin.get('target_point_id') == edge['arrival'], (source, target, origin)
        checked += 1

def reachable(source, target):
    seen, queue = {source}, [source]
    for node in queue:
        if node == target:
            return True
        for neighbor in graph.get(node, {}):
            if neighbor not in seen and neighbor != 'farm':
                seen.add(neighbor)
                queue.append(neighbor)
    return False

count = 0
for day, season, weather in product(range(14), seasons, climates):
    selected = {}
    for npc in schedules:
        candidates = [r for r in rules[npc] if (not r.get('weekdays') or day % 7 in r['weekdays']) and (not r.get('weather') or weather in r['weather']) and (not r.get('seasons') or season in r['seasons']) and (r.get('week_parity', -1) < 0 or day // 7 % 2 == r['week_parity'])]
        name = max(candidates, key=lambda r: r['priority'])['schedule'] if candidates else 'WEEKDAY'
        selected[npc] = schedules[npc][name]
        for a, b in zip(selected[npc], selected[npc][1:]):
            assert reachable(a['map'], b['map']), (npc, a, b)
    for minute in range(360, 1561, 10):
        occupied = {}
        for npc, slots in selected.items():
            goal = next(s for s in reversed(slots) if s['minute'] <= minute)
            key = goal['map'], goal['point']
            assert key not in occupied, ('destino simultâneo', npc, occupied.get(key), day, minute, key)
            occupied[key] = npc
            count += 1
            if npc == 'matilda':
                assert (goal['activity'] == 'work') == (day % 7 != 0 and weather != 'Tempestade' and 1020 <= minute < 1440)
print(f'OK: {len(schedules)} NPCs; {sum(map(len, schedules.values()))} agendas; {len(used)} destinos; {len(markers)} marcadores; {checked} conexões direcionais; {count} resoluções de agenda; {len(owners)} lojas com titular único.')
print('Limite: fazenda/caminho da fazenda, colisões, importação e física não validados por este teste textual.')
