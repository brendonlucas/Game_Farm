# NPCs V1.7 — Personalidades

Requer NPCs V1.1–V1.6. Extrair na raiz do projeto. Não altera autoloads, saves, mapas, tilesets, agendas, navegação, comércio, preços ou imagens. Se personalizou DeveloperMenu.gd ou o cadastro de NPCs, mescle as diferenças antes de substituir.

## Perfis e comportamento
Cada personagem pode ter um `personality_profile` em `NPCDatabase.gd`. O perfil é estático, não faz parte do save. `traits` define sociability (sociabilidade) e patience (paciência), em 0–100. `topics` mapeia o ID do assunto à afinidade inteira de -2 (detesta) a +2 (adora) e às falas escritas especificamente para o personagem. `replies` contém reações contextuais `busy`, `reserved`, `brief`, `close`. Personagens sem perfil continuam com a conversa normal.

- Assuntos disponíveis: fazenda, natureza, comércio, fofocas, vida pessoal. NPCs podem oferecer um subconjunto dos assuntos.
- A afinidade negativa sempre conserva a resposta negativa escrita para o tema. Para assuntos não negativos, trabalhar e estar pouco paciente (<60), ou já ter conversado hoje, produz uma resposta de ocupado (exceto o tema comércio). Abaixo de 60 de sociabilidade, vida pessoal com menos de 250 de amizade resulta em uma resposta reservada. Com paciência abaixo de 60, repetir uma conversa no mesmo dia produz uma resposta breve. Vida pessoal com 250+ de amizade e sem as condições anteriores pode revelar uma fala de maior proximidade. Esses limites são provisórios para teste; o sistema de amizade V1.8 vai definir o balanceamento definitivo.
- V1.7 não altera a amizade, não concede pontos e não implementa presentes. Não muda a agenda ou velocidade de caminhada. A reação de personalidade é um comportamento social, não um novo sistema de humor persistente.
- `NPCPersonality.select_topic` retorna assunto, afinidade, reação e falas; `NPCDialogueDatabase.select_topic` resolve pelo ID do NPC. O painel preserva a conversa normal como padrão e usa os mesmos mecanismos de pausa e conclusão da V1.5. O ID `personality_topic_<assunto>` pode ficar no último diálogo do save sem alteração de esquema. Cancelar não grava conversa.

## Testar no Godot
Abra `scenes/tests/npc_dialogue_demo.tscn` com F6. WASD para aproximar-se, F para conversar. Termine a primeira apresentação. Converse novamente e pressione Q ou clique no botão Assunto para percorrer os cinco temas ou voltar à conversa normal. Escolha o assunto antes de pressionar Espaço/Enter para avançar. Depois de começar a avançar, a seleção fica bloqueada até terminar/fechar. Esc cancela. B alterna amizade de teste (0/300); R restaura os dois NPCs. C/I/T continuam alterando clima, estação e horário para a conversa normal. Compare a reação à natureza, ao comércio, a fofocas e à vida pessoal; reinicie o estado com R e reapresente-se para comparar sem repetição no mesmo dia. A repetição influencia a resposta da moradora, não a do comerciante fora do trabalho. O F9 mostra os traços e afinidades apenas para depuração.

## Testes automatizados
`godot --headless --path . --script res://tests/test_npc_personality_v1_7.gd`

Também recomenda-se executar `res://tests/test_npc_dialogue_v1_5.gd` e `res://tests/test_npc_shop_v1_6.gd` para regressão. O Godot não estava disponível no ambiente de criação; a execução desses testes ainda está pendente.
