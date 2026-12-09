extends RefCounted

## BRUMAVALE — conteúdo do universo original.
const CONTENT_VERSION = "1.75.0"

const BASE_MAPS = {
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
		],
		"min_level": 1,
		"max_level": 5,
		"color": "#e3d09c",
		"weather": "clear",
		"loot_tier": 1,
		"resources": [
			{
				"id": "village-resource-0",
				"x": 31,
				"y": 22,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "village-resource-1",
				"x": 4,
				"y": 6,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "village-resource-2",
				"x": 27,
				"y": 13,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "village-resource-3",
				"x": 4,
				"y": 12,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "village-resource-4",
				"x": 10,
				"y": 6,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "village-resource-5",
				"x": 29,
				"y": 18,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "village-resource-6",
				"x": 29,
				"y": 9,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "village-resource-7",
				"x": 13,
				"y": 9,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			}
		],
		"world_pos": [
			1,
			2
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
		],
		"min_level": 2,
		"max_level": 6,
		"color": "#8da8c2",
		"weather": "cave",
		"loot_tier": 1,
		"resources": [
			{
				"id": "cave-resource-0",
				"x": 12,
				"y": 10,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "cave-resource-1",
				"x": 19,
				"y": 17,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "cave-resource-2",
				"x": 36,
				"y": 16,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "cave-resource-3",
				"x": 33,
				"y": 8,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "cave-resource-4",
				"x": 27,
				"y": 16,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "cave-resource-5",
				"x": 13,
				"y": 20,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "cave-resource-6",
				"x": 17,
				"y": 12,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "cave-resource-7",
				"x": 15,
				"y": 4,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			}
		],
		"world_pos": [
			0,
			1
		],
		"floor": -1,
		"features": [
			{
				"id": "amber_stair",
				"kind": "passage",
				"x": 32,
				"y": 19,
				"to": "amber_galleries",
				"spawn": {
					"x": 5,
					"y": 13
				},
				"mode": "stairs",
				"name": "Escada de Âmbar"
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
			},
			{
				"x": 16,
				"y": 22,
				"to": "marsh",
				"spawn": {
					"x": 3,
					"y": 25
				}
			},
			{
				"x": 18,
				"y": 12,
				"to": "sanctuary",
				"spawn": {
					"x": 3,
					"y": 17
				}
			}
		],
		"theme": "village",
		"tint": "#bccda1",
		"min_level": 4,
		"max_level": 8,
		"color": "#8bba7e",
		"weather": "mist",
		"loot_tier": 1,
		"resources": [
			{
				"id": "forest-resource-0",
				"x": 3,
				"y": 18,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "forest-resource-1",
				"x": 29,
				"y": 14,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "forest-resource-2",
				"x": 21,
				"y": 22,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "forest-resource-3",
				"x": 19,
				"y": 15,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "forest-resource-4",
				"x": 14,
				"y": 3,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "forest-resource-5",
				"x": 14,
				"y": 23,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "forest-resource-6",
				"x": 4,
				"y": 6,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "forest-resource-7",
				"x": 31,
				"y": 9,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			}
		],
		"world_pos": [
			2,
			2
		],
		"features": [
			{
				"id": "buried_roots",
				"kind": "passage",
				"x": 22,
				"y": 18,
				"to": "root_vault",
				"spawn": {
					"x": 5,
					"y": 13
				},
				"mode": "shovel",
				"tool": "shovel",
				"secret": true,
				"name": "Terra rachada sob as raízes"
			}
		]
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
		"tint": "#c4b59d",
		"min_level": 8,
		"max_level": 13,
		"color": "#bca393",
		"weather": "cave",
		"loot_tier": 2,
		"resources": [
			{
				"id": "ruins-resource-0",
				"x": 13,
				"y": 8,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "ruins-resource-1",
				"x": 31,
				"y": 7,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "ruins-resource-2",
				"x": 15,
				"y": 20,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "ruins-resource-3",
				"x": 5,
				"y": 14,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "ruins-resource-4",
				"x": 26,
				"y": 17,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "ruins-resource-5",
				"x": 28,
				"y": 12,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "ruins-resource-6",
				"x": 9,
				"y": 3,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "ruins-resource-7",
				"x": 7,
				"y": 18,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			}
		],
		"world_pos": [
			3,
			1
		],
		"features": [
			{
				"id": "archive_stair",
				"kind": "passage",
				"x": 28,
				"y": 6,
				"to": "valdren_library",
				"spawn": {
					"x": 5,
					"y": 14
				},
				"mode": "stairs",
				"name": "Escada da torre"
			}
		]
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
			},
			{
				"x": 20,
				"y": 23,
				"to": "mountains",
				"spawn": {
					"x": 3,
					"y": 29
				}
			}
		],
		"theme": "cave",
		"tint": "#bbadda",
		"min_level": 13,
		"max_level": 20,
		"color": "#ad91db",
		"weather": "cave",
		"loot_tier": 3,
		"resources": [
			{
				"id": "crypt-resource-0",
				"x": 29,
				"y": 8,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "crypt-resource-1",
				"x": 18,
				"y": 5,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "crypt-resource-2",
				"x": 9,
				"y": 5,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "crypt-resource-3",
				"x": 26,
				"y": 5,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "crypt-resource-4",
				"x": 3,
				"y": 6,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "crypt-resource-5",
				"x": 11,
				"y": 16,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "crypt-resource-6",
				"x": 14,
				"y": 7,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "crypt-resource-7",
				"x": 33,
				"y": 14,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			}
		],
		"world_pos": [
			4,
			1
		],
		"floor": -1,
		"features": [
			{
				"id": "ossuary_stair",
				"kind": "passage",
				"x": 30,
				"y": 19,
				"to": "eclipse_ossuary",
				"spawn": {
					"x": 5,
					"y": 16
				},
				"mode": "stairs",
				"name": "Escada do ossuário"
			}
		]
	},
	"marsh": {
		"id": "marsh",
		"name": "Pântano dos Esquecidos",
		"subtitle": "Águas antigas e ruínas submersas",
		"width": 64,
		"height": 50,
		"tiles": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T,o^obT............,,,..,...........,..,...,,..b...,,......,...T",
			"T.T.ToT.^T.................,..,.........,.......o........,.,...T",
			"T..,TbTTb..,..,...............,..,.,..,.,,....,...,..,.......,,T",
			"T.,...........,,......................................,.,,....,T",
			"T,...,.....,,.,..........,,....,.,...,.......,.....,.,.T.......T",
			"T.....,.,.....,.............,.........,,........,..,b..,Tb.,..,T",
			"T...,....,......,..,.........,.,....oT..............o..^.b.,...T",
			"T...............,...,...:::::...,.,.bToT..~~~~:::::.TobT.b..,..T",
			"T.,...,,,..........,....:::::::::::::::::::::::::::...bT.b,..,.T",
			"T...,.,...:::::...,.....:::::::::::::::::::::::::::............T",
			"T.,.......:::::::::::::::::::::::::::::::::::::::::~.,,........T",
			"T.,......,::::::::::::::::::::::::.,b.~~~~~~~~:::::~..,....,..,T",
			"T......,,.::::::::::::::::::::::::::::~~~~~~~~~~~~~~.......,,..T",
			"T........,:::::....,..,,...,...:::::::~~~~~~~~~~~~~~,...,......T",
			"T,....,..,....,,...,..,.^.T....:::::::~~~~~~~~~~~~~~....,......T",
			"T......,.........,...,..^oo...,:::::::.~~~~~~~~~~~~~........,..T",
			"T..............:::::.,....oo...:::::::.~~~~~~~~~~~~............T",
			"T.,...,........:::::::::::::::::::......~~~~~~~~~~..,..........T",
			"T..,...........:::::::::::::::::::........~~~~~~~,.............T",
			"T,...:::::.....:::::::::::::::::::.....,...,......,.:::::..,.,.T",
			"T....::::::::::::::::::::::::::::::::::::::::::::::::::::..,...T",
			"T....::::::::::::::::::::::::::::::::::::::::::::::::::::...,.,T",
			"T:::::::::::::::::::::::::::::::::::::::::::::::::::::::::.::::T",
			"T::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::T",
			"T::.::::::::::::::::::::::::::::::::::::::::::::::::::::::::.::T",
			"T::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::T",
			"T:::::.....^o..^T^......,.,,..:::::..,..,.........,..:::::.::::T",
			"T..,..,.....,o..bo.........,...:::.....,..,,...,.....o,..,o....T",
			"T...,...,................,....,:::..,,........,........^bb.....T",
			"T......,..................::::::::............,...,.,......,...T",
			"T,Tb.o.,........,.........::::::::....,......b^......,........,T",
			"To^.T,oTT:::::~~~..,......::::::::..........o^,obo,..:::::.....T",
			"T.^.TTob.:::::::::::::::::::::::::::::::::::::::::::::::::....,T",
			"T,ob..b..:::::::::::::::::::::::::::::::::::::::::::::::::..,..T",
			"T.^T,..b.:::::::::::::::::::::::::::::::::::::::::::::::::,,...T",
			"T..o....~:::::~~~~~~~..........:::::::::::::::::::::.:::::.....T",
			"T......,~~~~~~~~~~~~~...,......:::::::::::::::::::::...,...,.,.T",
			"T.....,.~~~~~~~~~~~:::::....,..:::::::....,....:::::.......,,..T",
			"T,......~~~~~~~~~~~:::::::::::::::::::,...,..,....,......,.....T",
			"T,....,,.~~~~~~~~~~:::::::::::::::^bo^b........................T",
			"T,.......~~~~~~~~~~:::::::::::::::bb.^ob..:::::....,.....,....,T",
			"T..,....,.~~~~~~~~~:::::.......::::::::::::::::,........,......T",
			"T....,.....,~~~~~T........,,...::::::::::::::::....,,..........T",
			"T................T..,..........::::::::::::::::,........,,.....T",
			"T.....,,...........................^...,..:::::...............,T",
			"T.........,...,..........................,..........,,.........T",
			"T.....,...................,....................,...,.....,,....T",
			"T.,..,.,...,...,......,^.^............,..........,.........,...T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT"
		],
		"start": {
			"x": 3,
			"y": 25
		},
		"npcs": [
			{
				"id": "marsh_guide",
				"x": 7,
				"y": 22,
				"name": "Erborista Nara",
				"kind": "quest"
			}
		],
		"enemies": [
			{
				"id": "marsh-0",
				"type": "bog",
				"x": 12,
				"y": 12
			},
			{
				"id": "marsh-1",
				"type": "bog",
				"x": 17,
				"y": 19
			},
			{
				"id": "marsh-2",
				"type": "bog",
				"x": 11,
				"y": 34
			},
			{
				"id": "marsh-3",
				"type": "bog",
				"x": 21,
				"y": 40
			},
			{
				"id": "marsh-4",
				"type": "bog",
				"x": 26,
				"y": 10
			},
			{
				"id": "marsh-5",
				"type": "bog",
				"x": 28,
				"y": 32
			},
			{
				"id": "marsh-6",
				"type": "bog",
				"x": 35,
				"y": 37
			},
			{
				"id": "marsh-7",
				"type": "bog",
				"x": 35,
				"y": 15
			},
			{
				"id": "marsh-8",
				"type": "bog",
				"x": 41,
				"y": 24
			},
			{
				"id": "marsh-9",
				"type": "spider",
				"x": 48,
				"y": 10
			},
			{
				"id": "marsh-10",
				"type": "spider",
				"x": 49,
				"y": 36
			},
			{
				"id": "marsh-11",
				"type": "spider",
				"x": 44,
				"y": 43
			},
			{
				"id": "marsh-12",
				"type": "spider",
				"x": 54,
				"y": 22
			},
			{
				"id": "marsh-13",
				"type": "spider",
				"x": 55,
				"y": 34
			},
			{
				"id": "marsh-boss",
				"type": "marsh_hydra",
				"x": 55,
				"y": 25
			}
		],
		"exits": [
			{
				"x": 2,
				"y": 25,
				"to": "forest",
				"spawn": {
					"x": 15,
					"y": 22
				}
			},
			{
				"x": 61,
				"y": 25,
				"to": "harbor",
				"spawn": {
					"x": 3,
					"y": 25
				}
			}
		],
		"theme": "village",
		"tint": "#83a59a",
		"min_level": 10,
		"max_level": 15,
		"color": "#6f9b87",
		"weather": "rain",
		"loot_tier": 2,
		"town": false,
		"resources": [
			{
				"id": "marsh-resource-0",
				"x": 24,
				"y": 14,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-1",
				"x": 33,
				"y": 4,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-2",
				"x": 10,
				"y": 36,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-3",
				"x": 53,
				"y": 17,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-4",
				"x": 53,
				"y": 39,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-5",
				"x": 40,
				"y": 26,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-6",
				"x": 12,
				"y": 46,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-7",
				"x": 15,
				"y": 34,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-8",
				"x": 49,
				"y": 7,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-9",
				"x": 35,
				"y": 20,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-10",
				"x": 49,
				"y": 47,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-11",
				"x": 50,
				"y": 31,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-12",
				"x": 58,
				"y": 6,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-13",
				"x": 48,
				"y": 37,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-14",
				"x": 20,
				"y": 24,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-15",
				"x": 58,
				"y": 15,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-16",
				"x": 33,
				"y": 42,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-17",
				"x": 25,
				"y": 41,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-18",
				"x": 26,
				"y": 28,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-19",
				"x": 6,
				"y": 42,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-20",
				"x": 30,
				"y": 47,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "marsh-resource-21",
				"x": 59,
				"y": 28,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			}
		],
		"world_pos": [
			2,
			3
		]
	},
	"harbor": {
		"id": "harbor",
		"name": "Porto da Maré",
		"subtitle": "Cidade mercantil · pesque e negocie",
		"width": 70,
		"height": 50,
		"tiles": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T^^oTb,....,,...,..bT^,......,....,..............,.....,......^..T.,.T",
			"TbT,.o.........,.,..,.,...,...,.....,...,...,.,...,..,.....,^...^o.,,T",
			"Toboob....,.....,,.,.....,..,...........,,.,..,...,.,...,.,..bT....,.T",
			"T.,.......,..,...,...............................,..,..,..,...,...,,.T",
			"T..,...........,......,,..,..........,.........,...TT,..............,T",
			"T.........,....,......,..................,.......^b^o..o,....,.,.....T",
			"T..........^........,..................,.............o.b.............T",
			"T......,,,,Tb,......HHHHHHHH..,.^^o,.........~~~~~~~~~.^.,...........T",
			"T.......,..,..,..,..HHHHHHHH...T^,...,......~~~HHHHHHHH.,..........,,T",
			"T.....,..,..HHHHHHHHHHHHHHHH,.,,.^......,.,~~~~HHHHHHHH~....,.....,,.T",
			"T...,.......HHHHHHHHHHHHHHHH...,^b,.......~~~~~HHHHHHHH~~............T",
			"T..........,HHHHHHHHWWWDWWWW.........,,...~~~~~HHHHHHHH~~,..,......,.T",
			"T,,....,,.,.HHHHHHHH............,....,....~~~~~WWWDWWWW~~...........,T",
			"T.,.........WWWDWWWW.,..........,.......b.~~~~~~~~~~~~~~~.........,,.T",
			"T.,......,....,.....,.bTo^,...,..........^~~~~~~~~~~~~~~~....,.......T",
			"T.,......,........,.^^o,.^....,.,:::::..^b~~~~~~~~~~~~~~~,.....,.....T",
			"T..,....,.......,...o.b..b.......:::::..TbT~~~~~~~~~~~~HHHHHHHH.o,,..T",
			"T......,............^.^o.^..,....:::::......~~~~~~~~~~~HHHHHHHH..,...T",
			"T,...,...,.......,.,..^oT,....,..:::::,......~~~~~~~~~.HHHHHHHH^..,..T",
			"T........,......,.....,...:::::.,:::::,:::::..,....,,..HHHHHHHH....,.T",
			"T.....,,.,.........,.....,::::::::::::::::::..,,..,.,..WWWDWWWW......T",
			"T........,,...............::::::::::::::::::............,.....,......T",
			"T:::::....^b.b.,.,,...,...::::::::::::::::::.,.............,.,,..::::T",
			"T::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::T",
			"T::.::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::.::T",
			"T::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::T",
			"T:::::,.o...,^^..,..,...,........:::::.............,oo..^..,.....::::T",
			"T...,....oTbTo,......,..,.:::::...:::...,,,,........,ToTT...........,T",
			"T..,...........,.......,,.:::::::::::,...,.,......,........,.........T",
			"T....,....,.,,.,.,....,..,:::::::::::.............,.,,,.,....,..,...,T",
			"TT^b,.,,..................:::::::::::......................,.....,..,T",
			"T.bb.o,......~~~~~~.......:::::,,...,...,.^.b.o........,..,..........T",
			"Too^,o....,~HHHHHHHH~.......,.,,...,.,...^^.T..,....,..,......b..,...T",
			"TT..b.....~~HHHHHHHH~~,..,............,....THHHHHHHH........,.....,..T",
			"TT^T......~~HHHHHHHH~~....,,.........,..o..^HHHHHHHH.,........,....,.T",
			"T.o......~~~HHHHHHHH~~~.......,,.,....,.,o.^HHHHHHHH.......,..,......T",
			"T........~~~WWWDWWWW~~~............,...o^.o,HHHHHHHH...HHHHHHHH..,.,.T",
			"T.,,.....~~~~~~~~~~~~~HHHHHHHH.....,........WWWDWWWW...HHHHHHHH......T",
			"T...,....~~~~~~~~~~~~~HHHHHHHH...........,...,...,...,,HHHHHHHH..,..,T",
			"T.....,,..~~~~~~~~~~~~HHHHHHHH.o...,,..........,....,..HHHHHHHH......T",
			"T.........~~~~~~~~~~~~HHHHHHHH.^..o.....,,,.........,.,WWWDWWWW..,...T",
			"T,.,,,,....~~~~~~~~~~.WWWDWWWW^.o.o.o.,....................,......,..T",
			"T.,..........~~~~~~..........^b..b,....,........,,..,.....,.,.,......T",
			"T,.......,..,...,....,,.....o..^^.^T,........,......,.,..,.......,...T",
			"T....,.........,.............,^b.,,,....,...........,....,...........T",
			"T.......,,................................,..,......................,T",
			"T..............,....,...,.........,...,.....,,........,......,.......T",
			"T.,.,.,..,...........^oo......,,.,,,..,....,...,...,..,..,....oo..T..T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT"
		],
		"start": {
			"x": 3,
			"y": 25
		},
		"npcs": [
			{
				"id": "harbor_merchant",
				"x": 28,
				"y": 22,
				"name": "Mestre Mercador",
				"kind": "merchant"
			},
			{
				"id": "harbor_smith",
				"x": 41,
				"y": 22,
				"name": "Ferreiro Mael",
				"kind": "smith"
			},
			{
				"id": "harbor_alchemist",
				"x": 28,
				"y": 30,
				"name": "Alquimista Sol",
				"kind": "alchemist"
			},
			{
				"id": "harbor_pilot",
				"x": 35,
				"y": 18,
				"name": "Capitã Lune",
				"kind": "guide"
			}
		],
		"enemies": [],
		"exits": [
			{
				"x": 2,
				"y": 25,
				"to": "marsh",
				"spawn": {
					"x": 60,
					"y": 25
				}
			},
			{
				"x": 67,
				"y": 25,
				"to": "desert",
				"spawn": {
					"x": 3,
					"y": 29
				}
			}
		],
		"theme": "village",
		"tint": "#cddbbe",
		"min_level": 10,
		"max_level": 16,
		"color": "#73c0cc",
		"weather": "coast",
		"loot_tier": 2,
		"town": true,
		"resources": [
			{
				"id": "harbor-resource-0",
				"x": 33,
				"y": 25,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-1",
				"x": 30,
				"y": 36,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-2",
				"x": 8,
				"y": 5,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-3",
				"x": 5,
				"y": 42,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-4",
				"x": 64,
				"y": 36,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-5",
				"x": 59,
				"y": 13,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-6",
				"x": 29,
				"y": 18,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-7",
				"x": 12,
				"y": 32,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-8",
				"x": 43,
				"y": 4,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-9",
				"x": 7,
				"y": 11,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-10",
				"x": 26,
				"y": 15,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-11",
				"x": 6,
				"y": 16,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-12",
				"x": 68,
				"y": 27,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-13",
				"x": 36,
				"y": 43,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-14",
				"x": 26,
				"y": 6,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-15",
				"x": 63,
				"y": 3,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-16",
				"x": 22,
				"y": 26,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-17",
				"x": 5,
				"y": 35,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-18",
				"x": 13,
				"y": 9,
				"kind": "herbalism",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-19",
				"x": 50,
				"y": 22,
				"kind": "mining",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-20",
				"x": 16,
				"y": 19,
				"kind": "fishing",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			},
			{
				"id": "harbor-resource-21",
				"x": 27,
				"y": 27,
				"kind": "woodcutting",
				"tier": 1,
				"amount": 1,
				"cooldown": 26
			}
		],
		"world_pos": [
			3,
			4
		],
		"features": [
			{
				"id": "harbor_gate",
				"kind": "passage",
				"x": 55,
				"y": 32,
				"to": "tide_tunnel",
				"spawn": {
					"x": 5,
					"y": 15
				},
				"mode": "gate",
				"key": "tide_key",
				"name": "Porta da Maré"
			}
		]
	},
	"desert": {
		"id": "desert",
		"name": "Deserto das Cinzas",
		"subtitle": "Caravanas, dunas e templos",
		"width": 80,
		"height": 58,
		"tiles": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T.............,.^T.b.o..,...........................,..,^....T.........,,.,..,.T",
			"TT..............o.^,......,..........,..............,....obbb...,.,....,...,...T",
			"T.....,..........,.,.,....................,.,.....,.....bT,.^..........,.......T",
			"T...,...,.....,.,....,,.............,.................,.....,.....,...,,.,.....T",
			"T......................................,..........T,..,.....,.,,......,........T",
			"T.....o..bo,....,......,...,................,..^,.TbT........,.,.....,....,....T",
			"T....,^,..b,..,.....,....,,.......,....,.,....o...^,.,.,.......,.,...,..,...,,.T",
			"T......^^bT......,.,,,...........,...........oTbTb,^.,,.....,..................T",
			"T,,.,.,..,...,..,............,^:::::..,......^b...bo......:::::,........,......T",
			"T......,,.,......,....,........::::::::::::::::::::::::::::::::.,.............,T",
			"T,......,.....:::::..........,.::::::::::::::::::::::::::::::::........,...,...T",
			"T...,.....,...:::::::::::::::::::::::::::::::::::::::::::::::::..,.............T",
			"T,...,....,...::::::::::::::::::::::::::::,...,..,........:::::....,...........T",
			"T.,.....,...,.::::::::::::::::::::::::::::.,....,......,.,....,...............^T",
			"T....,.,.....,:::::,.....,...,......TT.::::::::.....,.........,,..,,.........bTT",
			"T,,.....,..,.,.....o.,.......,,.....^T.::::::::............,...........,..,....T",
			"T.,.....,....,....T^^^...,......,,..b..::::::::........,.,.....,......,.......TT",
			"T,...,..,.........^..bo..,...........o.::::::::............,.........,........^T",
			"T............,........b................::::::::...,......,......,.........,.,o.T",
			"T..,,...,..........b:::::...........,..:::.........,..........,..,.,....,....,.T",
			"T..........,,.....,.::::::::::::::::::::::.......,.,......,..............,.....T",
			"T....,.,,..........,::::::::::::::::::::::,..,...........,.,,......,.T,.....,..T",
			"T.....,..T.......,..::::::::::::::::::::::,........,..............T,oo.^^......T",
			"T....:::::..........:::::..T.b........,:::.,....,...,..,........,.:::::bT,,....T",
			"T,..,::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::.^.,....T",
			"T....::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::o,.....,T",
			"T:::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::,::::T",
			"T::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::T",
			"T::.::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::.::T",
			"T::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::T",
			"T:::::...........,........,....,.,....:::::......,........^o.....,...:::::.::::T",
			"Tb,........,..........,,...............:::T.....,.....,..^............,.......,T",
			"T....................,.,.,....,......o,:::.b..,,.........bToo.,.,.........,....T",
			"TTo,.....,,..,.,..............,.....,.^:::,b..,......,...T,.o.,....,.........,.T",
			"T................................,::::::::oo...............,,.....,,.,....,.,..T",
			"T^..,.....,..,........,....,......::::::::o....,...........,.........,.........T",
			"T..........,:::::.........,..,....::::::::..,......,.,,......,.,...:::::....,..T",
			"T...........::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::.,..,.,T",
			"T.,..,......::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::.,.....T",
			"T.,.....,...::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::..,....T",
			"T...........:::::,........bboTo..o.....:::::::::::::::::::::::::,.,:::::^......T",
			"T..........,...,..,.....,,..b.o..b.....:::::::::::::::::::::::::.....ob.^,.....T",
			"T........................^bo.T..^b.....::::::::.......,....:::::..,.bb.o...,...T",
			"T........,.....,...,.,..:::::bT,.,....,::::::::..,.....,....,.,..,,..,bT.,.....T",
			"T.......................:::::::::::::::::::::::,.............,....,,T.^.,o.,...T",
			"T......,,.,,..,........,::::::::::::::::::..,..........,.....,,,.,.,...........T",
			"T.,.....,...,...,.......::::::::::::::::::..,...,..........,.................,.T",
			"T,..............Tbb.....:::::......,,..:::............:::::..,.,,,..........,..T",
			"T...,.......,,.T.T..o.^.,....,...,.....::::::::::::::::::::o^bo...,,,,........,T",
			"T.............,.T.b^..T.,..,.....,.....::::::::::::::::::::..b.T......,........T",
			"T........,.....b^^.Tb^..........,......::::::::::::::::::::...TT.........,..,..T",
			"T.,.....,.,.....T.boT^.,...............:::............:::::b.bT..........,.....T",
			"T................^,.o................,:::::..............b^.^^.b..,.,,.,,......T",
			"T......,....,....,.....,..............::.::....,........,.T.,^o.....,.....,,...T",
			"T...,.,...,..........,,.............,.:::::.....,,,.......,........,......,,..,T",
			"T...,..b..,......,......,,,...........:::::.......T,.,..,.,.,,,....,..,.,......T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT"
		],
		"start": {
			"x": 3,
			"y": 29
		},
		"npcs": [
			{
				"id": "desert_guide",
				"x": 7,
				"y": 26,
				"name": "Capitão Rhen",
				"kind": "quest"
			}
		],
		"enemies": [
			{
				"id": "desert-0",
				"type": "scorpion",
				"x": 16,
				"y": 13
			},
			{
				"id": "desert-1",
				"type": "scorpion",
				"x": 22,
				"y": 22
			},
			{
				"id": "desert-2",
				"type": "scorpion",
				"x": 14,
				"y": 39
			},
			{
				"id": "desert-3",
				"type": "scorpion",
				"x": 26,
				"y": 46
			},
			{
				"id": "desert-4",
				"type": "scorpion",
				"x": 33,
				"y": 11
			},
			{
				"id": "desert-5",
				"type": "scorpion",
				"x": 36,
				"y": 37
			},
			{
				"id": "desert-6",
				"type": "scorpion",
				"x": 44,
				"y": 43
			},
			{
				"id": "desert-7",
				"type": "scorpion",
				"x": 44,
				"y": 17
			},
			{
				"id": "desert-8",
				"type": "scorpion",
				"x": 52,
				"y": 27
			},
			{
				"id": "desert-9",
				"type": "raider",
				"x": 60,
				"y": 11
			},
			{
				"id": "desert-10",
				"type": "raider",
				"x": 61,
				"y": 41
			},
			{
				"id": "desert-11",
				"type": "raider",
				"x": 56,
				"y": 50
			},
			{
				"id": "desert-12",
				"type": "raider",
				"x": 68,
				"y": 26
			},
			{
				"id": "desert-13",
				"type": "raider",
				"x": 69,
				"y": 39
			},
			{
				"id": "desert-boss",
				"type": "sand_wyrm",
				"x": 71,
				"y": 29
			}
		],
		"exits": [
			{
				"x": 2,
				"y": 29,
				"to": "harbor",
				"spawn": {
					"x": 66,
					"y": 25
				}
			},
			{
				"x": 77,
				"y": 29,
				"to": "underrealm",
				"spawn": {
					"x": 3,
					"y": 28
				}
			},
			{
				"x": 40,
				"y": 55,
				"to": "capital",
				"spawn": {
					"x": 74,
					"y": 28
				}
			}
		],
		"theme": "village",
		"tint": "#d5b88b",
		"min_level": 20,
		"max_level": 30,
		"color": "#e8b77a",
		"weather": "sand",
		"loot_tier": 3,
		"town": false,
		"resources": [
			{
				"id": "desert-resource-0",
				"x": 75,
				"y": 49,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-1",
				"x": 72,
				"y": 56,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-2",
				"x": 5,
				"y": 19,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-3",
				"x": 4,
				"y": 52,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-4",
				"x": 12,
				"y": 42,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-5",
				"x": 61,
				"y": 14,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-6",
				"x": 15,
				"y": 54,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-7",
				"x": 78,
				"y": 11,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-8",
				"x": 35,
				"y": 45,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-9",
				"x": 11,
				"y": 23,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-10",
				"x": 38,
				"y": 49,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-11",
				"x": 24,
				"y": 50,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-12",
				"x": 41,
				"y": 15,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-13",
				"x": 16,
				"y": 30,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-14",
				"x": 66,
				"y": 43,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-15",
				"x": 52,
				"y": 49,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-16",
				"x": 36,
				"y": 31,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-17",
				"x": 65,
				"y": 29,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-18",
				"x": 41,
				"y": 35,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-19",
				"x": 43,
				"y": 6,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-20",
				"x": 13,
				"y": 6,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "desert-resource-21",
				"x": 21,
				"y": 13,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			}
		],
		"world_pos": [
			5,
			4
		]
	},
	"underrealm": {
		"id": "underrealm",
		"name": "Reino Subterrâneo",
		"subtitle": "Cristais e forjas profundas",
		"width": 74,
		"height": 56,
		"tiles": [
			"##########################################################################",
			"#............c.x.........................................c..#............#",
			"#............x..........................................#.c#.............#",
			"#......................................................x...c.............#",
			"#........................................................................#",
			"#.....#..................................................................#",
			"#.#.#...x......................................c..c......................#",
			"#.xx#..#...................................x#.cx.........................#",
			"#..x........................................cxc..#x~~~...................#",
			"#.c.c##.....................................#...~~~~~....................#",
			"#...#c...................................................................#",
			"#.........................................................~..............#",
			"#.........................................................~~.............#",
			"#............................................~~~~~~~~.....~~.............#",
			"#...........................................~~~~~~~~~~~~~~~~.............#",
			"#...............................c#..........~~~~~~~~~~~~~~~~.............#",
			"#...............................cxx.........~~~~~~~~~~~~~~~~.............#",
			"#..............#c#..............#cc#........~~~~~~~~~~~~~~~~.............#",
			"#...............###..............c.c.........~~~~~~~~~~~~~~~.............#",
			"#..............cx................c##.........~~~~~~~~~~~~~~..............#",
			"#.............................................~~~~~~~~~~~~...............#",
			"#...............................................~~~~~~~~~................#",
			"#.................................................~~~~~...........c.x....#",
			"#.......................xxc......................................xc......#",
			"#...c.............................................................c.cxc..#",
			"#................................................................cc.cc...#",
			"#........................................................................#",
			"#........................................................................#",
			"#........................................................................#",
			"#........................................................................#",
			"#........................................................................#",
			"#.....................................................c###...............#",
			"#....................................................c.#..c..............#",
			"#....................................................#.x#cx..............#",
			"#.....................................................xc..#..............#",
			"#.....................................................#..c...............#",
			"#...............~~~~.....................................................#",
			"#........................................................................#",
			"#........................................................................#",
			"#.........~..............................................................#",
			"#.........~.....~~~~~~~~.x..#............................................#",
			"#........~~~~~~~~~~~~~~~.#.c.............................................#",
			"#........~~~~~~~~~~~~~......#x#...............x...................x##....#",
			"#........~~~~~~~~~~~~~...........................................x.cx....#",
			"#.........~~~~~~~~~~~~...........................................x.x.c...#",
			"#.........~~~~~~~~~~~~...................................................#",
			"#..........~~~~~~~~~~~...................................................#",
			"#...........~~~~~~~~~~...................................................#",
			"#............~~~~~~~.....................................................#",
			"#..................x....................................c.c..............#",
			"#..............c..c......................................#xc.............#",
			"#...........#.c...#.....................................x..xc............#",
			"#............c..c....................................#.c....c............#",
			"#...........#x..c#x..................................#xx.#.#.............#",
			"#.....................................................#cxc##.............#",
			"##########################################################################"
		],
		"start": {
			"x": 3,
			"y": 28
		},
		"npcs": [
			{
				"id": "underrealm_guide",
				"x": 7,
				"y": 25,
				"name": "Mestre Borin",
				"kind": "quest"
			}
		],
		"enemies": [
			{
				"id": "underrealm-0",
				"type": "crystal_crawler",
				"x": 14,
				"y": 13
			},
			{
				"id": "underrealm-1",
				"type": "crystal_crawler",
				"x": 20,
				"y": 21
			},
			{
				"id": "underrealm-2",
				"type": "crystal_crawler",
				"x": 13,
				"y": 38
			},
			{
				"id": "underrealm-3",
				"type": "crystal_crawler",
				"x": 24,
				"y": 44
			},
			{
				"id": "underrealm-4",
				"type": "crystal_crawler",
				"x": 31,
				"y": 11
			},
			{
				"id": "underrealm-5",
				"type": "crystal_crawler",
				"x": 33,
				"y": 36
			},
			{
				"id": "underrealm-6",
				"type": "crystal_crawler",
				"x": 40,
				"y": 42
			},
			{
				"id": "underrealm-7",
				"type": "crystal_crawler",
				"x": 41,
				"y": 16
			},
			{
				"id": "underrealm-8",
				"type": "crystal_crawler",
				"x": 48,
				"y": 26
			},
			{
				"id": "underrealm-9",
				"type": "deep_knight",
				"x": 55,
				"y": 11
			},
			{
				"id": "underrealm-10",
				"type": "deep_knight",
				"x": 56,
				"y": 40
			},
			{
				"id": "underrealm-11",
				"type": "deep_knight",
				"x": 51,
				"y": 48
			},
			{
				"id": "underrealm-12",
				"type": "deep_knight",
				"x": 62,
				"y": 25
			},
			{
				"id": "underrealm-13",
				"type": "deep_knight",
				"x": 64,
				"y": 38
			},
			{
				"id": "underrealm-boss",
				"type": "magma_colossus",
				"x": 65,
				"y": 28
			}
		],
		"exits": [
			{
				"x": 2,
				"y": 28,
				"to": "desert",
				"spawn": {
					"x": 76,
					"y": 29
				}
			},
			{
				"x": 71,
				"y": 28,
				"to": "isles",
				"spawn": {
					"x": 3,
					"y": 28
				}
			}
		],
		"theme": "cave",
		"tint": "#9babe0",
		"min_level": 28,
		"max_level": 40,
		"color": "#859dd8",
		"weather": "cave",
		"loot_tier": 4,
		"town": false,
		"resources": [
			{
				"id": "underrealm-resource-0",
				"x": 12,
				"y": 54,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-1",
				"x": 4,
				"y": 8,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-2",
				"x": 35,
				"y": 3,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-3",
				"x": 31,
				"y": 54,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-4",
				"x": 46,
				"y": 10,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-5",
				"x": 45,
				"y": 35,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-6",
				"x": 72,
				"y": 32,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-7",
				"x": 30,
				"y": 16,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-8",
				"x": 15,
				"y": 28,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-9",
				"x": 38,
				"y": 10,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-10",
				"x": 15,
				"y": 6,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-11",
				"x": 22,
				"y": 52,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-12",
				"x": 48,
				"y": 50,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-13",
				"x": 26,
				"y": 37,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-14",
				"x": 33,
				"y": 22,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-15",
				"x": 63,
				"y": 35,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-16",
				"x": 3,
				"y": 44,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-17",
				"x": 49,
				"y": 6,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-18",
				"x": 50,
				"y": 38,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-19",
				"x": 36,
				"y": 29,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-20",
				"x": 13,
				"y": 32,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "underrealm-resource-21",
				"x": 62,
				"y": 41,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			}
		],
		"world_pos": [
			6,
			4
		],
		"floor": -1
	},
	"isles": {
		"id": "isles",
		"name": "Ilhas Perdidas",
		"subtitle": "Marés, ruínas e criaturas marinhas",
		"width": 76,
		"height": 56,
		"tiles": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T........b..o.o.......,........................,..^..^.o.^..,....,........,T",
			"T..........T.T..,.......,...........,.,.....,....,..o.,.T^.,............,,.T",
			"T..........bT.,.......,......,.......,.,,......,...b.Tb^...,,,.............T",
			"T................,..........,...................,..................,.......T",
			"T......,....................,.................,,.,....,.........,,.........T",
			"Tb.oTo.......,.....,..,......,..,...,..,..o..Tb,....,...,..................T",
			"T.b.^...............,......,......,....,..b........,.,.,.........,.........T",
			"To.^....,.,....,.....,.......,..,..,,...boTb.boo.,,.~~~,...................T",
			"ToT..o..................,..,.:::::..,..b...bT..,,~~~~~~:::::,.............,T",
			"T.T.T.,......,.,......,......:::::::::::::::::::::::::::::::.....,....,....T",
			"To.,......,,.:::::.,.........:::::::::::::::::::::::::::::::~.......,......T",
			"T............:::::::::::::::::::::::::::::::::::::::::::::::~..........,...T",
			"T............:::::::::::::::::::::::::::.,..,.~~~~~~~~~:::::~~.........,...T",
			"T............::::::::::::::::::::::::::::::::~~~~~~~~~~~~~~~~~.........,...T",
			"T............:::::...,.......^bT^...,::::::::~~~~~~~~~~~~~~~~~......,....b^T",
			"T.......,....,......,....,....b.T^b..::::::::~~~~~~~~~~~~~~~~~.........,,o.T",
			"T..,...,.....................b,^....b::::::::.~~~~~~~~~~~~~~~~..,,.....^T,bT",
			"T..,,..........,.............b.^o.,..::::::::.~~~~~~~~~~~~~~~.,,.,.......bTT",
			"T....,.,,..........:::::.....b^..^^,,:::.,.....~~~~~~~~~~~~~~,.....,...b..^T",
			"T..,............,..:::::::::::::::::::::.......~~~~~~~~~~~~~,.........^..b.T",
			"T..........,.......:::::::::::::::::::::.........~~~~~~~~~~..........,,....T",
			"T...,..........,..,:::::::::::::::::::::..........,~~~~~.......,..,.,,..,..T",
			"T,...:::::.........:::::,.,,.....,.,.:::.......,.......,......:::::^....,..T",
			"T..b.::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::T...,...T",
			"T..b.::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::,.,..,..T",
			"T:::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::.::::T",
			"T::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::T",
			"T::.::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::.::T",
			"T::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::T",
			"T:::::...............,,.,...,.......:::::...,,.,.................:::::.::::T",
			"T.......,......,..........,.......,..:::.......,..Tb..Tb........,........,.T",
			"T,........,..^...,...................:::.........o.o.To.T..,,......,....,,.T",
			"T........,.o,.....,........,.,.......:::.........^.TT..ob..................T",
			"T.......,...ob..........,.......::::::::...,,...,.T,.o^,...........,..,,.,.T",
			"T.,,,.....,..............,.,.,..::::::::...,....,T^^.....,.......,..,..,...T",
			"T.,........:::::~~~~~...,.......::::::::............T...........:::::..,...T",
			"T...,......::::::::::::::::::::::::::::::::::::::::::::::::::::::::::......T",
			"T....,,....::::::::::::::::::::::::::::::::::::::::::::::::::::::::::......T",
			"T....,....~::::::::::::::::::::::::::::::::::::::::::::::::::::::::::......T",
			"T.........~:::::~~~~~~~~...,........,::::::::::::::::::::::::...:::::......T",
			"T.,,..,..,~~~~~~~~~~~~~~~b....,.,....::::::::::::::::::::::::.,,...........T",
			"T.,......,~~~~~~~~~~~~~:::::.,.......:::::::...........,:::::..............T",
			"T.......,.~~~~~~~~~~~~~:::::::::::::::::::::.....,...,........,boo..,....,.T",
			"T...,...,.~~~~~~~~~~~~~:::::::::::::::::::::......,,.........,...,.,.....,.T",
			"T.........~~~~~~~~~~~~~:::::::::::::::::.....,,.,..,.......,...............T",
			"T..,,......~~~~~~~~~~~~:::::.........:::,.....,....:::::...,.....,.........T",
			"T,,.....,...~~~~~~~~~~...............:::::::::::::::::::...,.......,..,....T",
			"T...........,^~~~~~~~.,,......,......:::::::::::::::::::.................o^T",
			"T..,......ooo.^b........,,.,..,......:::::::::::::::::::........,...,.b..^.T",
			"T.........,^TT,.o..,..........,....,............,..:::::T.....,,,.,,..^T^b^T",
			"T.,.....,..,TTTo..,.......,,...............,,.,....b...To..,..........T,b.bT",
			"T........b.^.^,..............,....,....,.......,....bo^oTT......,......^..^T",
			"T.........bTTo^o..............,........,...,.,.....bT^..^b,.,...,..,.,.....T",
			"T......,.oo..ob................,...,.......,....,...^...T.......,..........T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT"
		],
		"start": {
			"x": 3,
			"y": 28
		},
		"npcs": [
			{
				"id": "isles_guide",
				"x": 7,
				"y": 25,
				"name": "Marinheira Ysra",
				"kind": "quest"
			}
		],
		"enemies": [
			{
				"id": "isles-0",
				"type": "sea_serpent",
				"x": 15,
				"y": 13
			},
			{
				"id": "isles-1",
				"type": "sea_serpent",
				"x": 21,
				"y": 21
			},
			{
				"id": "isles-2",
				"type": "sea_serpent",
				"x": 13,
				"y": 38
			},
			{
				"id": "isles-3",
				"type": "sea_serpent",
				"x": 25,
				"y": 44
			},
			{
				"id": "isles-4",
				"type": "sea_serpent",
				"x": 31,
				"y": 11
			},
			{
				"id": "isles-5",
				"type": "sea_serpent",
				"x": 34,
				"y": 36
			},
			{
				"id": "isles-6",
				"type": "sea_serpent",
				"x": 41,
				"y": 42
			},
			{
				"id": "isles-7",
				"type": "sea_serpent",
				"x": 42,
				"y": 16
			},
			{
				"id": "isles-8",
				"type": "sea_serpent",
				"x": 49,
				"y": 26
			},
			{
				"id": "isles-9",
				"type": "pirate",
				"x": 57,
				"y": 11
			},
			{
				"id": "isles-10",
				"type": "pirate",
				"x": 58,
				"y": 40
			},
			{
				"id": "isles-11",
				"type": "pirate",
				"x": 53,
				"y": 48
			},
			{
				"id": "isles-12",
				"type": "pirate",
				"x": 64,
				"y": 25
			},
			{
				"id": "isles-13",
				"type": "pirate",
				"x": 66,
				"y": 38
			},
			{
				"id": "isles-boss",
				"type": "leviathan",
				"x": 67,
				"y": 28
			}
		],
		"exits": [
			{
				"x": 2,
				"y": 28,
				"to": "underrealm",
				"spawn": {
					"x": 70,
					"y": 28
				}
			},
			{
				"x": 73,
				"y": 28,
				"to": "eclipse",
				"spawn": {
					"x": 3,
					"y": 30
				}
			},
			{
				"x": 38,
				"y": 28,
				"to": "volcano",
				"spawn": {
					"x": 3,
					"y": 26
				}
			}
		],
		"theme": "village",
		"tint": "#94c3c0",
		"min_level": 38,
		"max_level": 50,
		"color": "#7bd9cf",
		"weather": "coast",
		"loot_tier": 5,
		"town": false,
		"resources": [
			{
				"id": "isles-resource-0",
				"x": 61,
				"y": 46,
				"kind": "fishing",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-1",
				"x": 55,
				"y": 42,
				"kind": "woodcutting",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-2",
				"x": 5,
				"y": 51,
				"kind": "herbalism",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-3",
				"x": 39,
				"y": 44,
				"kind": "mining",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-4",
				"x": 47,
				"y": 53,
				"kind": "fishing",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-5",
				"x": 33,
				"y": 17,
				"kind": "woodcutting",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-6",
				"x": 48,
				"y": 24,
				"kind": "herbalism",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-7",
				"x": 39,
				"y": 34,
				"kind": "mining",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-8",
				"x": 50,
				"y": 12,
				"kind": "fishing",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-9",
				"x": 26,
				"y": 15,
				"kind": "woodcutting",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-10",
				"x": 25,
				"y": 42,
				"kind": "herbalism",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-11",
				"x": 26,
				"y": 34,
				"kind": "mining",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-12",
				"x": 16,
				"y": 12,
				"kind": "fishing",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-13",
				"x": 27,
				"y": 7,
				"kind": "woodcutting",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-14",
				"x": 4,
				"y": 18,
				"kind": "herbalism",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-15",
				"x": 42,
				"y": 31,
				"kind": "mining",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-16",
				"x": 32,
				"y": 44,
				"kind": "fishing",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-17",
				"x": 51,
				"y": 27,
				"kind": "woodcutting",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-18",
				"x": 68,
				"y": 9,
				"kind": "herbalism",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-19",
				"x": 59,
				"y": 10,
				"kind": "mining",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-20",
				"x": 39,
				"y": 17,
				"kind": "fishing",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			},
			{
				"id": "isles-resource-21",
				"x": 38,
				"y": 7,
				"kind": "woodcutting",
				"tier": 3,
				"amount": 2,
				"cooldown": 38
			}
		],
		"world_pos": [
			7,
			3
		]
	},
	"mountains": {
		"id": "mountains",
		"name": "Montanhas de Valdren",
		"subtitle": "Passagens nevadas e fortalezas",
		"width": 78,
		"height": 56,
		"tiles": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T......^.Tbo^..,,.....,............,.:::::.......,^.T..............Tb^T.,....T",
			"T.,....o.T.o,.......,,.............,,:::::.,.,...^^.o.......,...........,,.,.T",
			"T.........oo......................,..::.::,...,.....Tb,.,.....,.............,T",
			"T.......,.,.,............,,..........:::::....,...............,......,,....,.T",
			"T..............,.,....................:::.,.,......,..,.,,...................T",
			"T^......,....,............,..,,....,..:::.b...........,........,.............T",
			"T.^o..,..,...................,........:::^........,.....,.b.^..,.............T",
			"TT............,,....,...,....,..,.....:::.............,....,,.,..,,..,,.,,..,T",
			"T^.,,...,.....................:::::..b:::,bT............:::::.,...,....,.....T",
			"Tb............................:::::::::::::::::::::::::::::::......,.,.......T",
			"T..,.........:::::.......,....:::::::::::::::::::::::::::::::.....,..........T",
			"T........,...::::::::::::::::::::::::::::::::::::::::::::::::...,....,.......T",
			"T.....,.....,::::::::::::::::::::::::::::...............:::::.,..............T",
			"T.,......,...:::::::::::::::::::::::::::::::::...........,......,.......,,...T",
			"T,.,......,..:::::..........o.b.To....::::::::....,............,......T.b,...T",
			"T.........,.......,.......T^.o.^o^....::::::::................,.....^TT.,^...T",
			"T............,....,,..,...^b,,^.To....::::::::.......,.....,.,......obo^.^o..T",
			"T,.,.................,,......^o,T..,..::::::::........,..........,.bToT...o..T",
			"T..,...............:::::..^.oo.^b.....:::..............,......,....o^..^T...,T",
			"T....,.............::::::::::::::::::::::......................,.,.,,T.T.T...T",
			"T..........,.....,.::::::::::::::::::::::.,,,.,.,................,......,...,T",
			"T...........,...,..::::::::::::::::::::::....,...............,..,.....,...,..T",
			"T.,..:::::...,,.T..:::::,...,.,.......:::...,,............TTo.To:::::......,.T",
			"T....::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::........T",
			"T..,.::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::........T",
			"T:::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::.::::T",
			"T::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::T",
			"T:::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::.::T",
			"T::.:::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::T",
			"T:::::::::::::::::::::::::::::::::::::::::..............,,..,....,,:::::.::::T",
			"T::::,.^T........,.......,.,.,........:::......bb....o.,..,..................T",
			"T.....o^.Tb,.,..,...,.,....,.,........:::.....bbTbo,b...,...,.....,.....,....T",
			"T....,b.b^..,,.,.................,..,,:::..,..,,b..T.....,................,..T",
			"T......^b.bb..............,...,,.::::::::...,.o.b,T.T.....,.....,....,.......T",
			"T.......^.....,......,...,,...^b.::::::::..,...,..obo.,............,......,,.T",
			"T.......,.,.:::::......,........,::::::::.,.,..b.,.o......,.,....:::::.......T",
			"T...,.......::::::::::::::::::::::::::::::::::::::::::::::::::::::::::.......T",
			"T.,..,......::::::::::::::::::::::::::::::::::::::::::::::::::::::::::,......T",
			"T......,..,.::::::::::::::::::::::::::::::::::::::::::::::::::::::::::......,T",
			"T..,......,.:::::.,........,.....,..^.:::::::::::::::::::::::::..:::::.......T",
			"T...,..,............T......,.........^:::::::::::::::::::::::::.....,........T",
			"T.........,.....,,,^T..:::::.......,..:::::::.............:::::...........,.TT",
			"T.........,....,....^..::::::::::::::::::::::..,....,.....,......,....,.,..,.T",
			"T.,............,..o...^::::::::::::::::::::::.,..........,....,.........,...oT",
			"T,..,...,.........,^o..::::::::::::::::::...,..................,...,...,.....T",
			"T....,.,.,.,........,.,:::::...,......:::....,......:::::...,..,.........,...T",
			"T.,............,.,..,....,............:::::::::::::::::::,....,.......,......T",
			"T..,,...,.........,................,.,:::::::::::::::::::.....,.,..TTbo.T....T",
			"T...,...To.b,...,..,....,,...Tb.......:::::::::::::::::::,.........obT.bb^,..T",
			"T......,.,b...,...........................,,........:::::............oT.,T...T",
			"T.....Tbo..b................,...,........,...,...o,.o.,....,.......^,.,......T",
			"T.....,o.Tbo,....,.......,,.,....................^.T.^......,........b^b,....T",
			"T,,.,,..,,.T^b....,................,....,,....,..T..^...,,.....,.,..obT.,....T",
			"T...,..bT.T.^,..........,.................,,........,...,.,,............,,...T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT"
		],
		"start": {
			"x": 3,
			"y": 28
		},
		"npcs": [
			{
				"id": "mountains_guide",
				"x": 7,
				"y": 25,
				"name": "Sentinela Eira",
				"kind": "quest"
			}
		],
		"enemies": [
			{
				"id": "mountains-0",
				"type": "frost_wolf",
				"x": 15,
				"y": 13
			},
			{
				"id": "mountains-1",
				"type": "frost_wolf",
				"x": 21,
				"y": 21
			},
			{
				"id": "mountains-2",
				"type": "frost_wolf",
				"x": 14,
				"y": 38
			},
			{
				"id": "mountains-3",
				"type": "frost_wolf",
				"x": 25,
				"y": 44
			},
			{
				"id": "mountains-4",
				"type": "frost_wolf",
				"x": 32,
				"y": 11
			},
			{
				"id": "mountains-5",
				"type": "frost_wolf",
				"x": 35,
				"y": 36
			},
			{
				"id": "mountains-6",
				"type": "frost_wolf",
				"x": 42,
				"y": 42
			},
			{
				"id": "mountains-7",
				"type": "frost_wolf",
				"x": 43,
				"y": 16
			},
			{
				"id": "mountains-8",
				"type": "frost_wolf",
				"x": 50,
				"y": 26
			},
			{
				"id": "mountains-9",
				"type": "ice_golem",
				"x": 58,
				"y": 11
			},
			{
				"id": "mountains-10",
				"type": "ice_golem",
				"x": 60,
				"y": 40
			},
			{
				"id": "mountains-11",
				"type": "ice_golem",
				"x": 54,
				"y": 48
			},
			{
				"id": "mountains-12",
				"type": "ice_golem",
				"x": 66,
				"y": 25
			},
			{
				"id": "mountains-13",
				"type": "ice_golem",
				"x": 67,
				"y": 38
			},
			{
				"id": "mountains-boss",
				"type": "frost_drake",
				"x": 69,
				"y": 28
			}
		],
		"exits": [
			{
				"x": 2,
				"y": 29,
				"to": "crypt",
				"spawn": {
					"x": 19,
					"y": 23
				}
			},
			{
				"x": 75,
				"y": 28,
				"to": "capital",
				"spawn": {
					"x": 3,
					"y": 28
				}
			},
			{
				"x": 39,
				"y": 2,
				"to": "frosthold",
				"spawn": {
					"x": 3,
					"y": 24
				}
			}
		],
		"theme": "village",
		"tint": "#c6d9e4",
		"min_level": 15,
		"max_level": 23,
		"color": "#c5d5e6",
		"weather": "snow",
		"loot_tier": 2,
		"town": false,
		"resources": [
			{
				"id": "mountains-resource-0",
				"x": 67,
				"y": 53,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-1",
				"x": 68,
				"y": 46,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-2",
				"x": 19,
				"y": 52,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-3",
				"x": 40,
				"y": 50,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-4",
				"x": 16,
				"y": 27,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-5",
				"x": 17,
				"y": 4,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-6",
				"x": 46,
				"y": 48,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-7",
				"x": 13,
				"y": 8,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-8",
				"x": 16,
				"y": 11,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-9",
				"x": 6,
				"y": 49,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-10",
				"x": 37,
				"y": 23,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-11",
				"x": 11,
				"y": 13,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-12",
				"x": 6,
				"y": 42,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-13",
				"x": 27,
				"y": 21,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-14",
				"x": 22,
				"y": 18,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-15",
				"x": 44,
				"y": 35,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-16",
				"x": 42,
				"y": 11,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-17",
				"x": 8,
				"y": 21,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-18",
				"x": 56,
				"y": 4,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-19",
				"x": 35,
				"y": 17,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-20",
				"x": 30,
				"y": 28,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "mountains-resource-21",
				"x": 38,
				"y": 42,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			}
		],
		"world_pos": [
			4,
			0
		]
	},
	"capital": {
		"id": "capital",
		"name": "Vigília de Aurora",
		"subtitle": "Capital das três ordens",
		"width": 78,
		"height": 56,
		"tiles": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T..T...o....,..,.........,.....,.......,,.....bb.o...........,...b....,...,..T",
			"T...,.T,o^T...............,...,..........,,.,.b.....,.,.....,.,...b,...,..,.,T",
			"T..,b.^.^......,.,...,......................,..,.........,...........,....,..T",
			"T..................,.....,..........,,.......,...,...,.,..............,......T",
			"T.............,......,.....,...,.....................,..............,.,......T",
			"T....,...,,..,..,.....,...............,.,.........,...bTbT^.....,.......,..,.T",
			"T..............,.........,.......,.,.b.,,.........,..b.^..o.....,,,..,....,.,T",
			"T......,..,......,..HHHHHHHH..,..,T...^^b............,.^.,b..,..,......,.,...T",
			"T........,.,...,....HHHHHHHH..,.,..^bbT^^,,............HHHHHHHH..,..,........T",
			"T...,.,.....HHHHHHHHHHHHHHHH..,.,.b.T..b....,.......,..HHHHHHHH..............T",
			"T.,.........HHHHHHHHHHHHHHHH,.....Tbo.^.T.............,HHHHHHHH...........,..T",
			"T.....,....,HHHHHHHHWWWDWWWW......,.,..........,,...,..HHHHHHHH..,..,,,.,....T",
			"T,..........HHHHHHHH...,.....,..,..,.,...,...,....,.,..WWWDWWWW.,...,........T",
			"T...........WWWDWWWW.......,.,,.................,..,......,....,.,.,........,T",
			"T..........,......,..,,.^.bToT,....,.,..........,.........,.......,....,,....T",
			"T,....................,..,..^^o..,...........,,.,.,......,.......,.b^........T",
			"T..........,....,......b..,,bb........,,...,.....,.............HHHHHHHH,...,.T",
			"T..........,..........,.b..^.o....,......,..,...,,....,.......,HHHHHHHH,.,,..T",
			"T,.,.....,...,.......,..T..TT,.......:::::........,.,...,......HHHHHHHH,,..,.T",
			"T......,....,...,.,...,^.bo^o.,......:::::......,....,......,..HHHHHHHH......T",
			"T.,,.............,,..,,,............,:::::.........,....,....,.WWWDWWWW......T",
			"T.........,.....b.T..................:::::....,...............,...,.......,..T",
			"T............o..,.,.,.,.....,.:::::.,:::::,:::::.,.,.....o....,,............bT",
			"T...........,b^o.ooT.,....,.,.::::::::::::::::::....,..^T.^o,.........,.,..b^T",
			"T.....,......bb^T.boT..,......::::::::::::::::::......^.ToT...,..........,.o,T",
			"T:::::....,.b.....oo,..,......::::::::::::::::::,...,..b.ooT.....,.......::::T",
			"T::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::T",
			"T::.::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::.::T",
			"T::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::T",
			"T:::::....,...,................,...,.:::::.,.,..,...,....,..,.........,,.::::T",
			"T...^.T....,.,................:::::,..:::.,.,:::::o.....,........,...........T",
			"T,..TT^o^................,....::::::::::::::::::::o............,........,..,.T",
			"T.b^..ooo..........,,..,......::::::::::::::::::::T..,.....,.,.,...,.........T",
			"T...T,b^.....,....,......,....::::::::::::::::::::T.,........,.....,,....,.,,T",
			"T.,...bb..,.,...........,...,.:::::..:::::.^.:::::.........,,.,...,..,.......T",
			"T....b,..............,,.......,...,..:::::.^T.Too..........,................,T",
			"T,.....,,...........,..,.............:::::.,...b............,................T",
			"T.,.,..........,,..,,....,...,.,,....:::::.,..,......,......,.............,..T",
			"T....,,....,HHHHHHHH,,..,..,........TTb.....,,,.............,...,,...,.......T",
			"T...........HHHHHHHH.,.........,,obooTo.....,.....,.HHHHHHHH...,.,,...,....T^T",
			"T..........,HHHHHHHH......,.....,..,b..........,,...HHHHHHHH................^T",
			"T...........HHHHHHHH.,....,...,...TT.^T............,HHHHHHHH....,.,.....,,.boT",
			"T......,.,..WWWDWWWW,......,.,..,.oo.^Tb.,.,.....,..HHHHHHHH..,HHHHHHHH,.bTo.T",
			"T..............o..,...HHHHHHHH.....^o............,..WWWDWWWW...HHHHHHHH.....^T",
			"T..,............,T....HHHHHHHH,..,,,.,..,,..,............,.....HHHHHHHH....b^T",
			"T......,.....,...,.,..HHHHHHHH........,......,...,.....,.,.....HHHHHHHH.....,T",
			"T........,.,.........,HHHHHHHH.,,,,..............,.............WWWDWWWW,.....T",
			"T.................,,..WWWDWWWW....,................,............T.,.bo.,.....T",
			"T.....,.....,..,.......^o^.o....,......,.,..,.....,..............o..oT^.,.,..T",
			"T,.....^........,...,..^o^..o,....................,....,.,.....o...T.^^.,...,T",
			"T......b....,.....,..,..bb.bo......,.,..,.........,......,.....^b.obb^T,..,..T",
			"T......bo.b.........,.....b.,.....,..,,.,......o...........,....o.b..T,.,,...T",
			"T....o.,....................,.........,...,.........,............Tb,o........T",
			"T...TToo............,........,.............,,...,...,............,...........T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT"
		],
		"start": {
			"x": 3,
			"y": 28
		},
		"npcs": [
			{
				"id": "capital_merchant",
				"x": 32,
				"y": 25,
				"name": "Mestre Mercador",
				"kind": "merchant"
			},
			{
				"id": "capital_smith",
				"x": 45,
				"y": 25,
				"name": "Ferreiro Mael",
				"kind": "smith"
			},
			{
				"id": "capital_alchemist",
				"x": 32,
				"y": 33,
				"name": "Alquimista Sol",
				"kind": "alchemist"
			},
			{
				"id": "faction_wardens",
				"x": 39,
				"y": 21,
				"name": "Comandante da Vigília",
				"kind": "faction"
			},
			{
				"id": "faction_ancients",
				"x": 47,
				"y": 33,
				"name": "Oráculo da Aurora",
				"kind": "faction"
			},
			{
				"id": "faction_traders",
				"x": 39,
				"y": 36,
				"name": "Mestre do Sindicato",
				"kind": "faction"
			}
		],
		"enemies": [],
		"exits": [
			{
				"x": 2,
				"y": 28,
				"to": "mountains",
				"spawn": {
					"x": 74,
					"y": 28
				}
			},
			{
				"x": 75,
				"y": 28,
				"to": "desert",
				"spawn": {
					"x": 40,
					"y": 54
				}
			},
			{
				"x": 39,
				"y": 28,
				"to": "home",
				"spawn": {
					"x": 3,
					"y": 16
				}
			}
		],
		"theme": "village",
		"tint": "#c3cda4",
		"min_level": 20,
		"max_level": 50,
		"color": "#e1be85",
		"weather": "clear",
		"loot_tier": 3,
		"town": true,
		"resources": [
			{
				"id": "capital-resource-0",
				"x": 19,
				"y": 31,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-1",
				"x": 10,
				"y": 47,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-2",
				"x": 9,
				"y": 15,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-3",
				"x": 29,
				"y": 4,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-4",
				"x": 66,
				"y": 14,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-5",
				"x": 35,
				"y": 24,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-6",
				"x": 37,
				"y": 37,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-7",
				"x": 71,
				"y": 22,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-8",
				"x": 47,
				"y": 3,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-9",
				"x": 74,
				"y": 8,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-10",
				"x": 47,
				"y": 31,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-11",
				"x": 59,
				"y": 34,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-12",
				"x": 54,
				"y": 49,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-13",
				"x": 4,
				"y": 36,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-14",
				"x": 73,
				"y": 28,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-15",
				"x": 13,
				"y": 51,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-16",
				"x": 30,
				"y": 47,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-17",
				"x": 75,
				"y": 32,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-18",
				"x": 51,
				"y": 25,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-19",
				"x": 26,
				"y": 13,
				"kind": "fishing",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-20",
				"x": 42,
				"y": 48,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "capital-resource-21",
				"x": 48,
				"y": 53,
				"kind": "woodcutting",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			}
		],
		"world_pos": [
			5,
			2
		],
		"features": [
			{
				"id": "aurora_gate",
				"kind": "passage",
				"x": 26,
				"y": 38,
				"to": "aurora_cistern",
				"spawn": {
					"x": 5,
					"y": 14
				},
				"mode": "gate",
				"key": "tide_key",
				"name": "Porta da cisterna"
			}
		]
	},
	"eclipse": {
		"id": "eclipse",
		"name": "Terras do Eclipse",
		"subtitle": "Fortalezas da noite eterna",
		"width": 84,
		"height": 60,
		"tiles": [
			"####################################################################################",
			"#..c.#c..............#..c.....................................ccxx.................#",
			"#..##c#.....................................................#.cx#c.................#",
			"#..cccc............................................................................#",
			"#..................................................................................#",
			"#..................................................cx..............................#",
			"#.................................................x#...............................#",
			"#..................................................c.c.x...........................#",
			"#...........#...................c.c.................cc..x..........................#",
			"#................................c.#c..............#.cxx...........................#",
			"#...............................c.....................x............................#",
			"#...............................c..................................................#",
			"#..................................................................................#",
			"#..................................................................................#",
			"#................................................................................#.#",
			"#...............................................................................c..#",
			"#.......................c.......................................................cx.#",
			"#....................c..xc......................................cc#.............xx.#",
			"#....................c.....#...................................#x.c..............cc#",
			"#...................#.c.xcxx...................................#.#................x#",
			"#....................c.xc.c........................................................#",
			"#..................................................................................#",
			"#..................................................................................#",
			"#............x..c..........................................................#.......#",
			"#.........c#....#c....................................x................##x.#.......#",
			"#.........x##..c.x......................................#.................c........#",
			"#..................................................................................#",
			"#..................................................................................#",
			"#..................................................................................#",
			"#..................................................................................#",
			"#..................................................................................#",
			"#..................................................................................#",
			"#.....#............................................................................#",
			"#ccx..#.................................c...xx.#...................................#",
			"#.x..c..................................#...#..x...................................#",
			"#.#..#..................................c.....#....................................#",
			"#xx.....................................x...#xx....................................#",
			"#...........................................c......................................#",
			"#..................................................................................#",
			"#..................................................................................#",
			"#...........................................................................x......#",
			"#............................................................................#.....#",
			"#............................c...xc#c.......................................#......#",
			"#................................#cx#..................................#..xc.......#",
			"#............................#xxx#..x..................................x...x##.....#",
			"#.............................#xcc.....................................#.c.cc......#",
			"#.......................................................................c.x........#",
			"#..................................................................................#",
			"#.....................x.x.....................................ccc.#................#",
			"#..................cc.#c.....................................c..#..c...............#",
			"#..c.#................x......................................#.xc#.................#",
			"#....x.............#cc...c....................................#.#..................#",
			"#..x................xcx.c....................................#..#.#x...............#",
			"#.c.c.................#..........................................c#................#",
			"#..x.#.........................................................xc..................#",
			"#..................................................................................#",
			"#....................................................x.x...........................#",
			"#.........#x#c....................................c#.xx.x..........................#",
			"#...........###...................................#.xx..x..........................#",
			"####################################################################################"
		],
		"start": {
			"x": 3,
			"y": 30
		},
		"npcs": [
			{
				"id": "eclipse_guide",
				"x": 7,
				"y": 27,
				"name": "Vidente Noctis",
				"kind": "quest"
			}
		],
		"enemies": [
			{
				"id": "eclipse-0",
				"type": "void_reaver",
				"x": 16,
				"y": 14
			},
			{
				"id": "eclipse-1",
				"type": "void_reaver",
				"x": 23,
				"y": 23
			},
			{
				"id": "eclipse-2",
				"type": "void_reaver",
				"x": 15,
				"y": 40
			},
			{
				"id": "eclipse-3",
				"type": "void_reaver",
				"x": 27,
				"y": 48
			},
			{
				"id": "eclipse-4",
				"type": "void_reaver",
				"x": 35,
				"y": 12
			},
			{
				"id": "eclipse-5",
				"type": "void_reaver",
				"x": 37,
				"y": 39
			},
			{
				"id": "eclipse-6",
				"type": "void_reaver",
				"x": 46,
				"y": 45
			},
			{
				"id": "eclipse-7",
				"type": "void_reaver",
				"x": 47,
				"y": 18
			},
			{
				"id": "eclipse-8",
				"type": "void_reaver",
				"x": 54,
				"y": 28
			},
			{
				"id": "eclipse-9",
				"type": "eclipse_mage",
				"x": 63,
				"y": 12
			},
			{
				"id": "eclipse-10",
				"type": "eclipse_mage",
				"x": 64,
				"y": 43
			},
			{
				"id": "eclipse-11",
				"type": "eclipse_mage",
				"x": 58,
				"y": 52
			},
			{
				"id": "eclipse-12",
				"type": "eclipse_mage",
				"x": 71,
				"y": 27
			},
			{
				"id": "eclipse-13",
				"type": "eclipse_mage",
				"x": 73,
				"y": 40
			},
			{
				"id": "eclipse-boss",
				"type": "night_dragon",
				"x": 75,
				"y": 30
			}
		],
		"exits": [
			{
				"x": 2,
				"y": 30,
				"to": "isles",
				"spawn": {
					"x": 72,
					"y": 28
				}
			},
			{
				"x": 81,
				"y": 30,
				"to": "citadel",
				"spawn": {
					"x": 3,
					"y": 30
				}
			}
		],
		"theme": "cave",
		"tint": "#9f86bf",
		"min_level": 48,
		"max_level": 60,
		"color": "#b993ed",
		"weather": "storm",
		"loot_tier": 7,
		"town": false,
		"resources": [
			{
				"id": "eclipse-resource-0",
				"x": 19,
				"y": 58,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-1",
				"x": 39,
				"y": 6,
				"kind": "herbalism",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-2",
				"x": 74,
				"y": 12,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-3",
				"x": 51,
				"y": 21,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-4",
				"x": 78,
				"y": 7,
				"kind": "herbalism",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-5",
				"x": 11,
				"y": 4,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-6",
				"x": 51,
				"y": 34,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-7",
				"x": 34,
				"y": 45,
				"kind": "herbalism",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-8",
				"x": 44,
				"y": 41,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-9",
				"x": 9,
				"y": 17,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-10",
				"x": 54,
				"y": 25,
				"kind": "herbalism",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-11",
				"x": 76,
				"y": 37,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-12",
				"x": 41,
				"y": 10,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-13",
				"x": 15,
				"y": 27,
				"kind": "herbalism",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-14",
				"x": 53,
				"y": 5,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-15",
				"x": 46,
				"y": 3,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-16",
				"x": 74,
				"y": 58,
				"kind": "herbalism",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-17",
				"x": 34,
				"y": 38,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-18",
				"x": 20,
				"y": 20,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-19",
				"x": 15,
				"y": 8,
				"kind": "herbalism",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-20",
				"x": 21,
				"y": 43,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "eclipse-resource-21",
				"x": 57,
				"y": 44,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			}
		],
		"world_pos": [
			8,
			2
		]
	},
	"citadel": {
		"id": "citadel",
		"name": "Cidadela da Bruma",
		"subtitle": "Dungeon final · coração da noite",
		"width": 74,
		"height": 60,
		"tiles": [
			"##########################################################################",
			"##.x............c#.#......................................#x...c.........#",
			"#...................#....................................ccc...#.........#",
			"#........................................................c.x#c...........#",
			"#........................................................................#",
			"#........................................................................#",
			"#........x#....................................x.#..xx...................#",
			"#.........cc..................................#..xx.c....................#",
			"#......c...c...................#..................c.x....................#",
			"#.......x.#...................##c..................#xx...................#",
			"#..............................................xx.c#x....................#",
			"#........................................................................#",
			"#........................................................................#",
			"#........................................................................#",
			"#......................................x.................................#",
			"#......................................###x..............................#",
			"#.....................#..................................................#",
			"#...................c#...................................................#",
			"#.................xc.c...................................................#",
			"#..................xxcx..................................................#",
			"#.................c#..c..................................................#",
			"#........................................................................#",
			"#....................................................................xx..#",
			"#..........#.x......................................................x###.#",
			"#......c...xc.......................................................xc..c#",
			"#..........x..c..................................x...#.............c....c#",
			"#...................................................................c#x..#",
			"#...................................................................#.xx.#",
			"#........................................................................#",
			"#........................................................................#",
			"#........................................................................#",
			"#........................................................................#",
			"#.......................................x..#..............cx.c...........#",
			"#.xx...................................xcc##..............c..c...........#",
			"#.#....................................##..x..............#.c............#",
			"#c......................................x.#.c............................#",
			"#.......................................c#.x.............................#",
			"#......................................#.x...............................#",
			"#........................................................................#",
			"#........................................................................#",
			"#........................................................................#",
			"#.....................................................................xc##",
			"#..........................c#..c.cx...................................#x.#",
			"#..........................c##.x..#.................................#...##",
			"#.........................##....#....................................c..x#",
			"#..........................#....c...................................x#c.c#",
			"#.....................................................................#xx#",
			"#........................................................................#",
			"#.................c..c.......................................c...........#",
			"#...............c.#.x.....................................xxc.#c.........#",
			"#................xcx.c.....................................#.c#..........#",
			"#x...............x..#.x#..................................x....cc........#",
			"#...............##...cx..................................##.c.c..........#",
			"#c...............x.#.#......................................cc.x.........#",
			"#........................................................#c.ccx..........#",
			"#........................................................................#",
			"#.......#.........................................xx.....................#",
			"#.....#cc..#....................................#.#c.x...................#",
			"#.....x#x.c....................................#xxx.##...................#",
			"##########################################################################"
		],
		"start": {
			"x": 3,
			"y": 30
		},
		"npcs": [
			{
				"id": "citadel_guide",
				"x": 7,
				"y": 27,
				"name": "Último Guardião",
				"kind": "quest"
			}
		],
		"enemies": [
			{
				"id": "citadel-0",
				"type": "abyss_guard",
				"x": 14,
				"y": 14
			},
			{
				"id": "citadel-1",
				"type": "abyss_guard",
				"x": 20,
				"y": 23
			},
			{
				"id": "citadel-2",
				"type": "abyss_guard",
				"x": 13,
				"y": 40
			},
			{
				"id": "citadel-3",
				"type": "abyss_guard",
				"x": 24,
				"y": 48
			},
			{
				"id": "citadel-4",
				"type": "abyss_guard",
				"x": 31,
				"y": 12
			},
			{
				"id": "citadel-5",
				"type": "abyss_guard",
				"x": 33,
				"y": 39
			},
			{
				"id": "citadel-6",
				"type": "abyss_guard",
				"x": 40,
				"y": 45
			},
			{
				"id": "citadel-7",
				"type": "abyss_guard",
				"x": 41,
				"y": 18
			},
			{
				"id": "citadel-8",
				"type": "abyss_guard",
				"x": 48,
				"y": 28
			},
			{
				"id": "citadel-9",
				"type": "void_beast",
				"x": 55,
				"y": 12
			},
			{
				"id": "citadel-10",
				"type": "void_beast",
				"x": 56,
				"y": 43
			},
			{
				"id": "citadel-11",
				"type": "void_beast",
				"x": 51,
				"y": 52
			},
			{
				"id": "citadel-12",
				"type": "void_beast",
				"x": 62,
				"y": 27
			},
			{
				"id": "citadel-13",
				"type": "void_beast",
				"x": 64,
				"y": 40
			},
			{
				"id": "citadel-boss",
				"type": "beast_king",
				"x": 65,
				"y": 30
			}
		],
		"exits": [
			{
				"x": 2,
				"y": 30,
				"to": "eclipse",
				"spawn": {
					"x": 80,
					"y": 30
				}
			}
		],
		"theme": "cave",
		"tint": "#cfa6b9",
		"min_level": 55,
		"max_level": 70,
		"color": "#df9c9c",
		"weather": "storm",
		"loot_tier": 7,
		"town": false,
		"resources": [
			{
				"id": "citadel-resource-0",
				"x": 45,
				"y": 25,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-1",
				"x": 33,
				"y": 57,
				"kind": "herbalism",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-2",
				"x": 38,
				"y": 16,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-3",
				"x": 31,
				"y": 13,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-4",
				"x": 10,
				"y": 38,
				"kind": "herbalism",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-5",
				"x": 36,
				"y": 32,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-6",
				"x": 48,
				"y": 51,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-7",
				"x": 48,
				"y": 9,
				"kind": "herbalism",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-8",
				"x": 22,
				"y": 58,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-9",
				"x": 33,
				"y": 51,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-10",
				"x": 55,
				"y": 53,
				"kind": "herbalism",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-11",
				"x": 25,
				"y": 46,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-12",
				"x": 14,
				"y": 44,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-13",
				"x": 30,
				"y": 4,
				"kind": "herbalism",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-14",
				"x": 26,
				"y": 32,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-15",
				"x": 66,
				"y": 13,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-16",
				"x": 41,
				"y": 29,
				"kind": "herbalism",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-17",
				"x": 5,
				"y": 44,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-18",
				"x": 58,
				"y": 22,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-19",
				"x": 7,
				"y": 5,
				"kind": "herbalism",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-20",
				"x": 67,
				"y": 56,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			},
			{
				"id": "citadel-resource-21",
				"x": 52,
				"y": 28,
				"kind": "mining",
				"tier": 4,
				"amount": 3,
				"cooldown": 44
			}
		],
		"world_pos": [
			9,
			1
		],
		"features": [
			{
				"id": "veil_shaft",
				"kind": "passage",
				"x": 60,
				"y": 36,
				"to": "citadel_reliquary",
				"spawn": {
					"x": 5,
					"y": 18
				},
				"mode": "shovel",
				"tool": "shovel",
				"secret": true,
				"name": "Laje solta do relicário"
			}
		]
	},
	"frosthold": {
		"id": "frosthold",
		"name": "Cripta do Inverno",
		"subtitle": "Dungeon opcional · gelo ancestral",
		"width": 60,
		"height": 48,
		"tiles": [
			"############################################################",
			"#............xcx.x......................................c.x#",
			"#............x.#..c....................................#..x#",
			"#..........................................................#",
			"#..........................................................#",
			"#..........................................................#",
			"#..x..cc.....................................c...xx........#",
			"#.......c..........................................x.......#",
			"#.....#.........................................x.c........#",
			"#..x.##...........................................#........#",
			"#....#c..........................................cx........#",
			"#...............................................c..........#",
			"#..........................................................#",
			"#..........................................................#",
			"#....................................x.#...................#",
			"#.....................................xx...................#",
			"#....................................#cx...................#",
			"#................................c.#xxxx...................#",
			"#...................................x......................#",
			"#..........................................................#",
			"#..........................................................#",
			"#..........................................................#",
			"#..........................................................#",
			"#..........................................................#",
			"#..........................................................#",
			"#..........................................................#",
			"#.....c...#..............c.c....................c..........#",
			"#...#x.cx.x....................................#...........#",
			"#...c.cx.c.................................................#",
			"#....x..c..................................................#",
			"#..........................................................#",
			"#.......................................................xcx#",
			"#..........................................................#",
			"#......................................................xc..#",
			"#......................................................x...#",
			"#.......................................................x..#",
			"#...................................#......................#",
			"#.....................................#x...................#",
			"#..........................................................#",
			"#..........................................................#",
			"#..........................................................#",
			"#........................x#xc..............................#",
			"#.......................cx.c..................c............#",
			"#......................#x...xc#c...........................#",
			"#......................x.#...#.............................#",
			"#......................#xx..c..............................#",
			"#........................xx................................#",
			"############################################################"
		],
		"start": {
			"x": 3,
			"y": 24
		},
		"npcs": [
			{
				"id": "frosthold_guide",
				"x": 7,
				"y": 21,
				"name": "Guia Isen",
				"kind": "quest"
			}
		],
		"enemies": [
			{
				"id": "frosthold-0",
				"type": "frost_wolf",
				"x": 12,
				"y": 11
			},
			{
				"id": "frosthold-1",
				"type": "frost_wolf",
				"x": 16,
				"y": 18
			},
			{
				"id": "frosthold-2",
				"type": "frost_wolf",
				"x": 10,
				"y": 32
			},
			{
				"id": "frosthold-3",
				"type": "frost_wolf",
				"x": 19,
				"y": 38
			},
			{
				"id": "frosthold-4",
				"type": "frost_wolf",
				"x": 25,
				"y": 9
			},
			{
				"id": "frosthold-5",
				"type": "frost_wolf",
				"x": 27,
				"y": 31
			},
			{
				"id": "frosthold-6",
				"type": "frost_wolf",
				"x": 33,
				"y": 36
			},
			{
				"id": "frosthold-7",
				"type": "frost_wolf",
				"x": 33,
				"y": 14
			},
			{
				"id": "frosthold-8",
				"type": "frost_wolf",
				"x": 39,
				"y": 23
			},
			{
				"id": "frosthold-9",
				"type": "ice_golem",
				"x": 45,
				"y": 9
			},
			{
				"id": "frosthold-10",
				"type": "ice_golem",
				"x": 46,
				"y": 34
			},
			{
				"id": "frosthold-11",
				"type": "ice_golem",
				"x": 42,
				"y": 41
			},
			{
				"id": "frosthold-12",
				"type": "ice_golem",
				"x": 51,
				"y": 21
			},
			{
				"id": "frosthold-13",
				"type": "ice_golem",
				"x": 52,
				"y": 32
			},
			{
				"id": "frosthold-boss",
				"type": "winter_titan",
				"x": 51,
				"y": 24
			}
		],
		"exits": [
			{
				"x": 2,
				"y": 24,
				"to": "mountains",
				"spawn": {
					"x": 39,
					"y": 3
				}
			}
		],
		"theme": "cave",
		"tint": "#b9d8ef",
		"min_level": 24,
		"max_level": 35,
		"color": "#9ddcf1",
		"weather": "snow",
		"loot_tier": 4,
		"town": false,
		"resources": [
			{
				"id": "frosthold-resource-0",
				"x": 51,
				"y": 13,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-1",
				"x": 9,
				"y": 23,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-2",
				"x": 29,
				"y": 33,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-3",
				"x": 20,
				"y": 12,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-4",
				"x": 34,
				"y": 29,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-5",
				"x": 26,
				"y": 6,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-6",
				"x": 23,
				"y": 35,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-7",
				"x": 14,
				"y": 5,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-8",
				"x": 14,
				"y": 45,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-9",
				"x": 38,
				"y": 46,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-10",
				"x": 25,
				"y": 31,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-11",
				"x": 41,
				"y": 14,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-12",
				"x": 52,
				"y": 8,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-13",
				"x": 52,
				"y": 19,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-14",
				"x": 11,
				"y": 39,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-15",
				"x": 6,
				"y": 12,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-16",
				"x": 29,
				"y": 17,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-17",
				"x": 53,
				"y": 43,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-18",
				"x": 33,
				"y": 13,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-19",
				"x": 13,
				"y": 33,
				"kind": "herbalism",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-20",
				"x": 3,
				"y": 5,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			},
			{
				"id": "frosthold-resource-21",
				"x": 46,
				"y": 46,
				"kind": "mining",
				"tier": 2,
				"amount": 2,
				"cooldown": 32
			}
		],
		"world_pos": [
			5,
			0
		],
		"floor": -1,
		"features": [
			{
				"id": "ice_shaft",
				"kind": "passage",
				"x": 46,
				"y": 30,
				"to": "frozen_depths",
				"spawn": {
					"x": 5,
					"y": 17
				},
				"mode": "rope",
				"tool": "rope",
				"name": "Poço glacial"
			}
		]
	},
	"sanctuary": {
		"id": "sanctuary",
		"name": "Santuário dos Ecos",
		"subtitle": "Expedição secreta",
		"width": 46,
		"height": 34,
		"tiles": [
			"##############################################",
			"#............................................#",
			"#............................................#",
			"#............................................#",
			"#.......#.b..................................#",
			"#.....b...#..................................#",
			"#...............................b............#",
			"#....o......#.......................#........#",
			"#.........#b....b.............#..............#",
			"#.........o.bo.................b....#........#",
			"#.........b...#..............................#",
			"#............b..##.............o..o...#o#....#",
			"#....o.o....o.#.............o................#",
			"#..........o...................o.............#",
			"#............................................#",
			"#............................................#",
			"#............................................#",
			"#............................................#",
			"#............................................#",
			"#............................................#",
			"#............................................#",
			"#..........b.b..#.............#.....#........#",
			"#.........o....b..................b..........#",
			"#......#....#.....o..........................#",
			"#........#.b...................#.............#",
			"#........##..................................#",
			"#................#............o.#....o.......#",
			"#....o........................#..o.b.b.......#",
			"#....o.........o.............................#",
			"#............#.b..............#......o.......#",
			"#............................................#",
			"#............................................#",
			"#............................................#",
			"##############################################"
		],
		"start": {
			"x": 3,
			"y": 17
		},
		"npcs": [
			{
				"id": "sanctuary_guide",
				"x": 5,
				"y": 16,
				"name": "Exploradora Nara",
				"kind": "quest"
			}
		],
		"enemies": [
			{
				"id": "sanctuary-1",
				"type": "echo_sprite",
				"x": 10,
				"y": 6
			},
			{
				"id": "sanctuary-2",
				"type": "echo_guard",
				"x": 14,
				"y": 6
			},
			{
				"id": "sanctuary-3",
				"type": "echo_sprite",
				"x": 18,
				"y": 6
			},
			{
				"id": "sanctuary-4",
				"type": "echo_guard",
				"x": 22,
				"y": 6
			},
			{
				"id": "sanctuary-5",
				"type": "echo_sprite",
				"x": 26,
				"y": 6
			},
			{
				"id": "sanctuary-6",
				"type": "echo_guard",
				"x": 30,
				"y": 6
			},
			{
				"id": "sanctuary-7",
				"type": "echo_sprite",
				"x": 10,
				"y": 13
			},
			{
				"id": "sanctuary-8",
				"type": "echo_guard",
				"x": 14,
				"y": 13
			},
			{
				"id": "sanctuary-9",
				"type": "echo_sprite",
				"x": 18,
				"y": 13
			},
			{
				"id": "sanctuary-10",
				"type": "echo_guard",
				"x": 22,
				"y": 13
			},
			{
				"id": "sanctuary-11",
				"type": "echo_sprite",
				"x": 26,
				"y": 13
			},
			{
				"id": "sanctuary-12",
				"type": "echo_guard",
				"x": 30,
				"y": 13
			},
			{
				"id": "sanctuary-13",
				"type": "echo_sprite",
				"x": 10,
				"y": 20
			},
			{
				"id": "sanctuary-14",
				"type": "echo_guard",
				"x": 14,
				"y": 20
			},
			{
				"id": "sanctuary-15",
				"type": "echo_sprite",
				"x": 18,
				"y": 20
			},
			{
				"id": "sanctuary-16",
				"type": "echo_guard",
				"x": 22,
				"y": 20
			},
			{
				"id": "sanctuary-boss",
				"type": "echo_keeper",
				"x": 40,
				"y": 17
			}
		],
		"exits": [
			{
				"x": 2,
				"y": 17,
				"to": "forest",
				"spawn": {
					"x": 17,
					"y": 12
				}
			}
		],
		"theme": "cave",
		"tint": "#9bccc4",
		"color": "#9bccc4",
		"min_level": 8,
		"max_level": 15,
		"weather": "cave",
		"loot_tier": 2,
		"town": false,
		"resources": [
			{
				"id": "sanctuary-resource-0",
				"kind": "mining",
				"x": 7,
				"y": 13,
				"tier": 1,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "sanctuary-resource-1",
				"kind": "woodcutting",
				"x": 12,
				"y": 13,
				"tier": 1,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "sanctuary-resource-2",
				"kind": "herbalism",
				"x": 17,
				"y": 13,
				"tier": 1,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "sanctuary-resource-3",
				"kind": "fishing",
				"x": 22,
				"y": 13,
				"tier": 1,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "sanctuary-resource-4",
				"kind": "mining",
				"x": 27,
				"y": 13,
				"tier": 1,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "sanctuary-resource-5",
				"kind": "woodcutting",
				"x": 32,
				"y": 13,
				"tier": 1,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "sanctuary-resource-6",
				"kind": "herbalism",
				"x": 7,
				"y": 21,
				"tier": 1,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "sanctuary-resource-7",
				"kind": "fishing",
				"x": 12,
				"y": 21,
				"tier": 1,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "sanctuary-resource-8",
				"kind": "mining",
				"x": 17,
				"y": 21,
				"tier": 1,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "sanctuary-resource-9",
				"kind": "woodcutting",
				"x": 22,
				"y": 21,
				"tier": 1,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "sanctuary-resource-10",
				"kind": "herbalism",
				"x": 27,
				"y": 21,
				"tier": 1,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "sanctuary-resource-11",
				"kind": "fishing",
				"x": 32,
				"y": 21,
				"tier": 1,
				"amount": 2,
				"cooldown": 35
			}
		],
		"world_pos": [
			1,
			3
		]
	},
	"volcano": {
		"id": "volcano",
		"name": "Caldeira de Ignivar",
		"subtitle": "Expedição secreta",
		"width": 76,
		"height": 52,
		"tiles": [
			"############################################################################",
			"#..........................................................................#",
			"#..........................................................................#",
			"#..........................................................................#",
			"#.......b...o..............#...............#......b...o....................#",
			"#......................................................#....#...o.o...o....#",
			"#............b...........b....b..b.......................#o................#",
			"#....#.#.......#.b...........b......................................b......#",
			"#....b.............................................#........#....#.#.b.....#",
			"#.............##............#....#..............o....#.#...........o.......#",
			"#..................#..o.#.........................#............o...........#",
			"#...........#..#................o.................b.....b.....b............#",
			"#...........o.b..............................o....#o.....o.........b.#.....#",
			"#..............o....o........................................o.......o.....#",
			"#...........................b..............................o...............#",
			"#.......bb....b.......oo......................b...#o.......................#",
			"#.............b..............#.o...........b......b......b.................#",
			"#.............#..............##........................o.......#...........#",
			"#.........o......................#................#........b.#..o....b.....#",
			"#..........#...........#.....................b.b........#....o.............#",
			"#.........................#.......................#.............o.....b....#",
			"#........b...............#......................b.......o.#...o......#.....#",
			"#.......#............o......................................o........#.....#",
			"#..........................................................................#",
			"#..........................................................................#",
			"#..........................................................................#",
			"#..........................................................................#",
			"#..........................................................................#",
			"#..........................................................................#",
			"#..........................................................................#",
			"#.............................##...........b.....................o.........#",
			"#...........................................b...#..o.#o.......#.#..........#",
			"#............b..b.#....o........................................b.o........#",
			"#.....b#...b..........bb.........o........................bo...............#",
			"#.............b....o.......#....oo.........................................#",
			"#...............#...........o...............o...........b........#.........#",
			"#.............................b.............#.........b...........#........#",
			"#.....o......#.b................b..........o.......b...............#.......#",
			"#..........o...........#...................................................#",
			"#.......................b......................o..........#.....#..........#",
			"#.....................o........b..........................b.o.#.#.b........#",
			"#....o....b........o.......#...o...............#o....b..............#......#",
			"#....o.....b....#.o......#..................b...........#..........o.......#",
			"#......#.##..........o.b....b..b.o...............b.......o.................#",
			"#........o.....bo.##..........................#b.o......o.....#......#.....#",
			"#.......b...........#........b.#bb..................b.........b............#",
			"#..........oo..b..............................#.............b..............#",
			"#...............................#..........b...b.................o.........#",
			"#..........................................................................#",
			"#..........................................................................#",
			"#..........................................................................#",
			"############################################################################"
		],
		"start": {
			"x": 3,
			"y": 26
		},
		"npcs": [
			{
				"id": "volcano_guide",
				"x": 5,
				"y": 25,
				"name": "Guardião Fyr",
				"kind": "quest"
			}
		],
		"enemies": [
			{
				"id": "volcano-1",
				"type": "ember_lizard",
				"x": 10,
				"y": 6
			},
			{
				"id": "volcano-2",
				"type": "ember_golem",
				"x": 19,
				"y": 6
			},
			{
				"id": "volcano-3",
				"type": "ember_lizard",
				"x": 28,
				"y": 6
			},
			{
				"id": "volcano-4",
				"type": "ember_golem",
				"x": 37,
				"y": 6
			},
			{
				"id": "volcano-5",
				"type": "ember_lizard",
				"x": 46,
				"y": 6
			},
			{
				"id": "volcano-6",
				"type": "ember_golem",
				"x": 55,
				"y": 6
			},
			{
				"id": "volcano-7",
				"type": "ember_lizard",
				"x": 10,
				"y": 19
			},
			{
				"id": "volcano-8",
				"type": "ember_golem",
				"x": 19,
				"y": 19
			},
			{
				"id": "volcano-9",
				"type": "ember_lizard",
				"x": 28,
				"y": 19
			},
			{
				"id": "volcano-10",
				"type": "ember_golem",
				"x": 37,
				"y": 19
			},
			{
				"id": "volcano-11",
				"type": "ember_lizard",
				"x": 46,
				"y": 19
			},
			{
				"id": "volcano-12",
				"type": "ember_golem",
				"x": 55,
				"y": 19
			},
			{
				"id": "volcano-13",
				"type": "ember_lizard",
				"x": 10,
				"y": 32
			},
			{
				"id": "volcano-14",
				"type": "ember_golem",
				"x": 19,
				"y": 32
			},
			{
				"id": "volcano-15",
				"type": "ember_lizard",
				"x": 28,
				"y": 32
			},
			{
				"id": "volcano-16",
				"type": "ember_golem",
				"x": 37,
				"y": 32
			},
			{
				"id": "volcano-boss",
				"type": "ember_empress",
				"x": 70,
				"y": 26
			}
		],
		"exits": [
			{
				"x": 2,
				"y": 26,
				"to": "isles",
				"spawn": {
					"x": 37,
					"y": 28
				}
			}
		],
		"theme": "cave",
		"tint": "#cf8763",
		"color": "#cf8763",
		"min_level": 60,
		"max_level": 80,
		"weather": "ash",
		"loot_tier": 8,
		"town": false,
		"resources": [
			{
				"id": "volcano-resource-0",
				"kind": "mining",
				"x": 7,
				"y": 22,
				"tier": 4,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "volcano-resource-1",
				"kind": "woodcutting",
				"x": 17,
				"y": 22,
				"tier": 4,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "volcano-resource-2",
				"kind": "herbalism",
				"x": 27,
				"y": 22,
				"tier": 4,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "volcano-resource-3",
				"kind": "fishing",
				"x": 37,
				"y": 22,
				"tier": 4,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "volcano-resource-4",
				"kind": "mining",
				"x": 47,
				"y": 22,
				"tier": 4,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "volcano-resource-5",
				"kind": "woodcutting",
				"x": 57,
				"y": 22,
				"tier": 4,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "volcano-resource-6",
				"kind": "herbalism",
				"x": 7,
				"y": 30,
				"tier": 4,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "volcano-resource-7",
				"kind": "fishing",
				"x": 17,
				"y": 30,
				"tier": 4,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "volcano-resource-8",
				"kind": "mining",
				"x": 27,
				"y": 30,
				"tier": 4,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "volcano-resource-9",
				"kind": "woodcutting",
				"x": 37,
				"y": 30,
				"tier": 4,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "volcano-resource-10",
				"kind": "herbalism",
				"x": 47,
				"y": 30,
				"tier": 4,
				"amount": 2,
				"cooldown": 35
			},
			{
				"id": "volcano-resource-11",
				"kind": "fishing",
				"x": 57,
				"y": 30,
				"tier": 4,
				"amount": 2,
				"cooldown": 35
			}
		],
		"world_pos": [
			8,
			4
		]
	},
	"home": {
		"id": "home",
		"name": "Refúgio do Vale",
		"subtitle": "Refúgio particular",
		"width": 38,
		"height": 32,
		"tiles": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T,,.,,.,.,,,.,,..,......,.,,,,,.,.,,,T",
			"T,,..,.,,..,,,.,.......,.,,,.,,,,,.,.T",
			"T..,..,,....,,.,.,...,,.,.,,...,,..,,T",
			"T,,,,o,o,,o.,,,,,,...,...,..,,.,.,.,,T",
			"T.,,,,,,,HHHHHH,,,....,,,,,.,..,T,,.,T",
			"T,,.,.,,,HHHHHH.,,...,,,,,.,^.,,.,,,.T",
			"T.,..,,oTHHHHHH,.,...,,.T....b,...,.,T",
			"T,,,,,,,,WWWDWW,,,...,.,Tb,.,,b,,,.,,T",
			"T.,.,,..,,,.^..,,,...,,,.^.,^.,o,,,.,T",
			"T,,,.,,^b,..,T,,,,...,.,,.,.,,,.,,.,,T",
			"T.,.,b,o..T,,,..,,....,,b,T,.,,,o,.,.T",
			"T,..,,,,.,,.^,.,,,...,.,,,,..,,,b.,..T",
			"T,.,,.,,,..,,,,,,,....,.,,,,.,,,..,,.T",
			"T....,..,,..,,,..,....,.,,,,...,.,.,.T",
			"T....................................T",
			"T....................................T",
			"T....................................T",
			"T,,,,,,,....,,,,.,...,.,,,..,,,,..,.,T",
			"T,,,.,,.,,.,,...........,,,,.,....,,,T",
			"T,,,,,,..,.,,,..............,,,,.,,,.T",
			"T....,,,T,,,.,..........,,,,,,...,.,,T",
			"T,.,.^,,,.T.,,..........,.b,,.^,.,,,,T",
			"T,,,,,o,..^.,,..........,,,,,,,..,.,.T",
			"T,,,,.o.,,.T,...........,T,o.,^.,,...T",
			"T,,,,,,.,,b,o..,,.....,..,,..,.^o,...T",
			"T,...,.T,,,...,,,.....,.,.,..,,,,.,,,T",
			"T,...,,,,.,.,,,..,...,.,,,,,o,,,,,..,T",
			"T.,.,.,.,,..,,,.,....,,,..,,,,.,,,,.,T",
			"T,,,.,.,,.,.,.,,.,....,,.,,,,..,,,,,,T",
			"T.,,...,.,.,,,.,,.....,,.,.....,,.,,,T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT"
		],
		"start": {
			"x": 3,
			"y": 16
		},
		"npcs": [
			{
				"id": "home_steward",
				"x": 12,
				"y": 10,
				"name": "Zelador da propriedade",
				"kind": "home",
				"dialogue": "Acesse Menu → Propriedade para plantar e cuidar do seu refúgio."
			}
		],
		"enemies": [],
		"exits": [
			{
				"x": 2,
				"y": 16,
				"to": "capital",
				"spawn": {
					"x": 38,
					"y": 28
				}
			}
		],
		"theme": "village",
		"tint": "#d8d2a0",
		"color": "#d8d2a0",
		"min_level": 1,
		"max_level": 80,
		"weather": "clear",
		"loot_tier": 1,
		"town": true,
		"resources": [],
		"world_pos": [
			5,
			1
		]
	},
	"amber_galleries": {
		"id": "amber_galleries",
		"name": "Galerias de Âmbar",
		"subtitle": "Procure suprimentos e o poço do Lago das Raízes.",
		"width": 36,
		"height": 27,
		"tiles": [
			"####################################",
			"####################################",
			"########.........##...........######",
			"########..~~.....##...........######",
			"########..~...................######",
			"########......................######",
			"########......................######",
			"########.........##...........######",
			"########.........##...............##",
			"##...............######...#.......##",
			"##...............######...#.......##",
			"##...............######...#.......##",
			"##...............##...............##",
			"##................................##",
			"##................................##",
			"##................................##",
			"##...............##...............##",
			"##...............##...............##",
			"########.........##...............##",
			"########..~~.....##...........######",
			"#########.~.....###...........######",
			"#########.......###...........######",
			"#########.......###...........######",
			"#########.......###...........######",
			"#########.......###...........######",
			"####################################",
			"####################################"
		],
		"start": {
			"x": 5,
			"y": 13
		},
		"npcs": [],
		"enemies": [
			{
				"id": "amber_galleries_1",
				"type": "amber_beetle",
				"x": 12,
				"y": 11
			},
			{
				"id": "amber_galleries_2",
				"type": "amber_beetle",
				"x": 12,
				"y": 5
			},
			{
				"id": "amber_galleries_3",
				"type": "amber_beetle",
				"x": 24,
				"y": 21
			},
			{
				"id": "amber_galleries_4",
				"type": "amber_beetle",
				"x": 24,
				"y": 15
			},
			{
				"id": "amber_galleries_5",
				"type": "root_lurker",
				"x": 12,
				"y": 21
			}
		],
		"exits": [
			{
				"x": 3,
				"y": 13,
				"to": "cave",
				"spawn": {
					"x": 31,
					"y": 19
				}
			}
		],
		"theme": "cave",
		"tint": "#c6ac78",
		"min_level": 4,
		"max_level": 9,
		"color": "#c6ac78",
		"weather": "cave",
		"loot_tier": 1,
		"resources": [],
		"world_pos": [
			0,
			1
		],
		"floor": -2,
		"root_region": "cave",
		"explore_hint": "Procure suprimentos e o poço do Lago das Raízes.",
		"features": [
			{
				"id": "amber_supplies",
				"kind": "chest",
				"x": 8,
				"y": 13,
				"name": "Baú do mineiro",
				"items": {
					"rope": 1,
					"shovel": 1,
					"torch": 2,
					"health": 2
				},
				"gold": 10,
				"xp": 20
			},
			{
				"id": "root_well",
				"kind": "passage",
				"x": 30,
				"y": 13,
				"to": "root_lake",
				"spawn": {
					"x": 5,
					"y": 16
				},
				"mode": "rope",
				"tool": "rope",
				"name": "Poço das raízes"
			}
		]
	},
	"root_lake": {
		"id": "root_lake",
		"name": "Lago das Raízes",
		"subtitle": "O lago esconde um caminho sob o bosque.",
		"width": 44,
		"height": 32,
		"tiles": [
			"############################################",
			"############################################",
			"##########.........######.........##########",
			"##########.........######..~~.....##########",
			"##########.........######..~......##########",
			"##########.........######.........##########",
			"##########.........######.........##########",
			"##########.........######.........##########",
			"##########.........######.........##########",
			"#############...############...#############",
			"#############...############...#############",
			"##.......####...############...#############",
			"##..................########...#############",
			"##..................#####..................#",
			"##..................#####..................#",
			"##.........................................#",
			"##.........................................#",
			"##.........................................#",
			"##..................#####..................#",
			"##..................#####..................#",
			"##..................########...#############",
			"##..................########...#############",
			"#########...........########...#############",
			"#########...........#####.........##########",
			"#########...........#####.........##########",
			"#########.........................##########",
			"#########.........................##########",
			"#########.........................##########",
			"#########...........#####.........##########",
			"#########...........#####.........##########",
			"############################################",
			"############################################"
		],
		"start": {
			"x": 5,
			"y": 16
		},
		"npcs": [],
		"enemies": [
			{
				"id": "root_lake_1",
				"type": "root_lurker",
				"x": 14,
				"y": 14
			},
			{
				"id": "root_lake_2",
				"type": "root_lurker",
				"x": 14,
				"y": 5
			},
			{
				"id": "root_lake_3",
				"type": "root_lurker",
				"x": 29,
				"y": 26
			},
			{
				"id": "root_lake_4",
				"type": "root_lurker",
				"x": 29,
				"y": 18
			},
			{
				"id": "root_lake_5",
				"type": "root_lurker",
				"x": 14,
				"y": 26
			},
			{
				"id": "root_lake_6",
				"type": "root_keeper",
				"x": 29,
				"y": 5
			}
		],
		"exits": [
			{
				"x": 3,
				"y": 16,
				"to": "amber_galleries",
				"spawn": {
					"x": 29,
					"y": 13
				}
			}
		],
		"theme": "cave",
		"tint": "#88b9ab",
		"min_level": 7,
		"max_level": 12,
		"color": "#88b9ab",
		"weather": "cave",
		"loot_tier": 2,
		"resources": [],
		"world_pos": [
			0,
			1
		],
		"floor": -3,
		"root_region": "cave",
		"explore_hint": "O lago esconde um caminho sob o bosque.",
		"features": [
			{
				"id": "lake_chest",
				"kind": "chest",
				"x": 38,
				"y": 16,
				"name": "Baú de exploração",
				"items": {
					"ring_1": 1,
					"iron_ore": 4,
					"health": 3
				},
				"gold": 35,
				"xp": 100,
				"defeat": "root_lake_6"
			},
			{
				"id": "lake_root_pass",
				"kind": "passage",
				"x": 28,
				"y": 5,
				"to": "root_vault",
				"spawn": {
					"x": 22,
					"y": 5
				},
				"mode": "crack",
				"secret": true,
				"name": "Fenda entre raízes"
			}
		]
	},
	"root_vault": {
		"id": "root_vault",
		"name": "Câmara das Raízes",
		"subtitle": "Uma câmara esquecida: há um caminho para a mina.",
		"width": 34,
		"height": 27,
		"tiles": [
			"##################################",
			"##################################",
			"########.......##...........######",
			"########.......##...........######",
			"########....................######",
			"########....................######",
			"########....................######",
			"########.......##...........######",
			"##.............##...........######",
			"##.......#...########...##########",
			"##...............................#",
			"##...............................#",
			"##...............................#",
			"##...............................#",
			"##...............................#",
			"##...............................#",
			"##...............................#",
			"##.......#...########...##########",
			"##.............##...........######",
			"########.......##...~~......######",
			"########.......##...~.......######",
			"########.......##...........######",
			"########.......##...........######",
			"########.......##...........######",
			"########.......##...........######",
			"##################################",
			"##################################"
		],
		"start": {
			"x": 5,
			"y": 13
		},
		"npcs": [],
		"enemies": [
			{
				"id": "root_vault_1",
				"type": "root_lurker",
				"x": 11,
				"y": 11
			},
			{
				"id": "root_vault_2",
				"type": "root_lurker",
				"x": 11,
				"y": 5
			},
			{
				"id": "root_vault_3",
				"type": "root_lurker",
				"x": 22,
				"y": 21
			},
			{
				"id": "root_vault_4",
				"type": "root_lurker",
				"x": 22,
				"y": 15
			},
			{
				"id": "root_vault_5",
				"type": "root_keeper",
				"x": 11,
				"y": 21
			}
		],
		"exits": [
			{
				"x": 3,
				"y": 13,
				"to": "forest",
				"spawn": {
					"x": 20,
					"y": 18
				}
			}
		],
		"theme": "cave",
		"tint": "#9bb589",
		"min_level": 6,
		"max_level": 12,
		"color": "#9bb589",
		"weather": "cave",
		"loot_tier": 2,
		"resources": [],
		"world_pos": [
			2,
			2
		],
		"floor": -1,
		"root_region": "forest",
		"explore_hint": "Uma câmara esquecida: há um caminho para a mina.",
		"features": [
			{
				"id": "root_lake_pass",
				"kind": "passage",
				"x": 22,
				"y": 5,
				"to": "root_lake",
				"spawn": {
					"x": 29,
					"y": 6
				},
				"mode": "crack",
				"name": "Fenda para o lago"
			},
			{
				"id": "root_cache",
				"kind": "chest",
				"x": 28,
				"y": 13,
				"name": "Baú de exploração",
				"items": {
					"boots_1": 1,
					"rune_fragment": 4,
					"torch": 2
				},
				"gold": 45,
				"xp": 120,
				"defeat": "root_vault_5"
			}
		]
	},
	"valdren_library": {
		"id": "valdren_library",
		"name": "Arquivo de Valdren",
		"subtitle": "Leia a inscrição e acione as três runas na ordem correta.",
		"width": 40,
		"height": 29,
		"tiles": [
			"########################################",
			"########################################",
			"#########.........#####.......##########",
			"#########..~~.....#####.......##########",
			"#########..~......#####.......##########",
			"#########.........#####.......##########",
			"#########.........#####.......##########",
			"########...........####.......##########",
			"########...........####.......##########",
			"##.................######...############",
			"##.................######...#..........#",
			"##..........................#..........#",
			"##.....................................#",
			"##.....................................#",
			"##.................####................#",
			"##.................####................#",
			"##.................####................#",
			"##.................####................#",
			"##.......###...########................#",
			"##.......###...########.......##########",
			"########...........##...........########",
			"########...~~......##...........########",
			"########...~....................########",
			"########........................########",
			"########........................########",
			"########...........##...........########",
			"########...........##...........########",
			"########################################",
			"########################################"
		],
		"start": {
			"x": 5,
			"y": 14
		},
		"npcs": [],
		"enemies": [
			{
				"id": "valdren_library_1",
				"type": "archive_wisp",
				"x": 13,
				"y": 12
			},
			{
				"id": "valdren_library_2",
				"type": "archive_wisp",
				"x": 13,
				"y": 5
			},
			{
				"id": "valdren_library_3",
				"type": "archive_wisp",
				"x": 26,
				"y": 23
			},
			{
				"id": "valdren_library_4",
				"type": "archive_wisp",
				"x": 26,
				"y": 16
			},
			{
				"id": "valdren_library_5",
				"type": "archive_wisp",
				"x": 13,
				"y": 23
			}
		],
		"exits": [
			{
				"x": 3,
				"y": 14,
				"to": "ruins",
				"spawn": {
					"x": 27,
					"y": 6
				}
			}
		],
		"theme": "cave",
		"tint": "#b7a9c7",
		"min_level": 10,
		"max_level": 16,
		"color": "#b7a9c7",
		"weather": "cave",
		"loot_tier": 2,
		"resources": [],
		"world_pos": [
			3,
			1
		],
		"floor": 1,
		"root_region": "ruins",
		"explore_hint": "Leia a inscrição e acione as três runas na ordem correta.",
		"features": [
			{
				"id": "archive_inscription",
				"kind": "inscription",
				"x": 9,
				"y": 14,
				"name": "Inscrição do astrônomo",
				"text": "O dia nasce no Sol, cede à Lua e termina na Estrela. Toque nesses três símbolos nesta ordem para abrir o observatório."
			},
			{
				"id": "archive_sun",
				"kind": "rune",
				"x": 12,
				"y": 5,
				"name": "Runa do Sol",
				"symbol": "sun",
				"puzzle": "archive"
			},
			{
				"id": "archive_moon",
				"kind": "rune",
				"x": 25,
				"y": 23,
				"name": "Runa da Lua",
				"symbol": "moon",
				"puzzle": "archive"
			},
			{
				"id": "archive_star",
				"kind": "rune",
				"x": 26,
				"y": 5,
				"name": "Runa da Estrela",
				"symbol": "star",
				"puzzle": "archive"
			},
			{
				"id": "observatory_gate",
				"kind": "passage",
				"x": 34,
				"y": 14,
				"to": "valdren_observatory",
				"spawn": {
					"x": 5,
					"y": 13
				},
				"mode": "gate",
				"flag": "archive_solved",
				"name": "Porta do observatório"
			}
		]
	},
	"valdren_observatory": {
		"id": "valdren_observatory",
		"name": "Observatório de Valdren",
		"subtitle": "A chave do antigo caminho marítimo repousa aqui.",
		"width": 36,
		"height": 27,
		"tiles": [
			"####################################",
			"####################################",
			"#######...........#...........######",
			"#######...........#...~~......######",
			"#######...............~.......######",
			"#######.......................######",
			"#######.......................######",
			"#######...........#...........######",
			"##................#...........######",
			"##................###.......########",
			"##................................##",
			"##................................##",
			"##................................##",
			"##................###.............##",
			"##................###.............##",
			"##................#####...#.......##",
			"##.......##...#########...#.......##",
			"##.......##...#########...##########",
			"##...............####.......########",
			"########.........####.......########",
			"########.........####.......########",
			"########.........####.......########",
			"########.........####.......########",
			"########.........####.......########",
			"########.........####.......########",
			"####################################",
			"####################################"
		],
		"start": {
			"x": 5,
			"y": 13
		},
		"npcs": [],
		"enemies": [
			{
				"id": "valdren_observatory_1",
				"type": "archive_wisp",
				"x": 12,
				"y": 11
			},
			{
				"id": "valdren_observatory_2",
				"type": "archive_wisp",
				"x": 12,
				"y": 5
			},
			{
				"id": "valdren_observatory_3",
				"type": "archive_wisp",
				"x": 24,
				"y": 21
			},
			{
				"id": "valdren_observatory_4",
				"type": "archive_wisp",
				"x": 24,
				"y": 15
			},
			{
				"id": "valdren_observatory_5",
				"type": "star_sentry",
				"x": 12,
				"y": 21
			}
		],
		"exits": [
			{
				"x": 3,
				"y": 13,
				"to": "valdren_library",
				"spawn": {
					"x": 33,
					"y": 14
				}
			}
		],
		"theme": "cave",
		"tint": "#a9b9d8",
		"min_level": 13,
		"max_level": 18,
		"color": "#a9b9d8",
		"weather": "cave",
		"loot_tier": 3,
		"resources": [],
		"world_pos": [
			3,
			1
		],
		"floor": 2,
		"root_region": "ruins",
		"explore_hint": "A chave do antigo caminho marítimo repousa aqui.",
		"features": [
			{
				"id": "astral_chest",
				"kind": "chest",
				"x": 30,
				"y": 13,
				"name": "Baú de exploração",
				"items": {
					"tide_key": 1,
					"helm_2": 1,
					"rune_fragment": 5
				},
				"gold": 70,
				"xp": 200,
				"defeat": "valdren_observatory_5"
			}
		]
	},
	"tide_tunnel": {
		"id": "tide_tunnel",
		"name": "Túnel das Marés",
		"subtitle": "Um túnel de contrabando liga o porto a Aurora.",
		"width": 50,
		"height": 31,
		"tiles": [
			"##################################################",
			"##################################################",
			"###########...........#######.........############",
			"###########...........#######.........############",
			"###########...........#######.........############",
			"###########...........#######.........############",
			"###########...........#######.........############",
			"###########...........#######.........############",
			"###########...........#######.........############",
			"###############...##############...###############",
			"###############...##############...###############",
			"##.......###.........###########...######.......##",
			"##.......###.........#########.......####.......##",
			"##.......###.........#########.......####.......##",
			"##...................#########.......####.......##",
			"##..............................................##",
			"##..............................................##",
			"##.......###....................................##",
			"##.......###.........#########.......####.......##",
			"##.......###.........#########.......####.......##",
			"###############...############.......#############",
			"###############...##############...###############",
			"#############.......########...........###########",
			"#############.......########...~~......###########",
			"#############..................~.......###########",
			"#############..........................###########",
			"#############..........................###########",
			"#############.......########...........###########",
			"#############.......########...........###########",
			"##################################################",
			"##################################################"
		],
		"start": {
			"x": 5,
			"y": 15
		},
		"npcs": [],
		"enemies": [
			{
				"id": "tide_tunnel_1",
				"type": "tide_crawler",
				"x": 16,
				"y": 13
			},
			{
				"id": "tide_tunnel_2",
				"type": "tide_crawler",
				"x": 16,
				"y": 5
			},
			{
				"id": "tide_tunnel_3",
				"type": "tide_crawler",
				"x": 33,
				"y": 25
			},
			{
				"id": "tide_tunnel_4",
				"type": "tide_crawler",
				"x": 33,
				"y": 17
			},
			{
				"id": "tide_tunnel_5",
				"type": "tide_crawler",
				"x": 16,
				"y": 25
			},
			{
				"id": "tide_tunnel_6",
				"type": "tide_crawler",
				"x": 33,
				"y": 5
			}
		],
		"exits": [
			{
				"x": 3,
				"y": 15,
				"to": "harbor",
				"spawn": {
					"x": 54,
					"y": 32
				}
			}
		],
		"theme": "cave",
		"tint": "#79a8af",
		"min_level": 14,
		"max_level": 22,
		"color": "#79a8af",
		"weather": "cave",
		"loot_tier": 3,
		"resources": [],
		"world_pos": [
			3,
			4
		],
		"floor": -1,
		"root_region": "harbor",
		"explore_hint": "Um túnel de contrabando liga o porto a Aurora.",
		"features": [
			{
				"id": "tide_to_cistern",
				"kind": "passage",
				"x": 44,
				"y": 15,
				"to": "aurora_cistern",
				"spawn": {
					"x": 30,
					"y": 13
				},
				"mode": "stairs",
				"name": "Escada para Aurora"
			},
			{
				"id": "tide_cache",
				"kind": "chest",
				"x": 32,
				"y": 5,
				"name": "Baú de exploração",
				"items": {
					"greater_health": 3,
					"rune_fragment": 5,
					"silver_ore": 3
				},
				"gold": 90,
				"xp": 180
			}
		]
	},
	"aurora_cistern": {
		"id": "aurora_cistern",
		"name": "Cisterna de Aurora",
		"subtitle": "Encontre a saída para a capital e o baú dos contrabandistas.",
		"width": 42,
		"height": 28,
		"tiles": [
			"##########################################",
			"##########################################",
			"#########...........#####.......##########",
			"#########...~~......#####.......##########",
			"#########...~...................##########",
			"#########.......................##########",
			"#########.......................##########",
			"#########...........#####.......##########",
			"#########...........#####.......##########",
			"#############...###########...#..........#",
			"##.......####...#########................#",
			"##.......####...#########................#",
			"##.......#.........######................#",
			"##.......#.........######................#",
			"##.......#.........######................#",
			"##.......................................#",
			"##.......................................#",
			"##.......................................#",
			"##.......#.........######................#",
			"##########.........#####.................#",
			"##########..~~.....#####.........#########",
			"###########.~.....######.........#########",
			"###########.......######.........#########",
			"###########.......######.........#########",
			"###########.......######.........#########",
			"###########.......######.........#########",
			"##########################################",
			"##########################################"
		],
		"start": {
			"x": 5,
			"y": 14
		},
		"npcs": [],
		"enemies": [
			{
				"id": "aurora_cistern_1",
				"type": "tide_crawler",
				"x": 14,
				"y": 12
			},
			{
				"id": "aurora_cistern_2",
				"type": "tide_crawler",
				"x": 14,
				"y": 5
			},
			{
				"id": "aurora_cistern_3",
				"type": "tide_crawler",
				"x": 28,
				"y": 22
			},
			{
				"id": "aurora_cistern_4",
				"type": "tide_crawler",
				"x": 28,
				"y": 16
			},
			{
				"id": "aurora_cistern_5",
				"type": "bone_sentinel",
				"x": 14,
				"y": 22
			}
		],
		"exits": [
			{
				"x": 3,
				"y": 14,
				"to": "capital",
				"spawn": {
					"x": 25,
					"y": 38
				}
			}
		],
		"theme": "cave",
		"tint": "#9bacbc",
		"min_level": 18,
		"max_level": 25,
		"color": "#9bacbc",
		"weather": "cave",
		"loot_tier": 3,
		"resources": [],
		"world_pos": [
			5,
			2
		],
		"floor": -1,
		"root_region": "capital",
		"explore_hint": "Encontre a saída para a capital e o baú dos contrabandistas.",
		"features": [
			{
				"id": "cistern_to_tide",
				"kind": "passage",
				"x": 30,
				"y": 13,
				"to": "tide_tunnel",
				"spawn": {
					"x": 43,
					"y": 15
				},
				"mode": "stairs",
				"name": "Escada para o Porto"
			},
			{
				"id": "cistern_cache",
				"kind": "chest",
				"x": 36,
				"y": 14,
				"name": "Baú de exploração",
				"items": {
					"ring_2": 1,
					"greater_mana": 3
				},
				"gold": 110,
				"xp": 250
			}
		]
	},
	"eclipse_ossuary": {
		"id": "eclipse_ossuary",
		"name": "Ossuário do Eclipse",
		"subtitle": "Cuidado com placas de espinhos. Procure a alavanca e a chave.",
		"width": 45,
		"height": 32,
		"tiles": [
			"#############################################",
			"#############################################",
			"###########.........######.........##########",
			"###########.........######..~~.....##########",
			"###########.........######..~......##########",
			"###########.........######.........##########",
			"###########.........######.........##########",
			"###########.........######.........##########",
			"###########.........######.........##########",
			"##############...############...#############",
			"##############...############...#############",
			"##.......##.........#######.......#.........#",
			"##.......##.........#######.......#.........#",
			"##.......##.........#######.......#.........#",
			"##.......##.......................#.........#",
			"##..........................................#",
			"##..........................................#",
			"##..................#######.................#",
			"##.......##.........#########...###.........#",
			"##.......##.........#########...###.........#",
			"##.......#####...############...###.........#",
			"##.......#####...############...###.........#",
			"##############...############...#############",
			"###########.........#######.......###########",
			"###########.........#######.......###########",
			"###########.......................###########",
			"###########.......................###########",
			"###########.......................###########",
			"###########.........#######.......###########",
			"###########.........#######.......###########",
			"#############################################",
			"#############################################"
		],
		"start": {
			"x": 5,
			"y": 16
		},
		"npcs": [],
		"enemies": [
			{
				"id": "eclipse_ossuary_1",
				"type": "bone_sentinel",
				"x": 15,
				"y": 14
			},
			{
				"id": "eclipse_ossuary_2",
				"type": "bone_sentinel",
				"x": 15,
				"y": 5
			},
			{
				"id": "eclipse_ossuary_3",
				"type": "bone_sentinel",
				"x": 30,
				"y": 26
			},
			{
				"id": "eclipse_ossuary_4",
				"type": "bone_sentinel",
				"x": 30,
				"y": 18
			},
			{
				"id": "eclipse_ossuary_5",
				"type": "bone_sentinel",
				"x": 15,
				"y": 26
			},
			{
				"id": "eclipse_ossuary_6",
				"type": "bone_sentinel",
				"x": 30,
				"y": 5
			}
		],
		"exits": [
			{
				"x": 3,
				"y": 16,
				"to": "crypt",
				"spawn": {
					"x": 29,
					"y": 19
				}
			}
		],
		"theme": "cave",
		"tint": "#b4a9c4",
		"min_level": 18,
		"max_level": 25,
		"color": "#b4a9c4",
		"weather": "cave",
		"loot_tier": 4,
		"resources": [],
		"world_pos": [
			4,
			1
		],
		"floor": -2,
		"root_region": "crypt",
		"explore_hint": "Cuidado com placas de espinhos. Procure a alavanca e a chave.",
		"features": [
			{
				"id": "ossuary_lever",
				"kind": "switch",
				"x": 14,
				"y": 5,
				"name": "Alavanca de bronze",
				"flag": "ossuary_safe"
			},
			{
				"id": "ossuary_trap_0",
				"kind": "trap",
				"x": 20,
				"y": 15,
				"name": "Placa de espinhos",
				"damage": 38,
				"disabled_by": "ossuary_safe"
			},
			{
				"id": "ossuary_trap_1",
				"kind": "trap",
				"x": 29,
				"y": 17,
				"name": "Placa de espinhos",
				"damage": 38,
				"disabled_by": "ossuary_safe"
			},
			{
				"id": "ossuary_trap_2",
				"kind": "trap",
				"x": 35,
				"y": 16,
				"name": "Placa de espinhos",
				"damage": 38,
				"disabled_by": "ossuary_safe"
			},
			{
				"id": "ossuary_trap_3",
				"kind": "trap",
				"x": 30,
				"y": 25,
				"name": "Placa de espinhos",
				"damage": 38,
				"disabled_by": "ossuary_safe"
			},
			{
				"id": "ossuary_cache",
				"kind": "chest",
				"x": 39,
				"y": 16,
				"name": "Baú de exploração",
				"items": {
					"ossuary_key": 1,
					"greater_health": 4,
					"rune_fragment": 6
				},
				"gold": 125,
				"xp": 280
			},
			{
				"id": "sepulcher_gate",
				"kind": "passage",
				"x": 39,
				"y": 13,
				"to": "eclipse_vault",
				"spawn": {
					"x": 5,
					"y": 15
				},
				"mode": "gate",
				"key": "ossuary_key",
				"name": "Portão do sepulcro"
			}
		]
	},
	"eclipse_vault": {
		"id": "eclipse_vault",
		"name": "Sepulcro do Eclipse",
		"subtitle": "O Senhor do Sepulcro protege tesouros antigos.",
		"width": 44,
		"height": 30,
		"tiles": [
			"############################################",
			"############################################",
			"#########...........####...........#########",
			"#########...........####...........#########",
			"#########..........................#########",
			"#########..........................#########",
			"#########..........................#########",
			"#########...........####...........#########",
			"#########...........####...........#########",
			"#############...############...#############",
			"#########...........########...#############",
			"#########...........########...##..........#",
			"##.............................##..........#",
			"##.........................................#",
			"##.........................................#",
			"##..................#####..................#",
			"##..................#####..................#",
			"##.......####...#########..................#",
			"##.......####...#########..................#",
			"#############...#########..................#",
			"#############...#########.........##########",
			"##########.........######.........##########",
			"##########.........#######.~~....###########",
			"##########.........#######.~.....###########",
			"##########.........#######.......###########",
			"##########.........#######.......###########",
			"##########.........#######.......###########",
			"##########.........#######.......###########",
			"############################################",
			"############################################"
		],
		"start": {
			"x": 5,
			"y": 15
		},
		"npcs": [],
		"enemies": [
			{
				"id": "eclipse_vault_1",
				"type": "bone_sentinel",
				"x": 14,
				"y": 13
			},
			{
				"id": "eclipse_vault_2",
				"type": "bone_sentinel",
				"x": 14,
				"y": 5
			},
			{
				"id": "eclipse_vault_3",
				"type": "bone_sentinel",
				"x": 29,
				"y": 24
			},
			{
				"id": "eclipse_vault_4",
				"type": "bone_sentinel",
				"x": 29,
				"y": 17
			},
			{
				"id": "eclipse_vault_5",
				"type": "bone_sentinel",
				"x": 14,
				"y": 24
			},
			{
				"id": "eclipse_vault_6",
				"type": "sepulcher_lord",
				"x": 29,
				"y": 5
			}
		],
		"exits": [
			{
				"x": 3,
				"y": 15,
				"to": "eclipse_ossuary",
				"spawn": {
					"x": 38,
					"y": 13
				}
			}
		],
		"theme": "cave",
		"tint": "#9f83bc",
		"min_level": 23,
		"max_level": 32,
		"color": "#9f83bc",
		"weather": "cave",
		"loot_tier": 4,
		"resources": [],
		"world_pos": [
			4,
			1
		],
		"floor": -3,
		"root_region": "crypt",
		"explore_hint": "O Senhor do Sepulcro protege tesouros antigos.",
		"features": [
			{
				"id": "sepulcher_cache",
				"kind": "chest",
				"x": 38,
				"y": 15,
				"name": "Baú de exploração",
				"items": {
					"frost_amulet": 1,
					"rune_fragment": 10,
					"greater_health": 4
				},
				"gold": 230,
				"xp": 500,
				"defeat": "eclipse_vault_6"
			}
		]
	},
	"frozen_depths": {
		"id": "frozen_depths",
		"name": "Profundezas Gélidas",
		"subtitle": "Uma camada ainda mais fria esconde o Colosso Glacial.",
		"width": 48,
		"height": 34,
		"tiles": [
			"################################################",
			"################################################",
			"############.........########.......############",
			"############..~~.....########.......############",
			"############..~......########.......############",
			"############.........########.......############",
			"############.........########.......############",
			"############.........########.......############",
			"############.........########.......############",
			"###############...#############...##############",
			"###############...#############...##############",
			"###############...#############...##############",
			"##.......######...##########.........###########",
			"##.......##...........######.........###########",
			"##.......##...........######.........##.......##",
			"##...................................##.......##",
			"##............................................##",
			"##............................................##",
			"##.......##...........######..................##",
			"##.......##...........######.........##.......##",
			"##.......######...##########.........##.......##",
			"##.......######...##########.........###########",
			"##.......######...##########.........###########",
			"###############...#############...##############",
			"###############...#############...##############",
			"#############.......########.........###########",
			"#############.~~....########.........###########",
			"#############.~......................###########",
			"#############........................###########",
			"#############........................###########",
			"#############.......########.........###########",
			"#############.......########.........###########",
			"################################################",
			"################################################"
		],
		"start": {
			"x": 5,
			"y": 17
		},
		"npcs": [],
		"enemies": [
			{
				"id": "frozen_depths_1",
				"type": "glacial_spider",
				"x": 16,
				"y": 15
			},
			{
				"id": "frozen_depths_2",
				"type": "glacial_spider",
				"x": 16,
				"y": 5
			},
			{
				"id": "frozen_depths_3",
				"type": "glacial_spider",
				"x": 32,
				"y": 28
			},
			{
				"id": "frozen_depths_4",
				"type": "glacial_spider",
				"x": 32,
				"y": 19
			},
			{
				"id": "frozen_depths_5",
				"type": "glacial_spider",
				"x": 16,
				"y": 28
			},
			{
				"id": "frozen_depths_6",
				"type": "glacial_spider",
				"x": 32,
				"y": 5
			},
			{
				"id": "frozen_depths_7",
				"type": "glacial_colossus",
				"x": 42,
				"y": 19
			}
		],
		"exits": [
			{
				"x": 3,
				"y": 17,
				"to": "frosthold",
				"spawn": {
					"x": 45,
					"y": 30
				}
			}
		],
		"theme": "cave",
		"tint": "#a5d1e7",
		"min_level": 30,
		"max_level": 40,
		"color": "#a5d1e7",
		"weather": "cave",
		"loot_tier": 5,
		"resources": [],
		"world_pos": [
			5,
			0
		],
		"floor": -2,
		"root_region": "frosthold",
		"explore_hint": "Uma camada ainda mais fria esconde o Colosso Glacial.",
		"features": [
			{
				"id": "glacial_cache",
				"kind": "chest",
				"x": 42,
				"y": 17,
				"name": "Baú de exploração",
				"items": {
					"helm_3": 1,
					"rune_fragment": 12,
					"greater_health": 5
				},
				"gold": 350,
				"xp": 800,
				"defeat": "frozen_depths_7"
			}
		]
	},
	"citadel_reliquary": {
		"id": "citadel_reliquary",
		"name": "Relicário do Véu",
		"subtitle": "Desative as armadilhas e enfrente a Serpente do Véu.",
		"width": 52,
		"height": 36,
		"tiles": [
			"####################################################",
			"####################################################",
			"############...........######...........############",
			"############...........######...~~......############",
			"############....................~.......############",
			"############............................############",
			"############............................############",
			"############...........######...........############",
			"############...........######...........############",
			"################...##############...################",
			"################...##############...################",
			"################...##############...################",
			"#############.........###########...################",
			"##.......####.........###########...################",
			"##.......####.........###########...#######.......##",
			"##.......####.........########.........####.......##",
			"##....................########.........####.......##",
			"##....................########....................##",
			"##................................................##",
			"##.......####.....................................##",
			"##.......####..........................####.......##",
			"##.......####.........########.........####.......##",
			"##.......####.........########.........####.......##",
			"##.......#######...###########.........#############",
			"################...##############...################",
			"################...##############...################",
			"################...##############...################",
			"############...........########.......##############",
			"############...........########.......##############",
			"############...........########.......##############",
			"############...........########.......##############",
			"############...........########.......##############",
			"############...........########.......##############",
			"############...........########.......##############",
			"####################################################",
			"####################################################"
		],
		"start": {
			"x": 5,
			"y": 18
		},
		"npcs": [],
		"enemies": [
			{
				"id": "citadel_reliquary_1",
				"type": "relic_guard",
				"x": 17,
				"y": 16
			},
			{
				"id": "citadel_reliquary_2",
				"type": "relic_guard",
				"x": 17,
				"y": 5
			},
			{
				"id": "citadel_reliquary_3",
				"type": "relic_guard",
				"x": 34,
				"y": 30
			},
			{
				"id": "citadel_reliquary_4",
				"type": "relic_guard",
				"x": 34,
				"y": 20
			},
			{
				"id": "citadel_reliquary_5",
				"type": "relic_guard",
				"x": 17,
				"y": 30
			},
			{
				"id": "citadel_reliquary_6",
				"type": "relic_guard",
				"x": 34,
				"y": 5
			},
			{
				"id": "citadel_reliquary_7",
				"type": "veil_serpent",
				"x": 46,
				"y": 20
			}
		],
		"exits": [
			{
				"x": 3,
				"y": 18,
				"to": "citadel",
				"spawn": {
					"x": 59,
					"y": 36
				}
			}
		],
		"theme": "cave",
		"tint": "#bc92ab",
		"min_level": 60,
		"max_level": 75,
		"color": "#bc92ab",
		"weather": "cave",
		"loot_tier": 8,
		"resources": [],
		"world_pos": [
			9,
			1
		],
		"floor": -1,
		"root_region": "citadel",
		"explore_hint": "Desative as armadilhas e enfrente a Serpente do Véu.",
		"features": [
			{
				"id": "veil_lever",
				"kind": "switch",
				"x": 16,
				"y": 5,
				"name": "Alavanca do Véu",
				"flag": "veil_safe"
			},
			{
				"id": "veil_trap_0",
				"kind": "trap",
				"x": 22,
				"y": 18,
				"name": "Placa do Véu",
				"damage": 110,
				"disabled_by": "veil_safe"
			},
			{
				"id": "veil_trap_1",
				"kind": "trap",
				"x": 34,
				"y": 18,
				"name": "Placa do Véu",
				"damage": 110,
				"disabled_by": "veil_safe"
			},
			{
				"id": "veil_trap_2",
				"kind": "trap",
				"x": 43,
				"y": 19,
				"name": "Placa do Véu",
				"damage": 110,
				"disabled_by": "veil_safe"
			},
			{
				"id": "veil_trap_3",
				"kind": "trap",
				"x": 33,
				"y": 30,
				"name": "Placa do Véu",
				"damage": 110,
				"disabled_by": "veil_safe"
			},
			{
				"id": "veil_cache",
				"kind": "chest",
				"x": 46,
				"y": 18,
				"name": "Baú de exploração",
				"items": {
					"ring_4": 1,
					"eclipse_amulet": 1,
					"rune_fragment": 20,
					"greater_health": 6
				},
				"gold": 750,
				"xp": 1800,
				"defeat": "citadel_reliquary_7"
			}
		]
	}
}

const FRONTIER = preload("res://game/expanded_world.gd")
const LORE = preload("res://game/living_world.gd")
const CITY = preload("res://game/city.gd")
const MYSTERIES = preload("res://game/mystery_rules.gd")
const DEPTHS = preload("res://game/depths.gd")
const BIOMES = preload("res://game/biomes.gd")
const HOMELANDS=preload("res://game/homelands.gd")
const TERRITORIES=preload("res://game/territories.gd")
const CITY_IDENTITY=preload("res://game/city_identity.gd")
const REGIONAL=preload("res://game/regional_economy.gd")
const AGE_WORLD=preload("res://game/age_world.gd")
const SECRET_DUNGEONS=preload("res://game/secret_dungeons.gd")
const CIVILIZATIONS=preload("res://game/civilization_rules.gd")
static var MAPS: Dictionary = _expanded_maps()

static func _expanded_maps() -> Dictionary:
	var result: Dictionary = BASE_MAPS.duplicate(true)
	for id in FRONTIER.REGIONS:
		var map: Dictionary = result[id]
		var extra: Dictionary = FRONTIER.REGIONS[id]
		map["base_width"] = map.width
		map["base_height"] = map.height
		map["base_enemy_count"] = map.enemies.size()
		map.width = extra.width
		map.height = extra.height
		map.tiles = extra.tiles
		map.enemies.append_array(extra.enemies)
		map.resources.append_array(extra.resources)
		map["features"] = map.get("features",[]) + extra.features
		map["zones"] = extra.zones
		map["survey"] = extra.survey
		map.npcs.append_array(LORE.NPCS.get(id,[]))
		map.features.append(LORE.SECRETS[id])
	CITY.decorate(result.village)
	BIOMES.decorate(result)
	MYSTERIES.decorate(result)
	DEPTHS.decorate(result)
	for id in ["forest","desert"]:
		var map:Dictionary=result[id]
		var entries:Array=[{"id":id+"-orc-warrior","type":"orc_warrior","x":65,"y":43},{"id":id+"-orc-shaman","type":"orc_shaman","x":68,"y":44}] if id=="forest" else [{"id":id+"-orc-warrior","type":"orc_warrior","x":64,"y":35},{"id":id+"-orc-shaman","type":"orc_shaman","x":67,"y":43}]
		map.race_spawn_count=entries.size()
		map.enemies.append_array(entries)
	CIVILIZATIONS.decorate(result)
	HOMELANDS.decorate(result)
	TERRITORIES.decorate(result)
	SECRET_DUNGEONS.decorate(result)
	AGE_WORLD.decorate(result)
	_organize_aurora(result.capital)
	return result

# Aurora's expanded geography reused forest/rock tokens as tall watchtowers.
# Keep the original district boundaries and openings, but render them as
# continuous masonry; interior plots regain clear ground. No occupied cell,
# destination, landmark, resource or existing walkable tile is moved.
const AURORA_WATCHTOWERS = [
	Vector2i(0,26),Vector2i(0,30),
	Vector2i(77,16),Vector2i(77,20),Vector2i(77,37),Vector2i(77,41),
	Vector2i(155,25),Vector2i(64,48)
]
static func _organize_aurora(city:Dictionary)->void:
	var district_edges_x:Array=[0,city.width-1,city.base_width-1,city.base_width,city.base_width*2-1,city.base_width*2]
	var district_edges_y:Array=[0,city.height-1,city.base_height-1,city.base_height]
	var kept:Dictionary={}
	for p in AURORA_WATCHTOWERS:kept[p]=true
	# Replace only the overloaded tower tokens. The exact road network,
	# manor footprints, other scenery and passable cells stay intact.
	var tiles:Array=[]
	for y in city.height:
		var row:String=city.tiles[y]
		var cleaned:=PackedStringArray()
		for x in city.width:
			var token:String=row[x]
			if token in ["T","^"] and not kept.has(Vector2i(x,y)):
				token="#" if x in district_edges_x or y in district_edges_y else "."
			cleaned.append(token)
		tiles.append("".join(cleaned))
	city.tiles=tiles

const PUZZLES = {"archive":{"order":["archive_sun","archive_moon","archive_star"],"flag":"archive_solved"}}

const BLOCKED_TILES = "~T^HWD#Fbocx"

const CLASSES = {
	"guardian": {
		"name": "Guerreiro",
		"description": "Luta de perto e aguenta mais golpes.",
		"hp": 125,
		"mana": 40,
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
		"name": "Arqueiro",
		"description": "Dispara à distância e ataca mais rápido.",
		"hp": 95,
		"mana": 55,
		"damage": 9,
		"armor": 1,
		"range": 5,
		"attackDelay": 0.53,
		"weapon": "bow",
		"skillName": "Tiro perfurante",
		"skillDescription": "Dispara a longa distância e reduz a velocidade do alvo.",
		"skillCost": 13,
		"skillDelay": 3.7
	},
	"mystic": {
		"name": "Mago",
		"description": "Usa magia à distância e atinge grupos de inimigos.",
		"hp": 80,
		"mana": 100,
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
	"wand_starter":{"name":"Varinha de aprendiz","kind":"equipment","slot":"weapon","branch":"staff","weapon_form":"wand","attack":2,"buy":18,"sell":4,"icon":"staff","rarity":"Comum","description":"Canalização rápida de curto alcance. Compartilha maestria arcana com cajados."},
	"wand_crystal":{"name":"Varinha de cristal","kind":"equipment","slot":"weapon","branch":"staff","weapon_form":"wand","attack":7,"buy":52,"sell":25,"icon":"staff","rarity":"Incomum","description":"Canalizador leve e rápido, com alcance menor que um cajado."},
	"wand_ember":{"name":"Varinha de brasas","kind":"equipment","slot":"weapon","branch":"staff","weapon_form":"wand","attack":24,"buy":240,"sell":90,"level":12,"mastery":5,"icon":"staff","element":"fire","rarity":"Raro","description":"Canaliza brasas em disparos rápidos de curto alcance."},
	"reg_capital_material":{"name":"Aço de Aurora","kind":"material","icon":"material","sell":9,"rarity":"Incomum","description":"Recurso típico da região. Usado nas oficinas de Mercado dos Estandartes.","regional_origin":"capital","regional_tint":"#bd9a68"},
	"reg_capital_weapon":{"name":"Espada das Torres","kind":"equipment","slot":"weapon","buy":104,"sell":42,"level":7,"icon":"sword","branch":"sword","mastery":3,"attack":17,"rarity":"Incomum","description":"Arma de tradição local, fabricada com aço de aurora.","regional_origin":"capital","regional_tint":"#bd9a68"},
	"reg_capital_armor":{"name":"Cota dos Estandartes","kind":"equipment","slot":"armor","buy":100,"sell":39,"level":7,"icon":"armor","defense":7,"rarity":"Incomum","resists":{"shadow":0.07},"description":"Vestimenta de proteção tradicional, preparada com aço de aurora.","regional_origin":"capital","regional_tint":"#bd9a68"},
	"reg_harbor_material":{"name":"Coral cinzento","kind":"material","icon":"material","sell":9,"rarity":"Incomum","description":"Recurso típico da região. Usado nas oficinas de Empório dos Recifes.","regional_origin":"harbor","regional_tint":"#65b0b9"},
	"reg_harbor_weapon":{"name":"Lança das Correntes","kind":"equipment","slot":"weapon","buy":104,"sell":42,"level":7,"icon":"spear","branch":"spear","mastery":3,"attack":17,"rarity":"Incomum","description":"Arma de tradição local, fabricada com coral cinzento.","regional_origin":"harbor","regional_tint":"#65b0b9","element":"ice"},
	"reg_harbor_armor":{"name":"Casaco dos Navegantes","kind":"equipment","slot":"armor","buy":100,"sell":39,"level":7,"icon":"armor","defense":7,"rarity":"Incomum","resists":{"ice":0.07},"description":"Vestimenta de proteção tradicional, preparada com coral cinzento.","regional_origin":"harbor","regional_tint":"#65b0b9"},
	"reg_arvendal_material":{"name":"Fibra de raiz rubra","kind":"material","icon":"material","sell":9,"rarity":"Incomum","description":"Recurso típico da região. Usado nas oficinas de Bazar das Raízes.","regional_origin":"arvendal","regional_tint":"#8baa67"},
	"reg_arvendal_weapon":{"name":"Arco da Seiva Rubra","kind":"equipment","slot":"weapon","buy":104,"sell":42,"level":7,"icon":"bow","branch":"bow","mastery":3,"attack":17,"rarity":"Incomum","description":"Arma de tradição local, fabricada com fibra de raiz rubra.","regional_origin":"arvendal","regional_tint":"#8baa67","element":"earth"},
	"reg_arvendal_armor":{"name":"Manto de Fibras","kind":"equipment","slot":"armor","buy":100,"sell":39,"level":7,"icon":"armor","defense":7,"rarity":"Incomum","resists":{"poison":0.07},"description":"Vestimenta de proteção tradicional, preparada com fibra de raiz rubra.","regional_origin":"arvendal","regional_tint":"#8baa67"},
	"reg_kragtor_material":{"name":"Couro de espinheiro","kind":"material","icon":"material","sell":9,"rarity":"Incomum","description":"Recurso típico da região. Usado nas oficinas de Forja dos Clãs.","regional_origin":"kragtor","regional_tint":"#9e835e"},
	"reg_kragtor_weapon":{"name":"Machado da Paliçada","kind":"equipment","slot":"weapon","buy":104,"sell":42,"level":7,"icon":"axe","branch":"axe","mastery":3,"attack":17,"rarity":"Incomum","description":"Arma de tradição local, fabricada com couro de espinheiro.","regional_origin":"kragtor","regional_tint":"#9e835e"},
	"reg_kragtor_armor":{"name":"Couraça do Clã","kind":"equipment","slot":"armor","buy":100,"sell":39,"level":7,"icon":"armor","defense":7,"rarity":"Incomum","resists":{"earth":0.07},"description":"Vestimenta de proteção tradicional, preparada com couro de espinheiro.","regional_origin":"kragtor","regional_tint":"#9e835e"},
	"reg_khazren_material":{"name":"Bronze de veios fundos","kind":"material","icon":"material","sell":9,"rarity":"Incomum","description":"Recurso típico da região. Usado nas oficinas de Galeria de Cobre.","regional_origin":"khazren","regional_tint":"#bc9667"},
	"reg_khazren_weapon":{"name":"Montante das Galerias","kind":"equipment","slot":"weapon","buy":136,"sell":55,"level":9,"icon":"greatsword","branch":"greatsword","mastery":3,"attack":21,"rarity":"Incomum","description":"Arma de tradição local, fabricada com bronze de veios fundos.","regional_origin":"khazren","regional_tint":"#bc9667","element":"earth"},
	"reg_khazren_armor":{"name":"Placas de Basalto","kind":"equipment","slot":"armor","buy":128,"sell":52,"level":9,"icon":"armor","defense":9,"rarity":"Incomum","resists":{"fire":0.07},"description":"Vestimenta de proteção tradicional, preparada com bronze de veios fundos.","regional_origin":"khazren","regional_tint":"#bc9667"},
	"reg_grimfenda_material":{"name":"Engrenagem de breu","kind":"material","icon":"material","sell":9,"rarity":"Incomum","description":"Recurso típico da região. Usado nas oficinas de Oficina da Catraca.","regional_origin":"grimfenda","regional_tint":"#b6a967"},
	"reg_grimfenda_weapon":{"name":"Besta da Catraca","kind":"equipment","slot":"weapon","buy":104,"sell":42,"level":7,"icon":"crossbow","branch":"crossbow","mastery":3,"attack":17,"rarity":"Incomum","description":"Arma de tradição local, fabricada com engrenagem de breu.","regional_origin":"grimfenda","regional_tint":"#b6a967"},
	"reg_grimfenda_armor":{"name":"Colete de Rebites","kind":"equipment","slot":"armor","buy":100,"sell":39,"level":7,"icon":"armor","defense":7,"rarity":"Incomum","resists":{"poison":0.07},"description":"Vestimenta de proteção tradicional, preparada com engrenagem de breu.","regional_origin":"grimfenda","regional_tint":"#b6a967"},
	"reg_vargom_material":{"name":"Junco de águas negras","kind":"material","icon":"material","sell":9,"rarity":"Incomum","description":"Recurso típico da região. Usado nas oficinas de Mercado das Canoas.","regional_origin":"vargom","regional_tint":"#72a48b"},
	"reg_vargom_weapon":{"name":"Lança do Junco","kind":"equipment","slot":"weapon","buy":104,"sell":42,"level":7,"icon":"spear","branch":"spear","mastery":3,"attack":17,"rarity":"Incomum","description":"Arma de tradição local, fabricada com junco de águas negras.","regional_origin":"vargom","regional_tint":"#72a48b","element":"poison"},
	"reg_vargom_armor":{"name":"Manto de Musgo","kind":"equipment","slot":"armor","buy":100,"sell":39,"level":7,"icon":"armor","defense":7,"rarity":"Incomum","resists":{"poison":0.07},"description":"Vestimenta de proteção tradicional, preparada com junco de águas negras.","regional_origin":"vargom","regional_tint":"#72a48b"},
	"reg_nexadria_material":{"name":"Pó de lápide","kind":"material","icon":"material","sell":9,"rarity":"Incomum","description":"Recurso típico da região. Usado nas oficinas de Casa dos Relicários.","regional_origin":"nexadria","regional_tint":"#aca0bd"},
	"reg_nexadria_weapon":{"name":"Cajado dos Memorialistas","kind":"equipment","slot":"weapon","buy":136,"sell":55,"level":9,"icon":"staff","branch":"staff","mastery":3,"attack":21,"rarity":"Incomum","description":"Arma de tradição local, fabricada com pó de lápide.","regional_origin":"nexadria","regional_tint":"#aca0bd","element":"shadow"},
	"reg_nexadria_armor":{"name":"Vestes dos Relicários","kind":"equipment","slot":"armor","buy":128,"sell":52,"level":9,"icon":"armor","defense":9,"rarity":"Incomum","resists":{"shadow":0.07},"description":"Vestimenta de proteção tradicional, preparada com pó de lápide.","regional_origin":"nexadria","regional_tint":"#aca0bd"},
	"reg_drakhar_material":{"name":"Geada cristalizada","kind":"material","icon":"material","sell":9,"rarity":"Incomum","description":"Recurso típico da região. Usado nas oficinas de Forja das Escamas.","regional_origin":"drakhar","regional_tint":"#a9d4de"},
	"reg_drakhar_weapon":{"name":"Espada da Crista","kind":"equipment","slot":"weapon","buy":136,"sell":55,"level":9,"icon":"sword","branch":"sword","mastery":3,"attack":21,"rarity":"Incomum","description":"Arma de tradição local, fabricada com geada cristalizada.","regional_origin":"drakhar","regional_tint":"#a9d4de","element":"ice"},
	"reg_drakhar_armor":{"name":"Cota de Geada","kind":"equipment","slot":"armor","buy":128,"sell":52,"level":9,"icon":"armor","defense":9,"rarity":"Incomum","resists":{"ice":0.07},"description":"Vestimenta de proteção tradicional, preparada com geada cristalizada.","regional_origin":"drakhar","regional_tint":"#a9d4de"},
	"reg_noxaria_material":{"name":"Vidro de cinza","kind":"material","icon":"material","sell":9,"rarity":"Incomum","description":"Recurso típico da região. Usado nas oficinas de Fundição da Brasa.","regional_origin":"noxaria","regional_tint":"#d48d70"},
	"reg_noxaria_weapon":{"name":"Cajado do Vidro Negro","kind":"equipment","slot":"weapon","buy":136,"sell":55,"level":9,"icon":"staff","branch":"staff","mastery":3,"attack":21,"rarity":"Incomum","description":"Arma de tradição local, fabricada com vidro de cinza.","regional_origin":"noxaria","regional_tint":"#d48d70","element":"fire"},
	"reg_noxaria_armor":{"name":"Manto das Cinzas","kind":"equipment","slot":"armor","buy":128,"sell":52,"level":9,"icon":"armor","defense":9,"rarity":"Incomum","resists":{"fire":0.07},"description":"Vestimenta de proteção tradicional, preparada com vidro de cinza.","regional_origin":"noxaria","regional_tint":"#d48d70"},
	"reg_asterion_material":{"name":"Cristal de lente celeste","kind":"material","icon":"material","sell":9,"rarity":"Incomum","description":"Recurso típico da região. Usado nas oficinas de Oficina das Lentes.","regional_origin":"asterion","regional_tint":"#c5b7df"},
	"reg_asterion_weapon":{"name":"Cajado do Meridiano","kind":"equipment","slot":"weapon","buy":136,"sell":55,"level":9,"icon":"staff","branch":"staff","mastery":3,"attack":21,"rarity":"Incomum","description":"Arma de tradição local, fabricada com cristal de lente celeste.","regional_origin":"asterion","regional_tint":"#c5b7df","element":"lightning"},
	"reg_asterion_armor":{"name":"Manto do Zênite","kind":"equipment","slot":"armor","buy":128,"sell":52,"level":9,"icon":"armor","defense":9,"rarity":"Incomum","resists":{"lightning":0.07},"description":"Vestimenta de proteção tradicional, preparada com cristal de lente celeste.","regional_origin":"asterion","regional_tint":"#c5b7df"},
	"reg_veilhaven_material":{"name":"Fibra de véu","kind":"material","icon":"material","sell":9,"rarity":"Incomum","description":"Recurso típico da região. Usado nas oficinas de Casa das Lanternas.","regional_origin":"veilhaven","regional_tint":"#917ea9"},
	"reg_veilhaven_weapon":{"name":"Adaga da Penumbra","kind":"equipment","slot":"weapon","buy":136,"sell":55,"level":9,"icon":"dagger","branch":"dagger","mastery":3,"attack":21,"rarity":"Incomum","description":"Arma de tradição local, fabricada com fibra de véu.","regional_origin":"veilhaven","regional_tint":"#917ea9","element":"shadow"},
	"reg_veilhaven_armor":{"name":"Manto do Véu","kind":"equipment","slot":"armor","buy":128,"sell":52,"level":9,"icon":"armor","defense":9,"rarity":"Incomum","resists":{"shadow":0.07},"description":"Vestimenta de proteção tradicional, preparada com fibra de véu.","regional_origin":"veilhaven","regional_tint":"#917ea9"},

	"civ_goblin":{"name":"Insígnia Goblin","kind":"material","icon":"material","rarity":"Raro","unique":true,"description":"Registro único de vitória sobre um líder territorial. Sem bônus de combate."},
	"civ_orc":{"name":"Insígnia Orc","kind":"material","icon":"material","rarity":"Raro","unique":true,"description":"Registro único de vitória sobre um líder territorial. Sem bônus de combate."},
	"civ_troll":{"name":"Marca Troll","kind":"material","icon":"material","rarity":"Raro","unique":true,"description":"Registro único de vitória sobre um líder territorial. Sem bônus de combate."},
	"civ_undead":{"name":"Selo da Necrópole","kind":"material","icon":"material","rarity":"Raro","unique":true,"description":"Registro único de vitória sobre um líder territorial. Sem bônus de combate."},
	"civ_dragon":{"name":"Escama Anciã","kind":"material","icon":"material","rarity":"Raro","unique":true,"description":"Registro único de vitória sobre um líder territorial. Sem bônus de combate."},
	"civ_demon":{"name":"Insígnia Demoníaca","kind":"material","icon":"material","rarity":"Raro","unique":true,"description":"Registro único de vitória sobre um líder territorial. Sem bônus de combate."},

	"trial_thorns_trophy":{"name":"Medalhão dos Espinhos","kind":"material","icon":"material","rarity":"Raro","unique":true,"description":"Marca de vitória na Provação dos Espinhos. Troféu sem bônus de combate."},
	"trial_urns_trophy":{"name":"Insígnia das Urnas","kind":"material","icon":"material","rarity":"Épico","unique":true,"description":"Marca de vitória na Provação das Urnas. Troféu sem bônus de combate."},
	"trial_winter_trophy":{"name":"Brasão do Inverno","kind":"material","icon":"material","rarity":"Lendário","unique":true,"description":"Marca de vitória na Provação do Inverno. Troféu sem bônus de combate."},
	"legend_breu_202612":{"name":"Escama de Varkul · Dezembro 2026","kind":"material","icon":"material","rarity":"Lendário","unique":true,"description":"Troféu exclusivo da primeira Caçada Lendária. A Sombra do Breu foi vencida durante o evento de 04 a 14 de dezembro de 2026. Não concede poder de combate."},
	# Relicário dos Nove Selos — equipamentos encontrados, não vendidos em lojas.
	"spoils_caverns_rare": {"name":"Lâmina do Veio","kind":"equipment","slot":"weapon","level":5,"rarity":"Raro","icon":"sword","description":"Aço esverdeado recuperado da primeira galeria.","sell":24,"spoils":"caverns","spoils_rank":"general","tint":"#78d3c7","branch":"sword","mastery":1,"attack":11},
	"spoils_caverns_epic": {"name":"Escudo da Rocha Viva","kind":"equipment","slot":"shield","level":10,"rarity":"Épico","icon":"shield","description":"Fragmentos de cristal presos em uma placa de ferro.","sell":52,"spoils":"caverns","spoils_rank":"commander","tint":"#78d3c7","branch":"shield","mastery":3,"defense":8},
	"spoils_caverns_legend": {"name":"Cajado do Lago Subterrâneo","kind":"equipment","slot":"weapon","level":12,"rarity":"Lendário","icon":"staff","description":"A água cristalizada nunca derrete.","sell":75,"spoils":"caverns","spoils_rank":"boss","tint":"#78d3c7","branch":"staff","mastery":6,"attack":26,"element":"ice"},
	"spoils_caverns_artifact": {"name":"Lente de Nharok","kind":"equipment","slot":"accessory","level":14,"rarity":"Mítico","icon":"accessory","description":"A lente conserva o último pulso do guardião mineral.","defense":2,"resists":{"lightning":0.08},"spoils":"caverns","spoils_rank":"elite","artifact":"dodge_cost","artifact_value":3,"artifact_hint":"Esquiva consome 3 pontos a menos de vigor.","unique":true,"tint":"#78d3c7"},
	"spoils_forest_rare": {"name":"Arco das Folhas Mortas","kind":"equipment","slot":"weapon","level":5,"rarity":"Raro","icon":"bow","description":"Galho de freixo curvado pelos druidas.","sell":24,"spoils":"forest","spoils_rank":"general","tint":"#96c67b","branch":"bow","mastery":1,"attack":12},
	"spoils_forest_epic": {"name":"Perneiras da Vigília Verde","kind":"equipment","slot":"legs","level":10,"rarity":"Épico","icon":"legs","description":"Couro trançado com fibras dos espinhos.","sell":52,"spoils":"forest","spoils_rank":"commander","tint":"#96c67b","defense":3},
	"spoils_forest_legend": {"name":"Machado do Tronco Antigo","kind":"equipment","slot":"weapon","level":12,"rarity":"Lendário","icon":"axe","description":"Séculos de crescimento gravados no cabo.","sell":75,"spoils":"forest","spoils_rank":"boss","tint":"#96c67b","branch":"axe","mastery":6,"attack":26},
	"spoils_forest_artifact": {"name":"Broto de Vyrna","kind":"equipment","slot":"accessory","level":14,"rarity":"Mítico","icon":"accessory","description":"Uma folha de prata que ainda procura o sol.","defense":2,"resists":{"poison":0.08},"spoils":"forest","spoils_rank":"elite","artifact":"heal_bonus","artifact_value":0.08,"artifact_hint":"Poções e alimentos de vida restauram 8% a mais.","unique":true,"tint":"#96c67b"},
	"spoils_marsh_rare": {"name":"Cajado das Águas Turvas","kind":"equipment","slot":"weapon","level":11,"rarity":"Raro","icon":"staff","description":"Madeira escura que absorveu o veneno das águas.","sell":42,"spoils":"marsh","spoils_rank":"general","tint":"#7ca797","branch":"staff","mastery":6,"attack":24,"element":"poison"},
	"spoils_marsh_epic": {"name":"Cota do Sino Afundado","kind":"equipment","slot":"armor","level":14,"rarity":"Épico","icon":"armor","description":"Elos cobertos por limo e inscrições antigas.","sell":68,"spoils":"marsh","spoils_rank":"commander","tint":"#7ca797","defense":9},
	"spoils_marsh_legend": {"name":"Lança dos Afogados","kind":"equipment","slot":"weapon","level":16,"rarity":"Lendário","icon":"spear","description":"Ponta forjada de bronze submerso.","sell":95,"spoils":"marsh","spoils_rank":"boss","tint":"#7ca797","branch":"spear","mastery":10,"attack":38,"element":"ice"},
	"spoils_marsh_artifact": {"name":"Sino do Refluxo","kind":"equipment","slot":"accessory","level":18,"rarity":"Mítico","icon":"accessory","description":"Seu toque recorda os avisos da cidade submersa.","defense":3,"resists":{"poison":0.1},"spoils":"marsh","spoils_rank":"elite","artifact":"venom","artifact_value":0.2,"artifact_hint":"Dano periódico de veneno reduzido em 20%.","unique":true,"tint":"#7ca797"},
	"spoils_ruins_rare": {"name":"Adaga do Escriba","kind":"equipment","slot":"weapon","level":9,"rarity":"Raro","icon":"dagger","description":"Estilete de metal usado para gravar lápides.","sell":36,"spoils":"ruins","spoils_rank":"general","tint":"#c1a3ec","branch":"dagger","mastery":3,"attack":17},
	"spoils_ruins_epic": {"name":"Elmo dos Arquivistas","kind":"equipment","slot":"head","level":25,"rarity":"Épico","icon":"head","description":"Uma máscara antiga de guardião dos arquivos.","sell":112,"spoils":"ruins","spoils_rank":"commander","tint":"#c1a3ec","defense":6},
	"spoils_ruins_legend": {"name":"Montante do Último Juramento","kind":"equipment","slot":"weapon","level":28,"rarity":"Lendário","icon":"greatsword","description":"A guarda contém as letras do quarto selo.","sell":155,"spoils":"ruins","spoils_rank":"boss","tint":"#c1a3ec","branch":"greatsword","mastery":14,"attack":55,"element":"light"},
	"spoils_ruins_artifact": {"name":"Selo de Aurelion","kind":"equipment","slot":"accessory","level":30,"rarity":"Mítico","icon":"accessory","description":"Um pequeno códice que preserva a linguagem proibida.","defense":3,"resists":{"shadow":0.1},"spoils":"ruins","spoils_rank":"elite","artifact":"rune_cost","artifact_value":2,"artifact_hint":"Runas custam 2 pontos a menos de mana.","unique":true,"tint":"#c1a3ec"},
	"spoils_desert_rare": {"name":"Besta dos Errantes","kind":"equipment","slot":"weapon","level":22,"rarity":"Raro","icon":"crossbow","description":"Madeira ressequida da antiga caravana.","sell":75,"spoils":"desert","spoils_rank":"general","tint":"#e0ba72","branch":"crossbow","mastery":10,"attack":38},
	"spoils_desert_epic": {"name":"Botas do Caminho Soterrado","kind":"equipment","slot":"boots","level":25,"rarity":"Épico","icon":"boots","description":"Solado marcado por cristais das dunas.","sell":112,"spoils":"desert","spoils_rank":"commander","tint":"#e0ba72","defense":4},
	"spoils_desert_legend": {"name":"Lâmina da Tempestade Ocre","kind":"equipment","slot":"weapon","level":28,"rarity":"Lendário","icon":"sword","description":"O metal vibra quando a tempestade se aproxima.","sell":155,"spoils":"desert","spoils_rank":"boss","tint":"#e0ba72","branch":"sword","mastery":14,"attack":55,"element":"lightning"},
	"spoils_desert_artifact": {"name":"Olho de Sahrak","kind":"equipment","slot":"accessory","level":32,"rarity":"Mítico","icon":"accessory","description":"Uma escama vitrificada que lê as correntes de vento.","defense":3,"resists":{"lightning":0.1},"spoils":"desert","spoils_rank":"elite","artifact":"dodge_delay","artifact_value":0.25,"artifact_hint":"Recarga de esquiva reduzida em 0,25 s.","unique":true,"tint":"#e0ba72"},
	"spoils_ice_rare": {"name":"Escudo da Geada","kind":"equipment","slot":"shield","level":18,"rarity":"Raro","icon":"shield","description":"Superfície recoberta de gelo antigo.","sell":63,"spoils":"ice","spoils_rank":"general","tint":"#98daf2","branch":"shield","mastery":10,"defense":15},
	"spoils_ice_epic": {"name":"Couraça da Geleira","kind":"equipment","slot":"armor","level":32,"rarity":"Épico","icon":"armor","description":"Placas azuis extraídas da fortaleza.","sell":140,"spoils":"ice","spoils_rank":"commander","tint":"#98daf2","defense":16},
	"spoils_ice_legend": {"name":"Machado do Inverno Eterno","kind":"equipment","slot":"weapon","level":35,"rarity":"Lendário","icon":"axe","description":"A lâmina permanece fria mesmo junto à chama.","sell":190,"spoils":"ice","spoils_rank":"boss","tint":"#98daf2","branch":"axe","mastery":20,"attack":75,"element":"ice"},
	"spoils_ice_artifact": {"name":"Coração de Iskarn","kind":"equipment","slot":"accessory","level":40,"rarity":"Mítico","icon":"accessory","description":"O cristal preserva a lembrança de um inverno sem fim.","defense":4,"resists":{"ice":0.12},"spoils":"ice","spoils_rank":"elite","artifact":"chill","artifact_value":0.25,"artifact_hint":"Congelamento aplicado por inimigos dura 25% menos.","unique":true,"tint":"#98daf2"},
	"spoils_coast_rare": {"name":"Lança dos Recifes","kind":"equipment","slot":"weapon","level":16,"rarity":"Raro","icon":"spear","description":"Uma arma de navegadores resgatada da maré.","sell":57,"spoils":"coast","spoils_rank":"general","tint":"#5eb4c6","branch":"spear","mastery":10,"attack":32},
	"spoils_coast_epic": {"name":"Anel do Farol Perdido","kind":"equipment","slot":"ring","level":42,"rarity":"Épico","icon":"ring","description":"A gema imita a luz dos faróis antigos.","sell":180,"spoils":"coast","spoils_rank":"commander","tint":"#5eb4c6","attack":5,"defense":2},
	"spoils_coast_legend": {"name":"Arco da Onda Partida","kind":"equipment","slot":"weapon","level":43,"rarity":"Lendário","icon":"bow","description":"Corda trançada com filamentos de concha.","sell":230,"spoils":"coast","spoils_rank":"boss","tint":"#5eb4c6","branch":"bow","mastery":26,"attack":95,"element":"ice"},
	"spoils_coast_artifact": {"name":"Bússola de Malthera","kind":"equipment","slot":"accessory","level":48,"rarity":"Mítico","icon":"accessory","description":"A agulha aponta para a frota perdida, não para o norte.","defense":4,"resists":{"ice":0.08},"spoils":"coast","spoils_rank":"elite","artifact":"mana_bonus","artifact_value":0.1,"artifact_hint":"Poções e bebidas de mana restauram 10% a mais.","unique":true,"tint":"#5eb4c6"},
	"spoils_volcano_rare": {"name":"Montante da Cinza Rubra","kind":"equipment","slot":"weapon","level":55,"rarity":"Raro","icon":"greatsword","description":"Aço temperado pela forja abandonada.","sell":174,"spoils":"volcano","spoils_rank":"general","tint":"#ff9b66","branch":"greatsword","mastery":32,"attack":118},
	"spoils_volcano_epic": {"name":"Elmo do Último Ferreiro","kind":"equipment","slot":"head","level":60,"rarity":"Épico","icon":"head","description":"Marcas de mãos antigas resistem à fuligem.","sell":252,"spoils":"volcano","spoils_rank":"commander","tint":"#ff9b66","defense":10},
	"spoils_volcano_legend": {"name":"Cajado da Chama Ancestral","kind":"equipment","slot":"weapon","level":62,"rarity":"Lendário","icon":"staff","description":"A brasa se mantém acesa sem combustível.","sell":325,"spoils":"volcano","spoils_rank":"boss","tint":"#ff9b66","branch":"staff","mastery":32,"attack":120,"element":"fire"},
	"spoils_volcano_artifact": {"name":"Brasa de Ignaroth","kind":"equipment","slot":"accessory","level":70,"rarity":"Mítico","icon":"accessory","description":"O carvão carrega a memória da primeira forja.","defense":5,"resists":{"fire":0.12},"spoils":"volcano","spoils_rank":"elite","artifact":"burn","artifact_value":0.2,"artifact_hint":"Dano periódico de queimadura reduzido em 20%.","unique":true,"tint":"#ff9b66"},
	"spoils_void_rare": {"name":"Adaga do Véu Partido","kind":"equipment","slot":"weapon","level":48,"rarity":"Raro","icon":"dagger","description":"A lâmina parece desaparecer na penumbra.","sell":153,"spoils":"void","spoils_rank":"general","tint":"#bd8adb","branch":"dagger","mastery":26,"attack":95},
	"spoils_void_epic": {"name":"Perneiras da Cidadela Caída","kind":"equipment","slot":"legs","level":58,"rarity":"Épico","icon":"legs","description":"Peças da guarda que resistiu ao Eclipse.","sell":244,"spoils":"void","spoils_rank":"commander","tint":"#bd8adb","defense":8},
	"spoils_void_legend": {"name":"Besta do Nono Crepúsculo","kind":"equipment","slot":"weapon","level":65,"rarity":"Lendário","icon":"crossbow","description":"O arco retém a sombra do último portal.","sell":340,"spoils":"void","spoils_rank":"boss","tint":"#bd8adb","branch":"crossbow","mastery":32,"attack":120,"element":"shadow"},
	"spoils_void_artifact": {"name":"Fragmento de Nocthar","kind":"equipment","slot":"accessory","level":68,"rarity":"Mítico","icon":"accessory","description":"Um pedaço do juramento rompido, silencioso quando empunhado.","defense":5,"resists":{"shadow":0.12},"spoils":"void","spoils_rank":"elite","artifact":"crit","artifact_value":0.025,"artifact_hint":"Chance de acerto crítico +2,5 pontos percentuais (limite existente).","unique":true,"tint":"#bd8adb"},

	"city_forge_blade": {"name": "Espada do Martelo","kind": "equipment","slot": "weapon","buy": 66,"sell": 30,"level": 5,"icon": "sword","rarity": "Incomum","description": "Forjada por Garrik com cobre do Vale.","branch": "sword","attack": 12,"mastery": 1},
	"city_guard_mail": {"name": "Cota da Vigília","kind": "equipment","slot": "armor","buy": 65,"sell": 30,"level": 5,"icon": "armor","rarity": "Incomum","description": "Elos reforçados nas oficinas de Elara.","defense": 5},
	"city_guard_shield": {"name": "Escudo do Vale","kind": "equipment","slot": "shield","buy": 54,"sell": 25,"level": 4,"icon": "armor","rarity": "Incomum","description": "Carvalho revestido de cobre.","branch": "shield","defense": 4},
	"city_ash_bow": {"name": "Arco do Freixo","kind": "equipment","slot": "weapon","buy": 66,"sell": 30,"level": 5,"icon": "bow","rarity": "Incomum","description": "Arco artesanal de Rowan.","branch": "bow","attack": 12,"mastery": 1},
	"city_ember_staff": {"name": "Cajado da Brasa","kind": "equipment","slot": "weapon","buy": 84,"sell": 38,"level": 6,"icon": "staff","rarity": "Incomum","description": "Cristal encantado por Miriel.","branch": "staff","attack": 12,"mastery": 1,"element": "fire"},
	"city_ward_amulet": {"name": "Amuleto da Lanterna","kind": "equipment","slot": "accessory","buy": 56,"sell": 25,"level": 5,"icon": "gem","rarity": "Incomum","description": "Proteção discreta contra sombras.","defense": 1,"resists": {"shadow": 0.08}},
	"city_moon_ring": {"name": "Anel de Prata Lunar","kind": "equipment","slot": "ring","buy": 52,"sell": 24,"level": 5,"icon": "gem","rarity": "Incomum","description": "Pequeno anel gravado por Selen.","attack": 2,"defense": 1},
	"travel_stew": {"name": "Ensopado do viajante","kind": "consumable","heal": 35,"buy": 8,"sell": 3,"icon": "health","description": "Prato quente da estalagem. Recupera 35 PV."},
	"herbal_tea": {"name": "Chá de ervas","kind": "consumable","mana": 28,"buy": 7,"sell": 3,"icon": "mana","description": "Infusão da estalagem. Recupera 28 mana."},
	"seal_caverns": {"name": "Âncora da Rocha","kind": "material","icon": "material","rarity": "Lendário","description": "Nó de cristal pulsante. Relíquia única de Nharok, Coração da Rocha. A sentinela de pedra fundiu-se à raiz ancestral quando o selo rachou. A água conduz seus pulsos e mantém adormecida a Bruma abaixo."},
	"seal_forest": {"name": "Semente de Vyrna","kind": "material","icon": "material","rarity": "Lendário","description": "Semente de prata. Relíquia única de Vyrna, Matriarca dos Espinhos. Vyrna foi uma árvore guardiã. Seus espinhos preservam os nomes dos druidas mortos, e sua fúria nasce do medo de perder a última semente."},
	"seal_marsh": {"name": "Sino dos Afogados","kind": "material","icon": "material","rarity": "Lendário","description": "Fragmento de sino submerso. Relíquia única de Devorador das Águas Mortas. O monstro guarda o sino da cidade afundada. Suas cabeças repetem os avisos que ninguém ouviu naquela noite."},
	"seal_ruins": {"name": "Códice de Aurelion","kind": "material","icon": "material","rarity": "Lendário","description": "Página de metal gravada. Relíquia única de Aurelion, Vigia dos Nove Selos. Último arquivista real, Aurelion jurou guardar os registros do ritual. Nem a morte anulou seu juramento."},
	"seal_desert": {"name": "Olho das Dunas","kind": "material","icon": "material","rarity": "Lendário","description": "Escama vitrificada. Relíquia única de Sahrak, Rei das Dunas. Sahrak aprendeu a ouvir o selo enterrado. Defende as ruínas para impedir que a tempestade que destruiu seu ninho retorne."},
	"seal_ice": {"name": "Coração Invernal","kind": "material","icon": "material","rarity": "Lendário","description": "Cristal de gelo eterno. Relíquia única de Iskarn, Fome do Inverno. Iskarn mantém o gelo eterno com o próprio coração. Seu dever tornou-se obsessão; cada fonte de calor é um inimigo."},
	"seal_coast": {"name": "Pérola da Maré","kind": "material","icon": "material","rarity": "Lendário","description": "Pérola com uma tempestade dentro. Relíquia única de Malthera, Soberana da Maré. Malthera vigia o altar onde os capitães quebraram o juramento das águas. Ataca quem tenta tomar outra relíquia do fundo."},
	"seal_volcano": {"name": "Brasa Primordial","kind": "material","icon": "material","rarity": "Lendário","description": "Carvão inesgotável. Relíquia única de Ignaroth, Primogênito da Brasa. Ignaroth carrega nas escamas as marcas dos ferreiros. A chama ancestral o mantém vivo enquanto o último martelo estiver quente."},
	"seal_void": {"name": "Fragmento do Nono Selo","kind": "material","icon": "material","rarity": "Lendário","description": "Pedra negra que sussurra. Relíquia única de Nocthar, Arauto da Bruma. Nocthar foi o protetor do último selo. Agora tenta convencer os outros guardiões de que abrir a prisão libertará o mundo."},

	"helm_1": {
		"name": "Capacete de couro",
		"kind": "equipment",
		"slot": "head",
		"defense": 1,
		"level": 1,
		"sell": 7,
		"icon": "armor",
		"rarity": "Comum",
		"description": "Proteção adicional para aventuras no Vale.",
		"buy": 14
	},
	"helm_2": {
		"name": "Capacete da vigília",
		"kind": "equipment",
		"slot": "head",
		"defense": 3,
		"level": 10,
		"sell": 32,
		"icon": "armor",
		"rarity": "Incomum",
		"description": "Proteção adicional para aventuras no Vale."
	},
	"helm_3": {
		"name": "Capacete de runas",
		"kind": "equipment",
		"slot": "head",
		"defense": 6,
		"level": 25,
		"sell": 110,
		"icon": "armor",
		"rarity": "Raro",
		"description": "Proteção adicional para aventuras no Vale."
	},
	"helm_4": {
		"name": "Capacete da aurora",
		"kind": "equipment",
		"slot": "head",
		"defense": 9,
		"level": 45,
		"sell": 280,
		"icon": "armor",
		"rarity": "Épico",
		"description": "Proteção adicional para aventuras no Vale."
	},
	"legs_1": {
		"name": "Calças reforçadas",
		"kind": "equipment",
		"slot": "legs",
		"defense": 1,
		"level": 1,
		"sell": 7,
		"icon": "armor",
		"rarity": "Comum",
		"description": "Proteção adicional para aventuras no Vale.",
		"buy": 14
	},
	"legs_2": {
		"name": "Calças de caçador",
		"kind": "equipment",
		"slot": "legs",
		"defense": 3,
		"level": 10,
		"sell": 32,
		"icon": "armor",
		"rarity": "Incomum",
		"description": "Proteção adicional para aventuras no Vale."
	},
	"legs_3": {
		"name": "Calças da bruma",
		"kind": "equipment",
		"slot": "legs",
		"defense": 5,
		"level": 25,
		"sell": 110,
		"icon": "armor",
		"rarity": "Raro",
		"description": "Proteção adicional para aventuras no Vale."
	},
	"legs_4": {
		"name": "Calças de obsidiana",
		"kind": "equipment",
		"slot": "legs",
		"defense": 8,
		"level": 45,
		"sell": 280,
		"icon": "armor",
		"rarity": "Épico",
		"description": "Proteção adicional para aventuras no Vale."
	},
	"boots_1": {
		"name": "Botas de viagem",
		"kind": "equipment",
		"slot": "boots",
		"defense": 1,
		"level": 1,
		"sell": 7,
		"icon": "armor",
		"rarity": "Comum",
		"description": "Proteção adicional para aventuras no Vale.",
		"buy": 14
	},
	"boots_2": {
		"name": "Botas de batedor",
		"kind": "equipment",
		"slot": "boots",
		"defense": 2,
		"level": 10,
		"sell": 32,
		"icon": "armor",
		"rarity": "Incomum",
		"description": "Proteção adicional para aventuras no Vale."
	},
	"boots_3": {
		"name": "Botas de cristal",
		"kind": "equipment",
		"slot": "boots",
		"defense": 4,
		"level": 25,
		"sell": 110,
		"icon": "armor",
		"rarity": "Raro",
		"description": "Proteção adicional para aventuras no Vale."
	},
	"boots_4": {
		"name": "Botas do eclipse",
		"kind": "equipment",
		"slot": "boots",
		"defense": 7,
		"level": 45,
		"sell": 280,
		"icon": "armor",
		"rarity": "Épico",
		"description": "Proteção adicional para aventuras no Vale."
	},
	"ring_1": {
		"name": "Anel de cobre",
		"kind": "equipment",
		"slot": "ring",
		"defense": 0,
		"level": 1,
		"sell": 9,
		"icon": "gem",
		"rarity": "Comum",
		"description": "Canaliza a energia do portador e amplia o poder ofensivo.",
		"attack": 1,
		"buy": 18
	},
	"ring_2": {
		"name": "Anel de âmbar",
		"kind": "equipment",
		"slot": "ring",
		"defense": 1,
		"level": 10,
		"sell": 35,
		"icon": "gem",
		"rarity": "Incomum",
		"description": "Canaliza a energia do portador e amplia o poder ofensivo.",
		"attack": 2
	},
	"ring_3": {
		"name": "Anel de ressonância",
		"kind": "equipment",
		"slot": "ring",
		"defense": 2,
		"level": 25,
		"sell": 120,
		"icon": "gem",
		"rarity": "Raro",
		"description": "Canaliza a energia do portador e amplia o poder ofensivo.",
		"attack": 4
	},
	"ring_4": {
		"name": "Anel de estrelas",
		"kind": "equipment",
		"slot": "ring",
		"defense": 3,
		"level": 45,
		"sell": 300,
		"icon": "gem",
		"rarity": "Épico",
		"description": "Canaliza a energia do portador e amplia o poder ofensivo.",
		"attack": 7
	},
	"sentinel_visor": {
		"name": "Visor da Sentinela",
		"kind": "equipment",
		"slot": "head",
		"level": 1,
		"defense": 4,
		"attack": 0,
		"sell": 48,
		"rarity": "Raro",
		"icon": "armor",
		"description": "Um capacete talhado na pedra viva da Sentinela."
	},
	"wolfhide_boots": {
		"name": "Botas do Lobo Cinzento",
		"kind": "equipment",
		"slot": "boots",
		"level": 5,
		"defense": 4,
		"attack": 1,
		"sell": 65,
		"rarity": "Raro",
		"icon": "armor",
		"description": "Couro raro dos lobos que habitam o vale."
	},
	"crystal_leggings": {
		"name": "Perneiras do Cristal Profundo",
		"kind": "equipment",
		"slot": "legs",
		"level": 15,
		"defense": 7,
		"attack": 0,
		"sell": 145,
		"rarity": "Épico",
		"icon": "armor",
		"description": "Cristais de grandes escavadores protegem as pernas."
	},
	"hydra_ring": {
		"name": "Anel da Hidra",
		"kind": "equipment",
		"slot": "ring",
		"level": 18,
		"defense": 3,
		"attack": 6,
		"sell": 180,
		"rarity": "Épico",
		"icon": "gem",
		"description": "Um anel que ecoa o poder do pântano."
	},
	"winter_visor": {
		"name": "Elmo do Inverno Eterno",
		"kind": "equipment",
		"slot": "head",
		"level": 35,
		"defense": 12,
		"attack": 2,
		"sell": 380,
		"rarity": "Lendário",
		"icon": "armor",
		"description": "A força do gelo antigo permanece congelada no metal."
	},
	"ember_ring": {
		"name": "Anel do Núcleo Rubro",
		"kind": "equipment",
		"slot": "ring",
		"level": 55,
		"defense": 6,
		"attack": 13,
		"sell": 750,
		"rarity": "Mítico",
		"icon": "gem",
		"description": "Forjado por uma chama que não se apaga."
	},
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
		"kind": "quest",
		"icon": "gem",
		"sell": 5,
		"description": "Troféu de missão. Guarde até entregar ao guia de Bosque da Névoa."
	},
	"ruins_token": {
		"name": "Selo de Valdren",
		"kind": "quest",
		"icon": "gem",
		"sell": 5,
		"description": "Troféu de missão. Guarde até entregar ao guia de Ruínas de Valdren."
	},
	"crypt_token": {
		"name": "Fragmento do Eclipse",
		"kind": "quest",
		"icon": "gem",
		"sell": 5,
		"description": "Troféu de missão. Guarde até entregar ao guia de Cripta do Eclipse."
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
	},
	"marsh_hydra_token": {
		"name": "Troféu · Hidra do Pântano",
		"kind": "quest",
		"sell": 30,
		"icon": "gem",
		"description": "Troféu de missão. Guarde até entregar ao guia de Pântano dos Esquecidos."
	},
	"sand_wyrm_token": {
		"name": "Troféu · Verme das Dunas",
		"kind": "quest",
		"sell": 40,
		"icon": "gem",
		"description": "Troféu de missão. Guarde até entregar ao guia de Deserto das Cinzas."
	},
	"magma_colossus_token": {
		"name": "Troféu · Colosso de Magma",
		"kind": "quest",
		"sell": 48,
		"icon": "gem",
		"description": "Troféu de missão. Guarde até entregar ao guia de Reino Subterrâneo."
	},
	"leviathan_token": {
		"name": "Troféu · Leviatã de Corais",
		"kind": "quest",
		"sell": 58,
		"icon": "gem",
		"description": "Troféu de missão. Guarde até entregar ao guia de Ilhas Perdidas."
	},
	"frost_drake_token": {
		"name": "Troféu · Dragão do Inverno",
		"kind": "quest",
		"sell": 35,
		"icon": "gem",
		"description": "Troféu de missão. Guarde até entregar ao guia de Montanhas de Valdren."
	},
	"night_dragon_token": {
		"name": "Troféu · Dragão da Noite",
		"kind": "quest",
		"sell": 68,
		"icon": "gem",
		"description": "Troféu de missão. Guarde até entregar ao guia de Terras do Eclipse."
	},
	"beast_king_token": {
		"name": "Troféu · Rei da Bruma",
		"kind": "quest",
		"sell": 75,
		"icon": "gem",
		"description": "Troféu de missão. Guarde até entregar ao guia de Cidadela da Bruma."
	},
	"winter_titan_token": {
		"name": "Troféu · Titã do Inverno",
		"kind": "quest",
		"sell": 44,
		"icon": "gem",
		"description": "Troféu de missão. Guarde até entregar ao guia de Cripta do Inverno."
	},
	"copper": {
		"buy": 14,
		"name": "Minério de cobre",
		"kind": "material",
		"icon": "gem",
		"sell": 5,
		"description": "Mineração · grau 1"
	},
	"iron_ore": {
		"name": "Minério de ferro",
		"kind": "material",
		"icon": "gem",
		"sell": 10,
		"description": "Mineração · grau 2"
	},
	"silver_ore": {
		"name": "Minério de prata",
		"kind": "material",
		"icon": "gem",
		"sell": 15,
		"description": "Mineração · grau 3"
	},
	"star_ore": {
		"name": "Minério estelar",
		"kind": "material",
		"icon": "gem",
		"sell": 20,
		"description": "Mineração · grau 4"
	},
	"wood": {
		"buy": 14,
		"name": "Madeira comum",
		"kind": "material",
		"icon": "gem",
		"sell": 5,
		"description": "Lenhador · grau 1"
	},
	"oak": {
		"name": "Carvalho",
		"kind": "material",
		"icon": "gem",
		"sell": 10,
		"description": "Lenhador · grau 2"
	},
	"ancient_wood": {
		"name": "Madeira ancestral",
		"kind": "material",
		"icon": "gem",
		"sell": 15,
		"description": "Lenhador · grau 3"
	},
	"moonwood": {
		"name": "Madeira lunar",
		"kind": "material",
		"icon": "gem",
		"sell": 20,
		"description": "Lenhador · grau 4"
	},
	"fish": {
		"buy": 12,
		"name": "Peixe comum",
		"kind": "material",
		"icon": "gem",
		"sell": 5,
		"description": "Pesca · grau 1"
	},
	"salmon": {
		"name": "Salmão",
		"kind": "material",
		"icon": "gem",
		"sell": 10,
		"description": "Pesca · grau 2"
	},
	"deep_fish": {
		"name": "Peixe abissal",
		"kind": "material",
		"icon": "gem",
		"sell": 15,
		"description": "Pesca · grau 3"
	},
	"moon_fish": {
		"name": "Peixe lunar",
		"kind": "material",
		"icon": "gem",
		"sell": 20,
		"description": "Pesca · grau 4"
	},
	"herb": {
		"buy": 12,
		"name": "Erva medicinal",
		"kind": "material",
		"icon": "gem",
		"sell": 5,
		"description": "Herbalismo · grau 1"
	},
	"sage": {
		"name": "Sálvia",
		"kind": "material",
		"icon": "gem",
		"sell": 10,
		"description": "Herbalismo · grau 2"
	},
	"nightflower": {
		"name": "Flor da noite",
		"kind": "material",
		"icon": "gem",
		"sell": 15,
		"description": "Herbalismo · grau 3"
	},
	"sunpetal": {
		"name": "Pétala solar",
		"kind": "material",
		"icon": "gem",
		"sell": 20,
		"description": "Herbalismo · grau 4"
	},
	"sword_5": {
		"name": "Espada da Forja",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "sword",
		"rarity": "Épico",
		"sell": 175,
		"level": 23,
		"mastery": 14,
		"icon": "sword",
		"description": "Grau 5 · requer nível 23 e maestria 14.",
		"attack": 55
	},
	"sword_6": {
		"name": "Espada das Marés",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "sword",
		"rarity": "Lendário",
		"sell": 210,
		"level": 32,
		"mastery": 20,
		"icon": "sword",
		"description": "Grau 6 · requer nível 32 e maestria 20.",
		"attack": 75
	},
	"sword_7": {
		"name": "Espada do Vazio",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "sword",
		"rarity": "Lendário",
		"sell": 245,
		"level": 42,
		"mastery": 26,
		"icon": "sword",
		"description": "Grau 7 · requer nível 42 e maestria 26.",
		"attack": 95
	},
	"sword_8": {
		"name": "Espada da Bruma",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "sword",
		"rarity": "Mítico",
		"sell": 280,
		"level": 50,
		"mastery": 32,
		"icon": "sword",
		"description": "Grau 8 · requer nível 50 e maestria 32.",
		"attack": 120
	},
	"bow_5": {
		"name": "Arco da Forja",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "bow",
		"rarity": "Épico",
		"sell": 175,
		"level": 23,
		"mastery": 14,
		"icon": "sword",
		"description": "Grau 5 · requer nível 23 e maestria 14.",
		"attack": 55
	},
	"bow_6": {
		"name": "Arco das Marés",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "bow",
		"rarity": "Lendário",
		"sell": 210,
		"level": 32,
		"mastery": 20,
		"icon": "sword",
		"description": "Grau 6 · requer nível 32 e maestria 20.",
		"attack": 75
	},
	"bow_7": {
		"name": "Arco do Vazio",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "bow",
		"rarity": "Lendário",
		"sell": 245,
		"level": 42,
		"mastery": 26,
		"icon": "sword",
		"description": "Grau 7 · requer nível 42 e maestria 26.",
		"attack": 95
	},
	"bow_8": {
		"name": "Arco da Bruma",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "bow",
		"rarity": "Mítico",
		"sell": 280,
		"level": 50,
		"mastery": 32,
		"icon": "sword",
		"description": "Grau 8 · requer nível 50 e maestria 32.",
		"attack": 120
	},
	"staff_5": {
		"name": "Cajado da Forja",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "staff",
		"rarity": "Épico",
		"sell": 175,
		"level": 23,
		"mastery": 14,
		"icon": "sword",
		"description": "Grau 5 · requer nível 23 e maestria 14.",
		"attack": 55
	},
	"staff_6": {
		"name": "Cajado das Marés",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "staff",
		"rarity": "Lendário",
		"sell": 210,
		"level": 32,
		"mastery": 20,
		"icon": "sword",
		"description": "Grau 6 · requer nível 32 e maestria 20.",
		"attack": 75
	},
	"staff_7": {
		"name": "Cajado do Vazio",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "staff",
		"rarity": "Lendário",
		"sell": 245,
		"level": 42,
		"mastery": 26,
		"icon": "sword",
		"description": "Grau 7 · requer nível 42 e maestria 26.",
		"attack": 95
	},
	"staff_8": {
		"name": "Cajado da Bruma",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "staff",
		"rarity": "Mítico",
		"sell": 280,
		"level": 50,
		"mastery": 32,
		"icon": "sword",
		"description": "Grau 8 · requer nível 50 e maestria 32.",
		"attack": 120
	},
	"shield_5": {
		"name": "Escudo da Forja",
		"kind": "equipment",
		"slot": "shield",
		"branch": "shield",
		"rarity": "Épico",
		"sell": 175,
		"level": 23,
		"mastery": 14,
		"icon": "armor",
		"description": "Grau 5 · requer nível 23 e maestria 14.",
		"defense": 24
	},
	"shield_6": {
		"name": "Escudo das Marés",
		"kind": "equipment",
		"slot": "shield",
		"branch": "shield",
		"rarity": "Lendário",
		"sell": 210,
		"level": 32,
		"mastery": 20,
		"icon": "armor",
		"description": "Grau 6 · requer nível 32 e maestria 20.",
		"defense": 28
	},
	"shield_7": {
		"name": "Escudo do Vazio",
		"kind": "equipment",
		"slot": "shield",
		"branch": "shield",
		"rarity": "Lendário",
		"sell": 245,
		"level": 42,
		"mastery": 26,
		"icon": "armor",
		"description": "Grau 7 · requer nível 42 e maestria 26.",
		"defense": 32
	},
	"shield_8": {
		"name": "Escudo da Bruma",
		"kind": "equipment",
		"slot": "shield",
		"branch": "shield",
		"rarity": "Mítico",
		"sell": 280,
		"level": 50,
		"mastery": 32,
		"icon": "armor",
		"description": "Grau 8 · requer nível 50 e maestria 32.",
		"defense": 36
	},
	"dagger_starter": {
		"name": "Adagas simples",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "dagger",
		"attack": 3,
		"buy": 28,
		"sell": 14,
		"rarity": "Comum",
		"icon": "sword",
		"description": "Uma nova família de armas para viajantes."
	},
	"dagger_1": {
		"name": "Adagas do Bosque",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "dagger",
		"rarity": "Incomum",
		"sell": 35,
		"level": 3,
		"mastery": 0,
		"icon": "sword",
		"description": "Grau 1 · requer nível 3 e maestria 0.",
		"attack": 10
	},
	"dagger_2": {
		"name": "Adagas de Valdren",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "dagger",
		"rarity": "Raro",
		"sell": 70,
		"level": 7,
		"mastery": 3,
		"icon": "sword",
		"description": "Grau 2 · requer nível 7 e maestria 3.",
		"attack": 17
	},
	"dagger_3": {
		"name": "Adagas do Eclipse",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "dagger",
		"rarity": "Épico",
		"sell": 105,
		"level": 11,
		"mastery": 6,
		"icon": "sword",
		"description": "Grau 3 · requer nível 11 e maestria 6.",
		"attack": 26
	},
	"dagger_4": {
		"name": "Adagas da Aurora",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "dagger",
		"rarity": "Lendário",
		"sell": 140,
		"level": 15,
		"mastery": 10,
		"icon": "sword",
		"description": "Grau 4 · requer nível 15 e maestria 10.",
		"attack": 38
	},
	"dagger_5": {
		"name": "Adagas da Forja",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "dagger",
		"rarity": "Épico",
		"sell": 175,
		"level": 23,
		"mastery": 14,
		"icon": "sword",
		"description": "Grau 5 · requer nível 23 e maestria 14.",
		"attack": 55
	},
	"dagger_6": {
		"name": "Adagas das Marés",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "dagger",
		"rarity": "Lendário",
		"sell": 210,
		"level": 32,
		"mastery": 20,
		"icon": "sword",
		"description": "Grau 6 · requer nível 32 e maestria 20.",
		"attack": 75
	},
	"dagger_7": {
		"name": "Adagas do Vazio",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "dagger",
		"rarity": "Lendário",
		"sell": 245,
		"level": 42,
		"mastery": 26,
		"icon": "sword",
		"description": "Grau 7 · requer nível 42 e maestria 26.",
		"attack": 95
	},
	"dagger_8": {
		"name": "Adagas da Bruma",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "dagger",
		"rarity": "Mítico",
		"sell": 280,
		"level": 50,
		"mastery": 32,
		"icon": "sword",
		"description": "Grau 8 · requer nível 50 e maestria 32.",
		"attack": 120
	},
	"axe_starter": {
		"name": "Machado simples",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "axe",
		"attack": 3,
		"buy": 28,
		"sell": 14,
		"rarity": "Comum",
		"icon": "sword",
		"description": "Uma nova família de armas para viajantes."
	},
	"axe_1": {
		"name": "Machado do Bosque",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "axe",
		"rarity": "Incomum",
		"sell": 35,
		"level": 3,
		"mastery": 0,
		"icon": "sword",
		"description": "Grau 1 · requer nível 3 e maestria 0.",
		"attack": 10
	},
	"axe_2": {
		"name": "Machado de Valdren",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "axe",
		"rarity": "Raro",
		"sell": 70,
		"level": 7,
		"mastery": 3,
		"icon": "sword",
		"description": "Grau 2 · requer nível 7 e maestria 3.",
		"attack": 17
	},
	"axe_3": {
		"name": "Machado do Eclipse",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "axe",
		"rarity": "Épico",
		"sell": 105,
		"level": 11,
		"mastery": 6,
		"icon": "sword",
		"description": "Grau 3 · requer nível 11 e maestria 6.",
		"attack": 26
	},
	"axe_4": {
		"name": "Machado da Aurora",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "axe",
		"rarity": "Lendário",
		"sell": 140,
		"level": 15,
		"mastery": 10,
		"icon": "sword",
		"description": "Grau 4 · requer nível 15 e maestria 10.",
		"attack": 38
	},
	"axe_5": {
		"name": "Machado da Forja",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "axe",
		"rarity": "Épico",
		"sell": 175,
		"level": 23,
		"mastery": 14,
		"icon": "sword",
		"description": "Grau 5 · requer nível 23 e maestria 14.",
		"attack": 55
	},
	"axe_6": {
		"name": "Machado das Marés",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "axe",
		"rarity": "Lendário",
		"sell": 210,
		"level": 32,
		"mastery": 20,
		"icon": "sword",
		"description": "Grau 6 · requer nível 32 e maestria 20.",
		"attack": 75
	},
	"axe_7": {
		"name": "Machado do Vazio",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "axe",
		"rarity": "Lendário",
		"sell": 245,
		"level": 42,
		"mastery": 26,
		"icon": "sword",
		"description": "Grau 7 · requer nível 42 e maestria 26.",
		"attack": 95
	},
	"axe_8": {
		"name": "Machado da Bruma",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "axe",
		"rarity": "Mítico",
		"sell": 280,
		"level": 50,
		"mastery": 32,
		"icon": "sword",
		"description": "Grau 8 · requer nível 50 e maestria 32.",
		"attack": 120
	},
	"spear_starter": {
		"name": "Lança simples",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "spear",
		"attack": 3,
		"buy": 28,
		"sell": 14,
		"rarity": "Comum",
		"icon": "sword",
		"description": "Uma nova família de armas para viajantes."
	},
	"spear_1": {
		"name": "Lança do Bosque",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "spear",
		"rarity": "Incomum",
		"sell": 35,
		"level": 3,
		"mastery": 0,
		"icon": "sword",
		"description": "Grau 1 · requer nível 3 e maestria 0.",
		"attack": 10
	},
	"spear_2": {
		"name": "Lança de Valdren",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "spear",
		"rarity": "Raro",
		"sell": 70,
		"level": 7,
		"mastery": 3,
		"icon": "sword",
		"description": "Grau 2 · requer nível 7 e maestria 3.",
		"attack": 17
	},
	"spear_3": {
		"name": "Lança do Eclipse",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "spear",
		"rarity": "Épico",
		"sell": 105,
		"level": 11,
		"mastery": 6,
		"icon": "sword",
		"description": "Grau 3 · requer nível 11 e maestria 6.",
		"attack": 26
	},
	"spear_4": {
		"name": "Lança da Aurora",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "spear",
		"rarity": "Lendário",
		"sell": 140,
		"level": 15,
		"mastery": 10,
		"icon": "sword",
		"description": "Grau 4 · requer nível 15 e maestria 10.",
		"attack": 38
	},
	"spear_5": {
		"name": "Lança da Forja",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "spear",
		"rarity": "Épico",
		"sell": 175,
		"level": 23,
		"mastery": 14,
		"icon": "sword",
		"description": "Grau 5 · requer nível 23 e maestria 14.",
		"attack": 55
	},
	"spear_6": {
		"name": "Lança das Marés",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "spear",
		"rarity": "Lendário",
		"sell": 210,
		"level": 32,
		"mastery": 20,
		"icon": "sword",
		"description": "Grau 6 · requer nível 32 e maestria 20.",
		"attack": 75
	},
	"spear_7": {
		"name": "Lança do Vazio",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "spear",
		"rarity": "Lendário",
		"sell": 245,
		"level": 42,
		"mastery": 26,
		"icon": "sword",
		"description": "Grau 7 · requer nível 42 e maestria 26.",
		"attack": 95
	},
	"spear_8": {
		"name": "Lança da Bruma",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "spear",
		"rarity": "Mítico",
		"sell": 280,
		"level": 50,
		"mastery": 32,
		"icon": "sword",
		"description": "Grau 8 · requer nível 50 e maestria 32.",
		"attack": 120
	},
	"crossbow_starter": {
		"name": "Besta simples",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "crossbow",
		"attack": 3,
		"buy": 28,
		"sell": 14,
		"rarity": "Comum",
		"icon": "sword",
		"description": "Uma nova família de armas para viajantes."
	},
	"crossbow_1": {
		"name": "Besta do Bosque",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "crossbow",
		"rarity": "Incomum",
		"sell": 35,
		"level": 3,
		"mastery": 0,
		"icon": "sword",
		"description": "Grau 1 · requer nível 3 e maestria 0.",
		"attack": 10
	},
	"crossbow_2": {
		"name": "Besta de Valdren",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "crossbow",
		"rarity": "Raro",
		"sell": 70,
		"level": 7,
		"mastery": 3,
		"icon": "sword",
		"description": "Grau 2 · requer nível 7 e maestria 3.",
		"attack": 17
	},
	"crossbow_3": {
		"name": "Besta do Eclipse",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "crossbow",
		"rarity": "Épico",
		"sell": 105,
		"level": 11,
		"mastery": 6,
		"icon": "sword",
		"description": "Grau 3 · requer nível 11 e maestria 6.",
		"attack": 26
	},
	"crossbow_4": {
		"name": "Besta da Aurora",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "crossbow",
		"rarity": "Lendário",
		"sell": 140,
		"level": 15,
		"mastery": 10,
		"icon": "sword",
		"description": "Grau 4 · requer nível 15 e maestria 10.",
		"attack": 38
	},
	"crossbow_5": {
		"name": "Besta da Forja",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "crossbow",
		"rarity": "Épico",
		"sell": 175,
		"level": 23,
		"mastery": 14,
		"icon": "sword",
		"description": "Grau 5 · requer nível 23 e maestria 14.",
		"attack": 55
	},
	"crossbow_6": {
		"name": "Besta das Marés",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "crossbow",
		"rarity": "Lendário",
		"sell": 210,
		"level": 32,
		"mastery": 20,
		"icon": "sword",
		"description": "Grau 6 · requer nível 32 e maestria 20.",
		"attack": 75
	},
	"crossbow_7": {
		"name": "Besta do Vazio",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "crossbow",
		"rarity": "Lendário",
		"sell": 245,
		"level": 42,
		"mastery": 26,
		"icon": "sword",
		"description": "Grau 7 · requer nível 42 e maestria 26.",
		"attack": 95
	},
	"crossbow_8": {
		"name": "Besta da Bruma",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "crossbow",
		"rarity": "Mítico",
		"sell": 280,
		"level": 50,
		"mastery": 32,
		"icon": "sword",
		"description": "Grau 8 · requer nível 50 e maestria 32.",
		"attack": 120
	},
	"greatsword_starter": {
		"name": "Espada grande simples",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "greatsword",
		"attack": 3,
		"buy": 28,
		"sell": 14,
		"rarity": "Comum",
		"icon": "sword",
		"description": "Uma nova família de armas para viajantes."
	},
	"greatsword_1": {
		"name": "Espada grande do Bosque",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "greatsword",
		"rarity": "Incomum",
		"sell": 35,
		"level": 3,
		"mastery": 0,
		"icon": "sword",
		"description": "Grau 1 · requer nível 3 e maestria 0.",
		"attack": 10
	},
	"greatsword_2": {
		"name": "Espada grande de Valdren",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "greatsword",
		"rarity": "Raro",
		"sell": 70,
		"level": 7,
		"mastery": 3,
		"icon": "sword",
		"description": "Grau 2 · requer nível 7 e maestria 3.",
		"attack": 17
	},
	"greatsword_3": {
		"name": "Espada grande do Eclipse",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "greatsword",
		"rarity": "Épico",
		"sell": 105,
		"level": 11,
		"mastery": 6,
		"icon": "sword",
		"description": "Grau 3 · requer nível 11 e maestria 6.",
		"attack": 26
	},
	"greatsword_4": {
		"name": "Espada grande da Aurora",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "greatsword",
		"rarity": "Lendário",
		"sell": 140,
		"level": 15,
		"mastery": 10,
		"icon": "sword",
		"description": "Grau 4 · requer nível 15 e maestria 10.",
		"attack": 38
	},
	"greatsword_5": {
		"name": "Espada grande da Forja",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "greatsword",
		"rarity": "Épico",
		"sell": 175,
		"level": 23,
		"mastery": 14,
		"icon": "sword",
		"description": "Grau 5 · requer nível 23 e maestria 14.",
		"attack": 55
	},
	"greatsword_6": {
		"name": "Espada grande das Marés",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "greatsword",
		"rarity": "Lendário",
		"sell": 210,
		"level": 32,
		"mastery": 20,
		"icon": "sword",
		"description": "Grau 6 · requer nível 32 e maestria 20.",
		"attack": 75
	},
	"greatsword_7": {
		"name": "Espada grande do Vazio",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "greatsword",
		"rarity": "Lendário",
		"sell": 245,
		"level": 42,
		"mastery": 26,
		"icon": "sword",
		"description": "Grau 7 · requer nível 42 e maestria 26.",
		"attack": 95
	},
	"greatsword_8": {
		"name": "Espada grande da Bruma",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "greatsword",
		"rarity": "Mítico",
		"sell": 280,
		"level": 50,
		"mastery": 32,
		"icon": "sword",
		"description": "Grau 8 · requer nível 50 e maestria 32.",
		"attack": 120
	},
	"staff_fire": {
		"name": "Cajado de Brasa",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "staff",
		"attack": 35,
		"level": 15,
		"mastery": 7,
		"rarity": "Épico",
		"sell": 165,
		"icon": "staff",
		"description": "Queimadura e dano em área.",
		"element": "fire"
	},
	"staff_ice": {
		"name": "Cajado de Geada",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "staff",
		"attack": 35,
		"level": 15,
		"mastery": 7,
		"rarity": "Épico",
		"sell": 165,
		"icon": "staff",
		"description": "Congela e desacelera o alvo.",
		"element": "ice"
	},
	"staff_lightning": {
		"name": "Cajado de Tormenta",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "staff",
		"attack": 35,
		"level": 15,
		"mastery": 7,
		"rarity": "Épico",
		"sell": 165,
		"icon": "staff",
		"description": "Descarga em cadeia.",
		"element": "lightning"
	},
	"staff_heal": {
		"name": "Cajado de Aurora",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "staff",
		"attack": 35,
		"level": 15,
		"mastery": 7,
		"rarity": "Épico",
		"sell": 165,
		"icon": "staff",
		"description": "Cura o portador.",
		"element": "heal"
	},
	"staff_shadow": {
		"name": "Cajado de Vazio",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "staff",
		"attack": 35,
		"level": 15,
		"mastery": 7,
		"rarity": "Épico",
		"sell": 165,
		"icon": "staff",
		"description": "Rouba vida do inimigo.",
		"element": "shadow"
	},
	"warden_armor": {
		"name": "Armadura Vigília",
		"kind": "equipment",
		"slot": "armor",
		"defense": 10,
		"level": 10,
		"rarity": "Épico",
		"sell": 116,
		"icon": "armor",
		"set": "warden",
		"description": "Parte do conjunto Vigília"
	},
	"warden_amulet": {
		"name": "Amuleto Vigília",
		"kind": "equipment",
		"slot": "accessory",
		"attack": 4,
		"defense": 2,
		"level": 10,
		"rarity": "Épico",
		"sell": 84,
		"icon": "gem",
		"set": "warden",
		"description": "Parte do conjunto Vigília"
	},
	"frost_armor": {
		"name": "Armadura Inverno",
		"kind": "equipment",
		"slot": "armor",
		"defense": 16,
		"level": 23,
		"rarity": "Épico",
		"sell": 232,
		"icon": "armor",
		"set": "frost",
		"description": "Parte do conjunto Inverno"
	},
	"frost_amulet": {
		"name": "Amuleto Inverno",
		"kind": "equipment",
		"slot": "accessory",
		"attack": 8,
		"defense": 4,
		"level": 23,
		"rarity": "Épico",
		"sell": 168,
		"icon": "gem",
		"set": "frost",
		"description": "Parte do conjunto Inverno"
	},
	"eclipse_armor": {
		"name": "Armadura Eclipse",
		"kind": "equipment",
		"slot": "armor",
		"defense": 28,
		"level": 48,
		"rarity": "Épico",
		"sell": 464,
		"icon": "armor",
		"set": "eclipse",
		"description": "Parte do conjunto Eclipse"
	},
	"eclipse_amulet": {
		"name": "Amuleto Eclipse",
		"kind": "equipment",
		"slot": "accessory",
		"attack": 16,
		"defense": 8,
		"level": 48,
		"rarity": "Épico",
		"sell": 336,
		"icon": "gem",
		"set": "eclipse",
		"description": "Parte do conjunto Eclipse"
	},
	"greater_health": {
		"name": "Poção de cura maior",
		"kind": "consumable",
		"heal": 180,
		"buy": 55,
		"sell": 26,
		"icon": "health",
		"description": "Recupera 180 PV."
	},
	"greater_mana": {
		"name": "Poção de mana maior",
		"kind": "consumable",
		"mana": 160,
		"buy": 55,
		"sell": 26,
		"icon": "mana",
		"description": "Recupera 160 mana."
	},
	"ember_scale": {
		"name": "Escama de brasa",
		"kind": "material",
		"icon": "gem",
		"sell": 12,
		"description": "Material raro para fabricação, refinamento ou contratos."
	},
	"echo_dust": {
		"name": "Pó de eco",
		"kind": "material",
		"icon": "gem",
		"sell": 12,
		"description": "Material raro para fabricação, refinamento ou contratos."
	},
	"ember_crown": {
		"name": "Coroa de Magma",
		"kind": "quest",
		"icon": "gem",
		"sell": 45,
		"description": "Troféu de missão. Guarde até entregar ao guia de Caldeira de Ignivar."
	},
	"echo_heart": {
		"name": "Coração do Eco",
		"kind": "quest",
		"icon": "gem",
		"sell": 45,
		"description": "Troféu de missão. Guarde até entregar ao guia de Santuário dos Ecos."
	},
	"rune_fragment": {
		"name": "Fragmento rúnico",
		"kind": "material",
		"icon": "gem",
		"sell": 12,
		"description": "Material raro para fabricação, refinamento ou contratos."
	},
	"torch": {
		"name": "Tocha de viagem",
		"kind": "tool",
		"icon": "torch",
		"buy": 8,
		"sell": 3,
		"duration": 300,
		"description": "Ilumina cavernas e noites por 5 minutos de jogo. Apague para conservar a chama."
	},
	"rope": {
		"name": "Corda de exploração",
		"kind": "tool",
		"description": "Reutilizável. Toque em poços e escadas de corda para descer ou subir.",
		"buy": 12
	},
	"shovel": {
		"name": "Pá de exploração",
		"kind": "tool",
		"description": "Reutilizável. Toque em terra rachada para abrir entradas soterradas.",
		"buy": 16
	},
	"tide_key": {
		"name": "Chave da Maré",
		"kind": "quest",
		"description": "Abre as portas do antigo túnel entre o Porto e Aurora."
	},
	"ossuary_key": {
		"name": "Chave de Osso",
		"kind": "quest",
		"description": "Abre o sepulcro profundo do Eclipse."
	},
	"rune_fire": {
		"name": "Runa de Brasas",
		"kind": "rune",
		"rune_element": "fire",
		"level": 3,
		"mana_cost": 8,
		"buy": 10,
		"sell": 5,
		"power": 1.3,
		"area": 1,
		"reach": 5,
		"description": "Explode na criatura e nos alvos adjacentes; aplica queimadura.",
		"rarity": "Mágica"
	},
	"rune_ice": {
		"name": "Runa do Inverno",
		"kind": "rune",
		"rune_element": "ice",
		"level": 3,
		"mana_cost": 8,
		"buy": 10,
		"sell": 5,
		"power": 1.45,
		"area": 0,
		"reach": 5,
		"description": "Dano de gelo e lentidão no alvo.",
		"rarity": "Mágica"
	},
	"rune_lightning": {
		"name": "Runa do Trovão",
		"kind": "rune",
		"rune_element": "lightning",
		"level": 5,
		"mana_cost": 10,
		"buy": 14,
		"sell": 7,
		"power": 1.85,
		"area": 0,
		"reach": 5,
		"description": "Descarga concentrada que interrompe o alvo brevemente.",
		"rarity": "Mágica"
	},
	"rune_poison": {
		"name": "Runa de Víbora",
		"kind": "rune",
		"rune_element": "poison",
		"level": 5,
		"mana_cost": 9,
		"buy": 12,
		"sell": 6,
		"power": 1.15,
		"area": 0,
		"reach": 5,
		"description": "Veneno persistente, eficaz contra criaturas vulneráveis.",
		"rarity": "Mágica"
	},
	"rune_light": {
		"name": "Runa da Aurora",
		"kind": "rune",
		"rune_element": "light",
		"level": 8,
		"mana_cost": 12,
		"buy": 18,
		"sell": 9,
		"power": 1.65,
		"area": 1,
		"reach": 5,
		"description": "Rajada de luz contra o alvo e inimigos adjacentes.",
		"rarity": "Mágica"
	},
	"rune_shadow": {
		"name": "Runa do Véu",
		"kind": "rune",
		"rune_element": "shadow",
		"level": 10,
		"mana_cost": 14,
		"buy": 21,
		"sell": 10,
		"power": 1.85,
		"area": 0,
		"reach": 5,
		"description": "Drena parte do dano recebido pelo alvo para recuperar vida.",
		"rarity": "Mágica"
	},
	"rune_ward": {
		"name": "Runa de Proteção",
		"kind": "rune",
		"rune_element": "ward",
		"level": 6,
		"mana_cost": 10,
		"buy": 16,
		"sell": 8,
		"power": 0,
		"area": 0,
		"reach": 5,
		"description": "Reduz dano elemental recebido em 30% por 12 segundos, sem alvo.",
		"rarity": "Mágica"
	},
	"antidote": {
		"name": "Antídoto de ervas",
		"kind": "consumable",
		"cleanse": true,
		"buy": 8,
		"sell": 4,
		"description": "Remove queimadura e veneno imediatamente. Não consome a recarga das poções de vida ou mana."
	},
	"emberward_ring": {
		"name": "Anel da Brasa Fria",
		"kind": "equipment",
		"slot": "ring",
		"level": 12,
		"defense": 1,
		"resists": {
			"fire": 0.18
		},
		"sell": 45,
		"rarity": "Raro",
		"icon": "ring",
		"description": "Reduz dano de fogo em 18%."
	},
	"stormward_ring": {
		"name": "Anel do Céu Partido",
		"kind": "equipment",
		"slot": "ring",
		"level": 17,
		"defense": 2,
		"resists": {
			"lightning": 0.2
		},
		"sell": 60,
		"rarity": "Raro",
		"icon": "ring",
		"description": "Reduz dano de raio em 20%."
	},
	"shadeguard_amulet": {
		"name": "Talismã de Sal Lunar",
		"kind": "equipment",
		"slot": "accessory",
		"level": 22,
		"defense": 2,
		"resists": {
			"shadow": 0.18,
			"poison": 0.12
		},
		"sell": 80,
		"rarity": "Raro",
		"icon": "ring",
		"description": "Protege contra sombra (18%) e veneno (12%)."
	},
	"frontier_sword": {
		"name": "Lâmina do Vigia",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "sword",
		"attack": 13,
		"sell": 31,
		"level": 3,
		"mastery": 0,
		"rarity": "Raro",
		"icon": "sword",
		"description": "Espólio raro dos vigias das fronteiras. Poder ofensivo reforçado."
	},
	"frontier_bow": {
		"name": "Arco da Fronteira",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "bow",
		"attack": 23,
		"sell": 62,
		"level": 7,
		"mastery": 3,
		"rarity": "Raro",
		"icon": "bow",
		"description": "Espólio raro dos vigias das fronteiras. Poder ofensivo reforçado."
	},
	"frontier_staff": {
		"name": "Cajado dos Marcos",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "staff",
		"attack": 33,
		"sell": 117,
		"level": 11,
		"mastery": 6,
		"rarity": "Raro",
		"icon": "staff",
		"description": "Espólio raro dos vigias das fronteiras. Poder ofensivo reforçado.",
		"element": "light"
	},
	"frontier_shield": {
		"name": "Égide do Caminhante",
		"kind": "equipment",
		"slot": "shield",
		"branch": "shield",
		"defense": 19,
		"sell": 234,
		"level": 15,
		"mastery": 10,
		"rarity": "Lendário",
		"icon": "armor",
		"description": "Espólio raro dos vigias das fronteiras. Defesa reforçada.",
		"resists": {
			"shadow": 0.12,
			"fire": 0.1
		}
	},
	"frontier_axe": {
		"name": "Machado das Ravinas",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "axe",
		"rarity": "Lendário",
		"sell": 227,
		"level": 23,
		"mastery": 14,
		"icon": "sword",
		"description": "Espólio raro dos vigias das fronteiras. Poder ofensivo reforçado.",
		"attack": 67
	},
	"frontier_crossbow": {
		"name": "Besta da Penumbra",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "crossbow",
		"rarity": "Lendário",
		"sell": 273,
		"level": 32,
		"mastery": 20,
		"icon": "sword",
		"description": "Espólio raro dos vigias das fronteiras. Poder ofensivo reforçado.",
		"attack": 90
	},
	"frontier_blade": {
		"name": "Lâmina do Horizonte",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "greatsword",
		"rarity": "Lendário",
		"sell": 318,
		"level": 42,
		"mastery": 26,
		"icon": "sword",
		"description": "Espólio raro dos vigias das fronteiras. Poder ofensivo reforçado.",
		"attack": 113
	},
	"frontier_spear": {
		"name": "Lança do Último Vigia",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "spear",
		"rarity": "Lendário",
		"sell": 364,
		"level": 50,
		"mastery": 32,
		"icon": "sword",
		"description": "Espólio raro dos vigias das fronteiras. Poder ofensivo reforçado.",
		"attack": 140
	},
	"living_ring": {
		"name": "Anel do Caminhante",
		"kind": "equipment",
		"slot": "ring",
		"defense": 1,
		"level": 1,
		"sell": 32,
		"icon": "gem",
		"rarity": "Raro",
		"description": "Parte do conjunto Caminhante: 1, 2 e 3 peças concedem bônus cumulativos.",
		"attack": 1,
		"buy": 65,
		"set": "wanderer"
	},
	"living_boots": {
		"name": "Botas do Caminhante",
		"kind": "equipment",
		"slot": "boots",
		"defense": 3,
		"level": 10,
		"sell": 95,
		"icon": "armor",
		"rarity": "Raro",
		"description": "Parte do conjunto Caminhante: 1, 2 e 3 peças concedem bônus cumulativos.",
		"buy": 190,
		"set": "wanderer"
	},
	"living_helm": {
		"name": "Elmo do Caminhante",
		"kind": "equipment",
		"slot": "head",
		"defense": 7,
		"level": 25,
		"sell": 150,
		"icon": "armor",
		"rarity": "Raro",
		"description": "Parte do conjunto Caminhante: 1, 2 e 3 peças concedem bônus cumulativos.",
		"buy": 300,
		"set": "wanderer"
	},
	"rare_wanderer_ring": {
		"name": "Anel do Errante",
		"kind": "equipment",
		"slot": "ring",
		"defense": 3,
		"level": 10,
		"sell": 35,
		"icon": "gem",
		"rarity": "Lendário",
		"description": "Relíquia exclusiva dos errantes raros.",
		"attack": 2
	},
	"rare_wanderer_amulet": {
		"name": "Amuleto do Errante",
		"kind": "equipment",
		"slot": "accessory",
		"attack": 4,
		"defense": 4,
		"level": 10,
		"rarity": "Lendário",
		"sell": 84,
		"icon": "gem",
		"description": "Relíquia exclusiva dos errantes raros.",
		"resists": {
			"shadow": 0.12,
			"light": 0.08
		}
	},
	"rare_wanderer_blade": {
		"name": "Lâmina do Errante",
		"kind": "equipment",
		"slot": "weapon",
		"branch": "greatsword",
		"rarity": "Lendário",
		"sell": 245,
		"level": 42,
		"mastery": 26,
		"icon": "sword",
		"description": "Relíquia exclusiva dos errantes raros.",
		"attack": 107
	},
	"tide_tonic": {
		"name": "Tônico de Maré",
		"kind": "consumable",
		"heal": 95,
		"buy": 25,
		"sell": 11,
		"rarity": "Incomum",
		"icon": "health",
		"description": "Especialidade do Porto da Maré. Recupera 95 PV."
	},
	"aurora_tonic": {
		"name": "Elixir da Aurora",
		"kind": "consumable",
		"mana": 110,
		"buy": 35,
		"sell": 15,
		"rarity": "Incomum",
		"icon": "mana",
		"description": "Especialidade da capital. Recupera 110 mana."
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
	},
	"bog": {
		"name": "Saqueador do Pântano",
		"hp": 223,
		"damage": 28,
		"xp": 179,
		"gold": 41,
		"drop": "shard",
		"radius": 5,
		"speed": 0.52,
		"respawn": 20,
		"sprite": 2,
		"tint": "#739f72",
		"art": "beast",
		"boss": false
	},
	"spider": {
		"name": "Aranha da Névoa",
		"hp": 259,
		"damage": 32,
		"xp": 207,
		"gold": 47,
		"drop": "shard",
		"radius": 5,
		"speed": 0.52,
		"respawn": 20,
		"sprite": 2,
		"tint": "#a186be",
		"art": "spider",
		"boss": false
	},
	"marsh_hydra": {
		"name": "Hidra do Pântano",
		"hp": 1188,
		"damage": 48,
		"xp": 940,
		"gold": 212,
		"drop": "marsh_hydra_token",
		"radius": 8,
		"speed": 0.65,
		"respawn": 60,
		"sprite": 3,
		"tint": "#49b4a3",
		"art": "dragon",
		"boss": true
	},
	"scorpion": {
		"name": "Escorpião das Cinzas",
		"hp": 442,
		"damage": 48,
		"xp": 333,
		"gold": 74,
		"drop": "shard",
		"radius": 5,
		"speed": 0.52,
		"respawn": 20,
		"sprite": 2,
		"tint": "#d99e53",
		"art": "spider",
		"boss": false
	},
	"raider": {
		"name": "Saqueador das Dunas",
		"hp": 534,
		"damage": 55,
		"xp": 389,
		"gold": 86,
		"drop": "shard",
		"radius": 5,
		"speed": 0.52,
		"respawn": 20,
		"sprite": 2,
		"tint": "#ca9f72",
		"art": "humanoid",
		"boss": false
	},
	"sand_wyrm": {
		"name": "Verme das Dunas",
		"hp": 2536,
		"damage": 84,
		"xp": 1780,
		"gold": 392,
		"drop": "sand_wyrm_token",
		"radius": 8,
		"speed": 0.65,
		"respawn": 60,
		"sprite": 3,
		"tint": "#daac63",
		"art": "serpent",
		"boss": true
	},
	"crystal_crawler": {
		"name": "Rastejante Cristalino",
		"hp": 659,
		"damage": 64,
		"xp": 459,
		"gold": 101,
		"drop": "shard",
		"radius": 5,
		"speed": 0.52,
		"respawn": 20,
		"sprite": 2,
		"tint": "#82dae9",
		"art": "spider",
		"boss": false
	},
	"deep_knight": {
		"name": "Cavaleiro da Forja",
		"hp": 767,
		"damage": 72,
		"xp": 515,
		"gold": 113,
		"drop": "shard",
		"radius": 5,
		"speed": 0.52,
		"respawn": 20,
		"sprite": 2,
		"tint": "#d5a183",
		"art": "golem",
		"boss": false
	},
	"magma_colossus": {
		"name": "Colosso de Magma",
		"hp": 3644,
		"damage": 108,
		"xp": 2340,
		"gold": 512,
		"drop": "magma_colossus_token",
		"radius": 8,
		"speed": 0.65,
		"respawn": 60,
		"sprite": 3,
		"tint": "#f18b69",
		"art": "golem",
		"boss": true
	},
	"sea_serpent": {
		"name": "Serpente das Marés",
		"hp": 911,
		"damage": 81,
		"xp": 585,
		"gold": 128,
		"drop": "shard",
		"radius": 5,
		"speed": 0.52,
		"respawn": 20,
		"sprite": 2,
		"tint": "#70ddd7",
		"art": "serpent",
		"boss": false
	},
	"pirate": {
		"name": "Corsário Espectral",
		"hp": 1097,
		"damage": 91,
		"xp": 669,
		"gold": 146,
		"drop": "shard",
		"radius": 5,
		"speed": 0.52,
		"respawn": 20,
		"sprite": 2,
		"tint": "#a8bddf",
		"art": "humanoid",
		"boss": false
	},
	"leviathan": {
		"name": "Leviatã de Corais",
		"hp": 4920,
		"damage": 132,
		"xp": 2900,
		"gold": 632,
		"drop": "leviathan_token",
		"radius": 8,
		"speed": 0.65,
		"respawn": 60,
		"sprite": 3,
		"tint": "#55b9c3",
		"art": "dragon",
		"boss": true
	},
	"frost_wolf": {
		"name": "Lobo Boreal",
		"hp": 316,
		"damage": 37,
		"xp": 249,
		"gold": 56,
		"drop": "shard",
		"radius": 5,
		"speed": 0.52,
		"respawn": 20,
		"sprite": 2,
		"tint": "#b0deef",
		"art": "beast",
		"boss": false
	},
	"ice_golem": {
		"name": "Golem de Gelo",
		"hp": 399,
		"damage": 45,
		"xp": 305,
		"gold": 68,
		"drop": "shard",
		"radius": 5,
		"speed": 0.52,
		"respawn": 20,
		"sprite": 2,
		"tint": "#9ecdea",
		"art": "golem",
		"boss": false
	},
	"frost_drake": {
		"name": "Dragão do Inverno",
		"hp": 1860,
		"damage": 67,
		"xp": 1388,
		"gold": 308,
		"drop": "frost_drake_token",
		"radius": 8,
		"speed": 0.65,
		"respawn": 60,
		"sprite": 3,
		"tint": "#a5d8ff",
		"art": "dragon",
		"boss": true
	},
	"void_reaver": {
		"name": "Ceifador do Vazio",
		"hp": 1196,
		"damage": 97,
		"xp": 711,
		"gold": 155,
		"drop": "shard",
		"radius": 5,
		"speed": 0.52,
		"respawn": 20,
		"sprite": 2,
		"tint": "#b296de",
		"art": "humanoid",
		"boss": false
	},
	"eclipse_mage": {
		"name": "Arcanista do Eclipse",
		"hp": 1369,
		"damage": 106,
		"xp": 781,
		"gold": 170,
		"drop": "shard",
		"radius": 5,
		"speed": 0.52,
		"respawn": 20,
		"sprite": 2,
		"tint": "#d7a6ff",
		"art": "mage",
		"boss": false
	},
	"night_dragon": {
		"name": "Dragão da Noite",
		"hp": 6364,
		"damage": 156,
		"xp": 3460,
		"gold": 752,
		"drop": "night_dragon_token",
		"radius": 8,
		"speed": 0.65,
		"respawn": 60,
		"sprite": 3,
		"tint": "#a879df",
		"art": "dragon",
		"boss": true
	},
	"abyss_guard": {
		"name": "Guardião do Abismo",
		"hp": 1478,
		"damage": 111,
		"xp": 823,
		"gold": 179,
		"drop": "shard",
		"radius": 5,
		"speed": 0.52,
		"respawn": 20,
		"sprite": 2,
		"tint": "#c79fd7",
		"art": "golem",
		"boss": false
	},
	"void_beast": {
		"name": "Fera do Vazio",
		"hp": 1707,
		"damage": 122,
		"xp": 907,
		"gold": 197,
		"drop": "shard",
		"radius": 5,
		"speed": 0.52,
		"respawn": 20,
		"sprite": 2,
		"tint": "#e4a0ca",
		"art": "beast",
		"boss": false
	},
	"beast_king": {
		"name": "Rei da Bruma",
		"hp": 7976,
		"damage": 180,
		"xp": 4020,
		"gold": 872,
		"drop": "beast_king_token",
		"radius": 8,
		"speed": 0.65,
		"respawn": 60,
		"sprite": 3,
		"tint": "#ef8d91",
		"art": "dragon",
		"boss": true
	},
	"winter_titan": {
		"name": "Titã do Inverno",
		"hp": 2956,
		"damage": 93,
		"xp": 2004,
		"gold": 440,
		"drop": "winter_titan_token",
		"radius": 8,
		"speed": 0.65,
		"respawn": 60,
		"sprite": 3,
		"tint": "#92ecff",
		"art": "golem",
		"boss": true
	},
	"echo_sprite": {
		"name": "Espectro do Eco",
		"hp": 142,
		"damage": 25,
		"xp": 90,
		"gold": 20,
		"drop": "echo_dust",
		"radius": 6,
		"speed": 0.8,
		"respawn": 18,
		"sprite": 1,
		"tint": "#8ed9cb",
		"art": "mage",
		"boss": false
	},
	"echo_guard": {
		"name": "Guardião Espelhado",
		"hp": 210,
		"damage": 30,
		"xp": 125,
		"gold": 27,
		"drop": "echo_dust",
		"radius": 6,
		"speed": 0.8,
		"respawn": 18,
		"sprite": 1,
		"tint": "#b4afdf",
		"art": "golem",
		"boss": false
	},
	"echo_keeper": {
		"name": "Sentinela dos Ecos",
		"hp": 690,
		"damage": 43,
		"xp": 520,
		"gold": 140,
		"drop": "echo_heart",
		"radius": 8,
		"speed": 0.62,
		"respawn": 70,
		"sprite": 3,
		"tint": "#f0cba0",
		"art": "mage",
		"boss": true
	},
	"ember_lizard": {
		"name": "Lagarto Ígneo",
		"hp": 1120,
		"damage": 92,
		"xp": 700,
		"gold": 180,
		"drop": "ember_scale",
		"radius": 6,
		"speed": 0.8,
		"respawn": 18,
		"sprite": 1,
		"tint": "#dd8556",
		"art": "beast",
		"boss": false
	},
	"ember_golem": {
		"name": "Colosso de Brasa",
		"hp": 1550,
		"damage": 118,
		"xp": 960,
		"gold": 225,
		"drop": "ember_scale",
		"radius": 6,
		"speed": 0.8,
		"respawn": 18,
		"sprite": 1,
		"tint": "#e98260",
		"art": "golem",
		"boss": false
	},
	"ember_empress": {
		"name": "Imperatriz da Caldeira",
		"hp": 8800,
		"damage": 200,
		"xp": 4800,
		"gold": 1250,
		"drop": "ember_crown",
		"radius": 8,
		"speed": 0.62,
		"respawn": 70,
		"sprite": 3,
		"tint": "#f0a454",
		"art": "dragon",
		"boss": true
	},
	"amber_beetle": {
		"name": "Besouro de Âmbar",
		"hp": 45,
		"damage": 10,
		"xp": 25,
		"gold": 7,
		"drop": "fang",
		"radius": 5,
		"speed": 0.85,
		"respawn": 22,
		"art": "spider",
		"tint": "#c79a50",
		"boss": false
	},
	"root_lurker": {
		"name": "Espreitador das Raízes",
		"hp": 92,
		"damage": 15,
		"xp": 45,
		"gold": 12,
		"drop": "shard",
		"radius": 5,
		"speed": 0.85,
		"respawn": 22,
		"art": "beast",
		"tint": "#688d62",
		"boss": false
	},
	"root_keeper": {
		"name": "Vigia do Lago Sombrio",
		"hp": 260,
		"damage": 21,
		"xp": 125,
		"gold": 30,
		"drop": "shard",
		"radius": 7,
		"speed": 0.72,
		"respawn": 75,
		"art": "serpent",
		"tint": "#82c2b1",
		"boss": true
	},
	"archive_wisp": {
		"name": "Espectro do Arquivo",
		"hp": 145,
		"damage": 24,
		"xp": 75,
		"gold": 18,
		"drop": "shard",
		"radius": 5,
		"speed": 0.85,
		"respawn": 22,
		"art": "mage",
		"tint": "#b7a9dd",
		"boss": false
	},
	"star_sentry": {
		"name": "Sentinela Astral",
		"hp": 360,
		"damage": 33,
		"xp": 170,
		"gold": 42,
		"drop": "shard",
		"radius": 7,
		"speed": 0.72,
		"respawn": 75,
		"art": "golem",
		"tint": "#abbedf",
		"boss": true
	},
	"tide_crawler": {
		"name": "Caranguejo das Marés",
		"hp": 255,
		"damage": 32,
		"xp": 110,
		"gold": 25,
		"drop": "shard",
		"radius": 5,
		"speed": 0.85,
		"respawn": 22,
		"art": "spider",
		"tint": "#659e9e",
		"boss": false
	},
	"bone_sentinel": {
		"name": "Sentinela de Ossos",
		"hp": 330,
		"damage": 46,
		"xp": 160,
		"gold": 38,
		"drop": "shard",
		"radius": 5,
		"speed": 0.85,
		"respawn": 22,
		"art": "humanoid",
		"tint": "#d2c5a3",
		"boss": false
	},
	"sepulcher_lord": {
		"name": "Senhor do Sepulcro",
		"hp": 1100,
		"damage": 59,
		"xp": 460,
		"gold": 88,
		"drop": "shard",
		"radius": 7,
		"speed": 0.72,
		"respawn": 75,
		"art": "mage",
		"tint": "#bc8bee",
		"boss": true
	},
	"glacial_spider": {
		"name": "Aranha Glacial",
		"hp": 750,
		"damage": 64,
		"xp": 285,
		"gold": 65,
		"drop": "shard",
		"radius": 5,
		"speed": 0.85,
		"respawn": 22,
		"art": "spider",
		"tint": "#afddec",
		"boss": false
	},
	"glacial_colossus": {
		"name": "Colosso Glacial",
		"hp": 2800,
		"damage": 90,
		"xp": 950,
		"gold": 160,
		"drop": "shard",
		"radius": 7,
		"speed": 0.72,
		"respawn": 75,
		"art": "golem",
		"tint": "#b7e4f4",
		"boss": true
	},
	"relic_guard": {
		"name": "Guardião do Relicário",
		"hp": 1900,
		"damage": 120,
		"xp": 630,
		"gold": 135,
		"drop": "shard",
		"radius": 5,
		"speed": 0.85,
		"respawn": 22,
		"art": "golem",
		"tint": "#cf9da9",
		"boss": false
	},
	"veil_serpent": {
		"name": "Serpente do Véu",
		"hp": 6800,
		"damage": 165,
		"xp": 2000,
		"gold": 330,
		"drop": "shard",
		"radius": 7,
		"speed": 0.72,
		"respawn": 75,
		"art": "serpent",
		"tint": "#c27cce",
		"boss": true
	},
	"mine_bat": {"name": "Morcego da Mina","hp": 200,"damage": 7,"xp": 23,"gold": 6,"drop": "fang","radius": 4,"speed": 0.52,"respawn": 23,"art": "bat","tint": "#80678b","boss": false},
	"cave_centipede": {"name": "Centopeia Cavernícola","hp": 200,"damage": 9,"xp": 30,"gold": 6,"drop": "fang","radius": 4,"speed": 0.7,"respawn": 23,"art": "centipede","tint": "#b18a52","boss": false},
	"root_worm": {"name": "Verme das Raízes","hp": 200,"damage": 13,"xp": 40,"gold": 8,"drop": "spore","radius": 4,"speed": 0.7,"respawn": 23,"art": "worm","tint": "#947c56","boss": false},
	"crystal_larva": {"name": "Larva Cristalina","hp": 200,"damage": 17,"xp": 54,"gold": 10,"drop": "shard","radius": 4,"speed": 0.7,"respawn": 23,"art": "larva","tint": "#8fc1db","boss": false},
	"wild_boar": {"name": "Javali Selvagem","hp": 200,"damage": 9,"xp": 35,"gold": 7,"drop": "fang","radius": 4,"speed": 0.7,"respawn": 23,"art": "boar","tint": "#9a6956","boss": false},
	"mist_crow": {"name": "Corvo da Névoa","hp": 200,"damage": 10,"xp": 38,"gold": 7,"drop": "fang","radius": 4,"speed": 0.52,"respawn": 23,"art": "bird","tint": "#717d99","boss": false},
	"giant_wasp": {"name": "Vespa Gigante","hp": 200,"damage": 12,"xp": 46,"gold": 9,"drop": "fang","radius": 4,"speed": 0.52,"respawn": 23,"art": "wasp","tint": "#cdaa55","boss": false},
	"giant_leech": {"name": "Sanguessuga Gigante","hp": 200,"damage": 16,"xp": 67,"gold": 13,"drop": "fang","radius": 4,"speed": 0.7,"respawn": 23,"art": "leech","tint": "#82505f","boss": false},
	"venom_toad": {"name": "Sapo Venenoso","hp": 200,"damage": 19,"xp": 79,"gold": 15,"drop": "fang","radius": 4,"speed": 0.7,"respawn": 23,"art": "toad","tint": "#81a75f","boss": false},
	"wandering_skeleton": {"name": "Esqueleto Errante","hp": 200,"damage": 13,"xp": 48,"gold": 9,"drop": "shard","radius": 4,"speed": 0.7,"respawn": 23,"art": "skeleton","tint": "#c4bd9b","boss": false},
	"chained_wraith": {"name": "Espectro Acorrentado","hp": 200,"damage": 20,"xp": 82,"gold": 16,"drop": "shard","radius": 4,"speed": 0.7,"respawn": 23,"art": "ghost","tint": "#ac9bc9","boss": false},
	"tomb_scarab": {"name": "Escaravelho Funerário","hp": 200,"damage": 22,"xp": 88,"gold": 17,"drop": "shard","radius": 4,"speed": 0.7,"respawn": 23,"art": "beetle","tint": "#8c9471","boss": false},
	"dune_lizard": {"name": "Lagarto das Dunas","hp": 200,"damage": 25,"xp": 110,"gold": 22,"drop": "fang","radius": 4,"speed": 0.7,"respawn": 23,"art": "lizard","tint": "#c6a468","boss": false},
	"ash_vulture": {"name": "Abutre das Cinzas","hp": 200,"damage": 27,"xp": 120,"gold": 24,"drop": "fang","radius": 4,"speed": 0.52,"respawn": 23,"art": "bird","tint": "#a8947e","boss": false},
	"glacial_fox": {"name": "Raposa Glacial","hp": 200,"damage": 24,"xp": 103,"gold": 20,"drop": "fang","radius": 4,"speed": 0.52,"respawn": 23,"art": "fox","tint": "#b4d4da","boss": false},
	"frost_mite": {"name": "Ácaro do Gelo","hp": 200,"damage": 32,"xp": 158,"gold": 31,"drop": "shard","radius": 4,"speed": 0.7,"respawn": 23,"art": "spider","tint": "#91bcdf","boss": false},
	"tide_eel": {"name": "Enguia das Marés","hp": 200,"damage": 23,"xp": 92,"gold": 18,"drop": "fang","radius": 4,"speed": 0.7,"respawn": 23,"art": "eel","tint": "#6cabae","boss": false},
	"salt_amphibian": {"name": "Anfíbio Salino","hp": 200,"damage": 30,"xp": 138,"gold": 27,"drop": "fang","radius": 4,"speed": 0.7,"respawn": 23,"art": "toad","tint": "#72a6a3","boss": false},
	"ember_mite": {"name": "Ácaro de Brasa","hp": 200,"damage": 66,"xp": 480,"gold": 96,"drop": "shard","radius": 4,"speed": 0.7,"respawn": 23,"art": "beetle","tint": "#c46e46","boss": false},
	"void_larva": {"name": "Larva do Véu","hp": 200,"damage": 58,"xp": 420,"gold": 84,"drop": "shard","radius": 4,"speed": 0.7,"respawn": 23,"art": "larva","tint": "#9c73b9","boss": false},
	"orc_warrior":{"name":"Orc Guerreiro","hp":400,"damage":18,"xp":60,"gold":10,"drop":"shard","radius":4,"speed":0.67,"respawn":24,"art":"humanoid","tint":"#83ac58","boss":false},
	"orc_shaman":{"name":"Orc Xamã","hp":400,"damage":15,"xp":65,"gold":11,"drop":"rune_fragment","radius":4,"speed":0.74,"respawn":27,"art":"mage","tint":"#a4bc68","boss":false},
	"orc_archer":{"name":"Orc Arqueiro","hp":400,"damage":16,"xp":60,"gold":10,"drop":"shard","radius":4,"speed":0.72,"respawn":25,"art":"humanoid","tint":"#a5ba79","boss":false},
	"orc_champion":{"name":"Orc Campeão","hp":400,"damage":20,"xp":65,"gold":11,"drop":"shard","radius":4,"speed":0.72,"respawn":25,"art":"humanoid","tint":"#6f9554","boss":false},
	"goblin_scout":{"name":"Goblin Batedor","hp":200,"damage":8,"xp":25,"gold":5,"drop":"fang","radius":4,"speed":0.72,"respawn":25,"art":"humanoid","tint":"#a4b64b","boss":false},
	"goblin_alchemist":{"name":"Goblin Alquimista","hp":200,"damage":9,"xp":29,"gold":6,"drop":"herb","radius":4,"speed":0.72,"respawn":25,"art":"mage","tint":"#b9b754","boss":false},
	"troll_warrior":{"name":"Troll Guerreiro","hp":400,"damage":24,"xp":90,"gold":17,"drop":"shard","radius":4,"speed":0.72,"respawn":25,"art":"humanoid","tint":"#739b8e","boss":false},
	"troll_hunter":{"name":"Troll Caçador","hp":400,"damage":22,"xp":82,"gold":16,"drop":"fang","radius":4,"speed":0.72,"respawn":25,"art":"humanoid","tint":"#88a88a","boss":false},
	"undead_necromancer":{"name":"Necromante","hp":400,"damage":28,"xp":125,"gold":24,"drop":"rune_fragment","radius":4,"speed":0.72,"respawn":25,"art":"mage","tint":"#a69ab9","boss":false},
	"undead_lich":{"name":"Lich","hp":400,"damage":32,"xp":140,"gold":28,"drop":"rune_fragment","radius":4,"speed":0.72,"respawn":25,"art":"mage","tint":"#c4c8d1","boss":false},
	"dragon_young":{"name":"Dragão Jovem","hp":400,"damage":42,"xp":200,"gold":38,"drop":"fang","radius":4,"speed":0.72,"respawn":25,"art":"dragon","tint":"#84b7ca","boss":false},
	"dragon_drake":{"name":"Draco Adulto","hp":400,"damage":48,"xp":230,"gold":43,"drop":"shard","radius":4,"speed":0.72,"respawn":25,"art":"dragon","tint":"#6fa7c1","boss":false},
	"demon_servant":{"name":"Servo Demoníaco","hp":400,"damage":70,"xp":430,"gold":80,"drop":"shard","radius":4,"speed":0.72,"respawn":25,"art":"humanoid","tint":"#a76768","boss":false},
	"demon_herald":{"name":"Arauto Demoníaco","hp":400,"damage":85,"xp":480,"gold":90,"drop":"rune_fragment","radius":4,"speed":0.72,"respawn":25,"art":"mage","tint":"#c37d83","boss":false},
	"aurora_stag":{"name":"Cervo da Aurora","hp":400,"damage":57,"xp":390,"gold":58,"drop":"fang","radius":5,"speed":0.64,"respawn":30,"art":"beast","tint":"#8ecdd7","boss":false},
	"saffron_sentinel":{"name":"Sentinela de Açafrão","hp":400,"damage":64,"xp":440,"gold":70,"drop":"copper","radius":5,"speed":0.78,"respawn":30,"art":"golem","tint":"#d7a05b","boss":false},
	"conclave_oracle":{"name":"Oráculo de Âmbar Negro","hp":400,"damage":75,"xp":530,"gold":90,"drop":"rune_fragment","radius":5,"speed":0.80,"respawn":34,"art":"mage","tint":"#c09adb","boss":false}
}

# Drops exclusive to specific creatures, independent of regional equipment rolls.
const HUNT_DROPS = {
	"sentinel":{"item":"sentinel_visor","chance":0.035},
	"wolf":{"item":"wolfhide_boots","chance":0.025},
	"crystal_crawler":{"item":"crystal_leggings","chance":0.016},
	"marsh_hydra":{"item":"hydra_ring","chance":0.09},
	"winter_titan":{"item":"winter_visor","chance":0.07},
	"ember_empress":{"item":"ember_ring","chance":0.035}
}

const GEAR_SLOTS = {
	"head":"Capacete","armor":"Armadura","legs":"Calças","boots":"Botas",
	"weapon":"Arma","shield":"Escudo","accessory":"Amuleto","ring":"Anel"
}

const SHOP_ITEMS = [
	"helm_1", "legs_1", "boots_1", "ring_1",
	"health",
	"mana",
	"torch",
	"rope",
	"shovel",
	"mail",
	"ironblade",
	"longbow",
	"runestaff",
	"woodshield",
	"dagger_starter",
	"axe_starter",
	"spear_starter",
	"crossbow_starter",
	"greatsword_starter",
	"wand_starter", "wand_crystal", "wand_ember",
	"greater_health",
	"greater_mana",
	"rune_fire",
	"rune_ice",
	"rune_lightning",
	"rune_poison",
	"rune_light",
	"rune_shadow",
	"rune_ward",
	"antidote"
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
		"description": "Derrote 5 × Lobo da Bruma em Bosque da Névoa. Enfrente Ent da Névoa, recolha o troféu e volte ao guia."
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
		"description": "Derrote 5 × Cavaleiro Esquecido em Ruínas de Valdren. Enfrente Colosso de Valdren, recolha o troféu e volte ao guia."
	},
	"crypt": {
		"npc": "warden_npc",
		"title": "O último eclipse",
		"kill_type": "shade",
		"count": 5,
		"boss": "eclipse_lord",
		"token": "crypt_token",
		"xp": 600,
		"gold": 260,
		"level": 13,
		"description": "Derrote 5 × Sombra do Eclipse em Cripta do Eclipse. Enfrente Arauto do Eclipse, recolha o troféu e volte ao guia."
	},
	"marsh": {
		"npc": "marsh_guide",
		"title": "O veneno da névoa",
		"kill_type": "bog",
		"count": 8,
		"boss": "marsh_hydra",
		"token": "marsh_hydra_token",
		"xp": 700,
		"gold": 250,
		"level": 10,
		"description": "Derrote 8 × Saqueador do Pântano em Pântano dos Esquecidos. Enfrente Hidra do Pântano, recolha o troféu e volte ao guia."
	},
	"desert": {
		"npc": "desert_guide",
		"title": "O templo das cinzas",
		"kill_type": "scorpion",
		"count": 8,
		"boss": "sand_wyrm",
		"token": "sand_wyrm_token",
		"xp": 1400,
		"gold": 500,
		"level": 20,
		"description": "Derrote 8 × Escorpião das Cinzas em Deserto das Cinzas. Enfrente Verme das Dunas, recolha o troféu e volte ao guia."
	},
	"underrealm": {
		"npc": "underrealm_guide",
		"title": "O coração da forja",
		"kill_type": "crystal_crawler",
		"count": 8,
		"boss": "magma_colossus",
		"token": "magma_colossus_token",
		"xp": 1960,
		"gold": 700,
		"level": 28,
		"description": "Derrote 8 × Rastejante Cristalino em Reino Subterrâneo. Enfrente Colosso de Magma, recolha o troféu e volte ao guia."
	},
	"isles": {
		"npc": "isles_guide",
		"title": "O chamado das marés",
		"kill_type": "sea_serpent",
		"count": 8,
		"boss": "leviathan",
		"token": "leviathan_token",
		"xp": 2660,
		"gold": 950,
		"level": 38,
		"description": "Derrote 8 × Serpente das Marés em Ilhas Perdidas. Enfrente Leviatã de Corais, recolha o troféu e volte ao guia."
	},
	"mountains": {
		"npc": "mountains_guide",
		"title": "O frio de Valdren",
		"kill_type": "frost_wolf",
		"count": 8,
		"boss": "frost_drake",
		"token": "frost_drake_token",
		"xp": 1050,
		"gold": 375,
		"level": 15,
		"description": "Derrote 8 × Lobo Boreal em Montanhas de Valdren. Enfrente Dragão do Inverno, recolha o troféu e volte ao guia."
	},
	"eclipse": {
		"npc": "eclipse_guide",
		"title": "A noite sem fim",
		"kill_type": "void_reaver",
		"count": 8,
		"boss": "night_dragon",
		"token": "night_dragon_token",
		"xp": 3360,
		"gold": 1200,
		"level": 48,
		"description": "Derrote 8 × Ceifador do Vazio em Terras do Eclipse. Enfrente Dragão da Noite, recolha o troféu e volte ao guia."
	},
	"citadel": {
		"npc": "citadel_guide",
		"title": "O Rei da Bruma",
		"kill_type": "abyss_guard",
		"count": 8,
		"boss": "beast_king",
		"token": "beast_king_token",
		"xp": 3850,
		"gold": 1375,
		"level": 55,
		"description": "Derrote 8 × Guardião do Abismo em Cidadela da Bruma. Enfrente Rei da Bruma, recolha o troféu e volte ao guia."
	},
	"frosthold": {
		"npc": "frosthold_guide",
		"title": "O inverno eterno",
		"kill_type": "frost_wolf",
		"count": 8,
		"boss": "winter_titan",
		"token": "winter_titan_token",
		"xp": 1680,
		"gold": 600,
		"level": 24,
		"description": "Derrote 8 × Lobo Boreal em Cripta do Inverno. Enfrente Titã do Inverno, recolha o troféu e volte ao guia."
	},
	"sanctuary": {
		"npc": "sanctuary_guide",
		"title": "O Segredo dos Ecos",
		"kill_type": "echo_sprite",
		"count": 8,
		"boss": "echo_keeper",
		"token": "echo_heart",
		"xp": 850,
		"gold": 230,
		"level": 8,
		"description": "Derrote 8 × Espectro do Eco em Santuário dos Ecos. Enfrente Sentinela dos Ecos, recolha o troféu e volte ao guia."
	},
	"volcano": {
		"npc": "volcano_guide",
		"title": "O Fogo Eterno",
		"kill_type": "ember_lizard",
		"count": 8,
		"boss": "ember_empress",
		"token": "ember_crown",
		"xp": 5500,
		"gold": 1600,
		"level": 60,
		"description": "Derrote 8 × Lagarto Ígneo em Caldeira de Ignivar. Enfrente Imperatriz da Caldeira, recolha o troféu e volte ao guia."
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
	},
	"dagger": {
		"name": "Adagas duplas",
		"skill": "Dança das lâminas",
		"short": "Dança",
		"description": "Golpes rápidos com chance de sangramento.",
		"cost": 18,
		"delay": 5.5,
		"reach": 1,
		"combatClass": "guardian",
		"damage": 9,
		"range": 1,
		"attackDelay": 0.38
	},
	"axe": {
		"name": "Machados",
		"skill": "Fenda brutal",
		"short": "Fenda",
		"description": "Corte pesado em área.",
		"cost": 24,
		"delay": 7,
		"reach": 2,
		"combatClass": "guardian",
		"damage": 15,
		"range": 1,
		"attackDelay": 0.86
	},
	"spear": {
		"name": "Lanças",
		"skill": "Investida perfurante",
		"short": "Investida",
		"description": "Ataque de alcance e lentidão.",
		"cost": 22,
		"delay": 6,
		"reach": 3,
		"combatClass": "guardian",
		"damage": 11,
		"range": 2,
		"attackDelay": 0.63
	},
	"crossbow": {
		"name": "Bestas",
		"skill": "Virote explosivo",
		"short": "Virote",
		"description": "Virote pesado que atinge inimigos próximos.",
		"cost": 25,
		"delay": 7,
		"reach": 6,
		"combatClass": "scout",
		"damage": 15,
		"range": 4,
		"attackDelay": 0.93
	},
	"greatsword": {
		"name": "Espadas grandes",
		"skill": "Redemoinho",
		"short": "Redemoinho",
		"description": "Corte circular que atinge um grupo.",
		"cost": 26,
		"delay": 7,
		"reach": 2,
		"combatClass": "guardian",
		"damage": 17,
		"range": 1,
		"attackDelay": 0.93
	}
}

const PROFESSIONS = {
	"mining": {
		"name": "Mineração",
		"icon": "◆",
		"color": "#b7bfd0",
		"materials": [
			"copper",
			"iron_ore",
			"silver_ore",
			"star_ore"
		]
	},
	"woodcutting": {
		"name": "Lenhador",
		"icon": "♣",
		"color": "#93b36c",
		"materials": [
			"wood",
			"oak",
			"ancient_wood",
			"moonwood"
		]
	},
	"fishing": {
		"name": "Pesca",
		"icon": "≈",
		"color": "#79b9d9",
		"materials": [
			"fish",
			"salmon",
			"deep_fish",
			"moon_fish"
		]
	},
	"herbalism": {
		"name": "Herbalismo",
		"icon": "✿",
		"color": "#dca3c7",
		"materials": [
			"herb",
			"sage",
			"nightflower",
			"sunpetal"
		]
	},
	"smithing": {
		"name": "Forja",
		"icon": "⚒",
		"color": "#d5bc83",
		"materials": []
	},
	"alchemy": {
		"name": "Alquimia",
		"icon": "✦",
		"color": "#a6dacf",
		"materials": []
	}
}

const RECIPES = {
	"reg_capital_weapon":{"item":"reg_capital_weapon","quantity":1,"profession":"smithing","level":3,"materials":{"reg_capital_material":4,"wood":2},"gold":20,"region":"capital"},
	"reg_capital_armor":{"item":"reg_capital_armor","quantity":1,"profession":"smithing","level":3,"materials":{"reg_capital_material":4,"copper":1},"gold":20,"region":"capital"},
	"reg_harbor_weapon":{"item":"reg_harbor_weapon","quantity":1,"profession":"smithing","level":3,"materials":{"reg_harbor_material":4,"wood":2},"gold":20,"region":"harbor"},
	"reg_harbor_armor":{"item":"reg_harbor_armor","quantity":1,"profession":"smithing","level":3,"materials":{"reg_harbor_material":4,"copper":1},"gold":20,"region":"harbor"},
	"reg_arvendal_weapon":{"item":"reg_arvendal_weapon","quantity":1,"profession":"smithing","level":3,"materials":{"reg_arvendal_material":4,"wood":2},"gold":20,"region":"arvendal"},
	"reg_arvendal_armor":{"item":"reg_arvendal_armor","quantity":1,"profession":"smithing","level":3,"materials":{"reg_arvendal_material":4,"copper":1},"gold":20,"region":"arvendal"},
	"reg_kragtor_weapon":{"item":"reg_kragtor_weapon","quantity":1,"profession":"smithing","level":3,"materials":{"reg_kragtor_material":4,"wood":2},"gold":20,"region":"kragtor"},
	"reg_kragtor_armor":{"item":"reg_kragtor_armor","quantity":1,"profession":"smithing","level":3,"materials":{"reg_kragtor_material":4,"copper":1},"gold":20,"region":"kragtor"},
	"reg_khazren_weapon":{"item":"reg_khazren_weapon","quantity":1,"profession":"smithing","level":4,"materials":{"reg_khazren_material":4,"wood":2},"gold":28,"region":"khazren"},
	"reg_khazren_armor":{"item":"reg_khazren_armor","quantity":1,"profession":"smithing","level":4,"materials":{"reg_khazren_material":4,"copper":1},"gold":28,"region":"khazren"},
	"reg_grimfenda_weapon":{"item":"reg_grimfenda_weapon","quantity":1,"profession":"smithing","level":3,"materials":{"reg_grimfenda_material":4,"wood":2},"gold":20,"region":"grimfenda"},
	"reg_grimfenda_armor":{"item":"reg_grimfenda_armor","quantity":1,"profession":"smithing","level":3,"materials":{"reg_grimfenda_material":4,"copper":1},"gold":20,"region":"grimfenda"},
	"reg_vargom_weapon":{"item":"reg_vargom_weapon","quantity":1,"profession":"smithing","level":3,"materials":{"reg_vargom_material":4,"wood":2},"gold":20,"region":"vargom"},
	"reg_vargom_armor":{"item":"reg_vargom_armor","quantity":1,"profession":"smithing","level":3,"materials":{"reg_vargom_material":4,"copper":1},"gold":20,"region":"vargom"},
	"reg_nexadria_weapon":{"item":"reg_nexadria_weapon","quantity":1,"profession":"smithing","level":4,"materials":{"reg_nexadria_material":4,"wood":2},"gold":28,"region":"nexadria"},
	"reg_nexadria_armor":{"item":"reg_nexadria_armor","quantity":1,"profession":"smithing","level":4,"materials":{"reg_nexadria_material":4,"copper":1},"gold":28,"region":"nexadria"},
	"reg_drakhar_weapon":{"item":"reg_drakhar_weapon","quantity":1,"profession":"smithing","level":4,"materials":{"reg_drakhar_material":4,"wood":2},"gold":28,"region":"drakhar"},
	"reg_drakhar_armor":{"item":"reg_drakhar_armor","quantity":1,"profession":"smithing","level":4,"materials":{"reg_drakhar_material":4,"copper":1},"gold":28,"region":"drakhar"},
	"reg_noxaria_weapon":{"item":"reg_noxaria_weapon","quantity":1,"profession":"smithing","level":4,"materials":{"reg_noxaria_material":4,"wood":2},"gold":28,"region":"noxaria"},
	"reg_noxaria_armor":{"item":"reg_noxaria_armor","quantity":1,"profession":"smithing","level":4,"materials":{"reg_noxaria_material":4,"copper":1},"gold":28,"region":"noxaria"},
	"reg_asterion_weapon":{"item":"reg_asterion_weapon","quantity":1,"profession":"smithing","level":4,"materials":{"reg_asterion_material":4,"wood":2},"gold":28,"region":"asterion"},
	"reg_asterion_armor":{"item":"reg_asterion_armor","quantity":1,"profession":"smithing","level":4,"materials":{"reg_asterion_material":4,"copper":1},"gold":28,"region":"asterion"},
	"reg_veilhaven_weapon":{"item":"reg_veilhaven_weapon","quantity":1,"profession":"smithing","level":4,"materials":{"reg_veilhaven_material":4,"wood":2},"gold":28,"region":"veilhaven"},
	"reg_veilhaven_armor":{"item":"reg_veilhaven_armor","quantity":1,"profession":"smithing","level":4,"materials":{"reg_veilhaven_material":4,"copper":1},"gold":28,"region":"veilhaven"},

	"craft_antidote":{"item":"antidote","quantity":2,"profession":"alchemy","level":2,"materials":{"herb":2},"gold":3},
	"craft_torch":{"item":"torch","quantity":2,"profession":"smithing","level":1,"materials":{"wood":2,"herb":1},"gold":2},
	"craft_stew":{"item":"travel_stew","quantity":2,"profession":"alchemy","level":1,"materials":{"fish":2,"herb":1},"gold":2},
	"craft_tea":{"item":"herbal_tea","quantity":2,"profession":"alchemy","level":1,"materials":{"herb":2},"gold":2},
	"craft_rune_fire":{"item":"rune_fire","quantity":2,"profession":"smithing","level":2,"materials":{"copper":1,"herb":1},"gold":4},
	"craft_rune_ice":{"item":"rune_ice","quantity":2,"profession":"smithing","level":3,"materials":{"copper":1,"fish":1},"gold":4},
	"craft_rune_poison":{"item":"rune_poison","quantity":2,"profession":"smithing","level":4,"materials":{"iron_ore":1,"sage":1},"gold":4},
	"craft_rune_lightning":{"item":"rune_lightning","quantity":2,"profession":"smithing","level":4,"materials":{"iron_ore":1,"oak":1},"gold":6},
	"craft_rune_ward":{"item":"rune_ward","quantity":2,"profession":"smithing","level":5,"materials":{"silver_ore":1,"sage":1},"gold":8},
	"craft_rune_shadow":{"item":"rune_shadow","quantity":2,"profession":"smithing","level":7,"materials":{"silver_ore":1,"nightflower":1},"gold":10},
	"craft_rune_light":{"item":"rune_light","quantity":2,"profession":"smithing","level":6,"materials":{"silver_ore":1,"sunpetal":1},"gold":10},
	"city_forge_blade": {"item": "city_forge_blade","quantity": 1,"profession": "smithing","level": 2,"materials": {"copper": 4,"wood": 2},"gold": 12},
	"city_guard_mail": {"item": "city_guard_mail","quantity": 1,"profession": "smithing","level": 2,"materials": {"copper": 5,"wood": 1},"gold": 12},
	"city_guard_shield": {"item": "city_guard_shield","quantity": 1,"profession": "smithing","level": 2,"materials": {"wood": 4,"copper": 2},"gold": 10},
	"city_ash_bow": {"item": "city_ash_bow","quantity": 1,"profession": "smithing","level": 2,"materials": {"wood": 5,"copper": 1},"gold": 12},
	"city_ember_staff": {"item": "city_ember_staff","quantity": 1,"profession": "smithing","level": 2,"materials": {"wood": 4,"copper": 2,"rune_fragment": 1},"gold": 15},
	"city_ward_amulet": {"item": "city_ward_amulet","quantity": 1,"profession": "smithing","level": 2,"materials": {"copper": 4,"rune_fragment": 1},"gold": 12},
	"city_moon_ring": {"item": "city_moon_ring","quantity": 1,"profession": "smithing","level": 2,"materials": {"copper": 4,"rune_fragment": 1},"gold": 10},
	"health": {
		"item": "health",
		"quantity": 2,
		"profession": "alchemy",
		"level": 1,
		"materials": {
			"herb": 2
		},
		"gold": 2
	},
	"mana": {
		"item": "mana",
		"quantity": 2,
		"profession": "alchemy",
		"level": 1,
		"materials": {
			"herb": 1,
			"fish": 1
		},
		"gold": 2
	},
	"greater_health": {
		"item": "greater_health",
		"quantity": 2,
		"profession": "alchemy",
		"level": 4,
		"materials": {
			"sage": 2,
			"salmon": 1
		},
		"gold": 8
	},
	"greater_mana": {
		"item": "greater_mana",
		"quantity": 2,
		"profession": "alchemy",
		"level": 4,
		"materials": {
			"sage": 2,
			"silver_ore": 1
		},
		"gold": 8
	},
	"sword_craft_1": {
		"item": "sword_1",
		"quantity": 1,
		"profession": "smithing",
		"level": 1,
		"materials": {
			"copper": 3,
			"wood": 2
		},
		"gold": 6
	},
	"sword_craft_2": {
		"item": "sword_2",
		"quantity": 1,
		"profession": "smithing",
		"level": 2,
		"materials": {
			"copper": 4,
			"wood": 3
		},
		"gold": 12
	},
	"sword_craft_4": {
		"item": "sword_4",
		"quantity": 1,
		"profession": "smithing",
		"level": 3,
		"materials": {
			"iron_ore": 6,
			"oak": 4
		},
		"gold": 24
	},
	"sword_craft_6": {
		"item": "sword_6",
		"quantity": 1,
		"profession": "smithing",
		"level": 4,
		"materials": {
			"silver_ore": 8,
			"ancient_wood": 5
		},
		"gold": 36
	},
	"sword_craft_8": {
		"item": "sword_8",
		"quantity": 1,
		"profession": "smithing",
		"level": 5,
		"materials": {
			"star_ore": 10,
			"moonwood": 6
		},
		"gold": 48
	},
	"bow_craft_1": {
		"item": "bow_1",
		"quantity": 1,
		"profession": "smithing",
		"level": 1,
		"materials": {
			"copper": 3,
			"wood": 2
		},
		"gold": 6
	},
	"bow_craft_2": {
		"item": "bow_2",
		"quantity": 1,
		"profession": "smithing",
		"level": 2,
		"materials": {
			"copper": 4,
			"wood": 3
		},
		"gold": 12
	},
	"bow_craft_4": {
		"item": "bow_4",
		"quantity": 1,
		"profession": "smithing",
		"level": 3,
		"materials": {
			"iron_ore": 6,
			"oak": 4
		},
		"gold": 24
	},
	"bow_craft_6": {
		"item": "bow_6",
		"quantity": 1,
		"profession": "smithing",
		"level": 4,
		"materials": {
			"silver_ore": 8,
			"ancient_wood": 5
		},
		"gold": 36
	},
	"bow_craft_8": {
		"item": "bow_8",
		"quantity": 1,
		"profession": "smithing",
		"level": 5,
		"materials": {
			"star_ore": 10,
			"moonwood": 6
		},
		"gold": 48
	},
	"staff_craft_1": {
		"item": "staff_1",
		"quantity": 1,
		"profession": "smithing",
		"level": 1,
		"materials": {
			"copper": 3,
			"wood": 2
		},
		"gold": 6
	},
	"staff_craft_2": {
		"item": "staff_2",
		"quantity": 1,
		"profession": "smithing",
		"level": 2,
		"materials": {
			"copper": 4,
			"wood": 3
		},
		"gold": 12
	},
	"staff_craft_4": {
		"item": "staff_4",
		"quantity": 1,
		"profession": "smithing",
		"level": 3,
		"materials": {
			"iron_ore": 6,
			"oak": 4
		},
		"gold": 24
	},
	"staff_craft_6": {
		"item": "staff_6",
		"quantity": 1,
		"profession": "smithing",
		"level": 4,
		"materials": {
			"silver_ore": 8,
			"ancient_wood": 5
		},
		"gold": 36
	},
	"staff_craft_8": {
		"item": "staff_8",
		"quantity": 1,
		"profession": "smithing",
		"level": 5,
		"materials": {
			"star_ore": 10,
			"moonwood": 6
		},
		"gold": 48
	},
	"shield_craft_1": {
		"item": "shield_1",
		"quantity": 1,
		"profession": "smithing",
		"level": 1,
		"materials": {
			"copper": 3,
			"wood": 2
		},
		"gold": 6
	},
	"shield_craft_2": {
		"item": "shield_2",
		"quantity": 1,
		"profession": "smithing",
		"level": 2,
		"materials": {
			"copper": 4,
			"wood": 3
		},
		"gold": 12
	},
	"shield_craft_4": {
		"item": "shield_4",
		"quantity": 1,
		"profession": "smithing",
		"level": 3,
		"materials": {
			"iron_ore": 6,
			"oak": 4
		},
		"gold": 24
	},
	"shield_craft_6": {
		"item": "shield_6",
		"quantity": 1,
		"profession": "smithing",
		"level": 4,
		"materials": {
			"silver_ore": 8,
			"ancient_wood": 5
		},
		"gold": 36
	},
	"shield_craft_8": {
		"item": "shield_8",
		"quantity": 1,
		"profession": "smithing",
		"level": 5,
		"materials": {
			"star_ore": 10,
			"moonwood": 6
		},
		"gold": 48
	},
	"dagger_craft_1": {
		"item": "dagger_1",
		"quantity": 1,
		"profession": "smithing",
		"level": 1,
		"materials": {
			"copper": 3,
			"wood": 2
		},
		"gold": 6
	},
	"dagger_craft_2": {
		"item": "dagger_2",
		"quantity": 1,
		"profession": "smithing",
		"level": 2,
		"materials": {
			"copper": 4,
			"wood": 3
		},
		"gold": 12
	},
	"dagger_craft_4": {
		"item": "dagger_4",
		"quantity": 1,
		"profession": "smithing",
		"level": 3,
		"materials": {
			"iron_ore": 6,
			"oak": 4
		},
		"gold": 24
	},
	"dagger_craft_6": {
		"item": "dagger_6",
		"quantity": 1,
		"profession": "smithing",
		"level": 4,
		"materials": {
			"silver_ore": 8,
			"ancient_wood": 5
		},
		"gold": 36
	},
	"dagger_craft_8": {
		"item": "dagger_8",
		"quantity": 1,
		"profession": "smithing",
		"level": 5,
		"materials": {
			"star_ore": 10,
			"moonwood": 6
		},
		"gold": 48
	},
	"axe_craft_1": {
		"item": "axe_1",
		"quantity": 1,
		"profession": "smithing",
		"level": 1,
		"materials": {
			"copper": 3,
			"wood": 2
		},
		"gold": 6
	},
	"axe_craft_2": {
		"item": "axe_2",
		"quantity": 1,
		"profession": "smithing",
		"level": 2,
		"materials": {
			"copper": 4,
			"wood": 3
		},
		"gold": 12
	},
	"axe_craft_4": {
		"item": "axe_4",
		"quantity": 1,
		"profession": "smithing",
		"level": 3,
		"materials": {
			"iron_ore": 6,
			"oak": 4
		},
		"gold": 24
	},
	"axe_craft_6": {
		"item": "axe_6",
		"quantity": 1,
		"profession": "smithing",
		"level": 4,
		"materials": {
			"silver_ore": 8,
			"ancient_wood": 5
		},
		"gold": 36
	},
	"axe_craft_8": {
		"item": "axe_8",
		"quantity": 1,
		"profession": "smithing",
		"level": 5,
		"materials": {
			"star_ore": 10,
			"moonwood": 6
		},
		"gold": 48
	},
	"spear_craft_1": {
		"item": "spear_1",
		"quantity": 1,
		"profession": "smithing",
		"level": 1,
		"materials": {
			"copper": 3,
			"wood": 2
		},
		"gold": 6
	},
	"spear_craft_2": {
		"item": "spear_2",
		"quantity": 1,
		"profession": "smithing",
		"level": 2,
		"materials": {
			"copper": 4,
			"wood": 3
		},
		"gold": 12
	},
	"spear_craft_4": {
		"item": "spear_4",
		"quantity": 1,
		"profession": "smithing",
		"level": 3,
		"materials": {
			"iron_ore": 6,
			"oak": 4
		},
		"gold": 24
	},
	"spear_craft_6": {
		"item": "spear_6",
		"quantity": 1,
		"profession": "smithing",
		"level": 4,
		"materials": {
			"silver_ore": 8,
			"ancient_wood": 5
		},
		"gold": 36
	},
	"spear_craft_8": {
		"item": "spear_8",
		"quantity": 1,
		"profession": "smithing",
		"level": 5,
		"materials": {
			"star_ore": 10,
			"moonwood": 6
		},
		"gold": 48
	},
	"crossbow_craft_1": {
		"item": "crossbow_1",
		"quantity": 1,
		"profession": "smithing",
		"level": 1,
		"materials": {
			"copper": 3,
			"wood": 2
		},
		"gold": 6
	},
	"crossbow_craft_2": {
		"item": "crossbow_2",
		"quantity": 1,
		"profession": "smithing",
		"level": 2,
		"materials": {
			"copper": 4,
			"wood": 3
		},
		"gold": 12
	},
	"crossbow_craft_4": {
		"item": "crossbow_4",
		"quantity": 1,
		"profession": "smithing",
		"level": 3,
		"materials": {
			"iron_ore": 6,
			"oak": 4
		},
		"gold": 24
	},
	"crossbow_craft_6": {
		"item": "crossbow_6",
		"quantity": 1,
		"profession": "smithing",
		"level": 4,
		"materials": {
			"silver_ore": 8,
			"ancient_wood": 5
		},
		"gold": 36
	},
	"crossbow_craft_8": {
		"item": "crossbow_8",
		"quantity": 1,
		"profession": "smithing",
		"level": 5,
		"materials": {
			"star_ore": 10,
			"moonwood": 6
		},
		"gold": 48
	},
	"greatsword_craft_1": {
		"item": "greatsword_1",
		"quantity": 1,
		"profession": "smithing",
		"level": 1,
		"materials": {
			"copper": 3,
			"wood": 2
		},
		"gold": 6
	},
	"greatsword_craft_2": {
		"item": "greatsword_2",
		"quantity": 1,
		"profession": "smithing",
		"level": 2,
		"materials": {
			"copper": 4,
			"wood": 3
		},
		"gold": 12
	},
	"greatsword_craft_4": {
		"item": "greatsword_4",
		"quantity": 1,
		"profession": "smithing",
		"level": 3,
		"materials": {
			"iron_ore": 6,
			"oak": 4
		},
		"gold": 24
	},
	"greatsword_craft_6": {
		"item": "greatsword_6",
		"quantity": 1,
		"profession": "smithing",
		"level": 4,
		"materials": {
			"silver_ore": 8,
			"ancient_wood": 5
		},
		"gold": 36
	},
	"greatsword_craft_8": {
		"item": "greatsword_8",
		"quantity": 1,
		"profession": "smithing",
		"level": 5,
		"materials": {
			"star_ore": 10,
			"moonwood": 6
		},
		"gold": 48
	},
	"element_fire": {
		"item": "staff_fire",
		"quantity": 1,
		"profession": "smithing",
		"level": 4,
		"materials": {
			"silver_ore": 7,
			"ancient_wood": 3,
			"nightflower": 2
		},
		"gold": 48
	},
	"element_ice": {
		"item": "staff_ice",
		"quantity": 1,
		"profession": "smithing",
		"level": 4,
		"materials": {
			"silver_ore": 7,
			"ancient_wood": 3,
			"nightflower": 2
		},
		"gold": 48
	},
	"element_lightning": {
		"item": "staff_lightning",
		"quantity": 1,
		"profession": "smithing",
		"level": 4,
		"materials": {
			"silver_ore": 7,
			"ancient_wood": 3,
			"nightflower": 2
		},
		"gold": 48
	},
	"element_heal": {
		"item": "staff_heal",
		"quantity": 1,
		"profession": "smithing",
		"level": 4,
		"materials": {
			"silver_ore": 7,
			"ancient_wood": 3,
			"nightflower": 2
		},
		"gold": 48
	},
	"element_shadow": {
		"item": "staff_shadow",
		"quantity": 1,
		"profession": "smithing",
		"level": 4,
		"materials": {
			"silver_ore": 7,
			"ancient_wood": 3,
			"nightflower": 2
		},
		"gold": 48
	},
	"torch": {
		"item": "torch",
		"quantity": 2,
		"profession": "alchemy",
		"level": 1,
		"materials": {
			"wood": 1,
			"herb": 1
		},
		"gold": 1
	},
	"rune_fire": {
		"item": "rune_fire",
		"quantity": 3,
		"profession": "alchemy",
		"level": 1,
		"materials": {
			"rune_fragment": 1,
			"herb": 1
		},
		"gold": 3
	},
	"rune_ice": {
		"item": "rune_ice",
		"quantity": 3,
		"profession": "alchemy",
		"level": 1,
		"materials": {
			"rune_fragment": 1,
			"herb": 1
		},
		"gold": 3
	},
	"rune_lightning": {
		"item": "rune_lightning",
		"quantity": 3,
		"profession": "alchemy",
		"level": 2,
		"materials": {
			"rune_fragment": 1,
			"herb": 1
		},
		"gold": 4
	},
	"rune_poison": {
		"item": "rune_poison",
		"quantity": 3,
		"profession": "alchemy",
		"level": 2,
		"materials": {
			"rune_fragment": 1,
			"fang": 1
		},
		"gold": 4
	},
	"rune_light": {
		"item": "rune_light",
		"quantity": 3,
		"profession": "alchemy",
		"level": 3,
		"materials": {
			"rune_fragment": 1,
			"sage": 1
		},
		"gold": 6
	},
	"rune_shadow": {
		"item": "rune_shadow",
		"quantity": 3,
		"profession": "alchemy",
		"level": 4,
		"materials": {
			"rune_fragment": 1,
			"sage": 1
		},
		"gold": 7
	},
	"rune_ward": {
		"item": "rune_ward",
		"quantity": 3,
		"profession": "alchemy",
		"level": 2,
		"materials": {
			"rune_fragment": 1,
			"herb": 1
		},
		"gold": 5
	},
	"antidote": {
		"item": "antidote",
		"quantity": 2,
		"profession": "alchemy",
		"level": 1,
		"materials": {
			"herb": 2
		},
		"gold": 2
	},
	"living_ring": {
		"item": "living_ring",
		"quantity": 1,
		"profession": "smithing",
		"level": 2,
		"materials": {
			"copper": 4,
			"rune_fragment": 1
		},
		"gold": 12
	},
	"living_boots": {
		"item": "living_boots",
		"quantity": 1,
		"profession": "smithing",
		"level": 5,
		"materials": {
			"iron_ore": 5,
			"oak": 3,
			"rune_fragment": 2
		},
		"gold": 35
	},
	"living_helm": {
		"item": "living_helm",
		"quantity": 1,
		"profession": "smithing",
		"level": 8,
		"materials": {
			"silver_ore": 5,
			"ancient_wood": 3,
			"rune_fragment": 3
		},
		"gold": 65
	},
	"tide_tonic": {
		"item": "tide_tonic",
		"quantity": 2,
		"profession": "alchemy",
		"level": 3,
		"materials": {
			"herb": 2,
			"fish": 2
		},
		"gold": 6
	},
	"aurora_tonic": {
		"item": "aurora_tonic",
		"quantity": 2,
		"profession": "alchemy",
		"level": 6,
		"materials": {
			"sage": 2,
			"salmon": 2,
			"rune_fragment": 1
		},
		"gold": 12
	}
}

const PASSIVES = {
	"vigor": {
		"name": "Vigor",
		"description": "+2 defesa por grau.",
		"practice": "Evolui ao receber golpes de inimigos.",
		"max": 10
	},
	"precision": {
		"name": "Precisão",
		"description": "+3% de chance crítica por grau.",
		"practice": "Evolui com acertos de arco, besta ou lança.",
		"max": 10
	},
	"arcane": {
		"name": "Arcanismo",
		"description": "+1 mana regenerada fora de combate a cada 2 graus.",
		"practice": "Evolui usando cajados ou poderes com mana.",
		"max": 10
	},
	"fortune": {
		"name": "Fortuna",
		"description": "+1,5% chance de loot de equipamento por grau.",
		"practice": "Evolui ao coletar espólios de criaturas.",
		"max": 10
	},
	"ferocity": {
		"name": "Ferocidade",
		"description": "+2 de ataque por grau.",
		"practice": "Evolui ao acertar com armas corpo a corpo.",
		"max": 10
	}
}

const FACTIONS = {
	"wardens": {
		"name": "Ordem da Vigília",
		"description": "Defensores do vale. Caçadas e expedições aumentam reputação.",
		"color": "#d6bb7c",
		"reward": "warden_armor",
		"benefit": "Defesa +3 no grau 3."
	},
	"ancients": {
		"name": "Círculo da Aurora",
		"description": "Guardiões da magia. Coleta e alquimia aumentam reputação.",
		"color": "#9cdacf",
		"reward": "staff_heal",
		"benefit": "Regeneração de mana +2 no grau 3."
	},
	"traders": {
		"name": "Sindicato da Maré",
		"description": "Fabricantes e comerciantes. Fabricação e pesca aumentam reputação.",
		"color": "#b7a7e5",
		"reward": "warden_amulet",
		"benefit": "Ouro extra nas derrotas no grau 3."
	}
}

const SETS = {
	"warden": {
		"name": "Conjunto Vigília",
		"attack": 6,
		"defense": 4,
		"description": "Cada peça concede um bônus parcial; equipe armadura e amuleto para o bônus completo."
	},
	"frost": {
		"name": "Conjunto Inverno",
		"attack": 12,
		"defense": 8,
		"description": "Cada peça concede um bônus parcial; equipe armadura e amuleto para o bônus completo."
	},
	"eclipse": {
		"name": "Conjunto Eclipse",
		"attack": 24,
		"defense": 16,
		"description": "Cada peça concede um bônus parcial; equipe armadura e amuleto para o bônus completo."
	},
	"wanderer": {
		"name": "Conjunto Caminhante",
		"attack": 5,
		"defense": 5,
		"stages": [
			{
				"attack": 1,
				"defense": 1
			},
			{
				"attack": 3,
				"defense": 3
			},
			{
				"attack": 5,
				"defense": 5,
				"resists": {
					"poison": 0.08,
					"ice": 0.08
				}
			}
		]
	}
}



const ADVANCED = {
	"sword": {
		"name": "Ruptura do Guardião",
		"short": "Ruptura",
		"desc": "Golpe em arco: dano em área e aumento de defesa por 5 s.",
		"cost": 32,
		"delay": 10,
		"reach": 1,
		"style": "guard"
	},
	"shield": {
		"name": "Muralha Solar",
		"short": "Muralha",
		"desc": "Protege por 7 s e restaura vida.",
		"cost": 26,
		"delay": 14,
		"reach": 1,
		"style": "barrier"
	},
	"bow": {
		"name": "Flecha Estelar",
		"short": "Estelar",
		"desc": "Flecha de longo alcance e sangramento.",
		"cost": 30,
		"delay": 9,
		"reach": 7,
		"style": "bleed"
	},
	"staff": {
		"name": "Tempestade de Éter",
		"short": "Éter",
		"desc": "Explosão arcana em área, aplica queimadura.",
		"cost": 42,
		"delay": 12,
		"reach": 6,
		"style": "burn"
	},
	"dagger": {
		"name": "Corte Sombrio",
		"short": "Sombra",
		"desc": "Dano crítico e sangramento; esquiva momentânea.",
		"cost": 24,
		"delay": 8,
		"reach": 2,
		"style": "bleed"
	},
	"axe": {
		"name": "Ciclone de Ferro",
		"short": "Ciclone",
		"desc": "Giro em área, atordoa os inimigos próximos.",
		"cost": 32,
		"delay": 11,
		"reach": 1,
		"style": "stun"
	},
	"spear": {
		"name": "Estocada Solar",
		"short": "Estocada",
		"desc": "Avanço com dano, redução de movimento.",
		"cost": 26,
		"delay": 9,
		"reach": 4,
		"style": "slow"
	},
	"crossbow": {
		"name": "Virote Explosivo",
		"short": "Explosivo",
		"desc": "Explosão perfurante em área e lentidão.",
		"cost": 34,
		"delay": 10,
		"reach": 6,
		"style": "slow"
	},
	"greatsword": {
		"name": "Colisão Celeste",
		"short": "Colisão",
		"desc": "Impacto colossal em área; atordoa o alvo.",
		"cost": 42,
		"delay": 13,
		"reach": 2,
		"style": "stun"
	}
}


const PETS = {
	"fox": {
		"name": "Raposa do Vale",
		"cost": 250,
		"bonus": "Coleta +1 material"
	},
	"owl": {
		"name": "Coruja Astral",
		"cost": 450,
		"bonus": "XP +10% em combate"
	},
	"lynx": {
		"name": "Lince de Bruma",
		"cost": 650,
		"bonus": "Ataque +6"
	}
}


const MOUNTS = {
	"pony": {
		"name": "Pônei de viagem",
		"cost": 300,
		"speed": 0.105
	},
	"elk": {
		"name": "Cervo lunar",
		"cost": 900,
		"speed": 0.085
	}
}


const CONTRACTS = {
	"herbs": {
		"name": "Ervas para a botica",
		"materials": {
			"herb": 8
		},
		"gold": 80,
		"xp": 32
	},
	"wood": {
		"name": "Madeira para o porto",
		"materials": {
			"wood": 8
		},
		"gold": 75,
		"xp": 30
	},
	"copper": {
		"name": "Cobre para a forja",
		"materials": {
			"copper": 8
		},
		"gold": 80,
		"xp": 40
	},
	"fish": {
		"name": "Provisões da marinheira",
		"materials": {
			"fish": 8
		},
		"gold": 85,
		"xp": 35
	},
	"echo": {
		"name": "Estudos do eco",
		"materials": {
			"echo_dust": 5
		},
		"gold": 230,
		"xp": 110
	},
	"ember": {
		"name": "Artefatos ígneos",
		"materials": {
			"ember_scale": 5
		},
		"gold": 1400,
		"xp": 500
	}
}

const ACHIEVEMENTS = {
	"explorer":{"name":"Andarilho da Bruma","type":"maps","count":10,"gold":250,"xp":150,"runes":2},
	"cartographer":{"name":"Cartógrafo do Vale","type":"maps","count":18,"gold":750,"xp":1100,"runes":6},
	"hunter":{"name":"Caçador do Vale","type":"kills","count":100,"gold":300,"xp":250,"runes":3},
	"slayer":{"name":"Lenda da caça","type":"kills","count":500,"gold":1200,"xp":1600,"runes":8},
	"adventurer":{"name":"Aventuras além do selo","type":"quests","count":3,"gold":300,"xp":400,"runes":3},
	"hero":{"name":"Herói de Brumavale","type":"quests","count":13,"gold":3000,"xp":6000,"runes":12},
	"adept":{"name":"Despertar do talento","type":"level","count":20,"gold":400,"xp":200,"runes":2},
	"master":{"name":"Mestre lendário","type":"level","count":50,"gold":1500,"xp":1500,"runes":8},
	"forgemaster":{"name":"Forja primorosa","type":"refine","count":5,"gold":450,"xp":450,"runes":4}
}
