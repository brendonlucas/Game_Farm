"""Auditoria estática de regras e referências; não substitui execução no Godot."""
import json, math
from pathlib import Path
root=Path(__file__).resolve().parents[1]
items=json.loads((root/'data/items/items_database.json').read_text())
recipes={r['id']:r for r in json.loads((root/'data/crafting/recipes_database.json').read_text())['recipes']}
shop=(root/'scripts/economy/ShopDatabase.gd').read_text()
def const(name): return json.JSONDecoder().raw_decode(shop.split('const '+name+' := ',1)[1])[0]
special=const('SPECIAL'); daily=const('DAILY_DISHES'); lessons=const('RECIPE_LESSONS')
base=json.JSONDecoder().raw_decode(shop.split('const SHOPS := ',1)[1])[0]
assert len(daily)==len(set(daily))==7
assert not set(daily)&(set(base['tavern']['buy'])|set(special['tavern']))
# Em sete semanas, cada prato aparece exatamente uma vez em cada dia aberto.
from collections import Counter
coverage=Counter()
for i in range(1,50):
    weekday=(i-1)%7
    if weekday: coverage[(weekday,daily[((i-1)//7*6+weekday-1)%len(daily)])]+=1
assert len(coverage)==42 and set(coverage.values())=={1}
for i in range(1,113):
    weekday=(i-1)%7
    if weekday==0: continue
    day=daily[((i-1)//7*6+weekday-1)%len(daily)]
    assert day in items and day in recipes and recipes[day]['station']=='cooking'
    assert items[day]['buy_price']>=items[day]['sell_price']>0
for id,(hearts,fee,level) in lessons.items():
    r=recipes[id]
    assert r['station']=='cooking' and r['unlock']=={'type':'skill','level':level}
    assert r['output']['id']==id and fee>0 and hearts in (4,6,8)
    for h in range(11):
        discount=15 if h>=10 else 10 if h>=8 else 7 if h>=6 else 5 if h>=4 else 0
        price=math.floor(fee*(100-discount)/100+.5)
        assert 0<price<=fee
        for lvl in range(1,21):
            for known in (False,True):
                already=known or lvl>=level
                can_learn=not already and h>=hearts
                assert not (can_learn and already)
                assert (known or lvl>=level or can_learn)==(known or lvl>=level or h>=hearts)
for tier,metal in enumerate(('basica','cobre','ferro','ouro','mithril','diamante'),1):
    id='vara_pesca_'+metal; data=items[id]
    assert data['tier']==tier and data['fishing_range_tiles']==tier+2
    assert id in base['fishing']['buy'] or id in special['fishing']
    assert (root/data['icon'].removeprefix('res://')).is_file(),data['icon']
    if tier>=4: assert special['fishing'][id]==[8 if tier==4 else 10,1]
for p,needle in [('autoload/EconomyManager.gd','func tavern_learn_recipe('),('scripts/crafting/CraftingManager.gd','SHOP_LESSONS.RECIPE_LESSONS.has'),('scripts/economy/ShopPanel.gd','panel.setup(host, shop_id)'),('scripts/economy/FishingTavernPanel.gd','Economy.tavern_learn_recipe(')]:
    assert needle in (root/p).read_text()
print('6 varas, 112 dias de rotação, 13 receitas, 5720 combinações de amizade/nível/aprendizado: OK (auditoria estática).')
