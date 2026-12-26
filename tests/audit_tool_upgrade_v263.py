"""Auditoria estática dos IDs, níveis e regras do serviço. Executar na raiz do projeto."""
import json, re, ast
from pathlib import Path
root = Path(__file__).resolve().parents[1]
source = (root/'scripts/economy/ToolUpgradeDatabase.gd').read_text()
items = json.loads((root/'data/items/items_database.json').read_text())
def constant(name):
    return ast.literal_eval(re.search(r'^const '+name+r' := (.+)$',source,re.M)[1])
types, metals, fees, days, hearts, bars = [constant(x) for x in ('TYPES','METALS','FEES','DAYS','HEARTS','BARS')]
count=0
for kind in types:
    for i in range(len(metals)-1):
        old,new=(items[kind+'_'+m] for m in metals[i:i+2])
        mat=items['barra_'+metals[i+1]]
        assert old['max_stack']==new['max_stack']==1
        assert new['tier']==old['tier']+1
        assert mat['tier']==new['tier'] and mat['max_stack']>=bars
        assert new['subcategory']==old['subcategory']==kind
        for discount in (0,5,7,10,15):
            fee=int(fees[i]*(100-discount)/100+0.5)
            assert fee>0 and days[i]>0 and 0<=hearts[i]<=10
            # Even if a future shop allows tools to be sold, the value of the old
            # tool plus bars plus fee is above the new tool's base sell price.
            assert old['sell_price']+mat['sell_price']*bars+fee>=new['sell_price']
            count+=1
shop=(root/'scripts/economy/ShopPanel.gd').read_text()
clock=(root/'scripts/world/TimeSystem.gd').read_text()
economy=(root/'autoload/EconomyManager.gd').read_text()
assert clock.count('Economy.advance_tool_upgrade()')==1
assert 'if id == "blacksmith":\n\t\t_button("Melhorar ferramentas"' in shop
for name in ('tool_upgrade_job','tool_upgrade_quote','tool_upgrade_order','tool_upgrade_collect','tool_upgrade_collect_error','advance_tool_upgrade'):
    assert re.search(r'^func '+name+r'\(',economy,re.M)
print(f'{len(types)*(len(metals)-1)} melhorias, {count} combinações de taxa e desconto: OK')
