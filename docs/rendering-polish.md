# Polimento de renderização — Brumavale

Esta alteração é exclusivamente visual. Não modifica regras, colisões, mapas lógicos, atributos, combate, economia, progressão, salvamento, rede ou controles.

## Técnicas e implementação

1. **Instanciamento e batching:** o mundo já usa chunks de terreno e cache LRU de texturas/props; os mesmos atlas compartilhados e nós de chunk continuam sendo reutilizados. A alteração não cria nós por tile nem muda a grade lógica.
2. **Materiais PBR 2D:** os atlas de cenário e monstros continuam usando `CanvasTexture` com mapas normais. O especular foi refinado com intensidade moderada para destacar relevo sem aparência plástica.
3. **Reflexo de água:** os reflexos locais existentes receberam camadas de ripple, variação temporal e pequenos glints especulares. É uma aproximação planar estilizada em 2D, não um segundo render pass de geometria.
4. **Brilho emissivo:** o bloom seletivo já existente foi ligeiramente reforçado, preservando amostragem nearest-neighbor e os limites de cor.
5. **Luz volumétrica:** os feixes existentes agora variam com o padrão de nuvens e uma máscara angular suave, mantendo o custo do shader limitado.
6. **Correção de cores:** o passe atmosférico aplica contraste, saturação e temperatura discretos conforme clima/horror regional. O ajuste não altera texturas-fonte nem dados persistidos.

## Compatibilidade e limites

- Mantém Godot 4.7 e renderer GL Compatibility.
- O caminho Android/safe-rendering mantém o fallback leve já existente; recursos de screen texture continuam desativados nesse perfil.
- Não há alteração de gameplay nem migração para 3D.
- Reflexo planar fisicamente correto exigiria renderização adicional de cena/viewport e custo de GPU maior; esta entrega mantém a solução 2D compatível com o projeto.

## Validação pendente

Executar a suíte Godot e o workflow de revisão visual no branch candidato, comparando desktop e Android. Não promover automaticamente para main; seguir `docs/visual-quality-gate.md`.
