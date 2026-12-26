# Decoração V1.2.1 — Orientação da luminária

- Selecione a luminária na hotbar e pressione R para alternar entre direita e esquerda. A prévia acompanha a escolha; clique esquerdo posiciona.
- Clique direito em uma luminária instalada ao alcance para inverter seu lado. Shift + clique direito continua recolhendo o objeto.
- A posição da base, a colisão, a sombra e a célula reservada são mantidas ao girar. A luz acompanha a lanterna.
- O campo booleano flip_h é registrado no estado individual, com o lado direito como padrão para saves anteriores.
- Usa a sprite original espelhada, sem alterar os PNGs nem a intensidade da iluminação.
- Pisos, caminhos, cercas, portões e camas mantêm o comportamento anterior.

Teste manual: posicionar para ambos os lados, girar já colocada, circular pelo poste, verificar luz à noite, salvar e recarregar, recolher com Shift + clique direito. O teste de geometria incluído não foi executado no Godot neste ambiente.
