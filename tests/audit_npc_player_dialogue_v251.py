"""Auditoria textual de dados e modelo da seleção; não executa GDScript."""
import json
from pathlib import Path
from itertools import product
from collections import Counter
ROOT = Path(__file__).resolve().parents[1]
entries = json.loads((ROOT / 'scripts/npcs/dialogues/CeceDialogues.gd').read_text().split('const ENTRIES := ', 1)[1])
statuses = ['single', 'dating', 'engaged', 'married']
seasons = ['Primavera', 'Verão', 'Outono', 'Inverno']
weather = ['Ensolarado', 'Chuva', 'Tempestade', 'Neve']
assert len({e['id'] for e in entries}) == len(entries)
for e in entries:
    assert e['lines'] and all(isinstance(x,str) and x.strip() for x in e['lines'])
    assert len(e['lines']) == len(e['expressions']) and set(e['expressions']) <= {'happy','shy','sad','serious','angry'}
    assert e['id']=='cece_intro' or len(e['statuses'])==1 and e['statuses'][0] in statuses

def select(status, points, day, last, minute, climate, season, map_id, activity, history=(), met=True):
    def match(e):
        if e.get('met',True)!=met or status not in e.get('statuses', statuses): return False
        if points<e.get('min_friendship',0): return False
        for key,value in [('maps',map_id),('activities',activity),('weather',climate),('seasons',season)]:
            if key in e and value not in e[key]: return False
        if not e.get('from_minute',0)<=minute<e.get('until_minute',9999): return False
        if 'same_day' in e and (day==last)!=e['same_day']: return False
        if 'birthday' in e and (day%112==42 and season=='Verão')!=e['birthday']: return False
        if 'min_absence' in e or 'max_absence' in e:
            if last<=0 or not e.get('min_absence',0)<=day-last<=e.get('max_absence',999999): return False
        return True
    eligible=[e for e in entries if match(e)]
    assert eligible
    special=[e for e in eligible if not e.get('met',True) or e.get('birthday',False)]
    if special: return special[0]
    fresh=[e for e in eligible if e['id'] not in history]
    return max(fresh,key=lambda e:e['priority']) if fresh else min(eligible,key=lambda e:history.index(e['id']))

n=0
for status,points,(day,season),climate,minute,(map_id,activity),offset in product(statuses,[0,500,1000,1500,2000,2500,3000,3500],[(1,'Primavera'),(42,'Verão'),(60,'Outono'),(90,'Inverno')],weather,[360,600,1080,1320],[('cece_house','home'),('cece_house','water_flowers'),('cece_house','reading'),('general_store','work'),('lake','water_flowers'),('village','leisure'),('farm','home')],[0,1,5,10,16,999]):
    e=select(status,points,day,day-offset,minute,climate,season,map_id,activity)
    assert e['statuses']==[status]
    if day==42 and offset!=0: assert e.get('birthday')
    n+=1
for status in statuses:
    history=[]
    for i in range(30):
        e=select(status,2500,10,10,600,'Ensolarado','Primavera','cece_house','home',history)
        assert not history or e['id']!=history[-1]
        if e['id'] in history: history.remove(e['id'])
        history=(history+[e['id']])[-8:]
print(f'OK: {len(entries)} sequências, {sum(len(e["lines"]) for e in entries)} falas; {n} seleções modeladas; distribuição {dict(Counter(e.get("statuses",["intro"])[0] for e in entries))}.')
print('Limite: não comprova compilação, execução, retratos ou interface no Godot.')
