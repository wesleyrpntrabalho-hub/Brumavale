extends RefCounted

## Conteúdo original de Mundo Vivo. Gerado por tools/build_living_world.py.

const RACES = {
	"human": {
		"name": "Humano",
		"symbol": "◇",
		"description": "Versátil, sem fraqueza elemental. +1 em todos os testes sociais.",
		"checks": {
			"presence": 1,
			"lore": 1,
			"survival": 1
		},
		"resists": {},
		"color": "#dbc39c"
	},
	"sylvan": {
		"name": "Silvano",
		"symbol": "♣",
		"description": "Povo dos bosques: passos 10% mais rápidos, +12% contra veneno, −8% contra fogo. +3 Sobrevivência.",
		"move": 0.9,
		"resists": {
			"poison": 0.12,
			"fire": -0.08
		},
		"checks": {
			"survival": 3
		},
		"color": "#9fd795"
	},
	"forgekin": {
		"name": "Pétreo",
		"symbol": "◆",
		"description": "Filhos da pedra: +2 defesa, +15% contra fogo; passos 8% mais demorados. +3 Saber.",
		"defense": 2,
		"move": 1.08,
		"resists": {
			"fire": 0.15
		},
		"checks": {
			"lore": 3
		},
		"color": "#dbad7b"
	},
	"veiled": {
		"name": "Velado",
		"symbol": "☾",
		"description": "Nascidos na penumbra: +4% crítico, +12% contra sombra, −10% contra luz. +3 Presença.",
		"crit": 0.04,
		"resists": {
			"shadow": 0.12,
			"light": -0.1
		},
		"checks": {
			"presence": 3
		},
		"color": "#d7a7e6"
	},
	"tideborn": {
		"name": "Mareano",
		"symbol": "≈",
		"description": "Herdeiros das marés: +12% contra gelo, −10% contra raio, +1 peixe coletado. +3 Sobrevivência.",
		"fish": 1,
		"resists": {
			"ice": 0.12,
			"lightning": -0.1
		},
		"checks": {
			"survival": 3
		},
		"color": "#88dada"
	},
	"astral": {
		"name": "Astral",
		"symbol": "✦",
		"description": "Viajantes celestes: +1 mana/s fora de combate, +10% contra raio, −1 defesa. +3 Saber.",
		"regen": 1,
		"defense": -1,
		"resists": {
			"lightning": 0.1
		},
		"checks": {
			"lore": 3
		},
		"color": "#ead795"
	},
	"orc":{"resists":{"earth":0.04},"move":1.0,"defense":1,"name":"Orc","symbol":"⚔","description":"Clãs do bosque: +1 defesa, +4% contra terra, +2 Presença, +1 Sobrevivência.","checks":{"presence":2,"survival":1},"color":"#8da66b","skin":"#789460"},
	"goblin":{"resists":{"poison":0.10,"fire":-0.06},"move":0.93,"name":"Goblin","symbol":"◇","description":"Povo das galerias: passos 7% mais rápidos, +10% contra veneno, −6% contra fogo. +2 Saber, +1 Sobrevivência.","checks":{"lore":2,"survival":1},"color":"#b4ad6c","skin":"#a1a35c"},
	"troll":{"resists":{"poison":0.12,"fire":-0.08},"move":1.06,"defense":1,"name":"Troll","symbol":"◆","description":"Povo dos brejos: +1 defesa, +12% contra veneno, −8% contra fogo; passos 6% mais lentos. +3 Sobrevivência.","checks":{"survival":3},"color":"#73a49a","skin":"#638f84"},
	"undead":{"resists":{"poison":0.15,"light":-0.12},"move":1.0,"name":"Morto-vivo","symbol":"☠","description":"Morto consciente: +15% contra veneno e −12% contra luz. +2 Saber, +1 Presença.","checks":{"lore":2,"presence":1},"color":"#b8a4c9","skin":"#c5c5b9"},
	"dragonkin":{"resists":{"fire":0.13,"ice":-0.08},"move":1.0,"name":"Dracônico","symbol":"▲","description":"Descendente humanoide: +13% contra fogo, −8% contra gelo. +2 Presença, +1 Saber.","checks":{"presence":2,"lore":1},"color":"#a6c7db","skin":"#788eaf"},
	"demon":{"resists":{"shadow":0.12,"light":-0.10},"move":1.0,"name":"Demônio","symbol":"♦","description":"Demônio livre: +12% contra sombra, −10% contra luz. +2 Presença, +1 Saber.","checks":{"presence":2,"lore":1},"color":"#bf897e","skin":"#b66e70"}
}

const QUESTS = {
	"story_village": {
		"map": "village",
		"npc": "story_village",
		"title": "O remédio da névoa",
		"intro": "Uma família ficou doente após colher ervas perto da mina. Iria quer cuidar deles sem espalhar pânico.",
		"level": 1,
		"race": "sylvan",
		"check": "survival",
		"dc": 11,
		"region": "village",
		"aid": {
			"title": "Levar ervas para o remédio",
			"task": {
				"kind": "deliver",
				"item": "herb",
				"count": 3
			},
			"ending": "As famílias receberam o remédio; Iria abre as portas de casa a você.",
			"gold": 31,
			"xp": 66,
			"rep": 5,
			"reward": "health"
		},
		"action": {
			"title": "Eliminar os ratos da mina",
			"task": {
				"kind": "hunt",
				"map": "cave",
				"species": "rat",
				"count": 4
			},
			"ending": "O caminho para buscar ervas ficou mais seguro, mas os doentes ainda precisam de cuidados.",
			"gold": 48,
			"xp": 82,
			"rep": 3,
			"reward": "rune_fire"
		}
	},
	"story_cave": {
		"map": "cave",
		"npc": "story_cave",
		"title": "O veio perdido",
		"intro": "Um grupo de mineiros abandonou a galeria quando as sentinelas despertaram. Doran precisa decidir se vale a pena voltar.",
		"level": 1,
		"race": "forgekin",
		"check": "lore",
		"dc": 11,
		"region": "village",
		"aid": {
			"title": "Examinar amostras do minério",
			"task": {
				"kind": "deliver",
				"item": "copper",
				"count": 4
			},
			"ending": "O veio foi identificado sem despertar outras criaturas.",
			"gold": 31,
			"xp": 66,
			"rep": 5,
			"reward": "health"
		},
		"action": {
			"title": "Derrubar as sentinelas",
			"task": {
				"kind": "hunt",
				"map": "cave",
				"species": "sentinel",
				"count": 3
			},
			"ending": "Os mineiros retomaram a galeria à força.",
			"gold": 48,
			"xp": 82,
			"rep": 3,
			"reward": "rune_fire"
		}
	},
	"story_forest": {
		"map": "forest",
		"npc": "story_forest",
		"title": "O ninho e a lâmina",
		"intro": "Caçadores suspeitam que os lobos estão protegendo uma cria. Nim pede uma solução que não destrua o bosque.",
		"level": 3,
		"race": "sylvan",
		"check": "survival",
		"dc": 11,
		"region": "village",
		"aid": {
			"title": "Mapear a trilha e afastar as famílias",
			"task": {
				"kind": "survey",
				"marker": "frontier-forest-marker-1",
				"map": "forest"
			},
			"ending": "As famílias mudaram a rota; o ninho permaneceu intacto.",
			"gold": 31,
			"xp": 66,
			"rep": 5,
			"reward": "health"
		},
		"action": {
			"title": "Caçar os lobos agressivos",
			"task": {
				"kind": "hunt",
				"map": "forest",
				"species": "wolf",
				"count": 5
			},
			"ending": "A trilha ficou segura, mas Nim lamenta que o bando tenha sido desfeito.",
			"gold": 48,
			"xp": 82,
			"rep": 3,
			"reward": "rune_fire"
		}
	},
	"story_ruins": {
		"map": "ruins",
		"npc": "story_ruins",
		"title": "O juramento apagado",
		"intro": "Um texto antigo pode revelar por que Valdren caiu. Há partidários que preferem destruir as guardas rúnicas.",
		"level": 7,
		"race": "astral",
		"check": "lore",
		"dc": 12,
		"region": "village",
		"aid": {
			"title": "Registrar o claustro e salvar a história",
			"task": {
				"kind": "survey",
				"marker": "frontier-ruins-marker-1",
				"map": "ruins"
			},
			"ending": "A copista recuperou uma parte do juramento dos reis.",
			"gold": 44,
			"xp": 102,
			"rep": 5,
			"reward": "health"
		},
		"action": {
			"title": "Romper os vigias rúnicos",
			"task": {
				"kind": "hunt",
				"map": "ruins",
				"species": "runeguard",
				"count": 4
			},
			"ending": "A passagem foi desobstruída; parte da memória de pedra foi perdida.",
			"gold": 66,
			"xp": 124,
			"rep": 3,
			"reward": "rune_fire"
		}
	},
	"story_crypt": {
		"map": "crypt",
		"npc": "story_crypt",
		"title": "As urnas sem nome",
		"intro": "Oren promete proteger os restos mortais. As sombras rondam a cripta e ameaçam os peregrinos.",
		"level": 12,
		"race": "veiled",
		"check": "presence",
		"dc": 13,
		"region": "harbor",
		"aid": {
			"title": "Oferecer luz para o rito",
			"task": {
				"kind": "deliver",
				"item": "rune_light",
				"count": 2
			},
			"ending": "O rito devolveu nome aos esquecidos.",
			"gold": 57,
			"xp": 138,
			"rep": 5,
			"reward": "greater_health"
		},
		"action": {
			"title": "Combater as sombras",
			"task": {
				"kind": "hunt",
				"map": "crypt",
				"species": "shade",
				"count": 5
			},
			"ending": "A cripta se tornou mais quieta graças à sua caçada.",
			"gold": 84,
			"xp": 166,
			"rep": 3,
			"reward": "rune_ward"
		}
	},
	"story_marsh": {
		"map": "marsh",
		"npc": "story_marsh",
		"title": "A água amarga",
		"intro": "O pântano está contaminado. Mira procura ingredientes para um filtro; aldeões querem eliminar as criaturas.",
		"level": 9,
		"race": "tideborn",
		"check": "survival",
		"dc": 12,
		"region": "village",
		"aid": {
			"title": "Preparar o filtro de ervas",
			"task": {
				"kind": "deliver",
				"item": "herb",
				"count": 5
			},
			"ending": "Os viajantes agora têm água tratada.",
			"gold": 44,
			"xp": 102,
			"rep": 5,
			"reward": "health"
		},
		"action": {
			"title": "Expulsar as criaturas do brejo",
			"task": {
				"kind": "hunt",
				"map": "marsh",
				"species": "bog",
				"count": 5
			},
			"ending": "A travessia ficou menos perigosa, mas o filtro ainda será construído.",
			"gold": 66,
			"xp": 124,
			"rep": 3,
			"reward": "rune_fire"
		}
	},
	"story_harbor": {
		"map": "harbor",
		"npc": "story_harbor",
		"title": "O mapa dos náufragos",
		"intro": "Tessa ouviu relatos de pescadores desaparecidos e quer encontrar um caminho pela costa.",
		"level": 9,
		"race": "tideborn",
		"check": "presence",
		"dc": 12,
		"region": "harbor",
		"aid": {
			"title": "Ajudar os pescadores com provisões",
			"task": {
				"kind": "deliver",
				"item": "fish",
				"count": 5
			},
			"ending": "Os pescadores compartilham pistas e rotas seguras.",
			"gold": 44,
			"xp": 102,
			"rep": 5,
			"reward": "health"
		},
		"action": {
			"title": "Limpar a rota do pântano",
			"task": {
				"kind": "hunt",
				"map": "marsh",
				"species": "spider",
				"count": 5
			},
			"ending": "A rota comercial voltou a funcionar.",
			"gold": 66,
			"xp": 124,
			"rep": 3,
			"reward": "rune_fire"
		}
	},
	"story_mountains": {
		"map": "mountains",
		"npc": "story_mountains",
		"title": "Quando a neve cai",
		"intro": "A neve bloqueou a passagem dos viajantes. Bram pede suprimentos ou ajuda na patrulha.",
		"level": 14,
		"race": "forgekin",
		"check": "survival",
		"dc": 12,
		"region": "village",
		"aid": {
			"title": "Entregar lenha aos abrigos",
			"task": {
				"kind": "deliver",
				"item": "wood",
				"count": 6
			},
			"ending": "Os viajantes encontraram abrigo e calor.",
			"gold": 44,
			"xp": 102,
			"rep": 5,
			"reward": "health"
		},
		"action": {
			"title": "Patrulhar a neve",
			"task": {
				"kind": "hunt",
				"map": "mountains",
				"species": "frost_wolf",
				"count": 5
			},
			"ending": "Os lobos foram afastados da passagem.",
			"gold": 66,
			"xp": 124,
			"rep": 3,
			"reward": "rune_fire"
		}
	},
	"story_desert": {
		"map": "desert",
		"npc": "story_desert",
		"title": "A última caravana",
		"intro": "Uma caravana abandonou sua carga. Sahra busca água e ferramentas para reorganizar a travessia.",
		"level": 19,
		"race": "human",
		"check": "presence",
		"dc": 13,
		"region": "harbor",
		"aid": {
			"title": "Fornecer minério para reparar a caravana",
			"task": {
				"kind": "deliver",
				"item": "iron_ore",
				"count": 4
			},
			"ending": "A caravana retomou a jornada com apoio dos viajantes.",
			"gold": 57,
			"xp": 138,
			"rep": 5,
			"reward": "greater_health"
		},
		"action": {
			"title": "Enfrentar os saqueadores",
			"task": {
				"kind": "hunt",
				"map": "desert",
				"species": "raider",
				"count": 6
			},
			"ending": "Os saqueadores perderam o controle da estrada.",
			"gold": 84,
			"xp": 166,
			"rep": 3,
			"reward": "rune_ward"
		}
	},
	"story_underrealm": {
		"map": "underrealm",
		"npc": "story_underrealm",
		"title": "O fogo da forja",
		"intro": "Ferramentas antigas foram esquecidas no Reino Subterrâneo. A forja precisa de material para voltar a funcionar.",
		"level": 27,
		"race": "forgekin",
		"check": "lore",
		"dc": 14,
		"region": "harbor",
		"aid": {
			"title": "Restaurar a forja com prata",
			"task": {
				"kind": "deliver",
				"item": "silver_ore",
				"count": 3
			},
			"ending": "A forja voltou a produzir peças de proteção.",
			"gold": 70,
			"xp": 174,
			"rep": 5,
			"reward": "greater_health"
		},
		"action": {
			"title": "Enfrentar os cavaleiros profundos",
			"task": {
				"kind": "hunt",
				"map": "underrealm",
				"species": "deep_knight",
				"count": 5
			},
			"ending": "Os cavaleiros foram afastados das ferramentas antigas.",
			"gold": 102,
			"xp": 208,
			"rep": 3,
			"reward": "rune_ward"
		}
	},
	"story_isles": {
		"map": "isles",
		"npc": "story_isles",
		"title": "Um sinal na costa",
		"intro": "O farol apagou e os pescadores se perderam. Yara quer reconstruir a luz ou limpar a costa dos piratas.",
		"level": 37,
		"race": "tideborn",
		"check": "survival",
		"dc": 15,
		"region": "harbor",
		"aid": {
			"title": "Reabastecer os faróis",
			"task": {
				"kind": "deliver",
				"item": "torch",
				"count": 5
			},
			"ending": "Os faróis voltaram a orientar embarcações.",
			"gold": 83,
			"xp": 210,
			"rep": 5,
			"reward": "greater_health"
		},
		"action": {
			"title": "Caçar os corsários",
			"task": {
				"kind": "hunt",
				"map": "isles",
				"species": "pirate",
				"count": 6
			},
			"ending": "Os corsários perderam suas rotas de ataque.",
			"gold": 120,
			"xp": 250,
			"rep": 3,
			"reward": "rune_ward"
		}
	},
	"story_capital": {
		"map": "capital",
		"npc": "story_capital",
		"title": "O pacto dos artesãos",
		"intro": "As guildas disputam os materiais das oficinas. Lys busca um acordo antes que a disputa afete a cidade.",
		"level": 19,
		"race": "human",
		"check": "presence",
		"dc": 13,
		"region": "capital",
		"aid": {
			"title": "Negociar suprimentos para a guilda",
			"task": {
				"kind": "deliver",
				"item": "oak",
				"count": 4
			},
			"ending": "As guildas assinaram um acordo de ajuda mútua.",
			"gold": 57,
			"xp": 138,
			"rep": 5,
			"reward": "greater_health"
		},
		"action": {
			"title": "Abrir uma nova rota de minério",
			"task": {
				"kind": "hunt",
				"map": "underrealm",
				"species": "crystal_crawler",
				"count": 6
			},
			"ending": "A nova rota de mineração reduziu a escassez.",
			"gold": 84,
			"xp": 166,
			"rep": 3,
			"reward": "rune_ward"
		}
	},
	"story_frosthold": {
		"map": "frosthold",
		"npc": "story_frosthold",
		"title": "A voz sob o gelo",
		"intro": "Runas geladas começam a falar em sonhos. Aven precisa de energia para estudá-las ou proteção contra os guardas.",
		"level": 23,
		"race": "astral",
		"check": "lore",
		"dc": 14,
		"region": "harbor",
		"aid": {
			"title": "Estudar as runas com brasas",
			"task": {
				"kind": "deliver",
				"item": "rune_fire",
				"count": 3
			},
			"ending": "O intérprete preservou os registros das vozes.",
			"gold": 70,
			"xp": 174,
			"rep": 5,
			"reward": "greater_health"
		},
		"action": {
			"title": "Quebrar os golens de gelo",
			"task": {
				"kind": "hunt",
				"map": "frosthold",
				"species": "ice_golem",
				"count": 5
			},
			"ending": "Os corredores se tornaram mais seguros.",
			"gold": 102,
			"xp": 208,
			"rep": 3,
			"reward": "rune_ward"
		}
	},
	"story_sanctuary": {
		"map": "sanctuary",
		"npc": "story_sanctuary",
		"title": "A canção interrompida",
		"intro": "Os ecos tornaram a música do santuário perigosa. Oria procura compreender a ressonância.",
		"level": 7,
		"race": "astral",
		"check": "lore",
		"dc": 12,
		"region": "village",
		"aid": {
			"title": "Mapear o pórtico e a ressonância",
			"task": {
				"kind": "survey",
				"marker": "frontier-sanctuary-marker-1",
				"map": "sanctuary"
			},
			"ending": "A canção voltou a ser compreendida.",
			"gold": 44,
			"xp": 102,
			"rep": 5,
			"reward": "health"
		},
		"action": {
			"title": "Silenciar os ecos hostis",
			"task": {
				"kind": "hunt",
				"map": "sanctuary",
				"species": "echo_sprite",
				"count": 6
			},
			"ending": "A música ficou silenciosa e o salão voltou a ser acessível.",
			"gold": 66,
			"xp": 124,
			"rep": 3,
			"reward": "rune_fire"
		}
	},
	"story_eclipse": {
		"map": "eclipse",
		"npc": "story_eclipse",
		"title": "O preço da sombra",
		"intro": "Vesper quer reunir fragmentos de luz para proteger os exilados. Alguns pedem vingança contra os magos.",
		"level": 47,
		"race": "veiled",
		"check": "presence",
		"dc": 17,
		"region": "capital",
		"aid": {
			"title": "Levar runas para um novo abrigo",
			"task": {
				"kind": "deliver",
				"item": "rune_light",
				"count": 4
			},
			"ending": "Os exilados encontraram refúgio sem iniciar outra guerra.",
			"gold": 109,
			"xp": 282,
			"rep": 5,
			"reward": "greater_health"
		},
		"action": {
			"title": "Enfrentar os magos do Eclipse",
			"task": {
				"kind": "hunt",
				"map": "eclipse",
				"species": "eclipse_mage",
				"count": 6
			},
			"ending": "A queda dos magos permitiu aos exilados respirar.",
			"gold": 156,
			"xp": 334,
			"rep": 3,
			"reward": "rune_ward"
		}
	},
	"story_citadel": {
		"map": "citadel",
		"npc": "story_citadel",
		"title": "O último estandarte",
		"intro": "Rhoan quer registrar os nomes dos sobreviventes da cidadela antes que desapareçam.",
		"level": 54,
		"race": "human",
		"check": "lore",
		"dc": 17,
		"region": "capital",
		"aid": {
			"title": "Registrar o bastião e sua história",
			"task": {
				"kind": "survey",
				"marker": "frontier-citadel-marker-1",
				"map": "citadel"
			},
			"ending": "Os nomes serão lembrados no registro do Vale.",
			"gold": 109,
			"xp": 282,
			"rep": 5,
			"reward": "greater_health"
		},
		"action": {
			"title": "Enfrentar os guardas do abismo",
			"task": {
				"kind": "hunt",
				"map": "citadel",
				"species": "abyss_guard",
				"count": 6
			},
			"ending": "O acesso ao bastião foi reconquistado.",
			"gold": 156,
			"xp": 334,
			"rep": 3,
			"reward": "rune_ward"
		}
	},
	"story_volcano": {
		"map": "volcano",
		"npc": "story_volcano",
		"title": "O coração da cinza",
		"intro": "Kaia encontrou lembranças de uma antiga forja nas cinzas. Ela pede proteção contra a fúria das criaturas.",
		"level": 59,
		"race": "forgekin",
		"check": "survival",
		"dc": 17,
		"region": "capital",
		"aid": {
			"title": "Restaurar o símbolo da forja",
			"task": {
				"kind": "deliver",
				"item": "star_ore",
				"count": 4
			},
			"ending": "O símbolo da forja foi restaurado e os peregrinos voltaram.",
			"gold": 122,
			"xp": 318,
			"rep": 5,
			"reward": "greater_health"
		},
		"action": {
			"title": "Derrotar os golens de brasa",
			"task": {
				"kind": "hunt",
				"map": "volcano",
				"species": "ember_golem",
				"count": 6
			},
			"ending": "As encostas ficaram mais seguras para peregrinos.",
			"gold": 174,
			"xp": 376,
			"rep": 3,
			"reward": "rune_ward"
		}
	}
}

const NPCS = {
	"village": [
		{
			"id": "story_village",
			"name": "Iria, a Coletora",
			"kind": "story",
			"race": "sylvan",
			"x": 18,
			"y": 18
		}
	],
	"cave": [
		{
			"id": "story_cave",
			"name": "Doran, o Mineiro",
			"kind": "story",
			"race": "forgekin",
			"x": 8,
			"y": 14
		}
	],
	"forest": [
		{
			"id": "story_forest",
			"name": "Nim, a Batedora",
			"kind": "story",
			"race": "sylvan",
			"x": 6,
			"y": 15
		}
	],
	"ruins": [
		{
			"id": "story_ruins",
			"name": "Selka, a Copista",
			"kind": "story",
			"race": "astral",
			"x": 6,
			"y": 16
		}
	],
	"crypt": [
		{
			"id": "story_crypt",
			"name": "Oren, o Vigia",
			"kind": "story",
			"race": "veiled",
			"x": 6,
			"y": 16
		}
	],
	"marsh": [
		{
			"id": "story_marsh",
			"name": "Mira, a Curandeira",
			"kind": "story",
			"race": "tideborn",
			"x": 7,
			"y": 28
		}
	],
	"harbor": [
		{
			"id": "story_harbor",
			"name": "Tessa, a Cartógrafa",
			"kind": "story",
			"race": "tideborn",
			"x": 7,
			"y": 28
		}
	],
	"mountains": [
		{
			"id": "story_mountains",
			"name": "Bram, o Vigia",
			"kind": "story",
			"race": "forgekin",
			"x": 7,
			"y": 30
		}
	],
	"desert": [
		{
			"id": "story_desert",
			"name": "Sahra, a Errante",
			"kind": "story",
			"race": "human",
			"x": 7,
			"y": 32
		}
	],
	"underrealm": [
		{
			"id": "story_underrealm",
			"name": "Neral, o Fundidor",
			"kind": "story",
			"race": "forgekin",
			"x": 7,
			"y": 31
		}
	],
	"isles": [
		{
			"id": "story_isles",
			"name": "Yara, a Faroleira",
			"kind": "story",
			"race": "tideborn",
			"x": 7,
			"y": 31
		}
	],
	"capital": [
		{
			"id": "story_capital",
			"name": "Lys, a Mediadora",
			"kind": "story",
			"race": "human",
			"x": 7,
			"y": 30
		}
	],
	"frosthold": [
		{
			"id": "story_frosthold",
			"name": "Aven, o Intérprete",
			"kind": "story",
			"race": "astral",
			"x": 7,
			"y": 25
		}
	],
	"sanctuary": [
		{
			"id": "story_sanctuary",
			"name": "Oria, a Cantora",
			"kind": "story",
			"race": "astral",
			"x": 7,
			"y": 19
		}
	],
	"eclipse": [
		{
			"id": "story_eclipse",
			"name": "Vesper, o Exilado",
			"kind": "story",
			"race": "veiled",
			"x": 7,
			"y": 33
		}
	],
	"citadel": [
		{
			"id": "story_citadel",
			"name": "Rhoan, o Cronista",
			"kind": "story",
			"race": "human",
			"x": 7,
			"y": 33
		}
	],
	"volcano": [
		{
			"id": "story_volcano",
			"name": "Kaia, a Peregrina",
			"kind": "story",
			"race": "forgekin",
			"x": 7,
			"y": 28
		}
	]
}

const SHOPS = {
	"merchant": {
		"region": "village",
		"title": "Armazém do Vale",
		"specialty": [
			"torch",
			"rope",
			"shovel",
			"health",
			"mana"
		],
		"factor": 1.0,
		"stock": [
			"living_ring"
		]
	},
	"harbor_merchant": {
		"region": "harbor",
		"title": "Casa das Marés",
		"specialty": [
			"greater_health",
			"greater_mana",
			"antidote",
			"rune_ice",
			"rune_lightning"
		],
		"factor": 0.9,
		"stock": [
			"living_boots",
			"tide_tonic"
		]
	},
	"capital_merchant": {
		"region": "capital",
		"title": "Empório da Aurora",
		"specialty": [
			"rune_fire",
			"rune_ice",
			"rune_lightning",
			"rune_poison",
			"rune_light",
			"rune_shadow",
			"rune_ward"
		],
		"factor": 0.88,
		"stock": [
			"living_helm",
			"aurora_tonic"
		]
	}
}

const AFFIXES = {
	"keen": {
		"name": "Afiado",
		"stat": "crit",
		"values": [
			0.015,
			0.025,
			0.04
		],
		"slots": [
			"weapon",
			"ring",
			"accessory"
		]
	},
	"vampiric": {
		"name": "Vital",
		"stat": "leech",
		"values": [
			0.02,
			0.035,
			0.05
		],
		"slots": [
			"weapon",
			"ring",
			"accessory"
		]
	},
	"strong": {
		"name": "Potente",
		"stat": "attack",
		"values": [
			2,
			4,
			6
		],
		"slots": [
			"weapon",
			"ring",
			"accessory"
		]
	},
	"sturdy": {
		"name": "Robusto",
		"stat": "defense",
		"values": [
			1,
			2,
			4
		],
		"slots": [
			"armor",
			"head",
			"legs",
			"boots",
			"shield",
			"accessory",
			"ring"
		]
	},
	"fireward": {
		"name": "da Brasa",
		"stat": "fire",
		"values": [
			0.04,
			0.07,
			0.1
		],
		"slots": [
			"armor",
			"head",
			"legs",
			"boots",
			"shield",
			"ring",
			"accessory"
		]
	},
	"iceward": {
		"name": "da Geada",
		"stat": "ice",
		"values": [
			0.04,
			0.07,
			0.1
		],
		"slots": [
			"armor",
			"head",
			"legs",
			"boots",
			"shield",
			"ring",
			"accessory"
		]
	},
	"shadowward": {
		"name": "da Penumbra",
		"stat": "shadow",
		"values": [
			0.04,
			0.07,
			0.1
		],
		"slots": [
			"armor",
			"head",
			"legs",
			"boots",
			"shield",
			"ring",
			"accessory"
		]
	},
	"stormward": {
		"name": "do Trovão",
		"stat": "lightning",
		"values": [
			0.04,
			0.07,
			0.1
		],
		"slots": [
			"armor",
			"head",
			"legs",
			"boots",
			"shield",
			"ring",
			"accessory"
		]
	},
	"venomward": {
		"name": "do Antídoto",
		"stat": "poison",
		"values": [
			0.04,
			0.07,
			0.1
		],
		"slots": [
			"armor",
			"head",
			"legs",
			"boots",
			"shield",
			"ring",
			"accessory"
		]
	},
	"lightward": {
		"name": "do Alvorecer",
		"stat": "light",
		"values": [
			0.04,
			0.07,
			0.1
		],
		"slots": [
			"armor",
			"head",
			"legs",
			"boots",
			"shield",
			"ring",
			"accessory"
		]
	}
}

const RARE = {
	"frontier-cave-mob-5-1": {
		"map": "cave",
		"name": "Errante Mina do Breu",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-forest-mob-5-1": {
		"map": "forest",
		"name": "Errante Bosque da Névoa",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-ruins-mob-5-1": {
		"map": "ruins",
		"name": "Errante Ruínas de Valdren",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-crypt-mob-5-1": {
		"map": "crypt",
		"name": "Errante Cripta do Eclipse",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-marsh-mob-5-1": {
		"map": "marsh",
		"name": "Errante Pântano dos Esquecidos",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-desert-mob-5-1": {
		"map": "desert",
		"name": "Errante Deserto das Cinzas",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-underrealm-mob-5-1": {
		"map": "underrealm",
		"name": "Errante Reino Subterrâneo",
		"loot": "rare_wanderer_amulet",
		"chance": 0.1
	},
	"frontier-isles-mob-5-1": {
		"map": "isles",
		"name": "Errante Ilhas Perdidas",
		"loot": "rare_wanderer_amulet",
		"chance": 0.1
	},
	"frontier-mountains-mob-5-1": {
		"map": "mountains",
		"name": "Errante Montanhas de Valdren",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-eclipse-mob-5-1": {
		"map": "eclipse",
		"name": "Errante Terras do Eclipse",
		"loot": "rare_wanderer_blade",
		"chance": 0.1
	},
	"frontier-citadel-mob-5-1": {
		"map": "citadel",
		"name": "Errante Cidadela da Bruma",
		"loot": "rare_wanderer_blade",
		"chance": 0.1
	},
	"frontier-frosthold-mob-5-1": {
		"map": "frosthold",
		"name": "Errante Cripta do Inverno",
		"loot": "rare_wanderer_amulet",
		"chance": 0.1
	},
	"frontier-sanctuary-mob-5-1": {
		"map": "sanctuary",
		"name": "Errante Santuário dos Ecos",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-volcano-mob-5-1": {
		"map": "volcano",
		"name": "Errante Caldeira de Ignivar",
		"loot": "rare_wanderer_blade",
		"chance": 0.1
	},
	"frontier-amber_galleries-mob-5-1": {
		"map": "amber_galleries",
		"name": "Errante Galerias de Âmbar",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-root_lake-mob-5-1": {
		"map": "root_lake",
		"name": "Errante Lago das Raízes",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-root_vault-mob-5-1": {
		"map": "root_vault",
		"name": "Errante Câmara das Raízes",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-valdren_library-mob-5-1": {
		"map": "valdren_library",
		"name": "Errante Arquivo de Valdren",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-valdren_observatory-mob-5-1": {
		"map": "valdren_observatory",
		"name": "Errante Observatório de Valdren",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-tide_tunnel-mob-5-1": {
		"map": "tide_tunnel",
		"name": "Errante Túnel das Marés",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-aurora_cistern-mob-5-1": {
		"map": "aurora_cistern",
		"name": "Errante Cisterna de Aurora",
		"loot": "rare_wanderer_ring",
		"chance": 0.1
	},
	"frontier-eclipse_ossuary-mob-5-1": {
		"map": "eclipse_ossuary",
		"name": "Errante Ossuário do Eclipse",
		"loot": "rare_wanderer_amulet",
		"chance": 0.1
	},
	"frontier-eclipse_vault-mob-5-1": {
		"map": "eclipse_vault",
		"name": "Errante Sepulcro do Eclipse",
		"loot": "rare_wanderer_amulet",
		"chance": 0.1
	},
	"frontier-frozen_depths-mob-5-1": {
		"map": "frozen_depths",
		"name": "Errante Profundezas Gélidas",
		"loot": "rare_wanderer_amulet",
		"chance": 0.1
	},
	"frontier-citadel_reliquary-mob-5-1": {
		"map": "citadel_reliquary",
		"name": "Errante Relicário do Véu",
		"loot": "rare_wanderer_blade",
		"chance": 0.1
	}
}

const SECRETS = {
	"village": {
		"question": "Cresço quando me alimentam com lenha e desapareço com água. Quem sou?",
		"answers": [
			"Vento",
			"Fogo",
			"Pedra"
		],
		"correct": 1,
		"id": "buried-village",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 19,
		"y": 26,
		"secret": true,
		"gold": 21,
		"xp": 23,
		"items": {
			"rune_fragment": 1,
			"health": 1
		}
	},
	"cave": {
		"question": "Viajo sem pés, levo o barco e beijo a margem. Quem sou?",
		"answers": [
			"Água",
			"Cinza",
			"Areia"
		],
		"correct": 0,
		"id": "buried-cave",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 14,
		"y": 27,
		"secret": true,
		"gold": 21,
		"xp": 23,
		"items": {
			"rune_fragment": 1,
			"health": 1
		}
	},
	"forest": {
		"question": "Guardo a voz depois que a boca se cala. Quem sou?",
		"answers": [
			"Raiz",
			"Tocha",
			"Eco"
		],
		"correct": 2,
		"id": "buried-forest",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 16,
		"y": 26,
		"secret": true,
		"gold": 21,
		"xp": 23,
		"items": {
			"rune_fragment": 1,
			"health": 1
		}
	},
	"ruins": {
		"question": "Cubro o chão de branco, derreto ao calor e nasço do frio. Quem sou?",
		"answers": [
			"Neve",
			"Sal",
			"Brasa"
		],
		"correct": 0,
		"id": "buried-ruins",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 14,
		"y": 31,
		"secret": true,
		"gold": 30,
		"xp": 30,
		"items": {
			"rune_fragment": 2,
			"health": 1
		}
	},
	"crypt": {
		"question": "Nasço quando uma luz encontra um obstáculo, mas não posso ser tocada. Quem sou?",
		"answers": [
			"Névoa",
			"Sombra",
			"Ferro"
		],
		"correct": 1,
		"id": "buried-crypt",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 20,
		"y": 29,
		"secret": true,
		"gold": 39,
		"xp": 37,
		"items": {
			"rune_fragment": 3,
			"greater_health": 1
		}
	},
	"marsh": {
		"question": "Quando me enterram, posso crescer; quando me queimam, não volto. Quem sou?",
		"answers": [
			"Cristal",
			"Corda",
			"Semente"
		],
		"correct": 2,
		"id": "buried-marsh",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 34,
		"y": 59,
		"secret": true,
		"gold": 30,
		"xp": 30,
		"items": {
			"rune_fragment": 2,
			"health": 1
		}
	},
	"harbor": {
		"question": "Não tenho voz, mas levo notícias de um porto a outro, seladas com cera. Quem sou?",
		"answers": [
			"Carta",
			"Âncora",
			"Sino"
		],
		"correct": 0,
		"id": "buried-harbor",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 34,
		"y": 62,
		"secret": true,
		"gold": 30,
		"xp": 30,
		"items": {
			"rune_fragment": 2,
			"health": 1
		}
	},
	"desert": {
		"question": "Sou uma muralha de grãos que o vento constrói e desfaz. Quem sou?",
		"answers": [
			"Rocha",
			"Duna",
			"Rio"
		],
		"correct": 1,
		"id": "buried-desert",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 41,
		"y": 71,
		"secret": true,
		"gold": 39,
		"xp": 37,
		"items": {
			"rune_fragment": 3,
			"greater_health": 1
		}
	},
	"underrealm": {
		"question": "Vivo preso ao teto de uma caverna, cresço gota a gota e aponto para baixo. Quem sou?",
		"answers": [
			"Raiz",
			"Estrela",
			"Estalactite"
		],
		"correct": 2,
		"id": "buried-underrealm",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 36,
		"y": 69,
		"secret": true,
		"gold": 48,
		"xp": 44,
		"items": {
			"rune_fragment": 4,
			"greater_health": 1
		}
	},
	"isles": {
		"question": "Não tenho pernas, mas guio o marinheiro: minha agulha busca o norte. Quem sou?",
		"answers": [
			"Bússola",
			"Lanterna",
			"Remo"
		],
		"correct": 0,
		"id": "buried-isles",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 38,
		"y": 67,
		"secret": true,
		"gold": 57,
		"xp": 51,
		"items": {
			"rune_fragment": 5,
			"greater_health": 1
		}
	},
	"mountains": {
		"question": "Quanto mais alto subo, mais frio sinto, mas nunca dou um passo. Quem sou?",
		"answers": [
			"Fornalha",
			"Montanha",
			"Semente"
		],
		"correct": 1,
		"id": "buried-mountains",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 36,
		"y": 74,
		"secret": true,
		"gold": 30,
		"xp": 30,
		"items": {
			"rune_fragment": 2,
			"health": 1
		}
	},
	"capital": {
		"question": "Tenho dentes, mas não mordo; giro para abrir uma fechadura. Quem sou?",
		"answers": [
			"Pente",
			"Serra",
			"Chave"
		],
		"correct": 2,
		"id": "buried-capital",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 41,
		"y": 67,
		"secret": true,
		"gold": 39,
		"xp": 37,
		"items": {
			"rune_fragment": 3,
			"greater_health": 1
		}
	},
	"eclipse": {
		"question": "Surjo entre a luz do sol e a sombra da terra, e escureço o rosto da lua. Quem sou?",
		"answers": [
			"Eclipse",
			"Cometa",
			"Aurora"
		],
		"correct": 0,
		"id": "buried-eclipse",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 42,
		"y": 78,
		"secret": true,
		"gold": 75,
		"xp": 65,
		"items": {
			"rune_fragment": 7,
			"greater_health": 1
		}
	},
	"citadel": {
		"question": "Defendo a entrada sem espada; uma ponte me vence quando é baixada. Quem sou?",
		"answers": [
			"Muralha",
			"Fosso",
			"Porta"
		],
		"correct": 1,
		"id": "buried-citadel",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 34,
		"y": 75,
		"secret": true,
		"gold": 75,
		"xp": 65,
		"items": {
			"rune_fragment": 7,
			"greater_health": 1
		}
	},
	"frosthold": {
		"question": "Sou água que o frio tornou sólida; o calor me devolve ao rio. Quem sou?",
		"answers": [
			"Vapor",
			"Pedra",
			"Gelo"
		],
		"correct": 2,
		"id": "buried-frosthold",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 27,
		"y": 58,
		"secret": true,
		"gold": 48,
		"xp": 44,
		"items": {
			"rune_fragment": 4,
			"greater_health": 1
		}
	},
	"sanctuary": {
		"question": "Quanto mais cera perco, mais luz ofereço ao viajante. Quem sou?",
		"answers": [
			"Vela",
			"Espelho",
			"Chave"
		],
		"correct": 0,
		"id": "buried-sanctuary",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 16,
		"y": 40,
		"secret": true,
		"gold": 30,
		"xp": 30,
		"items": {
			"rune_fragment": 2,
			"health": 1
		}
	},
	"volcano": {
		"question": "Sou pedra derretida que corre e, ao esfriar, faço chão novo. Quem sou?",
		"answers": [
			"Areia",
			"Lava",
			"Neve"
		],
		"correct": 1,
		"id": "buried-volcano",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 38,
		"y": 65,
		"secret": true,
		"gold": 84,
		"xp": 72,
		"items": {
			"rune_fragment": 8,
			"greater_health": 1
		}
	},
	"home": {
		"question": "Abro meus braços à chuva e ao sol; abaixo de mim a família se abriga. Quem sou?",
		"answers": [
			"Ponte",
			"Farol",
			"Telhado"
		],
		"correct": 2,
		"id": "buried-home",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 20,
		"y": 36,
		"secret": true,
		"gold": 21,
		"xp": 23,
		"items": {
			"rune_fragment": 1,
			"health": 1
		}
	},
	"amber_galleries": {
		"question": "Prendi uma folha há muito tempo e guardo sua lembrança em resina dourada. Quem sou?",
		"answers": [
			"Âmbar",
			"Ferro",
			"Carvão"
		],
		"correct": 0,
		"id": "buried-amber_galleries",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 15,
		"y": 29,
		"secret": true,
		"gold": 21,
		"xp": 23,
		"items": {
			"rune_fragment": 1,
			"health": 1
		}
	},
	"root_lake": {
		"question": "Bebo do lago sem boca e sustento a árvore sem mãos. Quem sou?",
		"answers": [
			"Nuvem",
			"Raiz",
			"Lua"
		],
		"correct": 1,
		"id": "buried-root_lake",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 20,
		"y": 35,
		"secret": true,
		"gold": 30,
		"xp": 30,
		"items": {
			"rune_fragment": 2,
			"health": 1
		}
	},
	"root_vault": {
		"question": "Tenho argolas, firmeza e muitos elos; seguro o portão sem ser pedra. Quem sou?",
		"answers": [
			"Fivela",
			"Corda",
			"Corrente"
		],
		"correct": 2,
		"id": "buried-root_vault",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 18,
		"y": 30,
		"secret": true,
		"gold": 30,
		"xp": 30,
		"items": {
			"rune_fragment": 2,
			"health": 1
		}
	},
	"valdren_library": {
		"question": "Tenho folhas e lombada, mas não cresço no bosque. Quem sou?",
		"answers": [
			"Livro",
			"Planta",
			"Escudo"
		],
		"correct": 0,
		"id": "buried-valdren_library",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 16,
		"y": 33,
		"secret": true,
		"gold": 30,
		"xp": 30,
		"items": {
			"rune_fragment": 2,
			"health": 1
		}
	},
	"valdren_observatory": {
		"question": "Aproximo os astros com vidro e metal, sem subir ao céu. Quem sou?",
		"answers": [
			"Relógio",
			"Luneta",
			"Pássaro"
		],
		"correct": 1,
		"id": "buried-valdren_observatory",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 18,
		"y": 30,
		"secret": true,
		"gold": 39,
		"xp": 37,
		"items": {
			"rune_fragment": 3,
			"greater_health": 1
		}
	},
	"tide_tunnel": {
		"question": "Sobe e desce o mar ao meu ritmo, embora eu esteja longe no céu. Quem sou?",
		"answers": [
			"Vento",
			"Sol",
			"Lua"
		],
		"correct": 2,
		"id": "buried-tide_tunnel",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 26,
		"y": 35,
		"secret": true,
		"gold": 39,
		"xp": 37,
		"items": {
			"rune_fragment": 3,
			"greater_health": 1
		}
	},
	"aurora_cistern": {
		"question": "Bebo a chuva por cima e guardo água em meu ventre de pedra. Quem sou?",
		"answers": [
			"Cisterna",
			"Forja",
			"Celeiro"
		],
		"correct": 0,
		"id": "buried-aurora_cistern",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 26,
		"y": 31,
		"secret": true,
		"gold": 39,
		"xp": 37,
		"items": {
			"rune_fragment": 3,
			"greater_health": 1
		}
	},
	"eclipse_ossuary": {
		"question": "Fui parte de um guerreiro e descanso branco sob a terra. Quem sou?",
		"answers": [
			"Elmo",
			"Osso",
			"Fivela"
		],
		"correct": 1,
		"id": "buried-eclipse_ossuary",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 19,
		"y": 35,
		"secret": true,
		"gold": 48,
		"xp": 44,
		"items": {
			"rune_fragment": 4,
			"greater_health": 1
		}
	},
	"eclipse_vault": {
		"question": "Quanto mais tiro de dentro de mim, maior fico. Quem sou?",
		"answers": [
			"Tesouro",
			"Barril",
			"Buraco"
		],
		"correct": 2,
		"id": "buried-eclipse_vault",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 23,
		"y": 31,
		"secret": true,
		"gold": 48,
		"xp": 44,
		"items": {
			"rune_fragment": 4,
			"greater_health": 1
		}
	},
	"frozen_depths": {
		"question": "Caminho sobre a neve sem pernas: o vento me levanta e me espalha. Quem sou?",
		"answers": [
			"Floco",
			"Tocha",
			"Martelo"
		],
		"correct": 0,
		"id": "buried-frozen_depths",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 28,
		"y": 36,
		"secret": true,
		"gold": 57,
		"xp": 51,
		"items": {
			"rune_fragment": 5,
			"greater_health": 1
		}
	},
	"citadel_reliquary": {
		"question": "Não tenho vida, mas conto o tempo conforme a areia passa por minha cintura. Quem sou?",
		"answers": [
			"Mapa",
			"Ampulheta",
			"Anel"
		],
		"correct": 1,
		"id": "buried-citadel_reliquary",
		"kind": "buried",
		"name": "Tesouro enterrado",
		"x": 28,
		"y": 44,
		"secret": true,
		"gold": 84,
		"xp": 72,
		"items": {
			"rune_fragment": 8,
			"greater_health": 1
		}
	}
}
