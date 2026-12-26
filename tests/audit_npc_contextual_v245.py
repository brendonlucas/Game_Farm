"""Auditoria textual dos bancos; não executa GDScript."""
from pathlib import Path
import json, re
root = Path(__file__).resolve().parents[1]
source = (root/'scripts/npcs/NPCSocialDialogue.gd').read_text()
def constant(name):
    return json.JSONDecoder().raw_decode(source.split(f'const {name} := ',1)[1])[0]
banks, personal, greetings, labels = map(constant, ('BANKS','PERSONAL','GREETINGS','LABELS'))
affinity = (root/'scripts/npcs/NPCSocialAffinity.gd').read_text()
ids = json.loads(re.search(r'const NPC_IDS := (\[[^\n]+\])', affinity)[1])
assert set(personal) == set(ids) and len(ids) == 13
assert all(len(variants) == 3 for variants in personal.values())
assert set(banks) | set(greetings) <= set(labels)
all_lines=[]
for collection in (banks, personal, greetings):
    for key, variants in collection.items():
        assert len(variants) >= 2, key
        assert len({tuple(x) for x in variants}) == len(variants), key
        for exchange in variants:
            assert 2 <= len(exchange) <= 4
            for line in exchange:
                assert isinstance(line,str) and 0 < len(line) <= 55 and '\n' not in line, (key,line)
                all_lines.append(line)
for key in ('meal_morning','meal','meal_night','fishing','fishing_rain','tavern'):
    assert all(len(exchange) == 4 for exchange in banks[key])
for key in ('visit','walk'):
    assert all(len(exchange) == 2 for exchange in banks[key])
enc = (root/'scripts/npcs/NPCSocialEncounters.gd').read_text()
assert 'DIALOGUE.candidates(ids, map_id, ctx, activities, kind, casual)' in enc
assert '_try_planned(actors, map_id, doors, ctx)' in enc and '_begin(first, second, map_id, ctx)' in enc
assert '_last_dialogue.clear()' in enc
print(f'OK: {len(ids)} NPCs, {len(banks)} bancos contextuais, {sum(len(v) for v in personal.values())} trocas pessoais, {sum(len(v) for c in (banks,personal,greetings) for v in c.values())} sequências, {len(all_lines)} falas cadastradas (sem expansões).')
print('Limite: seleção em execução, layout e retomada física exigem Godot.')
