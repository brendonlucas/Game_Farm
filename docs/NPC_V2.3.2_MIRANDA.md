# V2.3.2 — Miranda
Base: V2.3.1.1 (Cece no lago). Patch incremental, sem exclusões.
- Casa: `scenes/world/village/interiors/miranda_house.tscn`; porta `miranda_house_door` em `village_npc_layout.tscn`.
- Loja de pesca: `scenes/world/village/interiors/fishing_shop.tscn`; porta `fishing_shop_door` em `beach.tscn`.
- Floresta e praia: marcadores `village_forest`, `forest_village`, `village_beach`, `beach_village`. Os mapas de terreno permanecem intactos, apenas acrescidos de marcadores/área de navegação. Se editou praia/floresta desde V0.9, transfira os nós de NPCPoints e as três referências de PackedScene em vez de substituir a cena.
- F9: testar `miranda_house/julia_hobby`, `forest/julia_investigation`, `beach/rodrigo_fishing`, `fishing_shop/fishing_shop_counter`. Dia 6 09h: Luiz atende, Cece folga. Dia 7 09h: Luiz e Rodrigo pescam na praia. Quinta 14h: Elizabeth visita ponto próximo a Patrícia. Júlia toma café às 07:30 para coincidir com os pais. Rodrigo sai da pesca às 08:40 para abrir a loja às 09h.
- Chuva mantém agenda; neve substitui destinos externos por atividades em casa; tempestade mantém os quatro em casa. Lojas de Luiz, Elizabeth e Rodrigo seguem expediente e exigem presença física; na tempestade fecham. Os demais comerciantes mantêm o atendimento provisório anterior.
- Atividades familiares usam marcadores distintos, sem animações especiais nem sincronização rígida de chegada. A visita à Patrícia usa ponto provisório na vila; não depende de rotina futura dela.
- Posição dos marcadores é provisória. Reposicione pelo editor; não altere os IDs. Casas e loja são decoradas com assets locais e novos pisos, não acabamento final.
- Teste runtime: `godot --headless --path . --script res://tests/test_npc_miranda_v232.gd` (não executado neste ambiente). Testar também entrada/saída da loja de pesca e salvar/carregar dentro dela.
