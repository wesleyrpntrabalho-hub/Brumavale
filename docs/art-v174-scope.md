# 1.74.0 — evolução visual, escopo aprovado
O candidato não é uma aprovação artística. Auditoria da 1.73.0 mostrou melhorias insuficientes. A entrega completa exige:
| Área | Implementação exigida | Evidência |
|---|---|---|
| Sprites | preservar arte detalhada; substituir somente após comparação de novos atlas com os anteriores | folhas e capturas de cada raça/espécie alterada |
| Animações | quadros individuais de antecipação, impacto e recuperação; caminhada e repouso distintos | sequências reais em ambos os perfis |
| Nitidez | nearest, contornos legíveis e proporções consistentes | capturas na escala real |
| NPCs | roupas e silhuetas próprias de profissão, raça e região, não só pigmentos | ruas habitadas, NPCs individuais |
| Armas | pontos de mão por direção e pose, pivôs específicos de arma e escudo | 4 direções, caminhada, ataque e conjuração |
| Magias | 8 quadros para cada uma das 9 famílias, formas diferentes | 3 instantes de cada família, desktop/mobile |
Primeira entrega deste escopo: novo atlas de 72 quadros em assets/world/art_v174/elemental_frames.svg, composto com a arte original; não muda hitbox, duração, dano ou alcance. A arte dos demais atores ainda precisa de trabalho adicional. Não publicar como pacote completo até validar os seis critérios. A nota de qualidade é revisão artística, não diferença de pixels. Não desativar testes nem contornar a trava.