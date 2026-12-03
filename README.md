# BRUMAVALE — versão 0.2.0: Expedições

RPG 2D offline original, desenvolvido com Godot 4.7.2. Esta expansão preserva a interface, a criação de personagem, a arte, a Vila do Vale, a Mina do Breu e a primeira missão originais. O protótipo HTML original encontra-se em `original/Brumavale.html` (arquivo histórico; as novidades estão no projeto Godot).

## Novidades

- **5 mapas**: Vila do Vale, Mina do Breu, Bosque da Névoa (níveis 4–8), Ruínas de Valdren (8–13) e Cripta do Eclipse (13–20). Saída para o bosque ao sul da vila. As setas douradas marcam as saídas e o Diário lista as rotas.
- **3 novas expedições**: cada região possui um guia, uma caçada, um chefe com troféu e uma recompensa de XP e moedas. São missões adicionais à campanha original.
- **9 novas espécies/variantes de monstros**, incluindo três chefes. Utilizam variações cromáticas dos sprites originais. Os chefes das expedições reaparecem e permitem continuar a caçada.
- **17 novos equipamentos** (quatro patamares de espadas, arcos, cajados e escudos, mais escudo de madeira). Incomum, raro, épico, lendário. Monstros comuns têm 17% de chance de dropar equipamento; chefes sempre dropam uma peça. O chefe da cripta tem 25% de chance de gerar o patamar lendário.
- **Maestrias**: a cada nível, 3 pontos de talento. Treine Espadas, Arcos, Cajados ou Escudos a qualquer momento. Cada ponto de arma dá +2 de ataque com aquela arma; escudo dá +1 defesa quando usado com uma espada. Requisitos de nível e maestria variam conforme o equipamento. As armas não são presas à classe escolhida no início.
- **Técnicas**: nível 10 + 5 de maestria na trilha + 2 pontos desbloqueiam Golpe devastador, Saraivada, Rajada de energia ou Baluarte. Habilidades podem evoluir até graduação 10, com custo crescente (3, 4, 5... pontos) e bônus de dano. Selecione a técnica no menu Talentos; o botão Habilidade / tecla Q executa a técnica escolhida.
- **Saves**: importação de saves do Godot v0.1.0 / formato 1 preservada; 3 pontos concedidos retroativamente a cada nível conquistado. Exporte um backup antes de instalar qualquer APK novo. O progresso reside no aparelho, não no GitHub.

## Abrir no PC

1. Instale / abra o Godot **4.7.2** padrão.
2. Importe o arquivo `project.godot` e pressione **F5**.
3. Converse com Anciã Amara para iniciar a história. Explore as áreas novas quando tiver força suficiente.

### Controles
- WASD ou setas: movimento; Espaço: ataque; Q: habilidade; E: interagir; B: mochila; J: diário; K: talentos; Esc: menu; 1: poção de vida e 2: poção de mana.
- Celular: toque no terreno, NPC, inimigo ou loot; use os controles e abas na tela.

## Atualizações gratuitas via GitHub

O código inclui o lançador `boot/launcher.gd` e o workflow `.github/workflows/build.yml`. Eles esperam o repositório **wesleyrpntrabalho-hub/Brumavale**. A URL precisa corresponder ao repositório criado.

**Primeira instalação:** exporte o APK do projeto atualizado com Godot, usando a configuração Android. O novo APK traz a permissão de internet e o lançador. Se tiver a chave original, use-a para instalar por cima da versão anterior; se a assinatura for diferente, o Android não permitirá sobrescrever o app. Exporte o save antes de qualquer troca/reinstalação. Nunca envie uma chave de assinatura para um repositório público.

**Atualizações de conteúdo:** a cada push de código na branch main, o GitHub Actions executará testes, exportará um pacote Godot PCK e um manifesto JSON e criará uma Release versionada. Ao iniciar, o lançador consulta a última Release, baixa apenas uma versão superior à instalada em cache, confere o tamanho e SHA-256 e monta o pacote antes de carregar os scripts e cenas do jogo. Funciona offline com o conteúdo do APK ou com o último pacote verificado. É possível ignorar a consulta com o botão Jogar offline. A URL de download é construída a partir do repositório fixo (não é recebida livremente do manifesto).

O PCK completo é destinado a mudanças de conteúdo e lógica de jogo compatíveis com **Godot 4.7.2**. Mudanças do motor, AndroidManifest, permissões ou código nativo exigem novo APK e confirmação de instalação do Android. O arquivo APK original não tinha atualizador ou permissão de internet; não pode se atualizar sozinho sem essa primeira instalação.

As Releases precisam ser acessíveis ao aparelho sem autenticação. Um repositório público permite isso e usa execução padrão gratuita do GitHub Actions; para manter o código privado, seria necessário um destino público separado para os pacotes. Não inclua credenciais no aplicativo. Proteja sua conta e os acessos de escrita ao repositório, pois conteúdo de jogo distribuído por Releases é executável.

### Assinatura do instalador

O workflow suporta os secrets `BRUMAVALE_KEYSTORE_BASE64`, `BRUMAVALE_KEY_ALIAS` e `BRUMAVALE_KEY_PASSWORD` (opcionais) para usar uma chave persistente de lançamento. Sem eles, a compilação usa uma chave debug nova: o APK serve como primeira instalação, mas não como atualização sobre um APK assinado com outra chave. Prefira usar a chave original do PC para o primeiro APK atualizado. Se exportar localmente, selecione Projeto → Exportar → Android.

### Testes

```sh
godot --headless --editor --import --quit
godot --headless --script tests/test_game.gd
```

Verificam formato de manifesto, caminhos e spawns dos 5 mapas, progressão, desbloqueio de técnicas, restrições de equipamentos, loot do chefe, entrega de missão e carregamento de save antigo e novo. A compilação Android exige SDK, Java 17, modelos de exportação e apksigner; não foi executada no aparelho neste ambiente.

## Estrutura

- `game/content.gd`: mapas, inimigos, equipamentos, maestrias, missões.
- `game/model.gd`: regras, combate, progressão, loot, saves.
- `game/world_view.gd`: renderização e quadrículas.
- `game/game_ui.gd`: interface e aba Talentos.
- `boot/launcher.gd`: verificação de conteúdo, cache, fallback.
- `.github/workflows/build.yml`: testes, build e lançamento.
