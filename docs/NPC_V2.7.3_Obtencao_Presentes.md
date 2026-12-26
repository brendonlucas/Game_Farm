# V2.7.3 — Obtenção de presentes e revisão

Base: V2.7.1 + V2.7.2. Extraia na raiz do projeto. Não há exclusões. Não foram alterados mapas regionais, preferências dos NPCs, saves, sprites existentes ou diálogos.

## Cultivos novos
| Cultivo | Estação | Dias até primeira colheita | Rebrota |
|---|---|---:|---:|
| Lírio branco | Primavera / verão | 6 | — |
| Flores do campo | Primavera / verão / outono | 4 | — |
| Uvas | Outono | 9 | 4 |
| Algodão | Verão / outono | 7 | — |
| Morango | Primavera | 7 | 4 |
| Grão de café | Primavera / verão | 9 | 4 |
| Folha de chá | Primavera / verão / outono | 6 | 4 |
| Arroz | Primavera / verão | 6 | — |

Sementes na loja geral, respeitando estação. Arroz colhido com foice; os demais seguem a colheita manual. Cada cultivo rende uma unidade por colheita nesta versão. Compatíveis com gerador de sementes e composteira. São 13 novos itens (8 sementes e 5 ingredientes), todos com PNG individual de 32x32. Estágios dos cultivos também têm PNGs próprios.

## Coleta e pesca
Arbustos comuns (SolidBush): 20% flores do campo e 15% cogumelo, por destruição, além da tabela existente. Tocos de carvalho: 35% madeira de lei. Tesouros da pesca: chance condicional de 8% pérola, 6% moeda antiga e 2% relíquia decorativa antiga; os 84% restantes usam a distribuição anterior. A chance de obter tesouro não muda. Mapas com instâncias que sobrescrevem a tabela de loot podem precisar atualizar a propriedade local.

## Receitas
Culinária: espaguete, tortas de maçã e morango, café, chá, costela assada, lasanha e risoto de cogumelos. Bancada de trabalho: tecido e tecido fino. As 6 novas receitas culinárias com bloqueio de nível também estão disponíveis nas aulas da Matilda. Preços e gostos anteriores preservados; novos ingredientes têm preço e categoria. Cerveja, vinho, chocolate, lã, perfume, livros e outros itens que exigem sistemas próprios continuam compráveis. Não há vinificação, criação de ovelhas ou fabricação de instrumentos nesta etapa.

## Validação
Python: auditorias anteriores mais audit_gift_sources_v273.py. Teste Godot: tests/test_gift_sources_v273.gd (não executado neste ambiente). Testes antigos com contagem fixa de receitas/itens atualizados. A compatibilidade visual e física precisa de teste no jogo.
