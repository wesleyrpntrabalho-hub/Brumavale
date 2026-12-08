# Renascimento Visual — 1.65

Arte original de Brumavale criada a partir das três pranchas conceituais aprovadas: cenários, habitantes/criaturas e magias. Os PNGs são sprites e texturas de produção, **não** imagens estáticas de mapas. O motor os compõe com os mapas e entidades reais.

- props.png — 36 objetos, seis biomas: neve, dunas, brejo, bosque, cinzas, costa.
- architecture.png — 24 objetos de fortalezas, criptas, observatórios e forjas.
- surfaces.png — 36 superfícies contínuas, amostras de 128px.
- npcs.png — 36 modelos de profissão e raça, com pigmentos individuais aplicados no runtime.
- creatures_a/b/c.png — 84 espécies, complementando os seis sprites da Mina da v1.62. Movimento, reação, ataque e queda são animados pelo motor, não por quadros independentes para todas as espécies.
- magic.png — nove efeitos de magia em 192px, com partículas, círculos rúnicos, trilha, escala e luminosidade animadas.

Os atlas foram recortados da arte gerada e preparados por `tools/prepare_art_v165.py`, com transparência, limites de células e resolução adequada ao jogo. O perfil Android seguro mantém o limite de 384×384 por chunk e não cria luzes extras por magia.
