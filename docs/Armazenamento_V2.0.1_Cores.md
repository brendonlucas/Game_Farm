# Armazenamento V2.0.1 — Correção de carregamento das cores
Instalar sobre V2.0 na raiz do projeto, onde está project.godot. Manter as pastas.
- Os dois atlas de 288×256 contêm os mesmos 144 quadros de 32×32 aprovados na V2.0. Cada linha é uma cor; cada coluna é um quadro.
- Preloads explícitos substituem a descoberta dinâmica dos arquivos individuais, evitando fallback silencioso para a cor original e garantindo referências na exportação.
- Prévia, seletor e mapa compartilham o carregador de texturas. O seletor marca a cor salva.
- Nenhum formato de save alterado. Animação, layout, nome e conteúdo preservados.
- Os 144 recortes foram comparados byte a byte aos PNGs da V2.0 e a distinção entre as oito cores e a base fixa foram verificadas com Python.
- Teste Godot atualizado, ainda não executado neste ambiente. Se o editor estiver aberto, deixe importar os dois PNGs novos antes de iniciar o jogo.
