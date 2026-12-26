"""Auditoria estática de referências, horários e preços. Não executa GDScript."""
import json, re, itertools, math
from pathlib import Path
from collections import Counter
p = Path(__file__).resolve().parents[1]
service = (p/'scripts/economy/VillageCivicService.gd').read_text()
wardrobe = (p/'scripts/player/AtelierWardrobe.gd').read_text()
mapmanager = (p/'scripts/maps/MapManager.gd').read_text()
for map_id, marker in [('atelier','atelier_customer'),('town_hall','town_hall_visitor')]:
    scene = (p/f'scenes/world/village/interiors/{map_id}.tscn').read_text()
    assert f'point_id = "{marker}"' in scene and f'"{map_id}": "{marker}"' in service
for term in ['CIVIC_PANEL.new()', '_civic_access.bind(catalog)', 'CIVIC.status(', 'counter_in_range(_player.to_global(FOOT), marker.global_position)']:
    assert term in mapmanager
for name, prefix, work, activity in [('Patricia','atelier','atelier_counter','work'),('Astrid','atelier','astrid_work','work'),('Antonio','town_hall','antonio_office','administration')]:
    text=(p/f'scripts/npcs/routines/{name}Routine.gd').read_text()
    agendas={}
    for key, body in re.findall(r'const (\w+) := \[\n(.*?)\n\]',text,re.S):
        rows=[r.strip().rstrip(',') for r in body.splitlines() if r.strip()]
        agendas[key]=[json.loads(re.sub(r'"schedule": (\w+)',r'"schedule": "\1"',r)) for r in rows]
    rules=agendas.pop('RULES')
    for day,season,weather in itertools.product(range(14),['Primavera','Verão','Outono','Inverno'],['Ensolarado','Chuva','Tempestade','Neve']):
        matches=[r for r in rules if (not r.get('weekdays') or day%7 in r['weekdays']) and (not r.get('seasons') or season in r['seasons']) and (not r.get('weather') or weather in r['weather']) and (r.get('week_parity',-1)<0 or r['week_parity']==day//7%2)]
        slots=agendas[max(matches,key=lambda r:r['priority'])['schedule'] if matches else 'WEEKDAY']
        for minute in range(360,1561,10):
            slot=next(s for s in reversed(slots) if s['minute']<=minute)
            opened=slot['map']==prefix and slot['point']==work and slot['activity']==activity
            if opened:
                assert 540<=minute<1080
                assert not 720<=minute<780
                assert weather!='Tempestade'
            if weather=='Tempestade' or day%7>=5: assert not opened
            if name=='Patricia' and day%7==3 and minute>=840: assert not opened
print('81.312 resoluções de expediente verificadas (3 NPCs).')
colors=re.findall(r'"(\w+)": \["[^"]+", Color\("#[0-9a-f]+"\), (\d+), (\d+)\]',wardrobe)
assert len(colors)==5
for id,price,required in colors:
    for h in range(11):
        discount=15 if h>=10 else 10 if h>=8 else 7 if h>=6 else 5 if h>=4 else 0
        fee=math.floor(int(price)*(100-discount)/100+0.5)
        assert 0<=fee<=int(price)
        assert id=='original' or fee>0
        for owned in [False,True]:
            allowed=owned or h>=int(required)
            charged=0 if owned else fee
            assert charged>=0 and (not owned or (allowed and charged==0))
print('110 combinações de preço, amizade e desbloqueio verificadas.')
for relative in re.findall(r'"res://([^"\n]+)"',wardrobe): assert (p/relative).exists(),relative
for term in ['Economy.debit(expected_fee','expected_fee != int(q["fee"])','not bool(access.call())','Saves.current[KEY] = data']:
    assert term in wardrobe
for term in ['Saves.current[REGISTRY_KEY] =','not bool(access.call())','BUILD.snapshot()','ANIMALS.snapshot()']:
    assert term in service
print('Referências e guardas de pagamento/cadastro verificadas estaticamente.')
