# FazendaRPG — Estações V1.0

Base: Armazenamento V2.0.2. Instale na raiz do projeto (project.godot), mantendo as pastas.

12 sprites de mundo e 12 ícones 32×32 RGBA com alfa binário. As novas artes foram extraídas da folha gerada, recortadas e convertidas para pixel art nativa. Os modelos de bancada e carpintaria usam 48×48 para evitar distorcer a silhueta. Sprites de mundo e ícones ficam em pastas separadas.

## Geometria (unidades locais do mapa; 1 tile = 16)

| ID | Visual | Colisão física | Reserva de células |
|---|---|---|---|
| bancada_trabalho | 32×32 | 28×10 | 2×1 |
| ferreiro_1 | 24×24 | 20×9 | 2×1 |
| ferreiro_2 | 32×32 | 28×12 | 2×2 |
| fornalha_1 | 16×24 | 14×8 | 1×1 |
| fornalha_2 | 32×32 | 28×10 | 2×1 |
| carpintaria | 32×32 | 28×10 | 2×1 |
| estacao_culinaria | 32×32 | 28×10 | 2×1 |
| composteira | 16×16 | 14×8 | 1×1 |
| maquina_maionese | 16×16 | 13×8 | 1×1 |
| maquina_queijo | 16×16 | 13×8 | 1×1 |
| maquina_geleia | 16×16 | 14×8 | 1×1 |
| gerador_sementes | 16×16 | 12×8 | 1×1 |

As sete estações conservam a reserva de células e coordenadas dos saves. As cinco novas máquinas são posicionáveis e recolhíveis, ocupam 1×1 tile e não processam produtos ainda. O sistema existente de produção, receitas, baús, personalização e salvamento não foi alterado. A fornalha usa arte apagada nesta etapa; estados animados entram na etapa 2. O Y-Sort e a prévia usam a mesma âncora e dimensão visual existentes.

Testes incluídos para colisões e recursos, não executados no Godot neste ambiente. Faça backup antes de instalar.
