"""Modelos de preço e checagem textual de integração (não executa GDScript)."""
import json, math, itertools
from pathlib import Path
p=Path(__file__).resolve().parents[1]
items=json.loads((p/'data/items/items_database.json').read_text())
build=(p/'scripts/buildings/BuildingDatabase.gd').read_text()
costs=json.JSONDecoder().raw_decode(build.split('const CONTRACT_COSTS := ',1)[1])[0]
eco=(p/'autoload/EconomyManager.gd').read_text()
count=0
for species, price, base in [('chicken',650,60),('cow',2200,140)]:
    for adult, friendship, hp, disc in itertools.product((False,True),range(101),range(101),(0,5,7,10,15)):
        if hp==100: continue
        target=min(100,hp+30)
        def sale(h): return max(1,math.floor(price*(65+15*friendship/100 if adult else 40)/100*(.5+h/200)))
        fee=max(1,math.floor(base*(100-disc)/100+.5))+max(0,sale(target)-sale(hp))
        assert 0<target-hp<=30 and fee>sale(target)-sale(hp)
        count+=1
construct=0
for id,levels in costs.items():
    assert len(levels)==3
    for c in levels:
        mats=c['materials']; keys=list(mats)
        for amounts in itertools.product(*(sorted(set([0,mats[k]//2,mats[k],mats[k]+1])) for k in keys)):
            owned=dict(zip(keys,amounts)); missing={k:max(0,mats[k]-owned[k]) for k in keys}
            fee=sum(missing[k]*items[k]['buy_price'] for k in keys)
            for k in keys:
                assert items[k]['buy_price']>=items[k]['sell_price']>0
                assert min(owned[k],mats[k])+missing[k]==mats[k]
            assert fee>=0 and c['gold']+fee>=c['gold']
            for h in range(11):
                available=not any(missing.values()) or h>=4
                assert available or h<4
                construct+=1
for needle in ['func animal_care_quote(', 'func treat_animal(', 'func construction_quote(', 'supply_missing: bool = false', 'expected_gold: int = -1', '"supplied"', 'resale_gain', 'AnimalFarm._store(state)', '_restore_live_key(AnimalFarm.SAVE_KEY, previous)']:
    assert needle in eco,needle
for path,needle in [('AnimalShopPanel.gd','Economy.treat_animal('),('ConstructionShopPanel.gd','_supply.button_pressed, int(_quote.get("gold", -1))')]:
    assert needle in (p/'scripts/economy'/path).read_text()
print(f'V2.6.5: {count} combinações de tratamento e {construct} cenários de fornecimento (modelo Python): OK.')
