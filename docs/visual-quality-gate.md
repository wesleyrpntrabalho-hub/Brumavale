# Protocolo de qualidade gráfica — Brumavale

A partir deste commit, push em main cria um candidato, não uma release. A versão pública anterior permanece intacta. Não alterar a jogabilidade como parte da auditoria.

## Evidência
O mesmo fixture Godot é copiado para a versão publicada e o candidato. Mesma seed, personagem, câmera, posições, horário, perfis desktop e mobile; imagens do framebuffer real. Vila, mina, floresta, NPC, três momentos de combate, magia e equipamento. Artefato visual-review-<run_id> contém capturas, comparações lado a lado, diferenças e métricas. A auditoria inicial reproduz 1.68.2 → 1.70.0 → 1.71.0 → 1.72.0 → 1.73.0.
Métricas detectam alteração, não beleza. Nunca confundir diferenças de cor, HUD ou ruído com redesenho. Exigir novos recursos/quadros quando prometidos, verificar as folhas de sprites e comparar a ação quadro a quadro. Não atribuir nota automática.

## Aprovação humana
Após o candidato passar todos os testes, abrir o artefato do run no Actions e avaliar sprites (25%), animação (20%), identidade (20%), legibilidade (15%), profundidade (10%) e consistência (10%). Nota ponderada >=85, cada dimensão >=60; descrever mudanças reais, limitações e cenas afetadas. Exigir melhora visível na área prometida e não aceitar apenas filtro/zoom. Se não houver melhoria, corrigir antes de aprovar.
Executar Build Brumavale via Run workflow na main **sem mudar o commit**. Preencher review_run_id com o run já aprovado tecnicamente, review_scores como JSON de seis chaves (sprites, animation, identity, clarity, depth, consistency), review_focus com nomes das cenas efetivamente melhoradas (ex.: mobile-forest,desktop-forest), review_notes com observações concretas (mínimo 80 caracteres), incluindo limitações de dispositivo. A trava verifica SHA, branch, workflow, baseline, métricas, nota e Android. A execução refaz testes e exporta os instaladores antes de publicar; não há publicação por push.
Não usar a nota para fingir garantia estética. A emulação e o renderizador de software não substituem teste físico de FPS, memória e estabilidade. Preservar todos os testes existentes. Sem novo commit de gameplay ou número de versão para esta auditoria.
