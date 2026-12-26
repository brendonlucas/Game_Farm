# Decoração V1.2.3 — correção de tipagem

Substitui PlaceableManager.gd da V1.2.2. O cálculo das posições dos postes agora usa float e Vector2 explícitos, sem inferir o tipo a partir de uma variável Variant de um array literal. Mantém as sombras e a proteção de remoção.

Extraia na raiz do projeto. Se ainda houver erro, abra a aba Erros do depurador e verifique a primeira mensagem de compilação em PlaceableManager.gd ou suas dependências. A execução no Godot não foi validada neste ambiente.
