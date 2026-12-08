# 1.66 — Animação e Forja

Pranchas originais produzidas com a ferramenta de imagem integrada a partir dos
atlas da 1.65. As células passam por recorte e preparação em
`tools/prepare_art_v166.py`:

- creature_poses: lobo, planta espinhosa, treant, revenant, golem rúnico e colosso de cristal; seis desenhos por linha (repouso, passo 1/2, ataque, dano, morte).
- npc_poses: ferreiro, taverneira, guarda, estudioso, agricultora, mercador; seis poses por linha (frente parada/andando, perfil parado/andando, costas, atividade).
- magic_phases: fogo, gelo, raio, necromancia, possessão, luz/cura, veneno, sombra e terra; quatro estágios distintos por efeito.
- gear: 36 modelos detalhados de armas, armaduras, escudos, acessórios e ferramentas de combate. `tools/build_gear_v166.py` usa o catálogo exportado de equipamentos para gerar inventory e equipped (194 células cada).

As páginas c1–c7 e n1–n3 completam as 90 espécies e 36 modelos de NPC.
Cada página contém seis linhas de seis poses. O recorte usa
`tools/prepare_pose_pages.py`, com escala constante por linha.
A arte clássica permanece disponível. O cache de páginas é limitado e
as texturas são carregadas conforme a necessidade.
