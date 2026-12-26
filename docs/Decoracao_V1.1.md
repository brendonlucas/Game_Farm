# Decoração V1.1 — integração

Instalar sobre Estações V1.1.3. Extrair na raiz do projeto (onde está project.godot). Não substitui StationVisual.gd nem as animações das fornalhas.

- Tocha e luminária: luz local PointLight2D acompanhando iluminação ambiente; tocha com seis quadros; colisões pequenas, sombras na base.
- Camas: clique direito ou F próximo. Reutilizam SleepSystem, confirmação, virada do dia, restauração e autosave. As camas posicionadas não substituem automaticamente a cama de desmaio. Busca posição livre para despertar; sem posição livre mantém posição anterior.
- Cercas: N=1, E=2, S=4, W=8; 16 variantes por material; união entre madeira e reforçada. Colisão de poste e braços. O portão acompanha o eixo dominante dos vizinhos (empate horizontal); clique direito abre/fecha, estado salvo. Transição visual imediata nesta versão; animação intermediária fica para polimento. Shift+clique direito recolhe.
- Ícones de inventário: 32x32 transparentes. As imagens do mapa e atlas ficam em paths específicos. Caminhos e pisos não foram alterados.
- Saves anteriores continuam com as mesmas células reservadas para camas e cercas. Portão antigo sem estado começa fechado. Luminária passa a ser posicionável.

Testes manuais sugeridos: colocar e remover cercas em retas, cantos, T, cruzamentos; portões nos dois eixos; salvar com portão aberto; clicar na cama e cancelar, dormir e acordar; testar luz ao anoitecer; verificar baús e fornalhas. Teste automatizado incluído para a geometria (não executado sem a engine).
