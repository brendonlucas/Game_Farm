# V2.4.3 — Afinidades sociais e contador de FPS
Base: V2.4.1/2 aplicada sobre V2.3.7. Extrair na raiz. Nenhuma exclusão.

## Afinidades
78 pares entre 13 NPCs. Categorias estáticas, simétricas e separadas da amizade com o jogador. Vínculos familiares e o casal Matheus/Liza, amizades próximas, amizades e relações profissionais registradas são usados; os demais são conhecidos (neutros). Cece/Luiz é classificado como profissional pelo vínculo de trabalho existente. Vínculos privados não alteram o comportamento público nem aparecem no F9. Nenhum novo romance ou desavença é criado. As categorias são uma tradução mecânica dos vínculos, não mudanças narrativas.

| Categoria | Chance por verificação elegível | Chance de conversa casual | Intervalo da dupla |
|---|---:|---:|---:|
| Família/casal | 38% | 75% | 50 s |
| Amizade próxima | 34% | 70% | 55 s |
| Amizade | 27% | 55% | 65 s |
| Profissional | 16% | 35% | 80 s |
| Conhecido | 9% | 20% | 100 s |

Valores provisórios de balanceamento; não são chance por encontro inteiro. Mantém 0,65 s de verificação, 25 s por NPC, distância, regras de disponibilidade, pausa e retomada, e diálogos genéricos da V2.4.1/2. F9 > NPCs > Integração, agenda e relacionamentos mostra as afinidades públicas do NPC selecionado.

## FPS
Configurações > Interface > Exibir contador de FPS > Aplicar > Manter. Desligado por padrão. Salvo em user://settings.cfg, sem mudar Engine.max_fps. Indicador no canto inferior esquerdo, acima da barra de XP, também em menus e durante pausas. Atualização de 0,5 s; verde >=60, amarelo >=30, vermelho <30. Timer parado quando desligado. Cancelar/reverter e restaurar padrões usam o fluxo de configurações já existente.

## Testes
- `godot --headless --path . --script res://tests/test_npc_affinity_fps_v243.gd`
- Reexecutar `test_npc_social_v241.gd`.
- Ativar FPS, aplicar e manter; trocar de mapa, pausar, reiniciar; desligar, confirmar, reiniciar; testar reverter e restaurar padrão.
- Comparar encontros entre Cece/Júlia e Cece/Astrid na praça; não esperar conversa em todo encontro. Checar rotas, balcões e interação com jogador.
- Sem alteração em mapas, rotinas ou formato de save. Testes Godot pendentes neste ambiente.
