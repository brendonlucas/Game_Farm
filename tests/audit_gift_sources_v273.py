"""Auditoria de dados, sprites e fontes de presentes. Não executa GDScript."""
from pathlib import Path
import json, re, struct
root=Path(__file__).resolve().parents[1]
def text(p): return (root/p).read_text(encoding='utf-8')
def const(p,n):return json.JSONDecoder().raw_decode(text(p).split('const '+n+' := ',1)[1])[0]
items=json.loads(text('data/items/items_database.json'))
recipes={r['id']:r for r in json.loads(text('data/crafting/recipes_database.json'))['recipes']}
farm=const('scripts/world/FarmSoil.gd','CROPS'); season=const('scripts/world/SeasonRules.gd','SEED_SEASONS')
proc=const('scripts/processing/ProcessorCore.gd','CROPS'); shops=const('scripts/economy/ShopDatabase.gd','SHOPS'); lessons=const('scripts/economy/ShopDatabase.gd','RECIPE_LESSONS')
new=['lirio_branco','flores_campo','uvas','algodao','morango','grao_cafe','folha_cha','arroz']
for k in new:
 seed='semente_'+k; row=farm[seed]; assert row['id']==k and k in proc and 0<row['days']<=28
 assert items[seed]['crop_id']==k and items[seed]['growth_days']==row['days'] and items[seed]['regrow_days']==row['regrow']
 assert seed in shops['agriculture']['buy'] and seed in shops['agriculture']['sell'] and k in shops['agriculture']['sell']
 assert set(season[seed])<=set(range(4)) and season[seed]
 assert 3*items[seed]['sell_price']<=items[k]['sell_price']
 for i in range(6 if row['regrow'] else 5):
  p=root/f'assets/world/farming/crops/{k}_{i}.png'; png=p.read_bytes()
  assert png[:8]==b'\x89PNG\r\n\x1a\n' and struct.unpack('>II',png[16:24])==(32,32) and png[25]==6
 for k2 in [k,seed]: assert (root/items[k2]['icon'][6:]).exists()
for k in ['espaguete','torta_maca','torta_morango','cafe','cha','costela_assada','lasanha','risoto_cogumelos','tecido','tecido_fino']:
 r=recipes[k]; assert r['output']['id']==k and all(x in items for x in r['ingredients'])
 assert r['station'] in ('cooking','workbench')
 if k in lessons: assert r['unlock']['level']==lessons[k][2]
for file,k,ch in [('bushes/SolidBush.tscn','flores_campo',20),('bushes/SolidBush.tscn','cogumelo',15),('trees/OakStump.tscn','madeira_lei',35)]:
 s=text('scenes/world/resources/'+file); assert re.search(r'item_id = "'+k+r'"\s+min_amount = 1\s+max_amount = 1\s+chance_percent = '+str(ch)+r'\.0',s)
 assert k in items
s=text('scripts/fishing/FishingGear.gd'); assert all('return "'+k+'"' in s for k in ['perola','moeda_antiga','reliquia_antiga','minerio_ferro','minerio_ouro','safira','rubi'])
print('OK: 8 cultivos, 44 estágios PNG, 10 receitas, 3 entradas de coleta e 3 novos tesouros; referências e economia de sementes.')
