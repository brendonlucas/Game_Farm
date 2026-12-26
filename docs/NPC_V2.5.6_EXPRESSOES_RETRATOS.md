# V2.5.6 — Expressões e acabamento

Base: V2.5.5. Instalar na raiz, substituindo somente os arquivos presentes neste ZIP.

- Lista e ficha de relacionamentos: retratos com margem proporcional de 17% em cada lado, área interna com recorte e proporção preservada. A arte original da moldura possui centro opaco, por isso permanece abaixo do retrato, com este limitado à abertura. Não modifica a arte ou os retratos do usuário.
- Diálogos: duas camadas internas recortadas, transição de 0,16 s quando a textura muda, sem reiniciar para a mesma expressão. Avanço rápido cancela a transição anterior; fechar cancela e limpa as camadas. Menu usa expressão neutra; fallback para sério/padrão, sprite idle ou texto "Sem retrato".
- Pequeno ajuste de espaçamento da coluna do retrato e texto; contador de falas mais claro.
- Nenhuma alteração no conteúdo das falas, agendas, regras de amizade, salvamento ou mapas.

## Validação

As auditorias Python V2.3.7, V2.4.4, V2.4.5, V2.5.4 e V2.5.5 passaram. O teste GDScript `tests/test_npc_portraits_v256.gd` foi incluído, mas não executado por ausência de Godot neste ambiente. Os retratos individuais não constam na base enviada; não foi possível validar sua aparência real.

Testar no jogo:
1. Abrir a lista de relacionamentos e a ficha de vários NPCs, conferir se as bordas ficam livres.
2. Abrir conversas com mais de uma expressão, avançar e fechar rapidamente.
3. Testar menu clássico e flutuante, retrato inexistente e janelas em resoluções diferentes.
