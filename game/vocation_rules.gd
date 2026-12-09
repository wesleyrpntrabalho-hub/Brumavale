extends RefCounted
## Pacote 2: catálogo candidato, ainda não conectado ao combate publicado.
## IDs internos legados são mantidos para compatibilidade de saves e rede.
const CLASSES={"guardian":{"name":"Guerreiro","weapons":["sword","greatsword","axe"]},"scout":{"name":"Arqueiro","weapons":["bow","crossbow"]},"mystic":{"name":"Mago","weapons":["staff","wand"]}}
const RACE_ATTRIBUTES={"human":[3,3,4,3,3],"sylvan":[3,3,4,5,2],"forgekin":[5,4,3,1,5],"veiled":[2,3,4,5,2],"tideborn":[4,3,4,3,3],"astral":[2,2,5,3,2],"orc":[5,5,2,3,5],"goblin":[2,2,3,5,2],"troll":[5,4,2,2,4],"undead":[3,3,5,3,3],"dragonkin":[4,4,4,2,4],"demon":[4,4,5,3,3]}
const ATTRIBUTES=["vida","forca","magia","agilidade","resistencia"]
const LEVELS=[1,5,10,20,35]
const COSTS=[7,12,16,24,34]
const COOLDOWNS=[3.5,5.0,8.0,12.0,18.0]
const SHAPES=["target","self","self_circle","target_circle","line","cone","chain"]
# name, element, geometry, reach, radius, damage factor, behavior
const CATALOG={
  "human": {
    "guardian": [
      [
        "Corte pesado",
        "physical",
        "target",
        1,
        0,
        1.55,
        "heavy"
      ],
      [
        "Corte flamejante",
        "fire",
        "target",
        1,
        0,
        1.65,
        "burn"
      ],
      [
        "Investida",
        "physical",
        "target",
        3,
        0,
        1.65,
        "dash"
      ],
      [
        "Redemoinho de aço",
        "physical",
        "self_circle",
        0,
        2,
        1.85,
        "damage"
      ],
      [
        "Lâmina da tempestade",
        "lightning",
        "cone",
        3,
        0,
        2.3,
        "shock"
      ]
    ],
    "scout": [
      [
        "Disparo preciso",
        "physical",
        "target",
        5,
        0,
        1.45,
        "precise"
      ],
      [
        "Flecha incendiária",
        "fire",
        "target",
        5,
        0,
        1.6,
        "burn"
      ],
      [
        "Flecha congelante",
        "ice",
        "target",
        5,
        0,
        1.65,
        "slow"
      ],
      [
        "Disparo múltiplo",
        "physical",
        "cone",
        5,
        0,
        1.7,
        "damage"
      ],
      [
        "Chuva elemental",
        "fire",
        "target_circle",
        5,
        2,
        2.1,
        "damage"
      ]
    ],
    "mystic": [
      [
        "Bola de fogo",
        "fire",
        "target",
        4,
        0,
        1.5,
        "burn"
      ],
      [
        "Lança de gelo",
        "ice",
        "line",
        4,
        0,
        1.6,
        "slow"
      ],
      [
        "Corrente elétrica",
        "lightning",
        "chain",
        4,
        2,
        1.65,
        "chain"
      ],
      [
        "Barreira arcana",
        "light",
        "self",
        0,
        0,
        0,
        "guard"
      ],
      [
        "Meteoro",
        "fire",
        "target_circle",
        4,
        2,
        2.3,
        "burn"
      ]
    ]
  },
  "orc": {
    "guardian": [
      [
        "Golpe brutal",
        "physical",
        "target",
        1,
        0,
        1.7,
        "heavy"
      ],
      [
        "Fúria",
        "physical",
        "self",
        0,
        0,
        0,
        "rage"
      ],
      [
        "Investida selvagem",
        "physical",
        "target",
        3,
        0,
        1.8,
        "dash"
      ],
      [
        "Terremoto",
        "earth",
        "self_circle",
        0,
        2,
        1.85,
        "stun"
      ],
      [
        "Carnificina",
        "physical",
        "cone",
        2,
        0,
        2.4,
        "damage"
      ]
    ],
    "scout": [
      [
        "Disparo carregado",
        "physical",
        "target",
        5,
        0,
        1.65,
        "charged"
      ],
      [
        "Flecha gigante",
        "physical",
        "target",
        5,
        0,
        1.8,
        "knockback"
      ],
      [
        "Disparo perfurante",
        "physical",
        "line",
        5,
        0,
        1.7,
        "pierce"
      ],
      [
        "Saraivada",
        "physical",
        "cone",
        5,
        0,
        1.8,
        "damage"
      ],
      [
        "Flecha devastadora",
        "earth",
        "target_circle",
        5,
        2,
        2.25,
        "damage"
      ]
    ],
    "mystic": [
      [
        "Punho de pedra",
        "earth",
        "target",
        1,
        0,
        1.75,
        "heavy"
      ],
      [
        "Erguer rocha",
        "earth",
        "target",
        3,
        0,
        1.65,
        "stun"
      ],
      [
        "Raio tribal",
        "lightning",
        "line",
        3,
        0,
        1.75,
        "shock"
      ],
      [
        "Mão colossal",
        "earth",
        "target_circle",
        3,
        1,
        1.9,
        "stun"
      ],
      [
        "Fúria ancestral",
        "lightning",
        "self_circle",
        0,
        2,
        2.3,
        "shock"
      ]
    ]
  },
  "undead": {
    "guardian": [
      [
        "Corte necrótico",
        "shadow",
        "target",
        1,
        0,
        1.5,
        "damage"
      ],
      [
        "Drenagem vital",
        "shadow",
        "target",
        1,
        0,
        1.65,
        "leech"
      ],
      [
        "Armadura de ossos",
        "shadow",
        "self",
        0,
        0,
        0,
        "guard"
      ],
      [
        "Golpe ceifador",
        "shadow",
        "cone",
        2,
        0,
        1.9,
        "damage"
      ],
      [
        "Cavaleiro da morte",
        "shadow",
        "self",
        0,
        0,
        0,
        "form"
      ]
    ],
    "scout": [
      [
        "Flecha óssea",
        "physical",
        "target",
        5,
        0,
        1.45,
        "damage"
      ],
      [
        "Flecha amaldiçoada",
        "shadow",
        "target",
        5,
        0,
        1.6,
        "slow"
      ],
      [
        "Disparo devorador",
        "shadow",
        "target",
        5,
        0,
        1.75,
        "leech"
      ],
      [
        "Flecha espectral",
        "shadow",
        "line",
        5,
        0,
        1.85,
        "pierce"
      ],
      [
        "Legião de arqueiros",
        "shadow",
        "target_circle",
        5,
        2,
        2.15,
        "spectral_volley"
      ]
    ],
    "mystic": [
      [
        "Toque da morte",
        "shadow",
        "target",
        2,
        0,
        1.6,
        "damage"
      ],
      [
        "Invocar esqueleto",
        "shadow",
        "self",
        0,
        0,
        0,
        "summon_skeleton"
      ],
      [
        "Maldição da decadência",
        "poison",
        "target_circle",
        4,
        1,
        1.65,
        "slow"
      ],
      [
        "Roubo de alma",
        "shadow",
        "target",
        3,
        0,
        2,
        "leech"
      ],
      [
        "Exército dos mortos",
        "shadow",
        "self",
        0,
        0,
        0,
        "summon_army"
      ]
    ]
  },
  "dragonkin": {
    "guardian": [
      [
        "Corte dracônico",
        "fire",
        "target",
        1,
        0,
        1.6,
        "burn"
      ],
      [
        "Escamas endurecidas",
        "earth",
        "self",
        0,
        0,
        0,
        "guard"
      ],
      [
        "Rugido dracônico",
        "physical",
        "self_circle",
        0,
        1,
        1.4,
        "stun"
      ],
      [
        "Sopro do dragão",
        "fire",
        "cone",
        3,
        0,
        1.9,
        "burn"
      ],
      [
        "Avatar dracônico",
        "fire",
        "self",
        0,
        0,
        0,
        "form"
      ]
    ],
    "scout": [
      [
        "Flecha dracônica",
        "fire",
        "target",
        5,
        0,
        1.5,
        "burn"
      ],
      [
        "Flecha de escamas",
        "physical",
        "target",
        5,
        0,
        1.65,
        "pierce"
      ],
      [
        "Disparo vulcânico",
        "fire",
        "target_circle",
        5,
        1,
        1.7,
        "burn"
      ],
      [
        "Flecha de tempestade",
        "lightning",
        "line",
        5,
        0,
        1.8,
        "shock"
      ],
      [
        "Presa do dragão",
        "fire",
        "line",
        5,
        0,
        2.35,
        "pierce"
      ]
    ],
    "mystic": [
      [
        "Chama dracônica",
        "fire",
        "target",
        4,
        0,
        1.55,
        "burn"
      ],
      [
        "Sopro ancestral",
        "fire",
        "cone",
        3,
        0,
        1.7,
        "burn"
      ],
      [
        "Círculo vulcânico",
        "fire",
        "target_circle",
        4,
        1,
        1.8,
        "burn"
      ],
      [
        "Espírito dracônico",
        "fire",
        "line",
        4,
        0,
        2,
        "projection"
      ],
      [
        "Despertar ancestral",
        "lightning",
        "target_circle",
        4,
        2,
        2.35,
        "storm"
      ]
    ]
  },
  "sylvan": {
    "guardian": [
      [
        "Corte espinhoso",
        "earth",
        "target",
        1,
        0,
        1.5,
        "damage"
      ],
      [
        "Lâmina venenosa",
        "poison",
        "target",
        1,
        0,
        1.65,
        "poison"
      ],
      [
        "Armadura de casca",
        "earth",
        "self",
        0,
        0,
        0,
        "guard"
      ],
      [
        "Investida das raízes",
        "earth",
        "target",
        3,
        0,
        1.8,
        "root_dash"
      ],
      [
        "Fúria da floresta",
        "earth",
        "self_circle",
        0,
        2,
        2.15,
        "slow"
      ]
    ],
    "scout": [
      [
        "Disparo veloz",
        "physical",
        "target",
        5,
        0,
        1.4,
        "precise"
      ],
      [
        "Flecha tóxica",
        "poison",
        "target",
        5,
        0,
        1.6,
        "poison"
      ],
      [
        "Flecha enraizadora",
        "earth",
        "target",
        5,
        0,
        1.65,
        "root"
      ],
      [
        "Disparo ricocheteante",
        "physical",
        "chain",
        5,
        2,
        1.7,
        "chain"
      ],
      [
        "Chuva de espinhos",
        "earth",
        "target_circle",
        5,
        2,
        2.15,
        "damage"
      ]
    ],
    "mystic": [
      [
        "Chicote de raízes",
        "earth",
        "target",
        3,
        0,
        1.45,
        "pull"
      ],
      [
        "Esporos venenosos",
        "poison",
        "target_circle",
        4,
        1,
        1.55,
        "poison"
      ],
      [
        "Regeneração natural",
        "light",
        "self",
        0,
        0,
        0,
        "heal"
      ],
      [
        "Guardião da floresta",
        "earth",
        "self",
        0,
        0,
        0,
        "summon_wood"
      ],
      [
        "Ira da natureza",
        "earth",
        "target_circle",
        4,
        2,
        2.2,
        "root"
      ]
    ]
  },
  "forgekin": {
    "guardian": [
      [
        "Golpe esmagador",
        "physical",
        "target",
        1,
        0,
        1.65,
        "heavy"
      ],
      [
        "Pele de granito",
        "earth",
        "self",
        0,
        0,
        0,
        "guard"
      ],
      [
        "Impacto sísmico",
        "earth",
        "self_circle",
        0,
        1,
        1.65,
        "stun"
      ],
      [
        "Ruptura mineral",
        "earth",
        "target",
        1,
        0,
        1.9,
        "pierce"
      ],
      [
        "Colosso de pedra",
        "earth",
        "self",
        0,
        0,
        0,
        "form"
      ]
    ],
    "scout": [
      [
        "Disparo pesado",
        "physical",
        "target",
        5,
        0,
        1.6,
        "heavy"
      ],
      [
        "Flecha de cristal",
        "earth",
        "target",
        5,
        0,
        1.65,
        "pierce"
      ],
      [
        "Projétil fragmentado",
        "earth",
        "target_circle",
        5,
        1,
        1.6,
        "damage"
      ],
      [
        "Disparo de impacto",
        "physical",
        "target",
        5,
        0,
        1.9,
        "knockback"
      ],
      [
        "Bombardeio mineral",
        "earth",
        "target_circle",
        5,
        2,
        2.2,
        "damage"
      ]
    ],
    "mystic": [
      [
        "Projétil rochoso",
        "earth",
        "target",
        3,
        0,
        1.6,
        "heavy"
      ],
      [
        "Estacas minerais",
        "earth",
        "line",
        3,
        0,
        1.65,
        "damage"
      ],
      [
        "Muralha de pedra",
        "earth",
        "self",
        0,
        0,
        0,
        "wall"
      ],
      [
        "Golem de granito",
        "earth",
        "self",
        0,
        0,
        0,
        "summon_golem"
      ],
      [
        "Cataclismo tectônico",
        "earth",
        "target_circle",
        3,
        2,
        2.25,
        "stun"
      ]
    ]
  },
  "veiled": {
    "guardian": [
      [
        "Corte sombrio",
        "shadow",
        "target",
        1,
        0,
        1.5,
        "damage"
      ],
      [
        "Passo das sombras",
        "shadow",
        "target",
        3,
        0,
        1.45,
        "dash"
      ],
      [
        "Marca da execução",
        "shadow",
        "target",
        1,
        0,
        1.65,
        "mark"
      ],
      [
        "Lâmina fantasma",
        "shadow",
        "target",
        2,
        0,
        1.95,
        "pierce"
      ],
      [
        "Dança da penumbra",
        "shadow",
        "self_circle",
        0,
        2,
        2.15,
        "damage"
      ]
    ],
    "scout": [
      [
        "Disparo silencioso",
        "physical",
        "target",
        5,
        0,
        1.45,
        "precise"
      ],
      [
        "Flecha sombria",
        "shadow",
        "target",
        5,
        0,
        1.6,
        "damage"
      ],
      [
        "Camuflagem",
        "shadow",
        "self",
        0,
        0,
        0,
        "evade"
      ],
      [
        "Disparo fantasma",
        "shadow",
        "line",
        5,
        0,
        1.85,
        "pierce"
      ],
      [
        "Execução da penumbra",
        "shadow",
        "target",
        5,
        0,
        2.35,
        "execute"
      ]
    ],
    "mystic": [
      [
        "Esfera sombria",
        "shadow",
        "target",
        4,
        0,
        1.5,
        "damage"
      ],
      [
        "Manto da escuridão",
        "shadow",
        "self",
        0,
        0,
        0,
        "evade"
      ],
      [
        "Aprisionamento sombrio",
        "shadow",
        "target",
        4,
        0,
        1.6,
        "root"
      ],
      [
        "Clone da penumbra",
        "shadow",
        "self",
        0,
        0,
        0,
        "summon_clone"
      ],
      [
        "Eclipse",
        "shadow",
        "target_circle",
        4,
        2,
        2.15,
        "zone"
      ]
    ]
  },
  "tideborn": {
    "guardian": [
      [
        "Corte da maré",
        "ice",
        "target",
        1,
        0,
        1.5,
        "damage"
      ],
      [
        "Lâmina congelante",
        "ice",
        "target",
        1,
        0,
        1.65,
        "slow"
      ],
      [
        "Armadura aquática",
        "ice",
        "self",
        0,
        0,
        0,
        "guard"
      ],
      [
        "Investida oceânica",
        "ice",
        "target",
        3,
        0,
        1.8,
        "dash_push"
      ],
      [
        "Fúria do oceano",
        "ice",
        "cone",
        3,
        0,
        2.15,
        "wave"
      ]
    ],
    "scout": [
      [
        "Flecha de pressão",
        "physical",
        "target",
        5,
        0,
        1.45,
        "damage"
      ],
      [
        "Flecha de gelo",
        "ice",
        "target",
        5,
        0,
        1.6,
        "slow"
      ],
      [
        "Disparo de correnteza",
        "ice",
        "target",
        5,
        0,
        1.7,
        "knockback"
      ],
      [
        "Flecha fragmentada de gelo",
        "ice",
        "target_circle",
        5,
        1,
        1.8,
        "slow"
      ],
      [
        "Tempestade oceânica",
        "ice",
        "target_circle",
        5,
        2,
        2.15,
        "wave"
      ]
    ],
    "mystic": [
      [
        "Jato de água",
        "ice",
        "target",
        4,
        0,
        1.5,
        "damage"
      ],
      [
        "Prisão de gelo",
        "ice",
        "target",
        4,
        0,
        1.6,
        "root"
      ],
      [
        "Água restauradora",
        "light",
        "self",
        0,
        0,
        0,
        "heal"
      ],
      [
        "Redemoinho",
        "ice",
        "target_circle",
        4,
        1,
        1.8,
        "pull"
      ],
      [
        "Tsunami",
        "ice",
        "cone",
        4,
        0,
        2.25,
        "wave"
      ]
    ]
  },
  "astral": {
    "guardian": [
      [
        "Corte estelar",
        "light",
        "target",
        1,
        0,
        1.5,
        "damage"
      ],
      [
        "Golpe gravitacional",
        "earth",
        "target",
        1,
        0,
        1.65,
        "slow"
      ],
      [
        "Armadura orbital",
        "light",
        "self",
        0,
        0,
        0,
        "guard"
      ],
      [
        "Ruptura espacial",
        "lightning",
        "line",
        3,
        0,
        1.85,
        "pierce"
      ],
      [
        "Supernova",
        "light",
        "self_circle",
        0,
        2,
        2.2,
        "damage"
      ]
    ],
    "scout": [
      [
        "Flecha estelar",
        "light",
        "target",
        5,
        0,
        1.45,
        "damage"
      ],
      [
        "Disparo gravitacional",
        "earth",
        "target",
        5,
        0,
        1.65,
        "pull"
      ],
      [
        "Flecha orbital",
        "light",
        "chain",
        5,
        2,
        1.65,
        "chain"
      ],
      [
        "Constelação",
        "light",
        "target_circle",
        5,
        1,
        1.8,
        "mark"
      ],
      [
        "Chuva de cometas",
        "lightning",
        "target_circle",
        5,
        2,
        2.25,
        "damage"
      ]
    ],
    "mystic": [
      [
        "Pulso arcano",
        "lightning",
        "target",
        4,
        0,
        1.5,
        "damage"
      ],
      [
        "Distorção gravitacional",
        "earth",
        "target_circle",
        4,
        1,
        1.6,
        "slow"
      ],
      [
        "Teletransporte",
        "light",
        "self",
        3,
        0,
        0,
        "teleport"
      ],
      [
        "Colapso estelar",
        "earth",
        "target_circle",
        4,
        1,
        1.85,
        "pull"
      ],
      [
        "Buraco negro",
        "shadow",
        "target_circle",
        4,
        2,
        2.2,
        "gravity_zone"
      ]
    ]
  },
  "goblin": {
    "guardian": [
      [
        "Corte rápido",
        "physical",
        "target",
        1,
        0,
        1.4,
        "precise"
      ],
      [
        "Lâmina ácida",
        "poison",
        "target",
        1,
        0,
        1.6,
        "poison"
      ],
      [
        "Bomba de fumaça",
        "shadow",
        "self",
        0,
        0,
        0,
        "evade"
      ],
      [
        "Ataque oportunista",
        "physical",
        "target",
        1,
        0,
        1.85,
        "execute"
      ],
      [
        "Frenesi alquímico",
        "poison",
        "self",
        0,
        0,
        0,
        "rage"
      ]
    ],
    "scout": [
      [
        "Disparo rápido",
        "physical",
        "target",
        5,
        0,
        1.4,
        "precise"
      ],
      [
        "Flecha explosiva",
        "fire",
        "target_circle",
        5,
        1,
        1.55,
        "burn"
      ],
      [
        "Armadilha mecânica",
        "physical",
        "target",
        4,
        0,
        1.55,
        "trap"
      ],
      [
        "Disparo corrosivo",
        "poison",
        "line",
        5,
        0,
        1.8,
        "poison"
      ],
      [
        "Bombardeio goblin",
        "fire",
        "target_circle",
        5,
        2,
        2.2,
        "damage"
      ]
    ],
    "mystic": [
      [
        "Frasco ácido",
        "poison",
        "target",
        4,
        0,
        1.45,
        "poison"
      ],
      [
        "Gás tóxico",
        "poison",
        "target_circle",
        4,
        1,
        1.55,
        "zone"
      ],
      [
        "Elixir instável",
        "light",
        "self",
        0,
        0,
        0,
        "elixir"
      ],
      [
        "Autômato",
        "earth",
        "self",
        0,
        0,
        0,
        "summon_machine"
      ],
      [
        "Reação em cadeia",
        "fire",
        "chain",
        4,
        2,
        2.2,
        "chain"
      ]
    ]
  },
  "troll": {
    "guardian": [
      [
        "Pancada selvagem",
        "physical",
        "target",
        1,
        0,
        1.65,
        "heavy"
      ],
      [
        "Regeneração acelerada",
        "earth",
        "self",
        0,
        0,
        0,
        "heal"
      ],
      [
        "Corte dilacerante",
        "physical",
        "target",
        1,
        0,
        1.75,
        "bleed"
      ],
      [
        "Esmagamento",
        "earth",
        "self_circle",
        0,
        1,
        1.9,
        "stun"
      ],
      [
        "Instinto primitivo",
        "physical",
        "self",
        0,
        0,
        0,
        "rage"
      ]
    ],
    "scout": [
      [
        "Flecha pesada",
        "physical",
        "target",
        5,
        0,
        1.6,
        "heavy"
      ],
      [
        "Flecha pantanosa",
        "earth",
        "target",
        5,
        0,
        1.6,
        "slow"
      ],
      [
        "Flecha infecciosa",
        "poison",
        "target",
        5,
        0,
        1.7,
        "poison"
      ],
      [
        "Disparo dilacerante",
        "physical",
        "line",
        5,
        0,
        1.8,
        "bleed"
      ],
      [
        "Chuva pestilenta",
        "poison",
        "target_circle",
        5,
        2,
        2.15,
        "zone"
      ]
    ],
    "mystic": [
      [
        "Cuspe ácido",
        "poison",
        "target",
        3,
        0,
        1.5,
        "poison"
      ],
      [
        "Lama aprisionadora",
        "earth",
        "target",
        3,
        0,
        1.6,
        "root"
      ],
      [
        "Ritual regenerativo",
        "earth",
        "self",
        0,
        0,
        0,
        "heal"
      ],
      [
        "Totem do pântano",
        "poison",
        "target_circle",
        3,
        1,
        1.75,
        "zone"
      ],
      [
        "Pântano vivo",
        "poison",
        "target_circle",
        3,
        2,
        2.15,
        "zone"
      ]
    ]
  },
  "demon": {
    "guardian": [
      [
        "Corte infernal",
        "fire",
        "target",
        1,
        0,
        1.6,
        "burn"
      ],
      [
        "Sacrifício de sangue",
        "shadow",
        "self",
        0,
        0,
        0,
        "sacrifice"
      ],
      [
        "Correntes infernais",
        "shadow",
        "target",
        3,
        0,
        1.65,
        "pull"
      ],
      [
        "Marca da corrupção",
        "shadow",
        "target",
        1,
        0,
        1.9,
        "mark"
      ],
      [
        "Metamorfose demoníaca",
        "shadow",
        "self",
        0,
        0,
        0,
        "form"
      ]
    ],
    "scout": [
      [
        "Flecha infernal",
        "fire",
        "target",
        5,
        0,
        1.5,
        "burn"
      ],
      [
        "Flecha de sangue",
        "shadow",
        "target",
        5,
        0,
        1.6,
        "leech"
      ],
      [
        "Disparo amaldiçoado",
        "shadow",
        "target",
        5,
        0,
        1.7,
        "slow"
      ],
      [
        "Flecha corruptora",
        "shadow",
        "chain",
        5,
        2,
        1.8,
        "chain"
      ],
      [
        "Chuva do inferno",
        "fire",
        "target_circle",
        5,
        2,
        2.2,
        "burn"
      ]
    ],
    "mystic": [
      [
        "Orbe infernal",
        "fire",
        "target",
        4,
        0,
        1.55,
        "burn"
      ],
      [
        "Correntes do abismo",
        "shadow",
        "target",
        4,
        0,
        1.65,
        "pull"
      ],
      [
        "Possessão",
        "shadow",
        "target",
        3,
        0,
        0,
        "possess"
      ],
      [
        "Portal infernal",
        "fire",
        "self",
        0,
        0,
        0,
        "summon_infernal"
      ],
      [
        "Apocalipse",
        "fire",
        "target_circle",
        4,
        2,
        2.25,
        "zone"
      ]
    ]
  }
}

static func available(race:String,class_id:String)->bool:
	return CATALOG.has(race) and CATALOG[race].has(class_id)

static func allows_weapon(class_id:String,branch:String)->bool:
	return branch in CLASSES.get(class_id,{}).get("weapons",[])

static func attributes(race:String)->Dictionary:
	var ratings:Array=RACE_ATTRIBUTES.get(race,[])
	var result:Dictionary={}
	for i in ratings.size():result[ATTRIBUTES[i]]=ratings[i]
	return result

static func skills(race:String,class_id:String)->Array:
	if not available(race,class_id):return []
	var result:Array=[]
	var entries:Array=CATALOG[race][class_id]
	for i in entries.size():
		var row:Array=entries[i]
		var delay:float=float(COOLDOWNS[i])
		if str(row[6]).begins_with("summon_"):delay=30.0 if i<4 else 55.0
		if row[6]=="possess":delay=35.0
		if row[6]=="form":delay=65.0
		if row[6] in ["guard","heal","evade","rage","elixir","sacrifice"]:delay=maxf(delay,12.0)
		if row[6]=="wall":delay=maxf(delay,16.0)
		if row[6]=="teleport":delay=maxf(delay,10.0)
		if row[6]=="spectral_volley":delay=maxf(delay,28.0)
		var cost:int=int(COSTS[i])
		if class_id=="mystic":cost=maxi(1,ceili(float(cost)*(1.0+(3-int(RACE_ATTRIBUTES[race][2]))*.08)))
		result.append({"id":"vocation_%s_%s_%d"%[race,class_id,i+1],"race":race,"class":class_id,"name":row[0],"element":row[1],"shape":row[2],"reach":row[3],"radius":row[4],"factor":row[5],"behavior":row[6],"level":LEVELS[i],"cost":cost,"delay":delay})
	return result

static func ability(race:String,class_id:String,id:String)->Dictionary:
	for spec in skills(race,class_id):
		if spec.id==id:return spec
	return {}

static func unlocked(race:String,class_id:String,level:int)->Array:
	return skills(race,class_id).filter(func(s):return int(s.level)<=level)

static func distance(a:Vector2i,b:Vector2i)->int:
	var d:Vector2i=(a-b).abs()
	return d.x+d.y

# Geometry is independent of damage, targeting permissions and line of sight.
# Caller must filter walls, allies, neutral mobs, map bounds and dead entities.
# Line/cone use the cardinal direction dominant in the aim vector.
static func direction(origin:Vector2i,aim:Vector2i)->Vector2i:
	var d:Vector2i=aim-origin
	if d==Vector2i.ZERO:return Vector2i.ZERO
	if absi(d.x)>=absi(d.y):return Vector2i(signi(d.x),0)
	return Vector2i(0,signi(d.y))

static func covers(spec:Dictionary,origin:Vector2i,aim:Vector2i,cell:Vector2i)->bool:
	var shape:String=str(spec.get("shape",""))
	var reach:int=int(spec.get("reach",0))
	var radius:int=int(spec.get("radius",0))
	if shape=="self":return cell==origin
	if shape=="self_circle":return cell!=origin and distance(origin,cell)<=radius
	if distance(origin,aim)>reach or aim==origin:return false
	if shape=="target" or shape=="chain":return cell==aim
	if shape=="target_circle":return cell!=origin and distance(aim,cell)<=radius
	var forward:Vector2i=direction(origin,aim)
	var offset:Vector2i=cell-origin
	var depth:int=offset.x*forward.x+offset.y*forward.y
	var lateral:int=absi(offset.x*forward.y-offset.y*forward.x)
	if depth<1 or depth+lateral>reach:return false
	if shape=="line":return lateral==0
	if shape=="cone":return lateral<=depth
	return false

# Stable, bounded grid footprint for a future visual telegraph and hit resolver.
# Chain jumps require a separate enemy-aware resolver.
static func footprint(spec:Dictionary,origin:Vector2i,aim:Vector2i,bounds:Rect2i)->Array[Vector2i]:
	var result:Array[Vector2i]=[]
	var reach:int=clampi(int(spec.get("reach",0)),0,8)
	var radius:int=clampi(int(spec.get("radius",0)),0,4)
	var limit:int=reach+radius
	var search:Rect2i=Rect2i(origin-Vector2i(limit,limit),Vector2i(limit*2+1,limit*2+1)).intersection(bounds)
	for y in range(search.position.y,search.end.y):
		for x in range(search.position.x,search.end.x):
			var cell:=Vector2i(x,y)
			if covers(spec,origin,aim,cell):result.append(cell)
	return result
