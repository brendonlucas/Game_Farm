"""Auditoria de dados e modelo Python do seletor V2.5.3. Não executa Godot."""
from pathlib import Path
from itertools import product
from collections import Counter
import json,re
ROOT=Path(__file__).resolve().parents[1]
STATUSES=('single','dating','engaged','married')
EXPRESSIONS={'happy','shy','serious','sad','angry'}
SEASONS=('Primavera','Verão','Outono','Inverno')
WEATHERS=('Ensolarado','Chuva','Tempestade','Neve')
MAPS={'Julia':[('miranda_house','reading'),('forest','investigate'),('tavern','socialize'),('miranda_house','meal'),('farm','home')], 'Luna':[('macedo_house','craft_accessories'),('blacksmith','work'),('forest','explore'),('village','training'),('lake','leisure'),('tavern','socialize'),('farm','home')], 'Astrid':[('almeida_house','music'),('atelier','work'),('mountain','stargazing'),('tavern','socialize'),('farm','home')]}
COND={'min_friendship','maps','activities','weather','seasons','weekdays','from_minute','until_minute','same_day','min_absence','max_absence','birthday'}
def select(entries,status,points,day,last,minute,weather,season,map_id,activity,history=(),met=True,birthday_day=None):
    def matches(e):
        if e.get('met',True)!=met or status not in e.get('statuses',STATUSES):return False
        if points<e.get('min_friendship',0):return False
        for k,v in [('maps',map_id),('activities',activity),('weather',weather),('seasons',season),('weekdays',(day-1)%7)]:
            if k in e and v not in e[k]:return False
        if not e.get('from_minute',0)<=minute<e.get('until_minute',99999):return False
        if 'same_day' in e and (day==last)!=e['same_day']:return False
        if 'birthday' in e and (birthday_day is not None and (day-1)%112+1==birthday_day and season==SEASONS[(birthday_day-1)//28])!=e['birthday']:return False
        if ('min_absence' in e or 'max_absence' in e) and (last<=0 or not e.get('min_absence',0)<=day-last<=e.get('max_absence',999999)):return False
        return True
    eligible=[e for e in entries if matches(e)]
    assert eligible
    for e in eligible:
        if not e.get('met',True) or e.get('birthday',False):return e
    fresh=[e for e in eligible if e['id'] not in history]
    return max(fresh,key=lambda e:e['priority']) if fresh else min(eligible,key=lambda e:history.index(e['id']))
all_ids=set(); total=0
for name,contexts in MAPS.items():
    entries=json.loads((ROOT/f'scripts/npcs/dialogues/{name}Dialogues.gd').read_text().split('const ENTRIES := ',1)[1]); id=name.lower()
    for e in entries:
        assert e['id'].startswith(id+'_') and e['id'] not in all_ids
        all_ids.add(e['id']); assert len(e['lines'])==len(e['expressions'])>0 and set(e['expressions'])<=EXPRESSIONS
        assert all(isinstance(s,str) and s.strip() for s in e['lines'])
        if e['met']: assert len(e['statuses'])==1 and e['statuses'][0] in STATUSES
        else: assert e['id']==id+'_intro'
        assert set(e.get('weather',[]))<=set(WEATHERS) and set(e.get('seasons',[]))<=set(SEASONS)
    for status in STATUSES: assert any(e.get('statuses')==[status] and not (COND & e.keys()) for e in entries)
    assert select(entries,'single',0,1,-1,600,WEATHERS[0],SEASONS[0],*contexts[0],met=False)['id']==id+'_intro'
    n=0; bday={'Julia':106,'Luna':8,'Astrid':75}[name]
    for status,points,(day,season),weather,minute,(map_id,activity),offset in product(STATUSES,[0,500,1500,2500,3000,3500],[(1,'Primavera'),(42,'Verão'),(60,'Outono'),(106,'Inverno'),(8,'Primavera'),(75,'Outono')],WEATHERS,[360,600,1080,1320],contexts,[0,1,5,16,999]):
        e=select(entries,status,points,day,day-offset,minute,weather,season,map_id,activity,birthday_day=bday)
        assert e['statuses']==[status]
        assert points>=e.get('min_friendship',0)
        if day==bday and offset!=0: assert e.get('birthday')
        n+=1
    for status in STATUSES:
        history=[]
        for _ in range(40):
            e=select(entries,status,3500,12,12,600,'Ensolarado','Primavera',*contexts[0],history)
            assert not history or e['id']!=history[-1]
            if e['id'] in history:history.remove(e['id'])
            history=(history+[e['id']])[-8:]
    db=(ROOT/'scripts/npcs/NPCDatabase.gd').read_text()
    line=next(l for l in db.splitlines() if l.startswith(f'\t"{id}": {{'))
    for action in ['declare','break_up','propose','ceremony','cancel_engagement']:
        assert f'"{action}": [' in line
    print(name,len(entries),'sequências;',sum(len(e['lines']) for e in entries),'falas;',dict(Counter(e.get('statuses',['intro'])[0] for e in entries)),n,'seleções')
    total+=n
print('OK:',total,'seleções modeladas; Godot não executado.')
