# V2.0.2 — Escala e colisão dos baús
Aplicar sobre V2.0.1 na raiz do projeto.
- Ambos os baús: arte 32×32 original, visual lógico 16×16 (32×32 no mapa com Ground em escala 2). Redução de 50% no tamanho linear.
- Colisão física de 28×16 unidades no mapa atual, com margem inferior de 2. Reserva continua 1 tile; validação de posicionamento continua conservadora na célula inteira.
- Preview, contorno, nome e sprites animados acompanham a escala. Âncora e Y-sort existentes preservados.
- Nenhuma alteração em saves, atlas, itens, capacidade ou outras estações.
- Teste de geometria incluído; execução em Godot pendente.
