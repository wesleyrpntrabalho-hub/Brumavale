# Brumavale

RPG 2D offline para Godot 4.7.2. A aventura começa na Vila do Vale e leva à Mina do Breu, onde vive o Guardião da Bruma.

## Abrir em outro computador

1. Extraia toda a pasta `brumavale`.
2. Abra o Godot 4.7.2 padrão e, no gerenciador de projetos, selecione **Importar**. Escolha o arquivo `project.godot` dentro da pasta extraída.
3. Abra o projeto e pressione **F5** para jogar. Na vila, fale com a Anciã Amara, marcada com `!`.

O jogo funciona offline depois que o projeto está aberto. O progresso automático fica no dispositivo. Para levar sua aventura junto, use **Exportar progresso** no menu do jogo e **Importar progresso** na tela inicial da outra cópia. Também é possível importar um save exportado pelo protótipo HTML.

## Controles

- Clique ou toque para andar, conversar, selecionar um inimigo ou recolher loot. Use os botões inferiores para mover, interagir, atacar e usar a habilidade da classe.
- No teclado, use **WASD** ou as **setas** para andar, **Espaço** para atacar, **Q** para a habilidade e **E** para interagir.
- Abra a mochila com **B**, o diário com **J** e o menu com **Esc**. Use **1** para poção de vida e **2** para poção de mana.

## Editar e exportar

- Abra as cenas da vila e da mina em `assets/world` para editar suas quadrículas no Godot.
- Edite classes, itens, coordenadas de personagens e inimigos em `game/content.gd`. As regras de combate e progressão ficam em `game/model.gd`.
- Para gerar outro APK, configure o SDK do Android, o Java e os modelos de exportação da sua versão do Godot. Depois selecione a configuração **Android** já incluída em **Projeto → Exportar**. [Exportação para Android](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html)
