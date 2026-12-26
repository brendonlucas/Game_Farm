"""Auditoria textual e modelo Python do seletor. Não executa o motor Godot."""
from pathlib import Path
from itertools import product
import json,re
ROOT=Path(__file__).resolve().parents[1]
exec((ROOT/'tests/audit_npc_player_dialogue_v253.py').read_text().split('all_ids=set(); total=0')[0],globals())
# exec above reuses __file__, so ROOT still points at project.
DATES={'Cece':42,'Julia':106,'Luna':8,'Astrid':75,'Eduardo':74,'Patricia':12,'Luiz':34,'Elizabeth':25,'Matilda':55,'Antonio':93,'Rodrigo':44,'Matheus':67,'Liza':91}
ROMANCE={'Cece','Julia','Luna','Astrid'}
allids=set(); count=0; total_lines=0; total_entries=0
for name, birthday in DATES.items():
    p=ROOT/f'scripts/npcs/dialogues/{name}Dialogues.gd'; es=json.loads(p.read_text().split('const ENTRIES := ',1)[1]); id=name.lower()
    db=(ROOT/'scripts/npcs/NPCDatabase.gd').read_text()
    ln=next(l for l in db.splitlines() if l.startswith(f'\t"{id}": {{'))
    actual=json.loads(re.search(r'"birthday": (\{[^}]*\})',ln)[1]); assert actual=={'season':SEASONS[(birthday-1)//28],'day':(birthday-1)%28+1}
    assert f'"{id}": return {name.upper()}_DIALOGUES.ENTRIES' in (ROOT/'scripts/npcs/NPCDialogueDatabase.gd').read_text()
    states=STATUSES if name in ROMANCE else ('single',)
    for e in es:
        assert e['id'].startswith(id+'_') and e['id'] not in allids; allids.add(e['id'])
        assert len(e['lines'])==len(e['expressions'])>0 and set(e['expressions'])<=EXPRESSIONS
        assert all(isinstance(t,str) and t.strip() for t in e['lines'])
        if e.get('met',True): assert len(e['statuses'])==1 and e['statuses'][0] in states
    if name not in ROMANCE:
        routine=(ROOT/f'scripts/npcs/routines/{name}Routine.gd').read_text()
        acts=set(re.findall(r'"activity": "([^"]+)"',routine)); maps=set(re.findall(r'"map": "([^"]+)"',routine))
        for e in es:
            assert set(e.get('activities',[]))<=acts and set(e.get('maps',[]))<=maps,(name,e)
    for status in states:
        assert any(e.get('statuses')==[status] and not (COND & e.keys()) for e in es)
        assert any(e.get('statuses')==[status] and e.get('birthday') and e.get('same_day') is False for e in es)
        for day,points,weather,minute,offset in product([1,29,57,85,birthday,birthday+112],[0,500,1500,2500],WEATHERS,[360,600,1080,1320],[0,1,5,10,16]):
            season=SEASONS[((day-1)%112)//28]
            e=select(es,status,points,day,day-offset,minute,weather,season,'village','home',birthday_day=birthday)
            assert e['statuses']==[status] and points>=e.get('min_friendship',0)
            if (day-1)%112+1==birthday and offset!=0: assert e.get('birthday'),(name,e)
            else: assert not e.get('birthday')
            count+=1
        history=[]
        for _ in range(25):
            e=select(es,status,2500,birthday,birthday,600,WEATHERS[0],actual['season'],'village','home',history,birthday_day=birthday)
            assert not history or e['id']!=history[-1]
            if e['id'] in history: history.remove(e['id'])
            history=(history+[e['id']])[-8:]
    total_entries+=len(es);total_lines+=sum(len(e['lines']) for e in es)
    print(name,len(es),sum(len(e['lines']) for e in es))
print('OK',len(DATES),'NPCs',total_entries,'sequências',total_lines,'falas',count,'seleções modeladas')
