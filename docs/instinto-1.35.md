# Instinto — IA de combate 1.35.0

A IA anterior (matilha, pesado, atirador e caçador) continua a determinar o movimento e os ataques comuns; funções de família adicionam decisões locais. A atualização não muda os pontos de vida regionais nem a tabela de recompensas dos inimigos permanentes.

## Funções

| Família | Comportamento | Contra-jogo |
|---|---|---|
| Orc | Vanguarda ocupa flanco ou passagem ao xamã; arqueiro permanece a distância; xamã cura o aliado mais ferido elegível abaixo de 70% | Interromper a canalização de 1,2s; atacar curandeiro à distância ou separar a formação |
| Goblin | Batedor busca lado distinto do aliado; alquimista prepara área corrosiva por 1,15s, recarga de 9s | Mover-se para fora da área; usar parede e gargalo |
| Dragão | Sopro territorial de 1,5s nos comuns (recarga 10s); grandes dragões alternam padrões de corredor e asas | Ler as marcas e mudar de célula; não há reajuste de alvo |
| Morto-vivo | Necromantes e liches canalizam por 1,5s, com 18s de recarga; máximo de duas invocações por encontro | Interromper, matar o invocador ou esperar expiração; esqueleto atacável e sem recompensa |
| Predadores | Sob 35% de PV do jogador, lobos/raposas/feras perseguem com intervalo de movimento 22% menor e memória adicional de 2s | Curar, quebrar linha de visão, sair do território |
| Chefes | Roteiros ordenados, mudança aos 50%; chefes e guardiões de história ganham fase final aos 25% | Ataques ainda telegrafados; novos padrões não aumentam PV ou multiplicam dano globalmente |

As curas são limitadas a 10% dos PV máximos por canalização e a duas por encontro. Esqueletos têm 18% dos PV máximos do invocador, entre 40 e 600 PV, e 55% do dano regional ordinário antes da defesa. Uma invocação por necromante, máximo de três na região. Invocações não concedem recompensas ou crédito em missões, não podem ser possuídas e não alteram o array canônico de inimigos. Duração de 12s, desaparecem ao morrer o invocador, ao controlá-lo ou ao deixar seu território. Não sobrevivem a viagens ou carregamento.

## Verificação

O teste `tests/test_instinct.gd` exercita seleção de alvo da cura, dano e duração das invocações, limite global, cancelamento por atordoamento, flancos, colisões, veneno, formas de ataque congeladas, fases, limite territorial, persistência e ausência de recompensas duplicadas. Os testes anteriores permanecem na validação da publicação.

Limites: a vanguarda ocupa posições físicas, não intercepta automaticamente projéteis. A simulação tática e os ataques marcados continuam centrados no anfitrião; a cooperação direta mantém seu combate de visitante simplificado. O balanceamento de todas as composições de grupos e o desempenho em celulares ainda exigem sessões reais de jogo.
