extends RefCounted

## Conteúdo original e expansão de Brumavale.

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
			},
			{
				"x": 14,
				"y": 23,
				"to": "forest",
				"spawn": {
					"x": 3,
					"y": 12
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
	},
	"forest": {
		"id": "forest",
		"name": "Bosque da Névoa",
		"subtitle": "Níveis 4–8 · Trilha dos lenhadores",
		"width": 34,
		"height": 25,
		"tiles": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TT.T..b,o.b..,.......o...,......TT",
			"T.b...,,o.^....T.T.ob.b.,.^,..,..T",
			"T.,.,...b,...^...,.,b^,....,,....T",
			"T..,.,,..,..b.oo............,.,..T",
			"T....o..,^,..b......,,,..b...,...T",
			"T,..,..To...,.T.,:::::::::...,...T",
			"T.,......,.....,.:::::::::.......T",
			"T..,T..,,....::::::,..,,.T,..,..^T",
			"TT.,,........::::::,..........,..T",
			"T..,......,.^.,,,::::......b,....T",
			"T......::...:::::::::............T",
			"T......::...::::::::::::::::.....T",
			"T...:::::...::::::::::::::::.....T",
			"T..,,T......bo...::...,,..,.,....T",
			"T,,,b.....b,,,..o::...o....,ob,,TT",
			"To.,.,,.,......o.:::::::.....o,o.T",
			"T.,,,,.o,.,...::::::::::...,.^,,.T",
			"T^,.,T..o,,...:::::T.o.,.T...,,^.T",
			"T..T..,,...^..,,.::.,oo..^b......T",
			"T,,,,.^.,...,,..,::::::::::.....bT",
			"T...,..^..,,.....::::::::::...o..T",
			"T.,....,..........,o,..,,.,b.b.,.T",
			"T...^..,,......,..b^.b,.oo,,^,T,,T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT"
		],
		"start": {
			"x": 2,
			"y": 12
		},
		"npcs": [
			{
				"id": "ranger",
				"x": 5,
				"y": 11,
				"name": "Caçadora Liora",
				"kind": "quest"
			}
		],
		"enemies": [
			{
				"id": "forest-0",
				"type": "wolf",
				"x": 10,
				"y": 12
			},
			{
				"id": "forest-1",
				"type": "wolf",
				"x": 11,
				"y": 8
			},
			{
				"id": "forest-2",
				"type": "wolf",
				"x": 12,
				"y": 17
			},
			{
				"id": "forest-3",
				"type": "wolf",
				"x": 18,
				"y": 5
			},
			{
				"id": "forest-4",
				"type": "wolf",
				"x": 20,
				"y": 15
			},
			{
				"id": "forest-5",
				"type": "thorn",
				"x": 22,
				"y": 10
			},
			{
				"id": "forest-6",
				"type": "thorn",
				"x": 25,
				"y": 16
			},
			{
				"id": "forest-7",
				"type": "thorn",
				"x": 27,
				"y": 6
			},
			{
				"id": "forest-8",
				"type": "thorn",
				"x": 28,
				"y": 20
			},
			{
				"id": "forest-9",
				"type": "treant",
				"x": 29,
				"y": 12
			}
		],
		"exits": [
			{
				"x": 2,
				"y": 12,
				"to": "village",
				"spawn": {
					"x": 14,
					"y": 22
				}
			},
			{
				"x": 31,
				"y": 12,
				"to": "ruins",
				"spawn": {
					"x": 3,
					"y": 13
				}
			}
		],
		"theme": "village",
		"tint": "#bccda1"
	},
	"ruins": {
		"id": "ruins",
		"name": "Ruínas de Valdren",
		"subtitle": "Níveis 8–13 · Fortaleza esquecida",
		"width": 38,
		"height": 27,
		"tiles": [
			"######################################",
			"#...........x.##...........c.....xc..#",
			"#...........#.#..........#......#x...#",
			"#.#....#..##..xc...c...........x.....#",
			"#...x.x.c.x.#...#....c#.c#..........x#",
			"#...#...c#c............x...x........##",
			"#...........x.c......................#",
			"#........x......#....................#",
			"#......c..x.............#c.x.......#.#",
			"#.........x.......................cc.#",
			"#.cc.#...#.....x................x..x.#",
			"#.........#...............#x.........#",
			"#....................................#",
			"#....................................#",
			"#....................................#",
			"#c..#......#c....#....c..#........x..#",
			"#........c............c.........c...x#",
			"#.......##.....x.c.........xx........#",
			"#...............................#....#",
			"#.#..........................#......c#",
			"#..............................x..x..#",
			"#.#x......x..........................#",
			"#..#.....#.....cc.......x..#..xc.....#",
			"#......x.......c....c..........x...x.#",
			"#..............x.x.c......x..........#",
			"#......c....xx........c..x....c.c#...#",
			"######################################"
		],
		"start": {
			"x": 2,
			"y": 13
		},
		"npcs": [
			{
				"id": "scholar",
				"x": 5,
				"y": 12,
				"name": "Erudito Cael",
				"kind": "quest"
			}
		],
		"enemies": [
			{
				"id": "ruins-0",
				"type": "revenant",
				"x": 10,
				"y": 13
			},
			{
				"id": "ruins-1",
				"type": "revenant",
				"x": 12,
				"y": 8
			},
			{
				"id": "ruins-2",
				"type": "revenant",
				"x": 12,
				"y": 20
			},
			{
				"id": "ruins-3",
				"type": "revenant",
				"x": 18,
				"y": 5
			},
			{
				"id": "ruins-4",
				"type": "revenant",
				"x": 19,
				"y": 19
			},
			{
				"id": "ruins-5",
				"type": "runeguard",
				"x": 23,
				"y": 12
			},
			{
				"id": "ruins-6",
				"type": "runeguard",
				"x": 25,
				"y": 6
			},
			{
				"id": "ruins-7",
				"type": "runeguard",
				"x": 27,
				"y": 20
			},
			{
				"id": "ruins-8",
				"type": "runeguard",
				"x": 30,
				"y": 9
			},
			{
				"id": "ruins-9",
				"type": "colossus",
				"x": 33,
				"y": 13
			}
		],
		"exits": [
			{
				"x": 2,
				"y": 13,
				"to": "forest",
				"spawn": {
					"x": 30,
					"y": 12
				}
			},
			{
				"x": 35,
				"y": 13,
				"to": "crypt",
				"spawn": {
					"x": 3,
					"y": 13
				}
			}
		],
		"theme": "cave",
		"tint": "#c4b59d"
	},
	"crypt": {
		"id": "crypt",
		"name": "Cripta do Eclipse",
		"subtitle": "Níveis 13–20 · Santuário das sombras",
		"width": 40,
		"height": 27,
		"tiles": [
			"########################################",
			"#.....................c...x............#",
			"#....x...x.c.......#..........#....c.c.#",
			"##.....c#...c.....x.........x..#.#..#.c#",
			"#..x#..................................#",
			"#...#..x#.c....#.................x.....#",
			"#....c..x.....cxc......................#",
			"#...........................#.....x....#",
			"#.....xcx.................c.........#..#",
			"#....#.................................#",
			"#............#..x.#....................#",
			"##.....x..........#..........#.xx.#.c..#",
			"#.....................................##",
			"#......................................#",
			"#......................................#",
			"#.........................#c...c....##.#",
			"#..x.x..#.....c.........x...........c.##",
			"#..............x#............c....#....#",
			"#...c....c..x...........#..............#",
			"#...c..x...c...#..#.....#......x.....x.#",
			"#..c......x....x.........#.....#...c...#",
			"#c........#......................c.....#",
			"#...#...........................#....c.#",
			"#.c#....#..............#.........x...x##",
			"#..c....c..........x.....#.......x.....#",
			"#.#...#..x.c......#........xx..x..x...x#",
			"########################################"
		],
		"start": {
			"x": 2,
			"y": 13
		},
		"npcs": [
			{
				"id": "warden_npc",
				"x": 5,
				"y": 12,
				"name": "Vigia Seraph",
				"kind": "quest"
			}
		],
		"enemies": [
			{
				"id": "crypt-0",
				"type": "shade",
				"x": 10,
				"y": 13
			},
			{
				"id": "crypt-1",
				"type": "shade",
				"x": 11,
				"y": 7
			},
			{
				"id": "crypt-2",
				"type": "shade",
				"x": 13,
				"y": 21
			},
			{
				"id": "crypt-3",
				"type": "shade",
				"x": 18,
				"y": 6
			},
			{
				"id": "crypt-4",
				"type": "shade",
				"x": 20,
				"y": 18
			},
			{
				"id": "crypt-5",
				"type": "eclipse_guard",
				"x": 24,
				"y": 12
			},
			{
				"id": "crypt-6",
				"type": "eclipse_guard",
				"x": 27,
				"y": 5
			},
			{
				"id": "crypt-7",
				"type": "eclipse_guard",
				"x": 28,
				"y": 21
			},
			{
				"id": "crypt-8",
				"type": "eclipse_guard",
				"x": 33,
				"y": 9
			},
			{
				"id": "crypt-9",
				"type": "eclipse_lord",
				"x": 36,
				"y": 13
			}
		],
		"exits": [
			{
				"x": 2,
				"y": 13,
				"to": "ruins",
				"spawn": {
					"x": 34,
					"y": 13
				}
			}
		],
		"theme": "cave",
		"tint": "#bbadda"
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
		"attack": 3,
		"sell": 3,
		"icon": "sword",
		"description": "Uma lâmina curta de ferro.",
		"branch": "sword",
		"rarity": "Comum"
	},
	"bow": {
		"name": "Arco de freixo",
		"kind": "equipment",
		"slot": "weapon",
		"attack": 3,
		"sell": 3,
		"icon": "bow",
		"description": "Um arco leve para a primeira caçada.",
		"branch": "bow",
		"rarity": "Comum"
	},
	"staff": {
		"name": "Cajado de aprendiz",
		"kind": "equipment",
		"slot": "weapon",
		"attack": 3,
		"sell": 3,
		"icon": "staff",
		"description": "Canaliza a magia do seu portador.",
		"branch": "staff",
		"rarity": "Comum"
	},
	"vest": {
		"name": "Colete de linho",
		"kind": "equipment",
		"slot": "armor",
		"defense": 1,
		"sell": 2,
		"icon": "armor",
		"description": "Proteção leve para viajantes.",
		"rarity": "Comum"
	},
	"mail": {
		"name": "Couraça do vigia",
		"kind": "equipment",
		"slot": "armor",
		"defense": 4,
		"buy": 42,
		"sell": 21,
		"icon": "armor",
		"description": "Couro rígido reforçado com anéis de cobre.",
		"rarity": "Incomum"
	},
	"ironblade": {
		"name": "Lâmina da vigília",
		"kind": "equipment",
		"slot": "weapon",
		"attack": 8,
		"buy": 46,
		"sell": 23,
		"icon": "sword",
		"description": "Lâmina longa forjada em Brumavale.",
		"branch": "sword",
		"rarity": "Incomum"
	},
	"longbow": {
		"name": "Arco da vigília",
		"kind": "equipment",
		"slot": "weapon",
		"attack": 8,
		"buy": 46,
		"sell": 23,
		"icon": "bow",
		"description": "Madeira escura e corda trançada.",
		"branch": "bow",
		"rarity": "Incomum"
	},
	"runestaff": {
		"name": "Cajado da vigília",
		"kind": "equipment",
		"slot": "weapon",
		"attack": 8,
		"buy": 46,
		"sell": 23,
		"icon": "staff",
		"description": "Seu cristal concentra energia arcana.",
		"branch": "staff",
		"rarity": "Incomum"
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
	},
	"forest_token": {
		"name": "Coração do Bosque",
		"kind": "material",
		"icon": "gem",
		"sell": 5,
		"description": "Troféu de uma criatura lendária."
	},
	"ruins_token": {
		"name": "Selo de Valdren",
		"kind": "material",
		"icon": "gem",
		"sell": 5,
		"description": "Troféu de uma criatura lendária."
	},
	"crypt_token": {
		"name": "Fragmento do Eclipse",
		"kind": "material",
		"icon": "gem",
		"sell": 5,
		"description": "Troféu de uma criatura lendária."
	},
	"sword_1": {
		"name": "Espada do Bosque",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "sword",
		"attack": 10,
		"sell": 24,
		"level": 3,
		"mastery": 0,
		"rarity": "Incomum",
		"icon": "sword",
		"description": "Arma incomum de Brumavale. Requer nível 3 e maestria 0."
	},
	"bow_1": {
		"name": "Arco do Bosque",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "bow",
		"attack": 10,
		"sell": 24,
		"level": 3,
		"mastery": 0,
		"rarity": "Incomum",
		"icon": "bow",
		"description": "Arma incomum de Brumavale. Requer nível 3 e maestria 0."
	},
	"staff_1": {
		"name": "Cajado do Bosque",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "staff",
		"attack": 10,
		"sell": 24,
		"level": 3,
		"mastery": 0,
		"rarity": "Incomum",
		"icon": "staff",
		"description": "Arma incomum de Brumavale. Requer nível 3 e maestria 0."
	},
	"shield_1": {
		"name": "Escudo do Bosque",
		"kind": "equipment",
		"slot": "shield",
		"branch": "shield",
		"defense": 4,
		"sell": 24,
		"level": 3,
		"mastery": 0,
		"rarity": "Incomum",
		"icon": "armor",
		"description": "Usado com espada; concede defesa adicional."
	},
	"sword_2": {
		"name": "Espada de Valdren",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "sword",
		"attack": 17,
		"sell": 48,
		"level": 7,
		"mastery": 3,
		"rarity": "Raro",
		"icon": "sword",
		"description": "Arma raro de Brumavale. Requer nível 7 e maestria 3."
	},
	"bow_2": {
		"name": "Arco de Valdren",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "bow",
		"attack": 17,
		"sell": 48,
		"level": 7,
		"mastery": 3,
		"rarity": "Raro",
		"icon": "bow",
		"description": "Arma raro de Brumavale. Requer nível 7 e maestria 3."
	},
	"staff_2": {
		"name": "Cajado de Valdren",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "staff",
		"attack": 17,
		"sell": 48,
		"level": 7,
		"mastery": 3,
		"rarity": "Raro",
		"icon": "staff",
		"description": "Arma raro de Brumavale. Requer nível 7 e maestria 3."
	},
	"shield_2": {
		"name": "Escudo de Valdren",
		"kind": "equipment",
		"slot": "shield",
		"branch": "shield",
		"defense": 7,
		"sell": 48,
		"level": 7,
		"mastery": 3,
		"rarity": "Raro",
		"icon": "armor",
		"description": "Usado com espada; concede defesa adicional."
	},
	"sword_3": {
		"name": "Espada do Eclipse",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "sword",
		"attack": 26,
		"sell": 90,
		"level": 11,
		"mastery": 6,
		"rarity": "Épico",
		"icon": "sword",
		"description": "Arma épico de Brumavale. Requer nível 11 e maestria 6."
	},
	"bow_3": {
		"name": "Arco do Eclipse",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "bow",
		"attack": 26,
		"sell": 90,
		"level": 11,
		"mastery": 6,
		"rarity": "Épico",
		"icon": "bow",
		"description": "Arma épico de Brumavale. Requer nível 11 e maestria 6."
	},
	"staff_3": {
		"name": "Cajado do Eclipse",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "staff",
		"attack": 26,
		"sell": 90,
		"level": 11,
		"mastery": 6,
		"rarity": "Épico",
		"icon": "staff",
		"description": "Arma épico de Brumavale. Requer nível 11 e maestria 6."
	},
	"shield_3": {
		"name": "Escudo do Eclipse",
		"kind": "equipment",
		"slot": "shield",
		"branch": "shield",
		"defense": 11,
		"sell": 90,
		"level": 11,
		"mastery": 6,
		"rarity": "Épico",
		"icon": "armor",
		"description": "Usado com espada; concede defesa adicional."
	},
	"sword_4": {
		"name": "Espada da Aurora",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "sword",
		"attack": 38,
		"sell": 180,
		"level": 15,
		"mastery": 10,
		"rarity": "Lendário",
		"icon": "sword",
		"description": "Arma lendário de Brumavale. Requer nível 15 e maestria 10."
	},
	"bow_4": {
		"name": "Arco da Aurora",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "bow",
		"attack": 38,
		"sell": 180,
		"level": 15,
		"mastery": 10,
		"rarity": "Lendário",
		"icon": "bow",
		"description": "Arma lendário de Brumavale. Requer nível 15 e maestria 10."
	},
	"staff_4": {
		"name": "Cajado da Aurora",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "staff",
		"attack": 38,
		"sell": 180,
		"level": 15,
		"mastery": 10,
		"rarity": "Lendário",
		"icon": "staff",
		"description": "Arma lendário de Brumavale. Requer nível 15 e maestria 10."
	},
	"shield_4": {
		"name": "Escudo da Aurora",
		"kind": "equipment",
		"slot": "shield",
		"branch": "shield",
		"defense": 15,
		"sell": 180,
		"level": 15,
		"mastery": 10,
		"rarity": "Lendário",
		"icon": "armor",
		"description": "Usado com espada; concede defesa adicional."
	},
	"woodshield": {
		"name": "Escudo de madeira",
		"kind": "equipment",
		"slot": "shield",
		"branch": "shield",
		"defense": 2,
		"buy": 20,
		"sell": 10,
		"rarity": "Comum",
		"icon": "armor",
		"description": "Proteção inicial; funciona com espada."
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
	},
	"wolf": {
		"name": "Lobo da Bruma",
		"hp": 54,
		"damage": 13,
		"xp": 35,
		"gold": 8,
		"drop": "fang",
		"radius": 5,
		"speed": 0.62,
		"respawn": 18,
		"sprite": 1,
		"tint": "#a3c6b9"
	},
	"thorn": {
		"name": "Espinheiro Vivo",
		"hp": 88,
		"damage": 17,
		"xp": 51,
		"gold": 13,
		"drop": "spore",
		"radius": 5,
		"speed": 0.62,
		"respawn": 18,
		"sprite": 0,
		"tint": "#b6d16a"
	},
	"treant": {
		"name": "Ent da Névoa",
		"hp": 230,
		"damage": 23,
		"xp": 150,
		"gold": 46,
		"drop": "forest_token",
		"radius": 5,
		"speed": 0.62,
		"respawn": 30,
		"sprite": 3,
		"tint": "#85c382"
	},
	"revenant": {
		"name": "Cavaleiro Esquecido",
		"hp": 110,
		"damage": 23,
		"xp": 65,
		"gold": 18,
		"drop": "shard",
		"radius": 5,
		"speed": 0.62,
		"respawn": 18,
		"sprite": 2,
		"tint": "#d5b29c"
	},
	"runeguard": {
		"name": "Vigia Rúnico",
		"hp": 151,
		"damage": 28,
		"xp": 86,
		"gold": 24,
		"drop": "shard",
		"radius": 5,
		"speed": 0.62,
		"respawn": 18,
		"sprite": 2,
		"tint": "#9eb9f4"
	},
	"colossus": {
		"name": "Colosso de Valdren",
		"hp": 390,
		"damage": 37,
		"xp": 250,
		"gold": 80,
		"drop": "ruins_token",
		"radius": 5,
		"speed": 0.62,
		"respawn": 35,
		"sprite": 3,
		"tint": "#e5ad78"
	},
	"shade": {
		"name": "Sombra do Eclipse",
		"hp": 185,
		"damage": 34,
		"xp": 112,
		"gold": 32,
		"drop": "shard",
		"radius": 5,
		"speed": 0.62,
		"respawn": 18,
		"sprite": 1,
		"tint": "#bca0ee"
	},
	"eclipse_guard": {
		"name": "Sentinela do Eclipse",
		"hp": 252,
		"damage": 41,
		"xp": 155,
		"gold": 42,
		"drop": "shard",
		"radius": 5,
		"speed": 0.62,
		"respawn": 18,
		"sprite": 2,
		"tint": "#a9a1f9"
	},
	"eclipse_lord": {
		"name": "Arauto do Eclipse",
		"hp": 620,
		"damage": 52,
		"xp": 420,
		"gold": 150,
		"drop": "crypt_token",
		"radius": 5,
		"speed": 0.62,
		"respawn": 45,
		"sprite": 3,
		"tint": "#e28ad2"
	}
}

const SHOP_ITEMS = [
	"health",
	"mana",
	"mail",
	"ironblade",
	"longbow",
	"runestaff",
	"woodshield"
]

const QUESTS = {
	"forest": {
		"npc": "ranger",
		"title": "O coração do bosque",
		"kill_type": "wolf",
		"count": 5,
		"boss": "treant",
		"token": "forest_token",
		"xp": 160,
		"gold": 80,
		"level": 4,
		"description": "Derrote cinco Lobos da Bruma e traga o Coração do Bosque do Ent."
	},
	"ruins": {
		"npc": "scholar",
		"title": "A vigília esquecida",
		"kill_type": "revenant",
		"count": 5,
		"boss": "colossus",
		"token": "ruins_token",
		"xp": 310,
		"gold": 145,
		"level": 8,
		"description": "Derrote cinco Cavaleiros Esquecidos e recupere o Selo de Valdren."
	},
	"crypt": {
		"npc": "warden_npc",
		"title": "O último eclipse",
		"kill_type": "shade",
		"count": 6,
		"boss": "eclipse_lord",
		"token": "crypt_token",
		"xp": 600,
		"gold": 260,
		"level": 13,
		"description": "Derrote seis Sombras do Eclipse e traga o Fragmento do Eclipse."
	}
}

const BRANCHES = {
	"sword": {
		"name": "Espadas",
		"skill": "Golpe devastador",
		"short": "Golpe",
		"description": "Um golpe pesado que atordoa o alvo.",
		"cost": 22,
		"delay": 7,
		"reach": 1
	},
	"bow": {
		"name": "Arcos",
		"skill": "Saraivada",
		"short": "Saraivada",
		"description": "Dispara uma chuva de flechas no alvo e inimigos próximos.",
		"cost": 22,
		"delay": 7,
		"reach": 5
	},
	"staff": {
		"name": "Cajados",
		"skill": "Rajada de energia",
		"short": "Rajada",
		"description": "Uma explosão arcana que atinge inimigos próximos.",
		"cost": 28,
		"delay": 7,
		"reach": 5
	},
	"shield": {
		"name": "Escudos",
		"skill": "Baluarte",
		"short": "Baluarte",
		"description": "Golpe defensivo que atordoa o alvo. Requer espada e escudo.",
		"cost": 18,
		"delay": 7,
		"reach": 1
	}
}

