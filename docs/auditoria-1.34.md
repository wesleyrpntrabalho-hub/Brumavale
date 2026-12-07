# Fundamentos — auditoria 1.34.0

## Escopo e método

Esta versão estabiliza os sistemas já existentes, sem introduzir novas classes, povos, deuses, arte-base ou regiões. Os testes correm com Godot em modo headless; são determinísticos quando utilizam aleatoriedade. As verificações de eficácia não substituem uma sessão completa de jogo em um dispositivo real.

| Verificação | Cobertura |
|---|---|
| Habilidades | 108 IDs únicos: 72 raciais, 12 dons, 24 supremas; mana, nível, choque, alcance, linha de visão, recarga, dano, cura, controle, efeitos elementais e exclusão de aliados |
| Começo do jogo | 36/36 vitórias contra a primeira criatura da Mina do Breu com personagem de nível 1, arma inicial, magias e atualização normal do motor; 11–16 segundos, nenhuma poção de vida usada na execução de referência |
| Progressão | As 12 raças alcançam nível 100 via função real de concessão de XP, crescimento de vida, mana e ataque, e restauração JSON do save; injeção de XP para auditoria, não uma medida do tempo de grind |
| Viagem | 12 trajetos da cidade natal à Vila do Vale e 12 retornos efetivamente percorridos; 92 destinos de portais e passagens validados em 43 mapas |
| Missões | Suítes existentes verificam campanha e 13 expedições, 37 missões locais, histórias opcionais, recompensas únicas e rastreamento; as derrotas simuladas dessas suítes testam progresso e recompensa, não a dificuldade de todas as lutas |

## Defeitos corrigidos

1. O dano de área não transmitia efeitos elementais aos alvos secundários. Os conjuradores local e cooperativo agora usam a mesma rotina, sem disparar o auxílio de companheiros repetidamente. O dano secundário mantém seu fator de 0,65.
2. Magias centradas no conjurador mostravam explosões sobre a presa. O efeito agora acompanha o centro real.
3. Uma guarda/evasão breve podia reduzir a duração de outra já ativa. Preserva-se o maior tempo restante.
4. Interagir sem apontar uma célula podia iniciar um ataque involuntário; o toque explícito em um inimigo continua selecionando e atacando.
5. Uma criatura possuída podia ser indicada no rastreador de caçadas; o objetivo volta a considerá-la apenas após o controle terminar.

## Limites

O teste de começo utiliza uma única criatura real e as três armas iniciais por raça, sem combate de grupo. Tempos variam com decisões e aleatoriedade. Não há estimativa de horas até nível 100, nem promessa de equilíbrio perfeito de todos os bosses e equipamentos. Nenhuma curva global foi alterada sem evidência. O próximo passo é testar encontros mais complexos e a inteligência dos inimigos na versão dedicada.
