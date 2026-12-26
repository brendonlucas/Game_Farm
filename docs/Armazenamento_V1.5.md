# Armazenamento V1.5 — Personalização e relógio

Base: V1.4.1 (inclui Ctrl + clique e grade de equipamentos 3 × 5, 3 linhas visíveis). Instalar mantendo as pastas do ZIP.

- Clique no título do baú para editar; Enter ou clique fora confirma; Esc cancela a edição. Máximo 40 caracteres; título vazio restaura o nome do tipo.
- Seletor discreto na lateral direita do cabeçalho, com oito cores. O sprite de mundo troca a paleta de madeira, conservando contorno, transparência e ferragens. A cor original usa a textura existente. O resultado é armazenado em cache por tipo e cor no mapa.
- Nome e cor são validados e gravados no estado já existente do objeto, usando o mesmo snapshot de salvamento do mundo (save manual/autosave). Sem migração do formato e sem alterações nos slots.
- O HUD do relógio pulsa a opacidade apenas dos números, em um ciclo de 1,1 s, enquanto o TimeSystem está parado (inventário comum, pausa geral, congelamento de debug). O relógio permanece estável durante o uso de baús e bancadas, salvo se outra pausa estiver ativa. Ao voltar a correr, opacidade 100%.
- Nome e contorno no hover, animações de abertura/fechamento: reservados à V1.7 conforme planejamento. Integração com crafting adiada.

## Verificação no Godot
1. Renomear dois baús; testar Enter, clique fora, Esc, nome vazio, acentos e letra I.
2. Selecionar todas as cores; verificar os dois tipos e restaurar original.
3. Salvar e carregar o mundo; confirmar nome, cor e conteúdo independentes.
4. Abrir inventário normal, pausar pelo menu e congelar o relógio pelo debug; verificar pulsação apenas dos números. Fechar/retomar; verificar opacidade estável.
5. Abrir baú e bancada física; verificar relógio continua avançando sem pulsar.
6. Conferir Ctrl + clique, botões de gerenciamento e rolagem dos equipamentos.
7. Teste de núcleo incluído: `godot --headless --path . --script res://tests/test_storage_customization.gd`.

Revisão estática somente; engine indisponível no ambiente.
