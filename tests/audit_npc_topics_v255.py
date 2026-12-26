"""Auditoria de dados e modelo Python das regras de assuntos; não executa Godot."""
from pathlib import Path
from itertools import product
import json
import re
ROOT = Path(__file__).resolve().parents[1]
source = (ROOT/'scripts/npcs/NPCPlayerTopics.gd').read_text()
def const(name):
    return json.JSONDecoder().raw_decode(source.split(f'const {name} := ',1)[1])[0]
profiles, labels, thresholds = map(const, ('PROFILES','LABELS','MIN_POINTS'))
romance = {'cece','julia','luna','astrid'}
assert set(profiles) == romance | {'eduardo','patricia','luiz','elizabeth','matilda','antonio','rodrigo','matheus','liza'}
assert thresholds == {'farm':0,'hobby':0,'work':0,'gossip':0,'family':500,'dreams':1000,'personal':1500,'relationship':0}
assert set(labels) == set(thresholds)

def topics(id, met, points, status):
    if not met: return []
    return [t for t in labels if t in profiles[id] and points >= thresholds[t]
            and (t != 'relationship' or id in romance and status in ('dating','engaged','married'))]

def select(id, met, points, status, activity, same_day, topic, history=()):
    if topic not in topics(id, met, points, status): return None
    profile=profiles[id]
    entry=profile[topic]
    suffix=topic
    affinity=entry.get('affinity',0)
    reaction='positive' if affinity>0 else 'negative' if affinity<0 else 'neutral'
    if topic=='relationship':
        entry=entry[status]; suffix+='_'+status; reaction='positive'
    if reaction!='negative' and topic!='work' and activity=='work' and (same_day or topic in ('personal','dreams','relationship')):
        entry=profile['busy'];suffix='busy_'+topic;reaction='busy'
    elif topic=='personal' and reaction=='positive': reaction='close'
    prefix=f'player_topic_{topic}:{id}_{suffix}_'
    ids=[prefix+str(i) for i in range(len(entry['lines']))]
    index=next((i for i,k in enumerate(ids) if k not in history),None)
    if index is None: index=min(range(len(ids)),key=lambda i:history.index(ids[i]))
    return ids[index],reaction,entry['affinity'],entry['lines'][index],entry['expression']

line_count=0; all_lines=[]; checks=0
for id,profile in profiles.items():
    assert ('relationship' in profile)==(id in romance)
    entries=[e for k,e in profile.items() if k!='relationship']+list(profile.get('relationship',{}).values())
    for e in entries:
        assert e['affinity'] in range(-2,3)
        assert e['expression'] in ('happy','shy','sad','angry','serious')
        assert all(isinstance(l,str) and l.strip() for l in e['lines'])
        line_count+=len(e['lines']); all_lines.extend(e['lines'])
    for met,points,status,activity,same_day,topic in product((False,True),(0,499,500,999,1000,1499,1500,2500,3500),('single','dating','engaged','married'),('home','work','leisure'),(False,True),labels):
        e=select(id,met,points,status,activity,same_day,topic)
        expected=met and points>=thresholds[topic] and (topic!='relationship' or id in romance and status!='single')
        assert bool(e)==expected
        if e:
            if topic=='relationship' and e[1]!='busy': assert f'relationship_{status}_' in e[0]
            if topic=='gossip' and profile['gossip']['affinity']<0: assert e[1]=='negative'
            if e[1]!='busy':
                other=select(id,met,points,status,activity,same_day,topic,[e[0]])
                assert other[0]!=e[0] and other[3]!=e[3]
            else: assert e[2]==0
        checks+=1
assert len(set(all_lines))==len(all_lines)
assert line_count==219
# Check integration points actually wired in the scripts.
db=(ROOT/'scripts/npcs/NPCDialogueDatabase.gd').read_text()
panel=(ROOT/'scripts/npcs/NPCDialoguePanel.gd').read_text()
manager=(ROOT/'autoload/NPCManager.gd').read_text()
assert 'PLAYER_TOPICS.available_topics(id, record, DB.info(id))' in db
assert 'PLAYER_TOPICS.select(id, record, ctx, DB.info(id), topic)' in db
assert 'topic_choice.pressed.connect(_choose_topic.bind(i))' in panel
assert 'sources.append_array(_topic_choices)' in panel
assert 'dialogue_id.trim_prefix("player_topic_").get_slice(":", 0)' in manager
assert 'if str(entry.get("id", "")) != dialogue_id: return false' in manager
print(f'OK: {len(profiles)} NPCs, {line_count} falas únicas, {checks} combinações modeladas')
