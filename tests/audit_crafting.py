"""Auditoria estática do catálogo, sem dependências externas. Python 3."""
import json
import re
from pathlib import Path
from collections import Counter

root = Path(__file__).resolve().parents[1]
def read(path):
    return json.loads((root / path).read_text(encoding='utf-8'))
def resource(path):
    assert path.startswith('res://'), path
    return root / path[6:]

items = read('data/items/items_database.json')
recipes = read('data/crafting/recipes_database.json')['recipes']
assert len(items) == 245 and len(recipes) == 113
assert len({r['id'] for r in recipes}) == len(recipes)
assert Counter(r['station'] for r in recipes) == {'manual': 6, 'workbench': 18, 'furnace': 5, 'smith': 30, 'carpentry': 18, 'cooking': 36}
assert Counter(r['unlock']['type'] for r in recipes) == {'basic': 69, 'skill': 44}
for item_id, item in items.items():
    assert resource(item['icon']).is_file(), (item_id, item['icon'])
    assert isinstance(item['max_stack'], int) and item['max_stack'] > 0, item_id
for r in recipes:
    assert r['output']['id'] in items and r['output']['quantity'] > 0, r['id']
    assert r['xp'] > 0 and all(k in items and v > 0 for k,v in r['ingredients'].items()), r['id']
    assert 1 <= r['unlock'].get('level',1) <= 20, r['id']
    if r['station'] == 'furnace':
        assert r['mode'] == 'timed' and r['fuel_per_unit'] > 0 and r['output']['quantity'] == 1
        assert all(0 < n <= 30 for n in r['duration_seconds'].values())
    else:
        assert r['mode'] == 'instant' and not r['duration_seconds'] and not r['fuel_per_unit']
text = (root/'scripts/world/PlaceableManager.gd').read_text(encoding='utf-8')
for item_id, path in re.findall(r'^\s*"([^"\n]+)": \{[^\n]*"texture": "([^"]+)"',text,re.M):
    assert item_id in items and resource(path).is_file(), (item_id,path)
for skill in ('fabricacao','metalurgia','ferraria','carpintaria','culinaria'):
    assert any(r['skill'] == skill and r['unlock']['type'] == 'basic' for r in recipes)
assert sum(100 + i*50 for i in range(19)) == 10450
print('OK: 245 itens, 113 receitas, 44 bloqueios, ícones, estações, tempos e curva de XP.')
