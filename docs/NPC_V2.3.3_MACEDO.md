# V2.3.3 — Família Macedo
Base: V2.3.2. Instalar na raiz após o patch anterior. Sem exclusões.

- Casa `macedo_house`, entrada pela vila em `macedo_house_door` (posição provisória).
- Luna e Eduardo têm agendas semanais e variações de clima. Chuva/neve substituem lazer externo por atividades em casa; tempestade mantém ambos em casa.
- Almoço nos dias úteis na ferraria, em pontos separados. Aos domingos visitam o lago em pontos separados.
- Ferraria: Eduardo é titular; Luna pode substituí-lo se estiver fisicamente no ponto de trabalho, durante o expediente do titular.
- Atividades sem sprites próprias usam idle; lembrança de Helena e decoração são provisórias.
- F9: `macedo_house/luna_hobby`, `forest/luna_exploration`, `lake/eduardo_fishing`, `tavern/luna_tavern`, `carpentry/eduardo_visit`.
- Mapas externos alterados: forest e lake. Se editados localmente, preserve terreno e copie apenas os novos marcadores finais do arquivo. Os pontos externos não foram testados na física do Godot.
- Sem migração destrutiva de saves: antigos destinos de vila e ferraria são mantidos.
