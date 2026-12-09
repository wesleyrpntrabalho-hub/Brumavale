# Brumavale — identidade racial e vocações (Pacote 2, aprovado em 09/12/2026)
Documento de design, não configuração ativa. Implementar somente depois do Pacote 1 (1.75.0: resgate, diário, respawn, proporções e sprites). Não altera saves, gameplay ou assets por si só.

## Contrato de design
12 raças existentes × 3 classes (Guerreiro, Arqueiro, Mago) × 5 habilidades em ordem de progressão = 36 combinações e 180 habilidades propostas. Camadas: raça (atributos, afinidades e limites), classe (armas, estilo), especialização/habilidades (progressão). Armas ofensivas: Guerreiro — espadas e machados; Arqueiro — arcos e bestas; Mago — cajados e varinhas. Resolver compatibilidade de escudos, cura universal e especializações anteriores antes de migrar. Preservar saves, inventário, loot, dificuldade, orientação vertical e desempenho Android. Habilidades semelhantes são permitidas quando coerentes, mas não apenas recoloridas. Necromancia exclusiva dos mortos-vivos, possessão exclusiva dos demônios, gravidade dos astrais. Não liberar todos os poderes raciais para todas as classes. Limitar invocações, controle e cura para evitar XP infinito e trivialização de chefes. Magias em área com círculos, cones, linhas, ondas e explosões; efeitos claros e animados, alinhados à quadrícula. Níveis, custos, dano, recarga e números finais ainda pendentes de balanceamento. Arte aprovada como direção visual: pixel art dark fantasy, 36 silhuetas de classe e efeitos temáticos; pranchas conceituais ainda não equivalem a 180 assets isolados, validados e importáveis. Produzir sprites e quadros efetivos antes da implementação. Não introduzir linhagens dracônicas sem nova aprovação.

## Atributos relativos (vida/força/magia/agilidade/resistência, 1–5; provisórios)
Humanos 3/3/4/3/3; Silvanos 3/3/4/5/2; Pétreos 5/4/3/1/5; Velados 2/3/4/5/2; Mareanos 4/3/4/3/3; Astrais 2/2/5/3/2; Orcs 5/5/2/3/5; Goblins 2/2/3/5/2; Trolls 5/4/2/2/4; Mortos-vivos 3/3/5/3/3; Dracônicos 4/4/4/2/4; Demônios 4/4/5/3/3. Compensar vantagens por custos, alcance, recargas, vulnerabilidades e velocidade; nenhuma raça deve dominar todas as demais.

## Humanos — elementos, versatilidade
- Guerreiro: Corte pesado (alvo), Corte flamejante (queimadura), Investida (avanço), Redemoinho de aço (área), Lâmina da tempestade (cortes elétricos).
- Arqueiro: Disparo preciso, Flecha incendiária, Flecha congelante, Disparo múltiplo, Chuva elemental (área).
- Mago: Bola de fogo, Lança de gelo, Corrente elétrica (salta), Barreira arcana, Meteoro (explosão em área).
## Silvanos — natureza, mobilidade, veneno; vulneráveis ao fogo
- Guerreiro: Corte espinhoso, Lâmina venenosa, Armadura de casca, Investida das raízes (imobiliza), Fúria da floresta (espinhos em área).
- Arqueiro: Disparo veloz, Flecha tóxica, Flecha enraizadora, Disparo ricocheteante, Chuva de espinhos (área).
- Mago: Chicote de raízes (puxa), Esporos venenosos (nuvem), Regeneração natural, Guardião da floresta (elemental temporário), Ira da natureza (raízes e espinhos em área).
## Pétreos — resistência mineral, lentidão
- Guerreiro: Golpe esmagador, Pele de granito, Impacto sísmico (área), Ruptura mineral (reduz armadura), Colosso de pedra (forma defensiva).
- Arqueiro: Disparo pesado, Flecha de cristal (penetração), Projétil fragmentado (estilhaços), Disparo de impacto (empurra), Bombardeio mineral (área).
- Mago: Projétil rochoso, Estacas minerais, Muralha de pedra, Golem de granito (defensivo), Cataclismo tectônico (área).
## Velados — sombra, furtividade, baixa resistência física
- Guerreiro: Corte sombrio, Passo das sombras, Marca da execução, Lâmina fantasma (ignora defesa), Dança da penumbra (cortes entre inimigos).
- Arqueiro: Disparo silencioso, Flecha sombria, Camuflagem, Disparo fantasma (linha), Execução da penumbra (alvo marcado e enfraquecido).
- Mago: Esfera sombria, Manto da escuridão, Aprisionamento sombrio, Clone da penumbra (distração), Eclipse (dano periódico em área).
## Mareanos — água, gelo, cura; vulneráveis a eletricidade
- Guerreiro: Corte da maré, Lâmina congelante, Armadura aquática, Investida oceânica (empurra), Fúria do oceano (ondas).
- Arqueiro: Flecha de pressão, Flecha de gelo, Disparo de correnteza, Flecha fragmentada de gelo, Tempestade oceânica (área).
- Mago: Jato de água, Prisão de gelo, Água restauradora, Redemoinho (atrai), Tsunami (onda).
## Astrais — gravidade, energia cósmica; baixa resistência física
- Guerreiro: Corte estelar, Golpe gravitacional, Armadura orbital, Ruptura espacial (alcance), Supernova (área).
- Arqueiro: Flecha estelar, Disparo gravitacional (atrai), Flecha orbital, Constelação (marca alvos), Chuva de cometas (área).
- Mago: Pulso arcano, Distorção gravitacional (lentidão em área), Teletransporte curto, Colapso estelar (agrupa), Buraco negro (atração e dano contínuo).
## Orcs — vida e força elevadas, afinidade mágica baixa; mago de batalha de curta/média distância
- Guerreiro: Golpe brutal, Fúria, Investida selvagem, Terremoto (área próxima), Carnificina.
- Arqueiro: Disparo carregado, Flecha gigante (empurra), Disparo perfurante, Saraivada, Flecha devastadora (área).
- Mago: Punho de pedra, Erguer rocha, Raio tribal, Mão colossal (esmagamento), Fúria ancestral (pedras e trovões em área).
## Goblins — engenharia e alquimia, pouca vida e força
- Guerreiro: Corte rápido, Lâmina ácida, Bomba de fumaça, Ataque oportunista, Frenesi alquímico.
- Arqueiro: Disparo rápido, Flecha explosiva, Armadilha mecânica, Disparo corrosivo, Bombardeio goblin.
- Mago: Frasco ácido, Gás tóxico (área), Elixir instável, Autômato temporário, Reação em cadeia (explosões).
## Trolls — regeneração e pântano, lentidão; fogo reduz regeneração
- Guerreiro: Pancada selvagem, Regeneração acelerada, Corte dilacerante, Esmagamento (área), Instinto primitivo.
- Arqueiro: Flecha pesada, Flecha pantanosa, Flecha infecciosa, Disparo dilacerante, Chuva pestilenta (área).
- Mago: Cuspe ácido, Lama aprisionadora, Ritual regenerativo, Totem do pântano (pulsos), Pântano vivo (terreno tóxico).
## Mortos-vivos — necromancia, resistência a veneno, vulnerabilidade sagrada
- Guerreiro: Corte necrótico, Drenagem vital, Armadura de ossos, Golpe ceifador, Cavaleiro da morte (forma).
- Arqueiro: Flecha óssea, Flecha amaldiçoada, Disparo devorador, Flecha espectral, Legião de arqueiros (saraivada por esqueletos temporários).
- Mago (necromante): Toque da morte, Invocar esqueleto, Maldição da decadência, Roubo de alma, Exército dos mortos (grupo limitado temporário).
## Dracônicos — sangue ancestral, escamas, poderes elementais
- Guerreiro: Corte dracônico, Escamas endurecidas, Rugido dracônico, Sopro do dragão (cone), Avatar dracônico.
- Arqueiro: Flecha dracônica, Flecha de escamas, Disparo vulcânico, Flecha de tempestade, Presa do dragão (linha).
- Mago: Chama dracônica, Sopro ancestral (cone), Círculo vulcânico (área), Espírito dracônico (projeção), Despertar ancestral (tempestade).
## Demônios — corrupção, possessão, fogo profano, sacrifício; vulnerabilidade sagrada
- Guerreiro: Corte infernal, Sacrifício de sangue, Correntes infernais (puxa), Marca da corrupção, Metamorfose demoníaca.
- Arqueiro: Flecha infernal, Flecha de sangue, Disparo amaldiçoado, Flecha corruptora (propagação), Chuva do inferno (área).
- Mago: Orbe infernal, Correntes do abismo, Possessão (criatura comum elegível), Portal infernal (invocação temporária), Apocalipse (fenda persistente em área).
