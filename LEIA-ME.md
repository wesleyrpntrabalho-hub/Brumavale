# BRUMAVALE — 1.68.2: Combate vivo

RPG 2D original em Godot 4.7.2, com campanha offline e grupo cooperativo direto opcional. A Vila do Vale, a Mina do Breu, os personagens e controles originais foram preservados.

## 1.68.2 — Vigília organizada

- Vigília de Aurora: remova as torres repetidas do interior, use muralhas contínuas nas divisões de distrito e preserve oito pontos de vigia, incluindo a área da Torre dos Sinais. Caminhos, edifícios, NPCs, passagens e missões mantêm as coordenadas.

## 1.68.1 — Combate vivo

- Correção do HUD: botão de esquiva removido, 13 controles anteriores preservados. Nenhum botão novo. Esquiva ativa pelo teclado e movimentação por toque no cenário.

- Esquiva por Espaço, com direção manual pelo teclado e escolha automática de uma rota livre dos avisos; até três passos, vigor e recarga. Não atravessa paredes, criaturas ou saídas.
- Escapar de uma área ameaçada com esquiva abre uma janela de 2,5 segundos após o impacto evitado: próximo ataque básico contra a criatura recebe +15%. Aberturas são temporárias, não persistem nos saves.
- Movimentos procedurais específicos para espada, adaga, lança, machado, espada grande, arco, besta e cajado; reutilizam as poses raciais desenhadas na versão anterior. Rastro de esquiva, contorno âmbar e indicador de progresso dos ataques.
- Oito novos padrões de criaturas comuns; três famílias de chefes adicionais e ritmo de preparação por golpe. Minions, XP, HP, inventário e visual do mundo preservados.
- Esquiva também funciona para visitantes cooperativos, incluindo recarga e vigor controlados pelo anfitrião. O combate contra ameaças marcadas segue o alvo do anfitrião. Não há botão de bloqueio. Saves v14 preservados.

## 1.67.0 — Identidade e Clareza

- 24 novos modelos jogáveis (duas vestes/silhuetas para cada uma das doze raças), 144 poses originais, com frente, perfil, costas e caminhada. Espelhamento de perfil para a esquerda.
- Criador com rotação, oito opções de penteado/crista, oito detalhes, três acabamentos, três portes, variantes raciais e escolha livre de cores para cabelo, olhos, roupa e ornamentos. Aparência também pode ser alterada em cidades seguras.
- Armadura, capacete, grevas e botas deixam de se sobrepor ao personagem em todos os modos de arte. Seus bônus e inventário não mudam; armas e escudos continuam na mão.
- Piso, adereços e fachadas menos contrastados; muralhas contínuas usam materiais conectados, sem repetição de sprites de torre. Objetos que cobrem seres vivos próximos tornam-se translúcidos.
- Identificação discreta por formas e cores: jogador dourado, aliados verdes, NPCs azuis, inimigos vermelhos e neutros cinza. Nomes e avisos de habitantes aparecem seletivamente.
- Moradores continuam existindo e com seus mesmos IDs, mas preferem posições mais espaçadas nas cidades; missões, comerciantes, mapas, colisões e minions preservados.

## 1.66.0 — Animação e Forja

- As 90 espécies de criaturas recebem seis poses desenhadas por espécie (repouso, dois passos, ataque, reação e queda), totalizando 540 quadros.
- Os 36 modelos de NPC recebem seis poses desenhadas cada (frente parada/andando, perfil parado/andando, costas e atividade), totalizando 216 quadros. Cores e aparências individuais preservadas.
- Nove famílias de magia recebem quatro estágios desenhados, mais variações de círculos, runas, motivos geométricos, tamanho e partículas pelo ID da habilidade (artes compartilhadas, não 108 folhas exclusivas).
- As 194 peças não-relíquias recebem versões detalhadas para inventário e equipamento, derivadas de 36 modelos originais e diferenciadas por materiais, proporções e marcas; as armaduras direcionais personalizáveis e as relíquias especiais continuam preservados.
- Apenas apresentação: nenhuma mudança em HP, dano, XP, minions, mapa, loot, saves v14 ou protocolo.

## 1.65.0 — Renascimento Visual

- As 48 regiões usam o modo de arte detalhada: 36 materiais regionais adicionais, 60 objetos/estruturas novos (incluindo neve, deserto, pântano, floresta, lava, litoral, fortalezas, criptas, observatórios e forjas). As novas fachadas seguem as quadrículas originais, não substituem a geometria.
- As 90 espécies de inimigos têm representação detalhada: 84 sprites novos, mais as seis espécies já redesenhadas da Mina. O sistema de movimento, impacto, escala por espécie e queda continua animando os sprites. NPCs têm 36 modelos de raça/ofício e cores locais individuais. Viajantes mantêm a personalização, armaduras e 12 poses direcionais.
- Nove artes de magia: fogo, gelo, raio, necromancia, possessão, luz/cura, veneno, sombra e terra. Efeitos com círculos animados, partículas, trilhas e luz transitória; no Android, brilho visual de baixo custo sem adicionar luzes dinâmicas ao perfil seguro.
- Arte moderna/econômica e clássica continuam selecionáveis. Colisões, mapas, missões, recompensas, dano, XP, minions, saves v14 e protocolo online 163 não mudaram.
- Os conceitos aprovados orientam os atlas de produção; o enquadramento e a escala reais do jogo variam conforme a câmera e os mapas existentes.

## 1.64.0 — Minions e início acessível

- Nova categoria **Minion**, abaixo do peão: criaturas selecionadas próximas às entradas da Vila do Vale e das cidades raciais têm 100 ou 150 PV; minions de rotas mais profundas têm 180–240 PV. Aparência menor e identificação própria. Cidades permanecem seguras.
- 40% do dano de base regional com teto de 4–7 de dano bruto, alcance curto, menor detecção, ataques simples e mais lentos, sem táticas especiais nem alertas de bando. Recompensas comuns de 35% do XP original da espécie com teto proporcional à vida (6–24 XP antes de bônus) e ouro reduzido; contam para missões, bestiário e loot automático. Peões, generais e chefes permanecem com a dificuldade de antes.
- Removido Bloq. da barra inferior; defesa de armaduras e escudos, magias defensivas e tecla G no teclado preservadas.
- Saves v14 anteriores migram os mesmos IDs e preservam a proporção de vida, inimigos derrotados, inventário e progresso. Multiplayer 163 permanece compatível.

## 1.63.0 — Multiplayer cooperativo pela internet

- Salas privadas de até quatro jogadores, código de convite de dez caracteres e relay WSS; Windows e Android usam o mesmo protocolo 163. Não precisa de encaminhamento de portas: o relay público está hospedado no Render.
- O anfitrião calcula colisões, movimentos, alcance, combate, inimigos e loot. Visitantes sincronizam o mapa, criaturas e equipe, mantêm sua aparência, podem atacar, usar magias raciais, cura universal, poções e tocha. A campanha, recompensas e progressão pertencem ao anfitrião; as fichas visitantes são temporárias. Sem PvP, MMO, conta ou mundo persistente.
- Encerre a sala ou desconecte para retornar ao progresso solo preservado. Salas são fechadas se o anfitrião sair; o mesmo código permite reentrada enquanto estiver ativo.
- Menu → Grupo online → Criar sala online / Entrar por código. O endereço público é consultado no diretório `docs/online-server.json`; configurado para o Render Free. Se necessário, informe manualmente `wss://brumavale-relay.onrender.com/ws`. A primeira conexão após inatividade pode demorar até 80 segundos; aguarde o servidor despertar. Wi-Fi/IP direto e UDP 24520 continuam disponíveis.
- Servidor independente em `server/`, sem banco, contas ou armazenamento de saves. Limite de convidados, versões, taxa, mensagem e memória; snapshots completos e deltas compactados. Instância Render Free ativa, com Blueprint e Dockerfile para hospedagens alternativas; a detecção de desconexão pode levar alguns segundos.
- Arte 1.62, HUD, mapas, loot automático e saves v14 preservados.

## 1.61.0–1.62.0 — Nova direção de arte

- **1.61 — Motor de apresentação:** desenho de objetos separado das quadrículas de colisão, ordenação por profundidade, sombras de contato, vegetação com transparência quando cobre o viajante, câmera suave com três distâncias. Doze poses direcionais do personagem e quatro famílias de vestimentas com quatro vistas cada; armaduras vestidas no corpo em vez de ícones sobrepostos. Mantém a personalização e as características raciais.
- **1.62 — Vila do Vale e Mina do Breu:** arte original em pixel art detalhada, 16 materiais de terreno, 16 objetos de cenário, 16 construções inteiras na Vila sobre seus blocos originais, seis espécies da Mina com quatro poses cada. Materiais contínuos entre blocos; telhados, poço, mercado, rochas, cristais e estruturas da mina.
- **Menu → Configurações:** arte detalhada (padrão), econômica ou clássica, além de três distâncias de câmera. Android usa texturas de até 384 × 384 por bloco e mantém os limites de luzes, sombras e cache. A arte clássica é a alternativa para aparelhos menos potentes.
- Os terrenos das demais regiões continuam com sua arte anterior; a apresentação dos humanoides é global. Não altera combate, rotas, NPCs, missões, loot automático, HUD, saves v14 ou multiplayer. As imagens comparativas da versão são capturadas pelo jogo real com os mesmos locais, horários e câmera.

## 1.56.0–1.60.0 — Identidade visual e jogabilidade

- **1.56 — Equipamentos:** 194 novos ícones individuais em pixel art, além dos nove artefatos existentes: 203 equipamentos com desenhos próprios. Armas, armaduras, escudos, elmos e botas aparecem no personagem quando equipados. Cards apresentam arte, alcance, ritmo e efeitos.
- **1.57 — Combate:** 120 armas com perfis de empunhadura; armas lendárias e míticas possuem assinaturas com 15 mecânicas (ricochete, gelo, queimadura, guarda, drenagem etc.). As nove armas lendárias regionais têm assinaturas distintas. Recarga compartilhada impede burlar os poderes trocando armas. Alcance especial, velocidade e potência têm contrapartidas. Cura universal e maestrias preservadas.
- **1.58 — Cenários:** microtexturas regionais de terreno, vegetação animada, tonalidades de água, atmosfera e efeitos elementais. Iluminação e tocha da Mina do Breu preservadas.
- **1.59 — Criaturas:** 33 espécies redesenhadas e 15 chefes com detalhes próprios (192 poses atualizadas). Animais voam, rastejam, saltam e investem com proporções distintas; 23 espécies têm golpes especiais sinalizados, 11 patrulham seus arredores e 15 perfis de chefes variam por fase. Defesa pelo posicionamento, sem botão de esquiva.
- **1.60 — Imersão e desempenho:** efeitos sonoros elementais e regionais; no PC, trilhas de exploração e combate por região. No Android, modo conservador mantém um único fluxo de música e inclui sinais sonoros regionais e variação de música. Animação de vegetação, neblina e áudio têm limites para reduzir pressão de memória. Controles existentes, loot automático, mapas, missões, Atlas e saves v14 preservados.

## 1.55.0 — Vida nas cidades

- Moradores com destinos de trabalho, descanso, ronda e encontros associados a marcos reais; deslocamento em quadrículas com busca local limitada, reservando vias, saídas e NPCs essenciais.
- Conversas em pares, frente a frente, sobre clima, suprimentos, reputação e notícias da cidade. Moradores procuram abrigo diante de perigo e guardas entram em alerta. Simulação ativa apenas na região visitada.
- Horários de comércio por ofício; o balcão permanece identificável quando fechado, e estalagens e atendimento médico funcionam 24h. Sessões de compra iniciadas podem terminar.
- Até três ofertas pessoais por cidade a cada dia simulado: entregar materiais, conferir um marco ou conversar com outro morador. Um pedido ativo por personagem, uma recompensa por cidade/dia, prazo de dois dias seguintes, confiança e modesta recompensa. Diário e Atlas rastreiam o objetivo real; escolhas ficam no save v14.
- Nenhum novo botão no HUD, nenhuma mudança no combate, nos mapas ou em missões existentes. IA de moradores distribuída em pequenos lotes e avisos visuais limitados no Android.

## 1.54.0 — Animação e combate visual

- Passadas articuladas, transições suaves entre quadrículas, respiração, balanço de roupas, postura de ataque e recuo dos personagens e moradores.
- Armas acompanham os gestos de ataque, disparo e conjuração; cura universal com animação própria e partículas leves.
- Criaturas antecipam ataques com o corpo, investem, recuam ao disparar, reagem ao dano e desvanecem ao serem derrotadas. Criaturas de perfil acompanham a direção horizontal; avisos e quadrículas de dano permanecem fixos.
- Trilhas de projéteis, faíscas, poeira, impactos elementais e cura animados, com partículas e quedas limitadas no Android. Nenhuma textura nova em memória, nenhum nó ou luz adicional.
- Combate, colisões, economia, missões, controles, loot automático e salvamentos v14 preservados. Animações são apenas apresentação e não mudam ataques, recargas ou dano.

## 1.53.0 — Evolução gráfica

- 36 poses de personagens redesenhadas em pixel art: silhuetas, armaduras, tecidos, botas e cabelo, preservando as máscaras de personalização das 12 raças.
- 57 espécies de criaturas redesenhadas (228 poses), com anatomias distintas, escamas, ossos, placas minerais, madeira e armaduras. As outras 33 mantêm seus sprites anteriores.
- 150 peças de cenário renovadas com folhagem, raízes, pedra, cristais, madeira, recipientes, iluminação e objetos de interiores. Mapas de relevo regenerados.
- Telhados, fachadas e portas com materiais regionais: telhas, madeira, alvenaria, janelas, ferragens e detalhes climáticos. Roupas dos moradores com dobras, costuras, punhos e aventais.
- Mesmas dimensões dos atlas, âncoras, colisões, controles, sistema de combate e salvamentos v14. O perfil móvel de 16 pixels por quadrícula e as proteções de memória da 1.52.0 permanecem ativos.

## 1.52.0 — Estabilidade Android

- Terreno móvel composto em faixas de quatro quadrículas: mesmos pixels da 1.51.0, menor imagem temporária. Cache de região anterior e grades inativas descartados antes de novas alocações; avisos de memória liberam caches reproduzíveis, sem remover terreno visível.
- Atlas e diário fechados liberam controles; histórico de animação de atores temporários é limpo periodicamente.
- Ao colocar o aplicativo em segundo plano, pausa da simulação e do áudio, um único salvamento e retomada sem compensar tempo ausente. Diagnóstico distingue saída normal de interrupção.
- Salvamento em arquivo de estágio independente, recuperação de temporário completo e preservação da última cópia válida quando o arquivo principal estiver corrompido. Sem mudança no formato v14.
- Diagnóstico local com picos de memória e tempo de quadro, duração/tamanho de salvamento, avisos de memória e pausas. Nada é enviado automaticamente. Testes ampliados com duas voltas por regiões, pausa/retomada e recuperação de saves.
- Controles, combate, raças, cura, loot automático e gráficos da versão anterior preservados.

## 1.51.0 — Controles, cura e mundo vivo

- HUD: saíram os botões Interagir, Esquiva e Carga. Toque nos NPCs, recursos, passagens ou criaturas; toque em quadrículas livres para andar e escapar dos ataques anunciados sem perder o alvo.
- Cura universal no nível 1, em todas as 12 raças, com atalho fixo Cura ou tecla 8: 10 mana, 6 segundos de recarga, aproximadamente 12% dos PV inicialmente. Arcanismo e maestria de cajado equipado fortalecem cura e magias elementais. Maestrias dos saves existentes são utilizadas.
- Mapa-múndi direto na barra superior, com posição, origem, destino e rota da missão selecionada ou em andamento. Talentos e maestrias ficam dentro do Menu.
- Fontes vetoriais DejaVu incorporadas, tamanhos padronizados e legendas do mundo desenhadas em tamanho de interface. Resolução lógica Android 480 × 768 com aspecto expandido; mantém 30 FPS e cache de terreno reduzido.
- Moradores com histórias de sua cultura, locais de trabalho reais, aspirações, preocupações e reações à confiança, clima e perigo. Rotinas seguem períodos do dia; NPCs de missão permanecem acessíveis.
- Atlas de texturas pixel art autoral com relevos de pedra, tijolos, grama, água, areia, neve, madeira e telhados. Mesmas dimensões e colisões. Saves v14, loot automático e estabilidade 1.50.2 preservados.

## 1.50.2 — Estabilidade em sessões Android

- Perfil Android dedicado: 30 FPS, renderização em resolução lógica, terreno com cache menor e sem cópia da tela para efeitos de névoa.
- Iluminação da tocha mantida; névoa, sangue e luzes decorativas simplificados, sem shaders de pós-processamento em tempo real.
- Música original contínua, sem troca de loops sintetizados durante a sessão. HUD e salvamento automático com frequência reduzida no Android.
- Diagnóstico local de última sessão, acessível em “Copiar diagnóstico”. Após uma interrupção inesperada, a próxima sessão inicia sem áudio para ajudar a isolar falhas. Nada é transmitido automaticamente.
- Saves, saque automático e conteúdo cumulativo preservados.

## 1.50.1 — Estabilidade e saque automático

- Ouro, itens, troféus e espólios de criaturas derrotadas entram automaticamente na mochila. O modo manual continua disponível no menu da aventura.
- Android: menor carga gráfica, sombras dinâmicas e partículas GPU desativadas; luz de tochas e cenários preservados.
- Modo seguro de inicialização: ignora pacotes baixados, preserva o save e evita reaplicar uma revisão cuja abertura foi interrompida.
- Preferências e progresso existentes são mantidos; o saque automático é ativado por padrão inclusive em saves anteriores.

## 1.43.0–1.50.0 — Era de Brumavale (atualização cumulativa)

- **1.43 — Ecos:** trilhas sintetizadas originais por bioma, ambiente climático contínuo, passos por superfície, oito sons de armas e sons específicos da transformação, bloqueio e golpe carregado.
- **1.44 — Identidade:** seis temperamentos, valores, alianças e rivalidades determinísticas entre moradores. Eles se aproximam de aliados ou evitam rivais; suas respostas e ajuda mudam uma confiança persistente, limitada a uma decisão por dia de jogo.
- **1.45 — Ascensão:** novos guardiões regionais e Oráculo das Três Âncoras, com três padrões de ataque e vulnerabilidades que mudam (raio, luz, terra). Desbloqueio da viagem no nível 45.
- **1.46 — Legado:** derrote os guardiões de Aurélia e Saffra para abrir o Conclave. Escolha entre três destinos definitivos, com recompensas e consequências comerciais ou de defesa territorial. O arco original permanece jogável.
- **1.47 — Renascimento:** novos sprites de criaturas em quatro quadros, mapas com detalhes regionais, luzes coerentes com os novos relevos, visual de botas/perneiras/set de armadura e indicador das âncoras do Oráculo.
- **1.48 — Expansão:** duas terras além-mar (Altiplano de Aurélia e Continente de Saffra), Conclave, três criaturas inéditas, seis moradores identificáveis, quinze marcos e três eventos locais. Explore a partir do Porto.
- **1.49 — Polimento:** decisões dos moradores distribuídas ao longo do tempo para reduzir picos de processamento, migração dos saves v14, testes de progressão, combate, interface, áudio e rotas.
- **1.50 — Era:** compilação automática Android e Windows x86-64, com pacote de conteúdo compartilhado e atualização automática. Não inclui publicação em lojas nem certificação de hardware.

### Instalação e controles
- Android: baixe Brumavale.apk na página de releases; permita instalação de fonte externa e mantenha o mesmo aplicativo para receber atualizações.
- Windows: extraia Brumavale-Windows.zip e abra Brumavale.exe. O jogo pode funcionar offline; o inicializador tenta buscar atualizações gratuitas antes da partida.
- O modo visitante continua usando o mundo do anfitrião. Faça backup do save antes de instalar versões experimentais. O desempenho em telefones e PCs físicos deve ser validado antes de publicar em lojas.

## 1.42.1 — conclusão das Crônicas do Vale

- Seis fronteiras disputadas por doze povos; cercos periódicos com três invasores reais, controle territorial, resultados autônomos e reflexos no mercado. Defender uma cidade concede recompensa única por cerco.
- Moradores não essenciais caminham em rotinas de trabalho, descanso e lazer; caravanas aparecem e circulam durante o abastecimento. Comerciantes e NPCs de missão permanecem acessíveis. Memória de visitas, reputação e acontecimentos locais influenciam diálogos.
- Doze transformações físicas ancestrais, com efeitos próprios por raça: desbloqueio no grau III e dois mistérios resolvidos, 30 mana, 18s de duração e 65s de recarga. Ative com X ou em Habilidades.
- Segure C (ou o botão de carga) por 0,65–1,5s e solte para um golpe de 1,45–2,2× (20 vigor; 5s de recarga). Golpes fortes podem provocar fraturas/traumas; poções e descanso ajudam na recuperação.
- Animações por arma, efeitos visuais das formas e transições suaves entre mapas.
- Dois calabouços secretos, Santuário das Raízes Ocultas e Catacumba da Cinza Real: cinco salas, armadilhas, mecanismos, dez peões, um general e relíquia única em cada um; dois acontecimentos locais inéditos.
- Saves v14 são mantidos; campos novos recebem valores padrão e os mapas novos são acrescentados aos saves antigos. O modo visitante usa a simulação do anfitrião.

## 1.36.0–1.42.0 — Crônicas do Vale (atualização cumulativa)

- **1.36.0 — Reações:** magias e runas podem combinar fogo/gelo, gelo/raio, veneno/fogo e sombra/luz. Janela de 4 segundos, bônus de 15% no segundo impacto, intervalo de 6 segundos por inimigo. Ataques comuns e dano periódico não disparam reações. Esquiva e bloqueio manual no HUD; consomem vigor, com janela de defesa e recarga.
- **1.37.0 — Crônicas:** oito alertas opcionais em regiões descobertas, com objetivo, prazo de quatro turnos climáticos, recompensa única diária e memória de visitas a NPCs. Consulte Menu → Mundo Vivo; o tempo do mundo só avança durante a exploração e descanso. Névoa, tempestade, neve e cinzas aumentam a chance de variantes raras no reaparecimento (limite de 25%).
- **1.38.0 — Despertar:** no grau III e após resolver dois mistérios, qualquer um dos 24 caminhos ancestrais manifesta uma aura racial e reduz o custo da suprema em 5 mana.
- **1.39.0 — Luz arcana:** impactos elementais iluminam o cenário com um conjunto fixo de luzes temporárias (duas no celular, três no desktop), sem substituir a direção artística.
- **1.40.0 — Caravanas:** ciclo de abastecimento regional com escassez, chegada de caravana ou normalidade; preços de consumíveis oscilam, com proteção contra revenda lucrativa e encomendas.
- **1.41.0 — Segredos:** três investigações inéditas (O juramento da bigorna, O sino sem voz, As asas esquecidas), nove locais físicos e recompensas únicas.
- **1.42.0 — Integração:** teste de regressão das reações, prazos, recompensas, economia, persistência e desbloqueio ancestral. Mantém o formato de save v14 e os sistemas da versão 1.35.0.

## Novidades 1.35.0 — Instinto

- 17 espécies com funções táticas adicionais: orcs, goblins, dragões, necromantes e predadores. Conservam os quatro estilos de movimento anteriores e as afinidades elementais. Nenhum aumento global de PV, dano, XP ou loot.
- Orcs: guerreiro e campeão podem ocupar um flanco ou interpor-se entre o jogador e o xamã. Xamãs curam 10% dos PV de um aliado engajado, abaixo de 70%, após canalizar por 1,2s (14s de recarga e até duas curas por encontro). Arqueiros conservam ataques telegrafados à distância. Não há cura de vigias opcionais ou inimigos possuídos.
- Goblins: batedores buscam flancos distintos do aliado engajado; alquimistas anunciam frascos corrosivos que causam veneno se o jogador permanecer na área marcada. Sem emboscadas invisíveis ou dano inevitável.
- Dragões jovens e adultos anunciam um corredor de sopro de 1,5s; chefes dracônicos alternam sopro, varredura de asas e demais padrões. Paredes bloqueiam marcas e os alvos não são reajustados durante a preparação.
- Necromantes e liches anunciam uma invocação de 1,5s, interrompível. Esqueletos conjurados duram 12s, têm PV e dano limitados, não concedem XP, ouro, loot, contagem de missão ou bestiário. Um por conjurador, máximo de três simultâneos e duas invocações por encontro. Desaparecem com a morte, possessão ou retirada do invocador, ao sair da região ou carregar um save.
- Lobos, raposas glaciais e feras do Vazio intensificam a perseguição com o jogador abaixo de 35% de PV; obedecem à visão, colisões e limite territorial. Chefes variam o repertório aos 50% e 25% de vida, sem alterar os roteiros próprios de eventos e provações.
- Indicadores pixelados de conjuração, impacto elemental, duração dos esqueletos e fase no alvo; bestiário descreve funções táticas. Preserva a direção de arte, as 108 habilidades ancestrais, cidades, história e saves v14. [Detalhes técnicos e limites](docs/instinto-1.35.md).

## Novidades 1.34.0 — Fundamentos

- Magias em área aplicam queimadura, veneno, congelamento ou chance de choque também aos inimigos secundários atingidos. O dano secundário continua em 65% da força base, sujeito às afinidades elementais, sem multiplicar o apoio de companheiros. Alvos possuídos, neutros não provocados e protegidos por paredes não sofrem dano colateral.
- Explosões centradas no personagem, como Redemoinho, mostram seu efeito no local real do impacto. Uma defesa ou evasão mais curta não diminui uma maior já ativa. As correções de área e defesa também se aplicam ao visitante cooperativo.
- O botão Interagir não inicia mais combates por engano: atacar exige selecionar o inimigo. O rastreador de missões não recomenda criaturas temporariamente possuídas.
- Auditoria automatizada: 108 habilidades (72 raciais, 12 inatas e 24 supremas), 36 combinações iniciais em combate simulado pelo motor com ataques e magias reais, progressão até nível 100 nas 12 raças, ida e volta das 12 cidades natais até a Vila do Vale, 92 pontos de transição. Os testes de missões, recompensas, salvamentos e demais sistemas continuam no processo obrigatório de build.
- Preserva a dificuldade regional, arte pixel art, mapa, identidade das raças, campanha, eventos e saves v14. Sem alterações na história divina. [Relatório de auditoria](docs/auditoria-1.34.md).

## Novidades 1.33.0 — Ascensão Ancestral

- Duas especializações mortais para cada uma das 12 raças: 24 caminhos e 24 magias supremas exclusivas, sem classes fixas ou pactos. O personagem continua mortal e pode explorar sem escolher um caminho.
- Maestria ancestral em três graus: nível 20 e 30 conjurações efetivas em combate; nível 30 e 80 conjurações; nível 40 e 160 conjurações. Magias falhas, curas fora de perigo e conjurações na cidade não contam. Não há gasto de XP nem bônus retroativos fictícios.
- Escolha ou troque seu caminho em Menu → Habilidades na cidade natal, após todas as recargas. Apenas um ativo por vez. O progresso acumulado permanece. O caminho aumenta a eficácia de magias específicas em 8%/16%/24% (controle e invocação têm limites próprios); a suprema libera no grau II e melhora no grau III.
- Demônios: Flagelo Infernal ou Dominador da Carne (possessão de até 9,5s no auge, apenas criaturas comuns). Mortos-vivos: Mestre das Ossadas (guardião fúnebre temporário) ou Ceifador de Almas. Demais raças têm caminhos próprios, como Guardião Elemental, Colosso de Basalto, Tecelão da Gravidade e Herança da Tormenta.
- Botão Ascensão no segundo atalho do HUD; tecla 7 no teclado. Mostra a nova maestria e ambos os caminhos em Habilidades. Saves v14 permanecem compatíveis; o progresso novo começa em zero. Visitantes cooperativos têm maestria temporária independente da do anfitrião.
- Não estabelece o panteão, deuses criadores ou origem divina dos poderes: essa história permanece aberta para criação conjunta.

## Novidades 1.32.0 — Despertar das Raças

- Não há mais escolha obrigatória de Guerreiro, Arqueiro ou Mago: escolha a raça, sua aparência e a arma inicial (espada, arco ou cajado). A arma equipada determina alcance e ataques básicos; trocá-la não muda as magias da raça.
- Doze tradições: artes elementais (humanos), raízes (silvanos), forja mineral (pétreos), penumbra (velados), marés (mareanos), artes celestes (astrais), ritos de guerra (orcs), alquimia (goblins), brejo (trolls), necromancia (mortos-vivos), herança dracônica e artes infernais (demônios).
- 72 novas magias desbloqueadas nos níveis 1, 5, 10, 16, 24 e 35, mais os 12 dons inatos existentes. Cada raça tem seis magias e um dom; mana, recarga, alcance e efeitos distintos. Magias estrangeiras não podem ser conjuradas.
- Demônios dominam um inimigo comum por seis segundos; chefes, elites, raros e criaturas de eventos são imunes. Mortos-vivos invocam esqueletos por 12s e espectros por 16s que acompanham o conjurador e atacam o alvo selecionado. Apenas um domínio ou lacaio por conjurador, com duração e recarga limitadas. Não atravessam regiões nem são salvos.
- Ataques por clique e movimento livre permanecem; maestrias e técnicas de armas, itens, níveis, atributos existentes e saves v14 são mantidos. Personagens novos têm base comum de vida/mana/armadura antes dos efeitos raciais e equipamentos. A mudança não determina a origem divina das tradições, reservada à história futura.

## Novidades 1.31.0 — Povos e Ofícios

- Todos os 308 NPCs nas doze cidades têm aparência rasterizada individual, com etnia local predominante, porte, roupa, cabelo, ornamentos e traços próprios. Moradores genéricos recebem nomes estáveis da tradição local. Seis silhuetas de vestuário civil e profissional; retrato e ocupação aparecem nas conversas. Os nomes e IDs dos personagens de campanha permanecem.
- A criação passa a usar uma galeria visual das doze raças e três classes, prévia ampliada, dom racial, cidade natal e três portes físicos cosméticos. Aprimora rostos, escamas, cristas, presas e proporções no mesmo estilo pixel art. A escolha de porte não altera atributos.
- Doze mercados com estoque especializado e suprimentos essenciais, 24 equipamentos típicos (12 armas e 12 vestimentas), 12 materiais regionais e 24 fontes de coleta nas regiões ligadas às cidades. As receitas são exclusivas da cidade de origem; qualquer raça ou classe pode adquirir e usar os equipamentos quando atingir os requisitos.
- Comércio entre cidades com encomendas diárias, produtos de outras terras, oficina diretamente no diálogo do mercador e reputação independente por cidade. +3 por missão local e +2 por encomenda (contribuição mercantil limitada). Preços respeitam o limite contra arbitragem de compras e encomendas.
- Mantém mapas, campanha, inimigos, cidades natais, habilidades raciais e saves v14. Saves antigos assumem porte equilibrado; missões locais já concluídas contam retroativamente para reputação.

## Novidades 1.30.0 — Identidades e Linhagens

- Doze capitais natais com identidade própria: dez plantas redesenhadas, e as plantas distintas de Aurora e Porto da Maré ampliadas com novos espaços culturais. Casas, canais, fortificações, galerias, caminhos e praças variam conforme a cultura local.
- 37 missões locais, 76 pontos de interesse e 308 NPCs nas cidades, com número de moradores gerado por semente estável e profissões, diálogos e aparência específicos. Missões incluem exploração, conversas e enigmas; recompensas são resgatadas uma única vez. Atlas e diário acompanham o progresso.
- Doze dons raciais disponíveis desde o nível 1, independentes da classe, com custos e recargas próprios. A criação mostra o dom e permite escolher tons de pele ou escamas e três variantes cosméticas específicas da raça. A aparência não modifica os atributos.
- A malha de estradas, regiões, fauna e campanha anterior permanece. Saves v14 são compatíveis; ao carregar um personagem dentro de uma cidade redesenhada, uma posição bloqueada é corrigida para uma célula caminhável. Nenhuma mudança da história divina ou das guerras antigas é estabelecida por esta atualização.

## Novidades 1.29.0 — Estradas e Civilizações

- As doze cidades natais estão integradas fisicamente ao mundo: a viagem passa pelas regiões existentes, com estradas demarcadas, entradas locais, nomes de destinos e rotas no Atlas. O Entreposto das Caravanas continua como parada local do Vale e não oferece atalhos globais.
- Mercadores, habitantes, artesãos e vigias das ancestralidades locais predominam nas cidades e fronteiras. NPCs e missões pré-existentes permanecem. As regiões dracônicas têm dracônicos como população dominante.
- Casas e abrigos regionais possuem materiais, paletas, ornamentos e formas diferentes, sem substituir o estilo pixel art nem bloquear o terreno antes caminhável. O Atlas mostra a ancestralidade dominante e criaturas do local.
- Novos grupos de fauna e inimigos típicos em áreas de caça, afastados das estradas. A proteção de viagem vale apenas para personagens abaixo do nível recomendado da região, na estrada e sem combate; entrar em combate cancela a proteção.
- Salvamentos anteriores preservam o personagem, seus itens, missões, inimigos existentes e posição. Personagens que estejam no antigo Entreposto podem retornar à Vila do Vale.

## Novidades 1.28.0 — Povos e Territórios

- Doze raças jogáveis, independentes da classe: humanos, silvanos, pétreos, velados, mareanos, astrais, orcs, goblins, trolls, mortos-vivos, dracônicos e demônios. As novas ancestralidades possuem aparência própria.
- Cada personagem novo nasce em sua cidade natal e renasce nela. Dez novos mapas de cidades, dois centros já existentes e um entreposto central de caravanas; 43 mapas no total. As cidades têm distritos, moradores, mercadores e rotas públicas para as regiões ancestrais.
- Atlas e destinos de viagem incluem as cidades natais. A rota segura via caravanas conecta todos os povos à campanha original da Vila do Vale. Personagens existentes preservam localização e progresso.
- Dracônicos são humanoides; dragões verdadeiros permanecem criaturas distintas, com jovens menores e adultos maiores. Povos livres não se confundem com inimigos de suas famílias.
- Nomes das novas cidades são sugestões de trabalho; a história, os soberanos e as guerras ainda serão desenvolvidos em conjunto. [Atlas e conflitos](docs/lore/atlas-e-conflitos.md).

## Novidades 1.27.0 — Carne e Bruma

- Iluminação direcional discreta nas áreas abertas, mapas normais de cenários e criaturas usando os sprites existentes e sombras locais das tochas.
- Pós-processamento integrado à bruma: granulação pixelada, realces seletivos, contraste frio, aberração nas bordas das áreas corrompidas e preservação do vermelho.
- Sangue em impactos de criaturas orgânicas e do jogador: gotas pixeladas e manchas orgânicas com brilho úmido; manchas temporárias, limitadas a 32 por mapa. Não altera dano, alcance ou recompensas.
- Esporos, poeira e cinzas de baixa opacidade nas regiões adequadas. A vila permanece relativamente acolhedora; criptas e Eclipse têm horror mais intenso.
- Preserva interface, sprites originais, campanha, classes, mapas, eventos e saves v14. Guia técnico em [Arte e renderização](docs/arte-render.md).

## Novidades 1.26.0 — Civilizações e Criaturas

- Seis núcleos territoriais opcionais: Posto dos Goblins (Mina do Breu), Acampamento dos Orcs (floresta), Reduto Troll (pântano), Necrópole (cripta), Ninho Dracônico (região gelada) e Reduto Demoníaco (Eclipse). Cada um possui marco visual, dois adversários comuns e um líder local de rank General ou Comandante.
- 12 novas espécies, 18 novos encontros permanentes, 48 quadros animados originais e seis troféus únicos sem bônus de poder. Cada família tem afinidades e padrões de combate próprios. A primeira vitória sobre o líder entrega o troféu diretamente; o líder pode voltar sem repetir o troféu.
- Menu → Civilizações e territórios: localização, descoberta, hierarquia local, PV, elemento e histórico de vitória. Os marcos aparecem no mapa local após revelar o setor. Territórios separados da campanha e dos eventos.
- Nenhuma nova origem, aliança, guerra, nome de soberano ou versão oficial da história foi estabelecida. Os núcleos são a base jogável para a futura criação conjunta do enredo.
- Preserva saves v14 anteriores, 300 quadros de sprites existentes, mapas e combate da 1.25.0. Os novos inimigos são anexados aos registros, sem reiniciar derrotas ou ferimentos antigos.

## Novidades 1.25.0 — Vocação e Raças

- Toque no inimigo para fixar o alvo e atacar automaticamente. Toque no chão para andar e continuar atacando dentro do alcance e com visibilidade, sem voltar automaticamente ao inimigo após andar. Selecione novamente o inimigo para persegui-lo. Não há esquiva automática invulnerável.
- Classes fixas: Guerreiro (espada, corpo a corpo), Arqueiro (flecha, distância) e Mago (Faísca, distância). Poderes liberados por nível, com mana e recargas independentes e intervalo compartilhado. Cura do mago desde o nível 1, fogo, gelo, terra, morte e raio; Guerreiro libera ataque pesado, redemoinho, guarda, ruptura e tremor; Arqueiro libera flechas especiais.
- Barra de poderes de classe sem botões Atacar/Esquiva. Poções, runas, tocha e interação em fila auxiliar. Atalhos 1–6 para poderes e H/N/U para poções e runa.
- Novos Orc Guerreiro e Orc Xamã na floresta e deserto, com comportamentos e resistências distintos. Bestiário e alvo indicam famílias, incluindo dracônicos, orcs, mortos-vivos e outras criaturas.
- Saves v14 preservados, novas criaturas acrescentadas sem alterar registros anteriores. Maestrias, itens e especializações permanecem; alcance básico pertence à classe, mesmo ao equipar outra arma. As Caçadas Lendárias mantêm o calendário original.

## Novidades 1.24.0 — Provações do Vale

- Três desafios permanentes opcionais: Espinhos (nível 8, 3 min), Urnas (nível 20, 4 min 20 s) e Inverno (nível 35, 6 min). Enfrente três adversários sucessivos, permanecendo a até 12 passos do selo azul.
- Cada vitória concede um troféu único, moedas e XP apenas após a terceira onda. Sair do círculo, morrer, viajar ou recarregar reinicia a tentativa; o histórico e as vitórias continuam no save.
- Menu → Provações do Vale: localização, níveis, ondas, progresso e troféus. O HUD indica onda e contagem regressiva durante a tentativa.
- A Sombra do Breu continua com o mesmo calendário de dez dias reais. Arte-base, campanha, inimigos normais, dificuldade e saves v14 preservados.

## Novidades 1.23.0 — Caçadas Lendárias

- Edições temporárias de dez dias reais, com calendário UTC fixo e histórico permanente. Primeira edição: A Sombra do Breu, de 04/12/2026 às 14h30 até 14/12/2026 às 14h30 (Brasília). Novas edições podem ser acrescentadas em futuras atualizações.
- Procure três vestígios na Mina do Breu, nas Galerias de Âmbar e no Lago das Raízes; com nível 12 ou superior e todos os vestígios, investigue o covil na Gruta dos Ecos. Varkul possui 6.500 PV, rank Comandante, comportamento de combate existente e uma aparência tonal personalizada.
- Vitória única: Escama de Varkul · Dezembro 2026, 120 moedas e 220 XP. O troféu é entregue imediatamente para não se perder ao encerrar a edição. Sem bônus de combate no troféu. Fugir ou recarregar a partida reinicia o combate, não as pistas.
- Menu → Caçadas Lendárias: calendário, contagem regressiva, pistas lidas, localização do covil e edições finalizadas. Ao expirar o evento, pistas e criatura desaparecem, inclusive durante a luta. O jogo offline usa o relógio do dispositivo e grava o maior horário observado; não há servidor antitrapaça.
- Saves v14 preservados. Sem modificações dos mapas existentes, inimigos normais, arte-base ou curva de progresso.

## Novidades 1.22.0 — Companheiros

- Três aliados de expedição recrutáveis: Brann, defensor da Vila do Vale (nível 6, 140 moedas); Lyra, arqueira do Porto das Marés (nível 10, 220 moedas); Mira, mística da Vigília de Aurora (nível 14, 320 moedas). Um aliado ativo por vez, independente dos mascotes e montarias existentes.
- Companheiros têm aparência e barra de vida próprias, seguem por terreno caminhável e respondem às ordens Seguir, Apoiar combate e Retaguarda. Não bloqueiam passagens. Brann absorve parte de um golpe; Lyra auxilia após ataques do jogador, sem finalizar criaturas; Mira cura pequenas feridas após golpes confirmados. Apoio de alcance limitado, com recarga e vigor próprio.
- Cada aliado evolui até nível 10 apenas por vitórias em que participou. Arma e armadura têm duas melhorias pagas com ferro e ouro, nos níveis 3 e 6. Vigor, ferimentos e quedas persistem até a recuperação paga em uma cidade; viagens e recarga de save não restauram esses recursos.
- Menu → Companheiros e montarias: recrutamento, progresso, equipamentos, ordens e descanso. Saves v14 anteriores, mascotes, montarias, XP, combate neutro, mapas e arte original preservados.

## Novidades 1.21.0 — Maestrias

- 18 especializações das nove famílias de armas, duas por família, com dois graus de domínio. Treino adicional começa no nível 10 e maestria 5; ataques básicos acertados (golpes de inimigos recebidos com escudo) e usos confirmados de técnicas alimentam trilhas distintas.
- Grau I: nível 12, maestria 8, técnica 2 e 100 golpes ou 20 técnicas. Grau II: nível 25, maestria 18, técnica 4 e 350 golpes ou 60 técnicas. Técnicas avançadas também contam. Sem gasto de XP, ouro ou pontos; ações frustradas não contam.
- Escolha uma única postura em Habilidades: golpes básicos (+4%/+8% de dano básico, −5%/−10% de dano direto de técnicas e maior custo), ou técnicas (−6%/−12% de dano básico, +2,5%/+5% de dano direto de técnicas, recarga −5%/−10% e custo +5%/+10%). Postura neutra mantém o combate antigo; troca fora de combate, somente com equipamento compatível. Runas e cura não recebem bônus de dano.
- Painel de habilidades mostra progresso, requisitos, vantagens e desvantagens. Saves v14 mantêm nível, maestrias, equipamentos e técnicas; contadores novos começam em zero. Mapas, gráficos, inimigos e curva de XP preservados.

## Novidades 1.20.0 — Profundezas

- Três cavernas opcionais interligadas: Gruta dos Ecos (níveis 12–17), Veios da Fratura (18–24) e Abismo Silencioso (25–32). O mundo passa a ter 32 mapas. Leve uma corda ao Lago das Raízes para encontrar a entrada; sempre há um retorno livre.
- 36 criaturas comuns e três Generais com PV e dano regionais, sem alteração da curva existente. Cada área tem cinco marcos, uma relíquia de recompensa única, duas placas de pressão contornáveis e uma alavanca que desarma os perigos.
- Três registros de história e três situações narrativas locais novas. A relíquia final libera uma rota secreta de ida e volta ao Lago das Raízes. A expedição não é necessária para a campanha.
- Saves v14 preservados; os novos mapas são inicializados ao carregar. Arte original, criaturas existentes, dificuldade, mapas anteriores e atualizador mantidos.

## Novidades 1.19.0 — Mistérios do Vale

- Seis investigações opcionais originais: A Última Lanterna, O Pacto das Raízes, O Rei sem Coroa, A Maré que Não Voltou, A Memória sob o Gelo e A Testemunha do Eclipse. 18 novos pontos físicos, posicionados nos setores exploráveis sem modificar terreno, NPCs ou a campanha.
- Encontre duas inscrições em regiões distintas ou setores diferentes e interprete suas pistas para abrir o selo. As pistas podem ser encontradas fora de ordem. Um erro bloqueia o selo por 60 minutos de jogo, inclusive após salvar e sair; a resposta correta entrega suprimentos, ouro e uma revelação da história, uma única vez. Sem XP adicional ou equipamento de poder superior.
- Menu → Mistérios do Vale: caderno de pistas descobertas, localização aproximada dos próximos pontos, relatos finais, progresso e tempo até nova tentativa. O Atlas marca somente inscrições lidas e selos encontrados. Arte discreta e original de pedras esculpidas e selos, sem substituir as texturas existentes.
- Saves v14 preservados; mistérios são novos conteúdos opcionais. Nenhuma alteração na curva de evolução, combate, facções, clima ou mapas anteriores.


## Novidades 1.18.0 — Facções e Reputação

- Cada uma das três facções tem seis patentes nomeadas, a 0, 25, 50, 100, 200 e 350 pontos de reputação. Benefícios e prêmio dos graus anteriores continuam iguais; as novas patentes de honra não aumentam dano, defesa ou XP.
- Doze serviços únicos, quatro por organização: patrulhas e um General opcional na Ordem da Vigília; investigação de marcos e entrega de fragmentos no Círculo da Aurora; quatro carregamentos de materiais no Sindicato da Maré. Aceite e entregue em Aurora, com requisitos progressivos de reputação. Caçadas contam somente após aceitar, na região indicada, e alvos de patente são específicos. Marcos já explorados continuam válidos.
- Menu → Facções e reputação: patente, barra de progresso, serviço atual, recompensas, histórico da cadeia, confiança e reputação regional, estimativa dos descontos já existentes. Painel rolável com pausa solo.
- Saves v14 preservados: serviços novos começam não aceitos; filiação, reputação, recompensa anterior, exploração e inventário permanecem. Sem novos multiplicadores de combate, XP ou mudanças de arte.


## Novidades 1.17.0 — Mundo Vivo

- Calendário persistente acompanha os dias e os quatro períodos do mundo. Exploração, descanso e escolhas narrativas avançam o tempo; sair do jogo não avança o calendário.
- Frentes regionais de seis horas alternam céu aberto, névoa, chuva e brisa marítima em localidades de clima temperado. A previsão usa o calendário do próprio personagem. Cavernas, neve, areia, tempestades permanentes e cinzas mantêm seu clima e suas identidades visuais.
- Menu → Mundo Vivo e clima: situação presente, previsão para três períodos seguintes e condições nas regiões descobertas. O diário de atividade anuncia mudanças de tempo. Coletores com profissão no nível 7 recebem +1 unidade em condições favoráveis, se houver o recurso na região, sem XP extra.
- Corrigida a largura do painel de mercados em telas estreitas, que bloqueava a compilação anterior.
- Saves v14, mapas, arte, tocha, combate e dificuldade preservados. O contador começa no dia 1 ao abrir um save anterior; mantém a hora existente. Não requer reinstalação do APK com atualizador.


## Novidades 1.16.0 — Mestres do Vale

- 11 receitas novas para tochas, antídotos, comida, chá e as sete runas, com ingredientes e perícia. Oficinas especializadas mantêm suas categorias; a estalagem fabrica alimentos.
- Graduação de profissão: aprendiz, oficial (7), veterano (15) e mestre (30). Coletores experientes ganham +1/+2 recursos por coleta; XP de personagem e de combate permanece igual.
- Mercados da Cidade do Vale, Porto das Marés e Vigília de Aurora têm demanda diária rotativa: bônus de venda de 20% no recurso local e encomenda pessoal de seis unidades, uma por dia em cada mercado. Painel Banco e contratos mostra preço e destino; registro persiste no save. Filtros de receitas por forja, alquimia ou disponíveis.
- Arte, mapa, dificuldade, loot e saves v14 preservados.

## Novidades 1.15.0 — Relicário dos Nove Selos

- 36 espólios originais em nove biomas: 9 raros, 9 épicos, 9 lendários e 9 artefatos míticos. As peças regionais têm níveis e maestrias fixos, comparáveis aos equipamentos anteriores. Não substituem armas comuns, espólios exclusivos, troféus, encantamentos ou recompensas de missão.
- Peões locais têm 2% de chance de largar a peça rara regional, guardiões da história 10% e vigias 12%. Na primeira vitória contra um General, Comandante ou Chefe opcional, a peça regional respectiva é garantida; nas seguintes, 18%, 23% ou 28%, respectivamente. Cada Elite concede seu artefato único, além da relíquia narrativa original; não há cópias se já estiver na mochila ou aguardando no espólio.
- Artefatos são amuletos não vendáveis, não refináveis e sem qualidade/encantamentos aleatórios. Apenas um pode estar equipado: bônus modestos de esquiva, poções, runas, veneno, queimadura, congelamento ou crítico limitado, além de resistência elemental. Os nove têm ícones pixel art próprios, lore e requisitos de nível. Nenhuma alteração nos multiplicadores de PV, XP, dano, arma normal ou IA.
- Menu → Relicário e espólios: catálogo de 36 peças, origem, chance, requisitos, efeito e estado de descoberta. O registro mantém a descoberta depois de vender equipamento regional. Painel rolável com pausa offline; espólios novos têm feixe e contorno pela raridade. Os saves v14 são compatíveis: artefatos de Elites derrotados antes da versão são recuperados uma única vez se ainda não estiverem na mochila ou no espólio. Arte, mapas, iluminação e personalização existentes preservados.

## Novidades 1.14.0 — Instinto da Bruma

- As 73 espécies têm quatro estilos táticos: matilhas alertam um aliado próximo da mesma família, caçadores lembram a última posição vista, pesados anunciam golpes e atiradores procuram espaço. A perseguição usa linha de visão, memória curta, desvio local limitado e retorno ao território. Sem convocar inimigos novos nem atravessar paredes, personagens ou portais.
- Generais, comandantes, chefes e elites têm sequências distintas de explosão, investida, varredura e ruptura. A fúria abaixo de 50% dos PV acelera os ataques e aumenta o alcance. As patentes opcionais continuam neutras até serem atacadas. Os multiplicadores de vida, dano, experiência e a curva de evolução foram preservados.
- Quadrículas vermelhas mostram exatamente onde o ataque causará dano, com aviso no alvo, marcador de preparação e efeito de impacto. Paredes bloqueiam as zonas de ataque. Golpes comuns podem ser interrompidos; técnicas de alta patente preservam sua resistência a controle. Esquiva, escudo, poções e posicionamento fazem diferença.
- Bestiário indica o comportamento das criaturas já registradas. Os avisos e a memória de perseguição são transitórios, cancelados ao trocar de mapa ou reiniciar o jogo. Saves v14, Diário, Atlas, pixel art, iluminação, mapas, áudio e personalização preservados. Novos testes de IA, zonas ameaçadas, paredes, perseguição, patentes e compatibilidade de save.

## Novidades 1.13.0 — Caminhos e Jornadas

- Diário unificado das 60 missões fixas mais a aventura emergente em andamento: filtros de missões em curso, disponíveis, concluídas e todas (incluindo bloqueadas com requisitos). Mostra a abordagem escolhida, objetivos, testes de d20 e desfechos.
- Rastreie uma jornada para acompanhar o objetivo atual no HUD e no Atlas. A indicação acompanha a entrega, caçada, recuperação de troféu, marcos ou desdobramentos da história. Nenhuma alteração na dificuldade, recompensas, campanhas ou geração de aventuras.
- Planeje rotas legais entre regiões, incluindo destinos livres pelo Atlas. Próxima passagem, coordenadas, nível recomendado e ferramentas/requisitos são indicados; o Atlas marca os pontos e conexões em dourado. Rotas subterrâneas respeitam descobertas, chaves, mecanismos e passagens secretas. O atalho de caminhada usa o caminho original, sem teleporte, ataque ou interação automática com NPCs e mecanismos.
- Diário e Atlas em painel amplo, com rolagem por toque e pausa no modo offline. O grupo online mantém o mundo em andamento.
- Guarda a jornada selecionada no save v14 (campo opcional); os saves 1.12.0 abrem diretamente. Toda a pixel art, animações, câmera, iluminação, sprites, tocha, personalização, mapas e colisões da 1.12.0 mantidos integralmente.

## Novidades 1.12.0 — A Jornada do Vale

- Curva de XP inspirada na progressão clássica: 15L² − 45L + 130 para o próximo nível; treino por uso custa ceil(20 × 1,10^maestria). Sem compra de habilidades ou pontos de atributo. Técnicas continuam desbloqueando no nível 10/20 com requisitos de prática. Armas, maestrias, refinamentos e habilidades passam a ter crescimento de poder mais moderado.
- Patentes opcionais conservam os PV regionais (1× / 4× / 16× / 40× / 400×); multiplicadores de dano 1× / 2× / 3× / 4,5× / 6×, redução de controle e armadura não anula o dano. Sem escalonamento pelo nível do jogador. A campanha básica continua acessível.
- Pixel art original com chão, árvores e arquitetura mais distinguíveis, neblina mais leve, sombras de contato, contornos de criaturas e câmera ligeiramente aproximada. A tocha mantém seu círculo quente e bordas escuras, sem exposição global. O mapa e as colisões não mudam.
- Abertura ilustrada original (horizontal e vertical) com "Toque na tela para começar"; menu de continuar/importar/criar e criador separado. Seis cores por categoria, cinco penteados, cinco detalhes, olhos e ornamentos, sorteio e prévia. Personagens antigos podem mudar os detalhes, penteados e cores em Menu → Aparência nas cidades; a tintura de túnicas mantém seu comércio.
- Migração v14 mantém o nível, maestrias, técnicas, itens, ouro e aventuras; converte a fração da XP e prática em andamento para seus novos custos. Testes para progressão, confrontos de General, apresentação responsiva e persistência. Nenhuma necessidade de recomeçar.

## Correção 1.11.1 — Crônicas do Vale

- História do mundo em seis eras, desde as primeiras manifestações da Bruma até a reconstrução da Cidade do Vale. Menu → Crônicas dos Nove Selos. Os guardiões, suas motivações, suas relíquias e as missões da campanha permanecem.
- 34 novos acontecimentos escritos para os 28 mapas públicos, 44 situações no total. Encontros sociais ficam nas localidades plausíveis; documentos e vestígios substituem viajantes nas profundezas. Acontecimentos urbanos específicos surgem junto a estabelecimentos relacionados.
- Cinco novos modos de resolução: ajuda com materiais ou tempo; investigação com prova ou suprimento; enigma com pistas e resposta; perigo ambiental com risco real de ferimento; caçada de criatura local sem retorno obrigatório. Histórias anteriores continuam compatíveis.
- Primeira oportunidade após 72 passos de exploração, depois 150–240 passos entre acontecimentos. A memória global impede repetir o mesmo acontecimento; não há geração infinita ao esgotar o conteúdo. Consequências possíveis surgem só depois de outros encontros, no mapa de origem. Recusar é gratuito e não reduz reputação.
- Saves v13 mantêm progresso e história já iniciada. O diretor atualiza sua própria estrutura, aproveita ocorrências antigas registradas e aumenta o intervalo. Testes de contexto, variedade, economia, ausência de repetição, recusa, enigmas, perigo e migração. A cadência em um celular físico ainda não foi testada.

## Novidades 1.11.0 — Cidade do Vale

- A Vila do Vale ganha oito estabelecimentos (forja, armeira, arqueiro artesão, artefatos mágicos, alquimista, estalagem, mercado de recursos e joalheira), um guarda que orienta viajantes, ruas, praça e casas nos terrenos já expandidos. Centro antigo, saídas, missões, recursos e área total de 108 × 52 quadrículas preservados.
- Compras e vendas por especialidade; abas de fabricação e refinamento nas oficinas adequadas. Sete equipamentos novos com requisitos e receitas, dois consumíveis e descanso opcional por seis moedas. As profissões existentes continuam disponíveis pelo menu, sem novos atributos ou sistema de pontos.
- Menu → Guia da Cidade e Atlas: marcadores coloridos e botão para caminhar até cada profissional.
- Saves v13 preservam personagens e aventuras antigas, deslocando para uma rua livre quem estava dentro de uma nova construção. Testes verificam acesso físico, comércio, fabricação, refinamento, descanso, interface e migração. Verificação em celular físico ainda pendente.

## Correção 1.10.1 — Dificuldade real

- Peão inicial de 200 para 400 PV e curva fixa crescente por região: 400 + 32n + arred(0,55n²), n = max(0, nível mínimo da região − 2). Inimigos comuns antigos também recebem reforço proporcional ao PV original. Generais, comandantes, chefes e elites mantêm 4×, 16×, 40× e 400× a base local.
- Vigias antigos (antes até menos resistentes que peões) têm pelo menos 16× a base e são opcionais até serem provocados. Guardiões de missão têm pelo menos 3× a base ou o dobro dos PV originais, sem exigir o combate com um novo chefe/elite. Espécies repetidas têm dano mínimo regional, e ameaças de aventuras emergentes usam os mesmos PV locais.
- O save v12 migra v11 e anteriores, mantendo a saúde percentual de inimigos feridos, derrotas, campanha e personagem. O menu identifica a versão de conteúdo efetivamente carregada. APKs novos recebem a revisão embarcada para evitar que um cache anterior sobreponha seu conteúdo.
- Testes de dificuldade utilizam ataques reais nas três classes e uma luta inicial, além de validar todos os atributos e a migração. A experiência de jogo em um aparelho físico continua pendente.


## Novidades 1.10.0 — A Era dos Nove Selos

- **Fauna:** 20 espécies originais, 138 novos surgimentos de peões em 25 áreas perigosas. Morcegos e ratos aparecem em vários túneis; a fauna se modifica conforme o clima e a profundidade. As quatro localidades seguras continuam sem monstros.
- **Hierarquia:** peões com pelo menos 200 PV, crescendo conforme a região, nunca o nível do jogador. Novos encontros: 25 generais (4× os PV-base locais), 9 comandantes (16×), 9 chefes (40×) e 9 elites (400×). Os guardiões da campanha e vigias das explorações anteriores mantêm seus atributos, IDs e objetivos originais.
- **Desafios opcionais:** toque diretamente no monstro para combatê-lo; não há aquisição automática de alvos neutros nem dano colateral neles. Uma fuga a mais de 12 quadrículas reinicia o encontro. Nenhum novo desafio é necessário para a campanha ou exploração anterior. Golpes telegrafados, fúria a meia vida, recompensas escaladas e equipamento de qualidade; cada elite entrega uma relíquia única na primeira vitória.
- **História:** nove selos ancestrais, nove protetores corrompidos e histórias próprias nos 29 locais. Menu → Crônicas dos Nove Selos; o Atlas exibe losangos por escalão nos setores descobertos.
- **Arte:** 20 novos sprites animados com quatro quadros cada, adicionados à textura de criaturas sem substituir as 53 anteriores. Gerador incremental: tools/build_biome_art.py. Paleta, neblina, tocha e mapa clicável preservados.
- **Saves v11:** migra v1–v10 mantendo personagem, inventário, missões, marcas, tesouros, criaturas vencidas e proporção de PV dos inimigos feridos. Novos pontos de surgimento são anexados aos anteriores; teste tests/test_biomes.gd verifica hierarquia, acesso às rotas, recompensas, painel e migração. Teste manual em aparelho Android ainda pendente.


## Correção 1.9.4 — Luz e Sombra

- Restauração das cores ambiente de 1.9.2, de dia, à noite e nas cavernas. Sem elevar o brilho global. A tocha clareia apenas o entorno imediato da chama com luz âmbar contida; transição suave em cerca de sete quadrículas, preservando a saturação e as texturas originais. Bordas escuras em cavernas e noites, sem vinheta extra durante o dia.
- Preservadas as regras de combustível, interações, saves v10, mapas e atualização automática. A luz portátil mantém bordas suaves no perfil móvel.
- O teste gráfico compara a luminosidade do centro e da periferia, limita a proporção de pixels brancos e verifica a volta à atmosfera original ao apagar ou esgotar a tocha. Teste físico em Android continua pendente.

## Correção 1.9.3 — Luz da Tocha

- A neblina e a vinheta se dissipam ao redor da chama, num raio de até nove quadrículas com transição suave. Luz mais ampla e intensa; um ajuste localizado dos tons médios realça o chão e os monstros, preservando o acabamento pixel art e os arredores sombrios. A iluminação ambiente das cavernas e noites foi elevada moderadamente.
- No perfil móvel, a tocha usa luz suave sem sombras duras da chama portátil. Nenhuma mudança em colisões, combate, combustível (300 segundos), saves ou áreas de toque.
- O botão da tocha continua acendendo/apagando e preservando combustível; a área iluminada acompanha o personagem e se apaga ao fim do tempo.
- Testes de estado e de movimento da chama, além de comparação de luminância do cenário renderizado com/sem tocha em paisagem e perfil móvel (OpenGL com Xvfb no CI). Desempenho e aparência final em aparelho Android real ainda precisam de verificação.

## Novidades da 1.9.2 — Bruma e Luz

- Acabamento em pixel art 2D baseado na versão visual fornecida pelo criador: cinco atlas recuperados, com os mesmos contratos de sprites e dimensões da versão anterior. Preservam-se as aparências personalizáveis, os 53 monstros e os ícones de equipamento.
- Neblina em duas camadas animadas, vinheta suave, iluminação de tochas e cristais, sombras projetadas, profundidade nas paredes e reflexos na água. A névoa respeita a área do mapa e nunca captura toques nem cobre a interface. Sombras, luzes e partículas têm limites reduzidos no Android.
- Interface azul-escura, dourado envelhecido, molduras chanfradas de nove fatias e efeitos de combate aprimorados. Inventário por categorias e rolagem por gesto preservados.
- Atualização estritamente visual: mantém os 29 mapas, as 60 missões fixas, aventuras emergentes, evolução por uso e saves v10. Não altera o multiplayer nem a dificuldade.
- Os cinco PNGs atuais foram recuperados das texturas importadas do APK de referência fornecido pelo criador; `tools/build_visual_art.py` é o gerador histórico da versão 1.5 e não deve sobrescrever a arte atual. A nova névoa usa `assets/game/vale_atmosphere.gdshader`. Testes automatizados de lógica e interface não substituem confirmação visual e desempenho em um aparelho físico.

## Correção 1.9.1 — Área navegável

- A tela do mapa termina acima do objetivo. Uma faixa inferior opaca de largura total contém o objetivo e os dois atalhos de ações; toques nos espaços da faixa não chegam à navegação.
- A câmera, os blocos de cenário e as interações utilizam a mesma área útil, inclusive após rotação e margens seguras do Android. É possível clicar até a borda inferior do mapa sem competir com magias ou itens.
- Todos os controles, aventuras e saves v10 foram mantidos. Teste automatizado `tests/test_playfield.gd` usa eventos de toque em quatro formatos de tela, verificando o limite inferior, botões, câmera e margens seguras. Teste físico Android pendente.

## Novidades da 1.9.0 — Crônicas Emergentes

- **Mestre de Aventuras procedural, totalmente offline:** o primeiro encontro pode surgir após cerca de 20 passos por locais diferentes, fora de combate, quando houver espaço acessível. Novos encontros surgem após 35–65 passos distintos e a resolução da história anterior. Usar o mesmo caminho curto repetidamente não avança a contagem; o refúgio privado permanece seguro.
- **Sete situações iniciais e três desdobramentos causais**, envolvendo viajantes, cartas, carroças, resgates, antigos santuários, pistas noturnas, ferramentas e disputas. Localizações, personagens, seleção de situação e resultado dos dados variam por partida e são persistidos. A hora, o ambiente e a memória regional influenciam a seleção.
- **Histórias de várias etapas:** encontro ou objeto encontrado → pista física → teste de d20 ou combate real quando disponível → complicação em caso de falha → retorno → decisão. Preparar suprimentos é opcional e melhora o teste; uma falha abre outra rota, em vez de impossibilitar o progresso. Pode-se abandonar explicitamente uma história, com consequências.
- **Memória regional:** ajudar aumenta confiança e reduz perigo; exigir pagamento maior ou abandonar pode elevar o perigo e diminuir confiança. Perigo aumenta a dificuldade dos testes; confiança pode conceder até 5% de desconto adicional nos três mercados regionais. Personagens podem retornar em histórias ligadas ao desfecho anterior. Histórico das 24 histórias mais recentes e totais cumulativos.
- **Menu → Crônicas de aventura** mostra objetivo, coordenadas, rolagem, memória e desfechos. O marcador violeta indica o ponto atual no Atlas e no cenário. Apenas uma história emergente fica ativa de cada vez, inclusive ao sair de uma região. Inimigos de aventura são reais, persistem no save e não alteram os pontos de surgimento da campanha.
- Save v10 migra v1–v9, preservando as 60 missões fixas, seis raças, equipamento, mapas e evolução por uso. Nenhum serviço pago, IA externa ou conexão é necessário para as aventuras. As 28 regiões públicas suportam encontros, o refúgio é excluído. Não é uma geração irrestrita de narrativas: o diretor combina situações escritas e regras determinísticas.
- Testes em `tests/test_adventures.gd` verificam deslocamento, 20 rotas de teste, os 28 mapas públicos, desdobramentos, descontos, persistência de combates, interface e migração. Teste físico em Android continua pendente.

## Novidades da 1.8.0 — Mundo Vivo

- **Seis ancestralidades originais:** Humano, Silvano, Pétreo, Velado, Mareano e Astral, com vantagens, particularidades, resistências e aparência próprias. A classe inicial não limita as armas. Em saves antigos, escolha uma única vez em Menu → Ficha do personagem, estando numa cidade; nada do progresso é apagado.
- **17 histórias originais**, cada qual com duas abordagens (ajuda/investigação ou combate), novos habitantes nos mapas existentes, objetivos e desfechos distintos. Testes de d20 somam bônus de ancestralidade e nível; mesmo ao falhar, é possível concluir. Sucesso dá reputação extra. O diário registra escolhas e progresso. São **60 missões** contando campanha e exploração anteriores.
- **Reputação regional:** descontos de até 15% por confiança; estoques exclusivos da vila, porto e capital, especialidades de cada comerciante e preços de venda locais.
- **25 variantes raras:** 10% de chance de surgirem após o retorno de um inimigo específico; dano aumentado e ataques especiais, mais XP e chance de relíquia única. O bestiário registra os encontros. Dez encantamentos em três graduações, até dois por equipamento; a mochila conserva a melhor combinação de cada tipo de item. Conjuntos concedem bônus progressivos por peça. Três novas peças do Caminhante, três relíquias dos Errantes e dois tônicos.
- **29 tesouros enterrados**, um por mapa, com 29 enigmas originais. Procure a terra remexida perto dos setores intermediários; a pá é reutilizável e cada recompensa só pode ser recolhida uma vez.
- Save v9 migra saves v1–v8. Mantidos os 29 mapas expandidos, a progressão por uso (sem compra de habilidades por XP), os controles por toque, a arte pixelada e o grupo cooperativo opcional.
- Testes automatizados em `tests/test_living_world.gd` cobrem as 34 abordagens de missão, os 29 enigmas, a migração, as seis aparências, os conjuntos, os encantamentos, o comércio e a interface. Teste físico em Android continua pendente.

## Novidades da 1.7.0 — Fronteiras do Vale

- Todos os **29 mapas existentes** (incluindo cidades, propriedade e 11 pisos subterrâneos) têm agora o triplo da largura e o dobro da altura: **401.280 quadrículas**, seis vezes as 66.880 anteriores (5,24 vezes as casas caminháveis: 50.685 → 265.719). Nenhuma cidade ou mapa novo; as coordenadas antigas, saídas, NPCs e chefes foram mantidas. As novas áreas são contínuas, com caminhos e portais abertos na própria grade, sem tela de carregamento entre setores.
- **145 setores nomeados**: pomares, dunas, galerias, catacumbas, lagos, fortalezas e trilhas conforme a região. São 790 novos pontos de surgimento (incluindo 25 vigias de elite), 555 pontos de coleta adicionais e 87 baús novos (58 esconderijos e 29 relíquias).
- **29 missões de exploração**, uma por região: toque nos cinco marcos, derrote o vigia quando houver e procure a relíquia no último setor. As quatro zonas originalmente seguras continuam sem monstros. Os vigias são variantes reforçadas das criaturas locais, com ataques especiais, retorno após 150s ativos na região e chance de 12% de espólio exclusivo: oito equipamentos (três raros e cinco lendários). Não substituem os chefes da campanha.
- O Atlas exibe mapa geral, zoom local, nomes dos setores, neblina e progresso das missões. O diário acompanha marcos e tesouros. Há agora **43 missões** contando as 14 anteriores.
- Renderização 2D com texturas de blocos de **24×24 quadrículas** e cache de até 16 blocos no uso móvel usual, sem reduzir a resolução da pixel art. Cenários, recursos e criaturas fora da área visível têm processamento reduzido.
- Save v8 migra v1–v7, anexando novos pontos de surgimento aos existentes sem apagar inventário, posição, tesouros, inimigos derrotados ou maestrias. O mundo e a atualização gratuita continuam offline-first; grupo cooperativo experimental preservado.
- O gerador determinístico `tools/expand_world.py` compila os setores em `game/expanded_world.gd`, mantendo as definições antigas em `BASE_MAPS`. A auditoria verifica a área, acessibilidade, coordenadas, missões, cache de blocos e migração. Desempenho em dispositivo Android físico ainda precisa de teste.

## Novidades da 1.6.0 — Combate Elemental

- **53 espécies com afinidades**: dano físico e seis elementos (fogo, gelo, raio, veneno, sombra e luz). Conheça as fraquezas, resistências e alcance dos monstros registrados no bestiário. Indicadores ↑/↓ mostram dano aumentado/reduzido no combate.
- **Sete runas consumíveis**: Brasas, Inverno, Trovão, veneno, luz, sombra e proteção. Compre com ouro, fabrique em Alquimia (oito receitas novas, incluindo antídoto) ou encontre no espólio. A partir do nível 3, receba um kit único de aprendiz. Prepare na Mochila → Runas e use o novo atalho inferior (tecla 3 no PC). Cada conjuração consome uma runa e mana; recarga de 5,5 segundos. A evolução por uso permanece.
- **Efeitos de estado**: queimadura e veneno causam dano ao longo do tempo; gelo aumenta o intervalo de movimento; choque impede temporariamente técnicas e runas. O antídoto remove queimadura e veneno. Runas de proteção conferem 30% de resistência elemental por 12s. Armaduras e três novas joias raras contribuem para proteção de até 60%.
- **Monstros mais estratégicos**: disparos telegrafados de criaturas à distância podem ser evitados saindo da casa marcada; chefes continuam usando ataques de área. Novos efeitos e ícones originais acompanham as magias.
- **Menu → Combate elemental** mostra proteção atual e guia das runas; bestiário lista afinidades após derrotar a criatura. Save v7 aceita v1–v6, preservando campanha, missões, mapas, inventário e maestrias. Mantém a arte 2D da 1.5.0 e o cooperativo experimental existente.

## Novidades da 1.5.0 — Renascimento Visual

- Direção artística original em **pixel art 2D medieval**, nítida, com paleta mais sombria e iluminação quente/fria. Os tiles passam de 16 para 32 pixels internos sem alterar a grade lógica; a perspectiva elevada continua 2D. O filtro nearest preserva bordas de pixel.
- 192 variações de solo e arquitetura (grama, pedra, areia, neve, pântano, água, telhados, paredes, pontes), com pedras irregulares, margens, rachaduras e sombras de contato. As regiões recebem tons distintos.
- 150 sprites de cenário e detalhes (árvores, cristais, rochas, lanternas, braseiros, colunas, flores, barris, ossadas, fungos, livros e trepadeiras). Os detalhes são cosméticos: não criam bloqueios, não ocupam pontos de missão e as copas ficam translúcidas ao encobrir o herói.
- 36 frames de personagem em 48×56 pixels, com quatro direções, três poses e personalização de cabelo, pele e roupa preservada; capacetes, escudos, armaduras e famílias de armas aparecem no personagem.
- 53 espécies de monstros com 212 frames de arte e 27 ícones de item por família visual. Armas, chaves, poções, corda, pá, armaduras e materiais ficam mais fáceis de distinguir. Equipamentos elementais recebem sua cor característica.
- Luzes de tochas, lanternas e cristais, ciclo dia/noite e maior legibilidade das cavernas; cache de apenas dois mapas de alta resolução para limitar o uso de memória. Sem 3D, sem alterar a jogabilidade, os 29 mapas, as 14 missões ou os saves v6.
- Os novos sprites são originais e gerados por `tools/build_visual_art.py` (Python e Pillow). Os testes em `tests/test_visuals.gd` verificam dimensões, correspondência dos sprites, terrenos, coordenadas de toque e preservação da grade.
- A validação automatizada não substitui o teste visual e de desempenho em um dispositivo Android real.

## Novidades da 1.4.0 — Caminhos Ocultos

- **29 mapas**: 11 novos andares e 63 novos pontos de surgimento de inimigos, com 12 espécies adicionais e cinco tipos de guardião. Os 18 mapas e as 14 missões anteriores permanecem.
- Mina do Breu: Galerias de Âmbar (piso -2) e Lago das Raízes (-3), ligados a uma câmara oculta sob o Bosque da Névoa. Ruínas: torre de Valdren, com arquivo e observatório (+1 e +2). A Chave da Maré permite usar o túnel entre o Porto e Aurora. Cripta do Eclipse: ossuário e sepulcro (-2 e -3). Cripta do Inverno e Cidadela: novas profundezas e relicário.
- **Ferramentas**: corda (12 moedas) e pá (16 moedas) reutilizáveis; adquira na loja ou encontre ambas no baú do mineiro na Galeria de Âmbar. Toque em escadas, poços, fendas, terra rachada e portas para interagir. Os retornos são livres, sem exigir a ferramenta ou chave.
- **Exploração**: leia inscrições, alinhe runas na ordem correta, use alavancas para desarmar placas de espinhos e enfrente os guardiões. São 11 baús de recompensa única por personagem; seis exigem derrotar o guardião do andar. Chaves ficam na mochila e não podem ser vendidas.
- **Atlas e diário**: pisos, rotas, requisitos, progresso de baús e andares; entradas secretas aparecem no atlas depois de abertas. A iluminação de cavernas e tocha continuam ativas.
- **Save v6**: migração compatível com v1–v5, sem reiniciar nível, maestrias, missões nem inventário; as descobertas, baús, chaves e enigmas persistem. Grupo cooperativo existente permanece experimental, com a campanha no anfitrião.

## Novidades da 1.3.0 — Maestria Viva

- A compra de talentos com pontos foi removida. XP continua elevando o nível de personagem, enquanto cada ataque bem-sucedido treina apenas a arma em uso. Escudos evoluem quando o personagem recebe golpes com espada e escudo; esquivas não contam. Cajados e habilidades gastando mana treinam Arcanismo; acertos à distância treinam Precisão; ataques corpo a corpo treinam Ferocidade; golpes recebidos treinam Vigor e espólios recolhidos treinam Fortuna. Alquimia e pesca continuam evoluindo pela atividade.
- Maestria até 60 com curva de prática crescente, técnica de grau 1 liberada automaticamente no nível 10 e maestria 5, graduação até 10 por uso real. Técnicas avançadas liberadas no nível 20, maestria 10 e técnica grau 3; evolução até grau 5 por uso. Confira barras e requisitos em Habilidades.
- Mochila → Em uso: oito slots — capacete, armadura, calças, botas, arma, escudo, amuleto e anel. São 22 itens novos (16 de progressão regional, 6 exclusivos de criaturas). Itens equipados podem ser removidos dos slots opcionais sem serem descartados. Arma e armadura básicas permanecem equipadas.
- Corpos de criaturas derrotadas ficam disponíveis para recolher espólios, com loot regional adicional e itens raros exclusivos. Após registrar a criatura no bestiário, consulte o nome do espólio raro.
- Menu → Registro de caçada: inicie e encerre sessões manualmente. Acompanhe duração em jogo, criaturas derrotadas, XP de combate, moedas e espólios recolhidos, custos estimados de suprimentos consumidos e perdas ao desmaiar. O saldo estimado usa o preço de venda dos itens (exclui troféus de missão) e não pressupõe venda realizada.
- Save v5 aceita v1–v4. Mantém nível, experiência do personagem, itens, ranks investidos, profissões e missões. Os pontos antigos ainda não gastos ficam arquivados, sem possibilidade de comprar habilidades; os novos contadores de prática iniciam em zero nos ranks preservados. Nenhuma mudança no modo cooperativo experimental.

## Novidades da 1.2.1 — Interface de toque

- Deslize o dedo em qualquer lugar das listas (inclusive sobre itens e botões): rolagem direta com inércia suave. Um deslize nunca compra, vende, equipa ou usa itens; um toque intencional continua acionando o botão. A roda do mouse e as barras de rolagem permanecem disponíveis.
- Cartões individuais com contorno mais forte, espaço entre entradas, ícones em molduras e destaque dourado nos equipamentos em uso. Missões, receitas, talentos, regiões, contratos e demais listas principais também foram agrupadas visualmente.
- Títulos longos quebram linha em telas estreitas. A organização, conteúdo e saves da versão 1.2.0 permanecem compatíveis.

## Novidades da 1.2.0 — Luz na Bruma

- Todas as 14 missões revisadas: objetivos exatos, crédito de caçadas anteriores, troféus de missão protegidos contra venda prematura e recuperação de troféus perdidos em saves antigos. Corrigida a quantidade de criaturas da Cripta do Eclipse (5 em vez de 6).
- Mochila em painel central com oito categorias e ícones: tudo, armas, armaduras, escudos/joias, poções, tochas, materiais e missões. O mundo pausa enquanto a mochila está aberta no solo; no cooperativo, continua em andamento.
- Barra inferior com ataque, poderes básicos, técnicas de nível 10 e 20 da arma equipada, técnicas de escudo (se equipado com espada), esquiva, poções, tocha e interação. As técnicas do mesmo grupo compartilham recarga. Movimento por toque no cenário, sem direcionais virtuais.
- Curva de XP crescente, redução do XP de criaturas muito fracas, dano mínimo percentual mesmo com armadura forte, chefes mais perigosos, cura parcial ao subir de nível, regeneração fora de combate mais lenta, recargas de poções (8 s de vida e 6 s de mana) e perda de 15% das moedas carregadas ao cair.
- Tocha comprável por 8 moedas, fabricável ou encontrada na exploração. Dura 5 minutos de jogo; apague para conservar combustível, reacenda para continuar. Cavernas e noites mais escuras, com luz quente real da tocha.
- Save v4 migra saves v1–v3, preservando nível, itens, pontos e percentual de XP do nível atual.

## Novidades da 1.1.0 — Ecos do Vale

A prioridade é a experiência solo. O grupo cooperativo existente permanece disponível, sem servidor novo.

- **18 mapas** (13 expedições), com Santuário dos Ecos, Caldeira de Ignivar (níveis 60–80) e Refúgio do Vale.
- Iluminação dinâmica, relógio persistente com ciclo de dia/noite, brasas, detalhes de cenário, brilho de loot e armas refinadas, ataques telegrafados. Trilha sonora original sintetizada (script em `tools/compose_music.py`) e efeitos de áudio; silencie no Menu.
- Nove técnicas secundárias avançadas (nível 20, maestria 10, graduação 3 na técnica anterior; liberação automática desde a 1.3.0). Cada uma tem cinco graduações. Use R ou o segundo botão na tela. Esquiva em Shift ou botão Esquiva: gasta 25 de vigor, move até três tiles e oferece breve invulnerabilidade.
- Chefes entram em fúria abaixo de 50% de vida, aumentando dano, área e frequência de habilidades.
- Equipamentos encontrados podem ter qualidade Fina, Excepcional ou Perfeita. A mochila continua agrupando por item-base e retém a melhor qualidade enquanto houver pelo menos um exemplar. Na cidade, refine até +10 usando ouro e fragmentos rúnicos.
- Banco para guardar moedas, seis contratos diários locais de materiais, bestiário e nove conquistas resgatáveis.
- Três mascotes com bônus diferentes, duas montarias que aceleram viagem fora de combate e oito cores de túnica.
- Com 750 moedas, adquira o Refúgio do Vale; acesse pela capital Vigília de Aurora. Quatro canteiros permitem cultivar ervas e mudas, com colheita após 60 segundos. Comércio e fabricação estão disponíveis em locais seguros.
- A migração do save 1.0.0 cria os campos e mapas novos sem apagar XP, itens ou pontos já investidos.

## Sistemas trazidos da versão 1.0.0

- **15 regiões conectadas**, incluindo Pântano dos Esquecidos, Porto da Maré, Deserto das Cinzas, Reino Subterrâneo, Ilhas Perdidas, Montanhas de Valdren, Vigília de Aurora, Terras do Eclipse, Cripta do Inverno e Cidadela da Bruma.
- **11 expedições** além da história do selo: caçadas, guia, chefes, troféus e recompensas. A Cidadela é a expedição final (nível recomendado 55–70).
- **132 itens**, oito graus de equipamento, nove maestrias (espada, escudo, arco, cajado, adaga, machado, lança, besta e espada grande), cajados elementais e três conjuntos de armadura/amuleto. Loot de equipamento, chance crítica e bônus de conjunto.
- **Talentos (sistema original substituído na 1.3.0)**: técnicas no nível 10 e maestria 5; graduação até 10. Cinco passivos adicionais.
- **Seis profissões**: mineração, lenhador, pesca, herbalismo, forja e alquimia. 54 receitas. Toque nos recursos para coletar; os recursos regeneram e patamares maiores exigem experiência. Fabrique em cidades seguras.
- **Três facções** na capital, reputação por atividade, recompensa única e benefício no grau 3. Adesão permanente.
- **Arte 2D original ampliada**: clima, partículas, água animada, detalhes de solo, novos monstros, recursos visíveis, armas equipadas e ataques de área telegrafados.
- **Atlas**: mapa local com exploração em neblina, rotas, regiões e nível recomendado.
- **Grupo online experimental gratuito**: até 4 jogadores, LAN ou conexão direta por UDP 24520. Não é um MMO com servidor persistente. A campanha, XP e loot são do anfitrião; visitantes usam avatares temporários e acompanham o anfitrião entre mapas. Para jogar pela internet, o anfitrião pode precisar habilitar encaminhamento de porta e firewall. Sem matchmaking, conta ou custo de servidor.
- **Saves**: versão 8, com migração de versões 1 a 7. Exporte um backup antes de reinstalar.

## Abrir no PC

Godot 4.7.2 → importar project.godot → F5. Primeiro fale com a Anciã Amara.

### Controles

- WASD/setas: movimento; Espaço: ataque; Q: técnica; R: técnica avançada; Shift: esquiva; E: interagir; B: mochila; J: diário; K: habilidades; M: atlas; P: profissões; F: facções; Esc: menu/fechar mochila; 1/2: poções; 3: runa preparada; T: tocha.
- Celular: toque no terreno para se mover; toque no NPC, inimigo, recurso ou loot para interagir. Use a barra inferior para poderes e consumíveis. Menu abre atlas, profissões, facções, banco e contratos, companheiros, propriedade, bestiário, registro de caçada, combate elemental e grupo online.
- Coop: anfitrião abre Menu → Grupo online → Hospedar aventura. Visitantes digitam o IP apresentado e entram. O visitante não altera nem substitui seu save local.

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
godot --headless --script tests/test_quests.gd
godot --headless --script tests/test_interface.gd
godot --headless --script tests/test_touch_scroll.gd
godot --headless --script tests/test_progression.gd
godot --headless --script tests/test_coop.gd -- --host &
godot --headless --script tests/test_coop.gd
```

Testes automatizados das 14 missões completas, migração de missões antigas, categorias da mochila, pausa solo, barra de poderes em três tamanhos de tela, tochas, recarga de poções, mapas, passagens, recursos, loot, missões, equipamentos, XP, talentos, profissões, facções, técnicas avançadas, esquiva, banco, contratos, propriedade, cultivo, mascotes, conquistas, migração de saves e comunicação cooperativa entre dois processos. A compilação Android verifica a assinatura. Testes de visualização e desempenho em aparelho físico ainda são necessários.

## Estrutura

- game/content.gd: mundo, itens, receitas, facções e missões.
- game/model.gd: simulação e saves.
- game/world_view.gd: arte, clima e renderização.
- game/map_view.gd: atlas.
- game/game_ui.gd: interface.
- game/network.gd: cooperação direta.
- boot/launcher.gd: atualizações, cache e fallback offline.
