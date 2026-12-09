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
Second candidate change: hand anchors measured from the original four racial atlases, branch-specific weapon pivots, matching body deformation; alternate full silhouettes for a subset of non-specialist residents; active nearby NPC articulation and active creature articulation in mobile safe rendering. These are incremental improvements. Full replacement of character/creature atlas and genuinely new actor action drawings remain pending; visual review must not pretend otherwise.

Third candidate change: explicit bool type for casual NPC selection (Android compilation failure); cached alpha-preserving local detail contrast for hero and NPC sprites. Added hand-anchor, pivot and silhouette/alpha regression tests. Contrast refinement is deliberately bounded and is not a replacement for new painted sprites; the latter remain pending artistic production and review.
