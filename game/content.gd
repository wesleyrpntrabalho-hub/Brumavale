extends RefCounted

## Dados dos mapas, classes e itens de Brumavale.

const MAPS = {
	"village": {
		"id": "village",
		"name": "Vila do Vale",
		"subtitle": "Abrigo dos viajantes",
		"width": 36,
		"height": 26,
		"tiles": [
			"^TTT^TTT^TTT^TTT^TTT^TTT~~TT^TTT^TTT",
			"^.....^,.,T.....,^..T..,~~.,.^.,...T",
			"^,T^T,.,T.,^..,T..T...,~~..,^.,,^.,T",
			"T,...T,..^...T,.,..T.,,~~....,,..T,T",
			"^^...,^,...,o.....,.,,~~,.,..##.,..^",
			"^.T...b,.,....,.b,..^.~~.o,.#####.^T",
			"T..T.^,,..,,b.,.....,~~.,,...####..T",
			"^.....HHHHHH..,.HHHHH~~,,,.o.#>#.,TT",
			"^.T,..HHHHHH.::.HHHHH~~,,,..,.:b.,,^",
			"T,.^T.HHHHHH*::*HHHHH,~~,.HHH::.T.TT",
			"^.^..bWWDWWW*::.WDWWW,~~..HHH::.o,.T",
			"^T,.,o.*:::*.::,::*,b,.~~,HHH::,.,.T",
			"T,T.,.F.:::F::::::*F..,~*,WDW::..T^^",
			"^.....F.:::F::::::.F*.~~,**..::....T",
			"^..,:::::::::::::::::====:::::::.,.T",
			"T...:::::::::::::::::====:::::::.,TT",
			"^T...**b...*::::::.F,,.~~~~**,**..,^",
			"^..T,,HHHHH,*::FFFFF,..~~~~,FFF.T..T",
			"T^...,HHHHH..:***...b,~~~~.~,.,,.^TT",
			"^.T..,HHHHH,.::.*..o.,~~~~,..b.*..,T",
			"^.....WWDWW..::,.T...~~~~,~.o.....^^",
			"T..^,T....b,.::,..^,.~~....b,T.....T",
			"^....,.b....b::..T..,~~...,T..^.,,.T",
			"^.T.T.^...,,.::,....~~..T,,.^,.T.,.T",
			"T,.^...T.^....,,.^T.~~,.,,^....,^T,^",
			"T^^T^^T^^T^^T^^T^^T^~~^^T^^T^^T^^T^^"
		],
		"start": {
			"x": 14,
			"y": 14
		},
		"npcs": [
			{
				"id": "elder",
				"x": 14,
				"y": 10,
				"name": "Anciã Amara",
				"kind": "quest"
			},
			{
				"id": "merchant",
				"x": 9,
				"y": 13,
				"name": "Bento",
				"kind": "merchant"
			}
		],
		"enemies": [],
		"exits": [
			{
				"x": 30,
				"y": 7,
				"to": "cave",
				"spawn": {
					"x": 4,
					"y": 13
				}
			}
		]
	},
	"cave": {
		"id": "cave",
		"name": "Mina do Breu",
		"subtitle": "Túneis sob o vale",
		"width": 40,
		"height": 25,
		"tiles": [
			"########################################",
			"########################################",
			"########################################",
			"##############..x.######################",
			"############.c......####################",
			"###########.c......c.###################",
			"###########.x.....x.###########.....####",
			"#############.......#########...c....###",
			"##############....c##~~~~~##..x...x.c.##",
			"###########....!....#~~~~~~#.........c.#",
			"#########.xc........x.~~~~~..c.....!...#",
			"########.c.........c.~~~~~~.x..!..!..c.#",
			"######.......!......!~~~~~~!.c.........#",
			"###<..!...x.........========..........c#",
			"####................========...........#",
			"########.!..........!.~~~~~!....!.!....#",
			"#########..........x..~~~~~.......x!.c##",
			"##########..c..x.....#~~~~~........c.###",
			"##########x......!.c.#~~~~##.c..c...####",
			"##########..........###~~####.....######",
			"###########c......x.##########...#######",
			"############......######################",
			"#############...c#######################",
			"########################################",
			"########################################"
		],
		"start": {
			"x": 4,
			"y": 13
		},
		"npcs": [],
		"enemies": [
			{
				"id": "fungo-entrada",
				"type": "mushling",
				"x": 10,
				"y": 12
			},
			{
				"id": "fungo-camara",
				"type": "mushling",
				"x": 13,
				"y": 14
			},
			{
				"id": "rato-camara",
				"type": "rat",
				"x": 16,
				"y": 12
			},
			{
				"id": "fungo-norte",
				"type": "mushling",
				"x": 15,
				"y": 5
			},
			{
				"id": "rato-norte",
				"type": "rat",
				"x": 18,
				"y": 5
			},
			{
				"id": "fungo-sul",
				"type": "mushling",
				"x": 12,
				"y": 19
			},
			{
				"id": "rato-sul",
				"type": "rat",
				"x": 16,
				"y": 20
			},
			{
				"id": "sentinela-ponte",
				"type": "sentinel",
				"x": 28,
				"y": 12
			},
			{
				"id": "rato-lago",
				"type": "rat",
				"x": 29,
				"y": 17
			},
			{
				"id": "sentinela-leste",
				"type": "sentinel",
				"x": 32,
				"y": 9
			},
			{
				"id": "guardiao-bruma",
				"type": "warden",
				"x": 36,
				"y": 13
			}
		],
		"exits": [
			{
				"x": 3,
				"y": 13,
				"to": "village",
				"spawn": {
					"x": 30,
					"y": 8
				}
			}
		]
	}
}

const BLOCKED_TILES = "~T^HWD#Fbocx"

const CLASSES = {
	"guardian": {
		"name": "Guardião",
		"description": "Luta de perto e aguenta mais golpes.",
		"hp": 112,
		"mana": 34,
		"damage": 10,
		"armor": 3,
		"range": 1,
		"attackDelay": 0.68,
		"weapon": "sword",
		"skillName": "Golpe de escudo",
		"skillDescription": "Causa dano e atordoa o alvo por dois segundos.",
		"skillCost": 11,
		"skillDelay": 4
	},
	"scout": {
		"name": "Batedor",
		"description": "Dispara à distância e ataca mais rápido.",
		"hp": 88,
		"mana": 45,
		"damage": 9,
		"armor": 1,
		"range": 3,
		"attackDelay": 0.53,
		"weapon": "bow",
		"skillName": "Tiro perfurante",
		"skillDescription": "Dispara a longa distância e reduz a velocidade do alvo.",
		"skillCost": 13,
		"skillDelay": 3.7
	},
	"mystic": {
		"name": "Místico",
		"description": "Usa magia à distância e atinge grupos de inimigos.",
		"hp": 79,
		"mana": 73,
		"damage": 12,
		"armor": 0,
		"range": 3,
		"attackDelay": 0.81,
		"weapon": "staff",
		"skillName": "Pulso arcano",
		"skillDescription": "Atinge o alvo e os inimigos próximos com energia arcana.",
		"skillCost": 19,
		"skillDelay": 4.3
	}
}

const ITEMS = {
	"sword": {
		"name": "Espada simples",
		"kind": "equipment",
		"slot": "weapon",
		"classId": "guardian",
		"attack": 3,
		"sell": 3,
		"icon": "sword",
		"description": "Uma lâmina curta de ferro."
	},
	"bow": {
		"name": "Arco de freixo",
		"kind": "equipment",
		"slot": "weapon",
		"classId": "scout",
		"attack": 3,
		"sell": 3,
		"icon": "bow",
		"description": "Um arco leve para a primeira caçada."
	},
	"staff": {
		"name": "Cajado de aprendiz",
		"kind": "equipment",
		"slot": "weapon",
		"classId": "mystic",
		"attack": 3,
		"sell": 3,
		"icon": "staff",
		"description": "Canaliza a magia do seu portador."
	},
	"vest": {
		"name": "Colete de linho",
		"kind": "equipment",
		"slot": "armor",
		"defense": 1,
		"sell": 2,
		"icon": "armor",
		"description": "Proteção leve para viajantes."
	},
	"mail": {
		"name": "Couraça do vigia",
		"kind": "equipment",
		"slot": "armor",
		"defense": 4,
		"buy": 42,
		"sell": 21,
		"icon": "armor",
		"description": "Couro rígido reforçado com anéis de cobre."
	},
	"ironblade": {
		"name": "Lâmina da vigília",
		"kind": "equipment",
		"slot": "weapon",
		"classId": "guardian",
		"attack": 8,
		"buy": 46,
		"sell": 23,
		"icon": "sword",
		"description": "Lâmina longa forjada em Brumavale."
	},
	"longbow": {
		"name": "Arco da vigília",
		"kind": "equipment",
		"slot": "weapon",
		"classId": "scout",
		"attack": 8,
		"buy": 46,
		"sell": 23,
		"icon": "bow",
		"description": "Madeira escura e corda trançada."
	},
	"runestaff": {
		"name": "Cajado da vigília",
		"kind": "equipment",
		"slot": "weapon",
		"classId": "mystic",
		"attack": 8,
		"buy": 46,
		"sell": 23,
		"icon": "staff",
		"description": "Seu cristal concentra energia arcana."
	},
	"health": {
		"name": "Poção de vida",
		"kind": "consumable",
		"heal": 48,
		"buy": 12,
		"sell": 5,
		"icon": "health",
		"description": "Recupera 48 pontos de vida."
	},
	"mana": {
		"name": "Poção de mana",
		"kind": "consumable",
		"mana": 38,
		"buy": 10,
		"sell": 4,
		"icon": "mana",
		"description": "Recupera 38 pontos de mana."
	},
	"spore": {
		"name": "Esporo luminoso",
		"kind": "material",
		"sell": 4,
		"icon": "spore",
		"description": "O brilho do esporo atrai compradores na vila."
	},
	"fang": {
		"name": "Presa da névoa",
		"kind": "material",
		"sell": 5,
		"icon": "fang",
		"description": "Presa afiada de um rato da névoa."
	},
	"shard": {
		"name": "Lasca de âmbar",
		"kind": "material",
		"sell": 8,
		"icon": "gem",
		"description": "Um fragmento encontrado nas galerias da mina."
	},
	"relic": {
		"name": "Selo de Brumavale",
		"kind": "quest",
		"icon": "gem",
		"description": "Prova da queda do Guardião da Bruma."
	}
}

const ENEMY_TYPES = {
	"mushling": {
		"name": "Cogumelo Errante",
		"hp": 25,
		"damage": 7,
		"xp": 17,
		"gold": 4,
		"drop": "spore",
		"radius": 4,
		"speed": 0.7,
		"respawn": 13
	},
	"rat": {
		"name": "Rato da Névoa",
		"hp": 34,
		"damage": 9,
		"xp": 21,
		"gold": 6,
		"drop": "fang",
		"radius": 5,
		"speed": 0.48,
		"respawn": 15
	},
	"sentinel": {
		"name": "Sentinela de Pedra",
		"hp": 73,
		"damage": 13,
		"xp": 44,
		"gold": 11,
		"drop": "shard",
		"radius": 5,
		"speed": 0.7,
		"respawn": 18
	},
	"warden": {
		"name": "Guardião da Bruma",
		"hp": 179,
		"damage": 19,
		"xp": 106,
		"gold": 32,
		"drop": "relic",
		"radius": 7,
		"speed": 0.69,
		"respawn": 0
	}
}

const SHOP_ITEMS = ["health","mana","mail","ironblade","longbow","runestaff"]
