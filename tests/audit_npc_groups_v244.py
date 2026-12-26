"""Verifica dados de grupo e sobreposição de agendas; não executa o Godot."""
from pathlib import Path
from itertools import product, combinations
import json, re, runpy, math
from collections import defaultdict
root = Path(__file__).resolve().parents[1]
data = runpy.run_path(str(root/'tests/audit_npc_v237.py'))
source = (root/'scripts/npcs/NPCSocialGroups.gd').read_text()
groups = json.loads(re.search(r'const GROUPS := (\{.*?\n\})', source, re.S)[1])
activities = json.loads(re.search(r'const ACTIVITIES := (\{[^\n]+\})', source)[1])
positions = {}
for f in data['files']:
    for block in re.split(r'(?=^\[node )', f.read_text(encoding='utf-8'), flags=re.M):
        values = dict(re.findall(r'^(\w+) = "([^"\n]+)"', block, re.M))
        pos = re.search(r'^position = Vector2\(([^,]+), ([^)]+)\)', block, re.M)
        if 'map_id' in values and 'point_id' in values and pos:
            positions[values['map_id'], values['point_id']] = tuple(map(float,pos.groups()))
schedules, rules = data['schedules'],data['rules']
registered = 0
for map_id, contexts in groups.items():
    for kind, members in contexts.items():
        assert kind in activities
        assert len(members) >= 2 and len(set(members.values())) == len(members)
        for npc, point in members.items():
            assert (map_id, point) in positions, (map_id, point)
            assert any(slot['map']==map_id and slot['point']==point and slot['activity'] in activities[kind] for slots in schedules[npc].values() for slot in slots), (npc,kind)
            registered += 1
max_size = defaultdict(int)
for day, season, weather in product(range(14), data['seasons'], data['climates']):
    selected = {}
    for npc in schedules:
        eligible = [r for r in rules[npc] if (not r.get('weekdays') or day % 7 in r['weekdays']) and (not r.get('weather') or weather in r['weather']) and (not r.get('seasons') or season in r['seasons']) and (r.get('week_parity', -1) < 0 or day//7 % 2 == r['week_parity'])]
        name = max(eligible, key=lambda r:r['priority'])['schedule'] if eligible else 'WEEKDAY'
        selected[npc] = schedules[npc][name]
    for minute in range(360,1561,10):
        goals = {npc:next(s for s in reversed(slots) if s['minute']<=minute) for npc,slots in selected.items()}
        for map_id, contexts in groups.items():
            for kind, members in contexts.items():
                points = [positions[map_id,point] for npc,point in members.items() if goals[npc]['map']==map_id and goals[npc]['point']==point and goals[npc]['activity'] in activities[kind]]
                for n in range(min(4,len(points)),1,-1):
                    if any(all(24<=math.dist(a,b)<=136 for a,b in combinations(group,2)) for group in combinations(points,n)):
                        max_size[map_id,kind] = max(max_size[map_id,kind], n)
                        break
for map_id, contexts in groups.items():
    for kind in contexts:
        assert max_size[map_id,kind]>=2,(map_id,kind)
        print(f'{map_id}/{kind}: até {max_size[map_id,kind]} participantes em horários coincidentes')
assert max_size['miranda_house','meal']==4
assert max_size['beach','fishing']==3
print(f'OK: {registered} vínculos de participantes a marcadores; {sum(map(len,groups.values()))} contextos com sobreposição de agendas e proximidade geométrica.')
print('Limite: não comprova chegada simultânea, linha de visão física ou execução no Godot.')
