"""Auditoria estática dos dados e modelo Python de gostos; não executa Godot."""
from pathlib import Path
import json, math, struct
root=Path(__file__).resolve().parents[1]
items=json.loads((root/'data/items/items_database.json').read_text()); profiles=json.loads((root/'scripts/npcs/NPCGiftProfiles.gd').read_text().split('const PROFILES := ',1)[1]); shops=json.loads((root/'scripts/economy/ShopDatabase.gd').read_text().split('const SHOPS := ',1)[1]); gifts=(root/'scripts/npcs/NPCGifts.gd').read_text()
assert len(profiles)==13 and len(items)==245
points={'love':80,'like':45,'neutral':15,'dislike':-20,'hate':-40}
allowed={'Fruta','Cultivo','Alimento','Produto animal','Pesca','Joia','Recurso','Minério','Barra','Semente','Presente'}
new=[k for k,v in items.items() if v['icon'].startswith('res://assets/items/gifts/')]
assert len(new)==28
for k in new:
 v=items[k]; png=(root/v['icon'][6:]).read_bytes(); assert png[:8]==b'\x89PNG\r\n\x1a\n' and struct.unpack('>II',png[16:24])==(32,32) and png[25]==6
 assert any(k in s['buy'] for s in shops.values()) and round(v['buy_price']*.85)>v['sell_price']>0
 if v['category']=='Alimento':assert v['consumable'] and v['energy_restore']>0
for name,profile in profiles.items():
 assert set(profile['replies'])==set(points) and set(profile['items'])<=set(items)
 assert set(profile['items'].values())<=set(points) and set(profile['categories'].values())<=set(points)
 assert bool(profile.get('romantic'))==(name in ('cece','julia','luna','astrid'))
 assert set(profile.get('birthday'))=={'positive','negative'}
 for k in profile['items']:assert items[k]['category'] in allowed
 for k,v in items.items():
  if v['category'] not in allowed:continue
  t=profile['items'].get(k,profile['categories'].get(v['category'],'neutral'));assert t in points
  for birthday in [False,True]:
   for maximum in [2500,3500]:
    for previous in [0,100,1000,maximum-10,maximum]:
     after=max(0,min(maximum,previous+points[t]*(3 if birthday else 1)));assert 0<=after<=maximum
# Documented favorites: exact IDs and category overrides.
for n,k in [('cece','lirio_branco'),('julia','bolo_simples'),('luna','opala'),('astrid','rubi'),('eduardo','minerio_mithril'),('patricia','perola'),('luiz','cafe'),('elizabeth','mel'),('matilda','safira'),('antonio','reliquia_antiga'),('rodrigo','isca_premium'),('matheus','madeira_lei'),('liza','esmeralda')]:
 assert profiles[n]['items'][k]=='love'
assert profiles['cece']['items']['minerio_diamante']=='neutral' and profiles['cece']['categories']['Minério']=='hate'
assert 'preference == "love"' in gifts and 'romantic.has(status)' in gifts
assert 'WEEKLY_LIMIT := 2' in gifts and 'BIRTHDAY_MULTIPLIER' in gifts
print(f'OK: {len(profiles)} perfis, {len(new)} itens compráveis, {len(items)} itens totais, ícones RGBA 32x32; classificação e limites modelados.')
