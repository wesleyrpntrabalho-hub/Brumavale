# Brumavale 1.27.0 — Carne e Bruma

## 1. Projeto (Godot 4.7.2)
Em Project > Project Settings:
- Display > Window > Size: viewport 400 × 640 e janela desktop 1152 × 720.
- Stretch: canvas_items, expand, fractional. A interface e a área interativa se adaptam a retrato/paisagem. O mundo mantém a câmera em coordenadas inteiras; o zoom adaptativo pode ser fracionário, portanto não se promete escala 1:1 do pixel em todos os aparelhos.
- Rendering > Textures > Canvas Textures > Default Texture Filter: Nearest; atlas PNG lossless, sem mipmaps.
- Rendering > 2D > Snap: Snap 2D Transforms to Pixel ativo, Snap 2D Vertices to Pixel desligado. MSAA 2D desativado.
- Compatibility/OpenGL permanece em desktop e Android. Se a prioridade futura for escalonamento inteiro absoluto, experimentar viewport + integer dentro de um SubViewport separado do HUD antes de migrar; isso requer revalidar a câmera e a projeção do toque.

## 2. Iluminação
O mundo já usa CanvasModulate, PointLight2D e oclusores reutilizáveis. Os valores em game/world_view.gd são a fonte de verdade.
- PointLight2D: altura virtual 0,65; tocha #ffd09a, energia 1,14 com oscilação pequena, sombra #131a2985. PCF5 suave 1,4 desktop e None mobile; sombras móveis da tocha acesa desligadas para preservar a visibilidade.
- DirectionalLight2D: altura 0,45, rotação -35°, cor #c4d6e8, energia 0,045–0,100. Sem sombras direcionais infinitas. Desligada em cavernas e cinzas.
- LightOccluder2D: polígono fechado de quatro pontos aderente ao terreno sólido; máximo de 72 no desktop ou 28 no mobile. Não modificar colisões. Use máscaras de luz/sombra correspondentes (1 por padrão).
- CanvasTexture: diffuse é sempre o atlas original; normal separado, RGB X+/Y+/Z+, textura lossless, filtro nearest. Os mapas gerados por tools/generate_relief.py são aproximações por luminância, não relevos anatômicos pintados manualmente. Intensidade moderada. Para um sprite independente, Inspector > Texture > New CanvasTexture > Diffuse/Normal Map; atribuir o original e o mapa correspondente. Para materiais que exigirem reflexo seletivo, pintar mapa especular com áreas úmidas claras e pedra/roupa escuras. A versão atual usa reflexo uniforme moderado e glints próprios do sangue.

## 3. Pós-processamento
Na versão atual, o shader world-only assets/game/vale_atmosphere.gdshader combina bruma anterior, vinheta, grão, desaturação regional, aberração periférica e brilho de pixels claros saturados. Não se adiciona segundo leitor de tela, nem blur de cena inteira. O HUD está no CanvasLayer acima do mundo.
- Vila e casa: horror 0,08; áreas abertas 0,22; névoa/chuva 0,40; cavernas/cinzas 0,56; Eclipse/vazio/criptas 0,88.
- Aberração com um pixel de deslocamento físico, mistura máxima 0,22 no vermelho e 0,18 no azul, apenas bordas. Preserva o centro.
- Bloom aproximado LDR: quatro amostras a 2 pixels, contribuição 0,022 por amostra e limiar de brilho 0,66–0,94; apenas cores saturadas.
- Grão de 0,012–0,034, ancorado no mundo, atualizado a 5 Hz.
- Vinheta anterior preservada. Luz da tocha continua reduzindo a bruma local.

### Variante de laboratório WorldEnvironment (não ativada)
Caso seja aprovada uma migração de renderizador, em uma cópia de teste: usar Mobile ou Forward+, habilitar Rendering > Viewport > HDR 2D e reiniciar. Adicionar WorldEnvironment com Environment, Background Mode Canvas, Canvas Max Layer 0 (HUD no CanvasLayer 1); Glow Enabled; Blend Mode Additive, Intensity 0,35, Strength 0,70, Bloom 0,0, HDR Threshold 1,0, HDR Scale 1,0, Luminance Cap 2,0; começar com níveis 1 e 2, demais desligados. Em Compatibility o glow tem implementação e controles diferentes, e HDR 2D não está disponível. Não acumular glow nativo e o aproximado: desligar fine_glow no shader. Ajustar emissivos específicos (olhos, magias) com intensidade modulate ligeiramente acima de 1; garantir conversão correta de cores linear/sRGB antes de comparar paletas. Ajustes sugeridos: Brightness 1,0, Contrast 1,05, Saturation 0,87; desativar o grading do shader se aplicar este global. São pontos de partida, não ajustes validados no Android.

## 4. Shaders
- assets/game/vale_atmosphere.gdshader: pronto e ligado ao ColorRect BrumaEmCamadas. A leitura screen usa filter_nearest. Se houver outra passada leitora, inserir BackBufferCopy antes dela.
- assets/game/organic_blood.gdshader: padrões de pigmento quantizados, brilho úmido pulsante, freshness e opacity. Usar em ColorRect com ShaderMaterial e Mouse Filter Ignore. Pode ser aplicado a Sprite2D/tiles de efeito como material de sobreposição; não substitui os sprites difusos, pois gera o pigmento em UV. Para manchas sobre um sprite, pôr o efeito em sprite filho e limitar o desenho com máscara alfa.
- Sangue permanece por 40 s, escurece em 14 s, máximo de 32 por mapa. Construções, espectros e esqueletos selecionados não possuem sangue. Não faz parte do save.
- As gotas são desenhadas em pixels discretos no efeito de impacto existente; não são uma mecânica de dano.

## 5. Partículas
GPUParticles2D EsporosAtmosfericos: 36 partículas desktop e 18 mobile, lifetime 4 s, caixa 150 × 95 em unidades do mundo, gravidade -1,2 em Y, velocidade 2–6, textura sólida 2 × 2 com nearest.
- Cinzas: cor #b6a8a34a; esporos/poeira: #b8c7a348. Emissões desligadas na vila clara/locais sem atmosfera densa.
- Para novo efeito de respingo GPU: emissor one_shot, 8–12 partículas, lifetime 0,4 s, velocidade 15–28, gravidade Y 40, mini textura vermelha sem filtragem. Não usar emissores ilimitados nem deixar efeitos cobrirem avisos de combate.
- Para testar, mover pela Vila > Mina > Eclipse e comparar com tocha desligada/acesa em tela estreita e larga. Verificar alvos, vida, avisos, caminhos e legibilidade antes de intensificar a atmosfera.

Documentação oficial: https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html ; https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html ; https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html
