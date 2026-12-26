"""Auditoria estática de dados e modelo de preço, sem executar Godot."""
import json,re,math
from pathlib import Path
p=Path(__file__).resolve().parents[1]; items=json.loads((p/'data/items/items_database.json').read_text()); cat=(p/'scripts/economy/ShopDatabase.gd').read_text(); allbuy=set(sum([re.findall(r'"([\w]+)"',s) for s in re.findall(r'"buy": \[(.*?)\]',cat,re.S)],[])); special=json.JSONDecoder().raw_decode(cat.split('const SPECIAL := ',1)[1])[0]; owners=json.JSONDecoder().raw_decode(cat.split('const OWNERS := ',1)[1])[0]; assert set(special)==set(owners); extra={k for group in special.values() for k in group}; assert not extra & allbuy; assert len(extra)==19; allbuy |= extra; allbuy |= set(json.JSONDecoder().raw_decode(cat.split("const DAILY_DISHES := ",1)[1])[0])
for group in special.values():
 for k,(h,n) in group.items():
  assert h in (4,6,8,10) and n>0 and items[k]['buy_price']>0

routes=[]
for r in json.loads((p/'data/crafting/recipes_database.json').read_text())['recipes']:
 i=r['ingredients'].copy(); f=r.get('fuel_per_unit',0); 
 if f: i['carvao']=i.get('carvao',0)+f
 routes.append((i,r['output']['id'],r['output']['quantity']))
proc=(p/'scripts/processing/ProcessorCore.gd').read_text(); crops=re.findall(r'"(\w+)"',re.search(r'const CROPS := \[(.*?)\]',proc).group(1)); fruits=re.findall(r'"(\w+)"',re.search(r'const FRUITS := \[(.*?)\]',proc).group(1));
for c in crops: routes.extend([({c:5},'fertilizante_basico',2),({c:1},'semente_'+c,3)])
for f in fruits: routes.append(({f:1},'geleia_'+f,1))
routes.extend([({'fibra':5},'fertilizante_basico',1),({'ovo':1},'maionese',1),({'leite':1},'queijo',1)])
def audit(percent):
 costs={k:max(1,items[k]['sell_price'], items['maionese']['sell_price'] if k=='ovo' else items['queijo']['sell_price'] if k=='leite' else 0, math.floor(items[k]['buy_price']*(100-percent)/100+.5)) for k in allbuy}; src={k:{k} for k in costs}
 for _ in range(len(items)):
  changed=False
  for ins,out,q in routes:
   if not all(k in costs for k in ins):continue
   v=sum(costs[k]*n for k,n in ins.items())/q
   if v<costs.get(out,float('inf'))-1e-6:costs[out]=v;src[out]=set.union(*(src[k] for k in ins));changed=True
  if not changed:break
 bad=[(k,round(v,2),items[k].get('sell_price',0),src[k]) for k,v in costs.items() if k!='caixa_vendas' and items[k]['category'] not in ('Ferramenta','Arma','Equipamento') and v+1e-6<items[k].get('sell_price',0)]
 return bad
for percent in (0,5,7,10,15):
 bad=audit(percent)
 assert not bad, (percent,bad)
print(f'V2.6: {len(allbuy)} IDs de compra distintos, {len(extra)} extras, {len(routes)} rotas de fabricação/processamento, 5 faixas de desconto: OK (modelo Python, qualidade normal).')
