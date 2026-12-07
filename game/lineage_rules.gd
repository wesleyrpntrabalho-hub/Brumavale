extends RefCounted
const Ancestry=preload("res://game/ancestry_rules.gd")
const TRADITIONS={"human": "Artes elementais", "sylvan": "Culto das raízes", "forgekin": "Forja mineral", "veiled": "Artes da penumbra", "tideborn": "Artes das marés", "astral": "Artes celestes", "orc": "Ritos de guerra", "goblin": "Alquimia corrosiva", "troll": "Ritos do brejo", "undead": "Necromancia", "dragonkin": "Herança dracônica", "demon": "Artes infernais"}
const STARTER_WEAPONS={"guardian":"sword","scout":"bow","mystic":"staff"}
const WEAPON_NAMES={"guardian":"Espada","scout":"Arco","mystic":"Cajado"}
const SPELLS={
	"human":[
		{"id":"lineage_human_spark","name":"Faísca","short":"Faísca","level":1,"cost":7,"delay":3.5,"reach":4,"element":"lightning","factor":1.35,"racial":true,"desc":"Descarga elétrica contra um alvo."},
		{"id":"lineage_human_fire","name":"Bola de fogo","short":"Fogo","level":5,"cost":12,"delay":5.0,"reach":4,"element":"fire","factor":1.85,"racial":true,"desc":"Incendeia o alvo e fere criaturas vizinhas.","area":1},
		{"id":"lineage_human_ice","name":"Lança de gelo","short":"Gelo","level":10,"cost":16,"delay":7.0,"reach":4,"element":"ice","factor":1.65,"racial":true,"desc":"Perfura e retarda o inimigo.","slow":3.0},
		{"id":"lineage_human_earth","name":"Espinhos de terra","short":"Terra","level":16,"cost":21,"delay":10.0,"reach":4,"element":"earth","factor":1.7,"racial":true,"desc":"Rasga o solo e retarda o alvo.","area":1,"slow":2.0},
		{"id":"lineage_human_death","name":"Toque da morte","short":"Morte","level":24,"cost":26,"delay":12.0,"reach":4,"element":"shadow","factor":2.65,"racial":true,"desc":"Energia mortal concentrada."},
		{"id":"lineage_human_storm","name":"Tempestade arcana","short":"Raios","level":35,"cost":34,"delay":16.0,"reach":4,"element":"lightning","factor":2.0,"racial":true,"desc":"Raios atingem um grupo inteiro.","area":2},
	],
	"sylvan":[
		{"id":"lineage_sylvan_thorn","name":"Espinho vivo","short":"Espinho","level":1,"cost":7,"delay":3.5,"reach":4,"element":"earth","factor":1.4,"racial":true,"desc":"Projeta um espinho de madeira viva."},
		{"id":"lineage_sylvan_sap","name":"Seiva restauradora","short":"Seiva","level":5,"cost":12,"delay":5.0,"reach":0,"element":"light","factor":0,"racial":true,"desc":"Restaura 18% da vida.","heal":0.18},
		{"id":"lineage_sylvan_vines","name":"Vinhas sufocantes","short":"Vinhas","level":10,"cost":16,"delay":7.0,"reach":4,"element":"earth","factor":1.5,"racial":true,"desc":"Vinhas retardam a presa.","slow":4.0},
		{"id":"lineage_sylvan_spores","name":"Nuvem de esporos","short":"Esporos","level":16,"cost":21,"delay":10.0,"reach":4,"element":"poison","factor":1.7,"racial":true,"desc":"Esporos tóxicos atingem o grupo.","area":1},
		{"id":"lineage_sylvan_bark","name":"Casca ancestral","short":"Casca","level":24,"cost":26,"delay":12.0,"reach":0,"element":"earth","factor":0,"racial":true,"desc":"Casca viva reduz danos por 6s.","guard":6.0},
		{"id":"lineage_sylvan_forest","name":"Floresta desperta","short":"Bosque","level":35,"cost":34,"delay":16.0,"reach":4,"element":"earth","factor":2.2,"racial":true,"desc":"Raízes violentas irrompem em área.","area":2},
	],
	"forgekin":[
		{"id":"lineage_forgekin_shard","name":"Fragmento mineral","short":"Fragmento","level":1,"cost":7,"delay":3.5,"reach":3,"element":"earth","factor":1.45,"racial":true,"desc":"Arremessa uma lasca mineral."},
		{"id":"lineage_forgekin_fist","name":"Punho de cobre","short":"Punho","level":5,"cost":12,"delay":5.0,"reach":1,"element":"physical","factor":1.9,"racial":true,"desc":"Impacto próximo interrompe o alvo.","stun":1.2},
		{"id":"lineage_forgekin_wall","name":"Muralha de basalto","short":"Basalto","level":10,"cost":16,"delay":7.0,"reach":0,"element":"earth","factor":0,"racial":true,"desc":"Endurece a pele por 5s.","guard":5.0},
		{"id":"lineage_forgekin_crack","name":"Fissura profunda","short":"Fissura","level":16,"cost":21,"delay":10.0,"reach":3,"element":"earth","factor":1.85,"racial":true,"desc":"Abre uma fissura sob os inimigos.","area":1},
		{"id":"lineage_forgekin_forge","name":"Forja viva","short":"Forja","level":24,"cost":26,"delay":12.0,"reach":3,"element":"fire","factor":2.6,"racial":true,"desc":"Jato de calor mineral concentrado."},
		{"id":"lineage_forgekin_tectonic","name":"Ruptura tectônica","short":"Ruptura","level":35,"cost":34,"delay":16.0,"reach":4,"element":"earth","factor":2.1,"racial":true,"desc":"Estilhaça a terra em área.","area":2},
	],
	"veiled":[
		{"id":"lineage_veiled_needle","name":"Agulha de sombra","short":"Agulha","level":1,"cost":7,"delay":3.5,"reach":4,"element":"shadow","factor":1.4,"racial":true,"desc":"Projeta uma agulha de penumbra."},
		{"id":"lineage_veiled_mist","name":"Manto de névoa","short":"Névoa","level":5,"cost":12,"delay":5.0,"reach":0,"element":"shadow","factor":0,"racial":true,"desc":"Evita impactos diretos por 2s.","evade":2.0},
		{"id":"lineage_veiled_bind","name":"Amarra do véu","short":"Amarra","level":10,"cost":16,"delay":7.0,"reach":4,"element":"shadow","factor":1.6,"racial":true,"desc":"Prende o alvo à própria sombra.","slow":4.0},
		{"id":"lineage_veiled_illusion","name":"Ruptura ilusória","short":"Ilusão","level":16,"cost":21,"delay":10.0,"reach":4,"element":"shadow","factor":1.8,"racial":true,"desc":"Explosão de penumbra em área.","area":1},
		{"id":"lineage_veiled_drain","name":"Dreno da penumbra","short":"Dreno","level":24,"cost":26,"delay":12.0,"reach":3,"element":"shadow","factor":2.1,"racial":true,"desc":"Drena 40% do dano real como vida.","leech":0.4},
		{"id":"lineage_veiled_eclipse","name":"Eclipse do véu","short":"Eclipse","level":35,"cost":34,"delay":16.0,"reach":4,"element":"shadow","factor":2.1,"racial":true,"desc":"Expande a escuridão sobre o grupo.","area":2},
	],
	"tideborn":[
		{"id":"lineage_tideborn_water","name":"Lâmina de maré","short":"Maré","level":1,"cost":7,"delay":3.5,"reach":4,"element":"ice","factor":1.4,"racial":true,"desc":"Corta o inimigo com água gelada."},
		{"id":"lineage_tideborn_current","name":"Correnteza","short":"Corrente","level":5,"cost":12,"delay":5.0,"reach":4,"element":"ice","factor":1.6,"racial":true,"desc":"A correnteza retarda a presa.","slow":4.0},
		{"id":"lineage_tideborn_mist","name":"Névoa purificadora","short":"Névoa","level":10,"cost":16,"delay":7.0,"reach":0,"element":"light","factor":0,"racial":true,"desc":"Restaura 20% da vida e remove veneno e queimadura.","heal":0.2,"cleanse":true},
		{"id":"lineage_tideborn_avalanche","name":"Avalanche de gelo","short":"Avalanche","level":16,"cost":21,"delay":10.0,"reach":4,"element":"ice","factor":1.8,"racial":true,"desc":"Dilacera os inimigos próximos ao alvo.","area":1},
		{"id":"lineage_tideborn_shield","name":"Escudo de maré","short":"Escudo","level":24,"cost":26,"delay":12.0,"reach":0,"element":"ice","factor":0,"racial":true,"desc":"Ondas amortecem danos por 6s.","guard":6.0},
		{"id":"lineage_tideborn_tsunami","name":"Maré colossal","short":"Onda","level":35,"cost":34,"delay":16.0,"reach":4,"element":"ice","factor":2.15,"racial":true,"desc":"Onda gelada atinge uma grande área.","area":2},
	],
	"astral":[
		{"id":"lineage_astral_ray","name":"Raio estelar","short":"Estrela","level":1,"cost":7,"delay":3.5,"reach":4,"element":"lightning","factor":1.4,"racial":true,"desc":"Dispara energia estelar."},
		{"id":"lineage_astral_orb","name":"Orbe de luz","short":"Orbe","level":5,"cost":12,"delay":5.0,"reach":4,"element":"light","factor":1.85,"racial":true,"desc":"Condensa luz contra o alvo."},
		{"id":"lineage_astral_pulsar","name":"Pulsar arcano","short":"Pulsar","level":10,"cost":0,"delay":30.0,"reach":0,"element":"lightning","factor":0,"racial":true,"desc":"Recupera 25% da mana máxima.","manaGain":0.25},
		{"id":"lineage_astral_gravity","name":"Campo gravitacional","short":"Campo","level":16,"cost":21,"delay":10.0,"reach":4,"element":"earth","factor":1.75,"racial":true,"desc":"Impacto gravitacional retarda o alvo.","area":1,"slow":3.0},
		{"id":"lineage_astral_phase","name":"Dobra celeste","short":"Dobra","level":24,"cost":26,"delay":12.0,"reach":0,"element":"light","factor":0,"racial":true,"desc":"Desvia impactos diretos por 2,5s.","evade":2.5},
		{"id":"lineage_astral_stars","name":"Chuva de estrelas","short":"Estrelas","level":35,"cost":34,"delay":16.0,"reach":4,"element":"lightning","factor":2.15,"racial":true,"desc":"Fragmentos estelares atingem o grupo.","area":2},
	],
	"orc":[
		{"id":"lineage_orc_strike","name":"Golpe feroz","short":"Feroz","level":1,"cost":7,"delay":3.5,"reach":1,"element":"physical","factor":1.7,"racial":true,"desc":"Golpe brutal de perto, com qualquer arma."},
		{"id":"lineage_orc_cry","name":"Grito de guerra","short":"Grito","level":5,"cost":12,"delay":5.0,"reach":0,"element":"physical","factor":0,"racial":true,"desc":"Reduz danos recebidos por 4s.","guard":4.0},
		{"id":"lineage_orc_whirl","name":"Redemoinho","short":"Giro","level":10,"cost":16,"delay":7.0,"reach":1,"element":"physical","factor":1.55,"racial":true,"desc":"Fere criaturas ao redor.","area":1,"self_area":true},
		{"id":"lineage_orc_eruption","name":"Estouro de terra","short":"Estouro","level":16,"cost":21,"delay":10.0,"reach":2,"element":"earth","factor":2.1,"racial":true,"desc":"Impacto que interrompe o alvo.","stun":1.2},
		{"id":"lineage_orc_blood","name":"Sangue de guerra","short":"Sangue","level":24,"cost":26,"delay":12.0,"reach":0,"element":"physical","factor":0,"racial":true,"desc":"Vigor recupera 24% da vida.","heal":0.24},
		{"id":"lineage_orc_rage","name":"Fúria sísmica","short":"Fúria","level":35,"cost":34,"delay":16.0,"reach":1,"element":"earth","factor":2.15,"racial":true,"desc":"Abala o solo ao redor.","area":2,"self_area":true},
	],
	"goblin":[
		{"id":"lineage_goblin_dart","name":"Dardo corrosivo","short":"Dardo","level":1,"cost":7,"delay":3.5,"reach":4,"element":"poison","factor":1.35,"racial":true,"desc":"Dispara veneno corrosivo."},
		{"id":"lineage_goblin_bomb","name":"Bomba de breu","short":"Bomba","level":5,"cost":12,"delay":5.0,"reach":4,"element":"fire","factor":1.7,"racial":true,"desc":"Explode próximo ao inimigo.","area":1},
		{"id":"lineage_goblin_glue","name":"Resina pegajosa","short":"Resina","level":10,"cost":16,"delay":7.0,"reach":4,"element":"earth","factor":1.15,"racial":true,"desc":"Reduz a mobilidade do alvo.","slow":5.0},
		{"id":"lineage_goblin_smoke","name":"Fumaça de fuga","short":"Fumaça","level":16,"cost":21,"delay":10.0,"reach":0,"element":"shadow","factor":0,"racial":true,"desc":"Oculta-se de impactos diretos por 2s.","evade":2.0},
		{"id":"lineage_goblin_elixir","name":"Elixir instável","short":"Elixir","level":24,"cost":26,"delay":12.0,"reach":0,"element":"light","factor":0,"racial":true,"desc":"Mistura restaura 22% da vida.","heal":0.22},
		{"id":"lineage_goblin_chain","name":"Reação em cadeia","short":"Reação","level":35,"cost":34,"delay":16.0,"reach":4,"element":"poison","factor":2.0,"racial":true,"desc":"Detona uma nuvem corrosiva em área.","area":2},
	],
	"troll":[
		{"id":"lineage_troll_clay","name":"Estilhaço de argila","short":"Argila","level":1,"cost":7,"delay":3.5,"reach":3,"element":"earth","factor":1.45,"racial":true,"desc":"Arremessa argila endurecida."},
		{"id":"lineage_troll_slime","name":"Lodo venenoso","short":"Lodo","level":5,"cost":12,"delay":5.0,"reach":3,"element":"poison","factor":1.7,"racial":true,"desc":"O lodo envenena a presa."},
		{"id":"lineage_troll_shell","name":"Carapaça do brejo","short":"Casca","level":10,"cost":16,"delay":7.0,"reach":0,"element":"earth","factor":0,"racial":true,"desc":"Resiste a impactos por 5s.","guard":5.0},
		{"id":"lineage_troll_swamp","name":"Veneno do pântano","short":"Brejo","level":16,"cost":21,"delay":10.0,"reach":3,"element":"poison","factor":1.8,"racial":true,"desc":"Espalha veneno na região do alvo.","area":1},
		{"id":"lineage_troll_regen","name":"Carne regenerada","short":"Regenerar","level":24,"cost":26,"delay":12.0,"reach":0,"element":"earth","factor":0,"racial":true,"desc":"Regenera 28% da vida.","heal":0.28},
		{"id":"lineage_troll_quake","name":"Terremoto do brejo","short":"Tremor","level":35,"cost":34,"delay":16.0,"reach":3,"element":"earth","factor":2.1,"racial":true,"desc":"Abala o chão em uma grande área.","area":2},
	],
	"undead":[
		{"id":"lineage_undead_bone","name":"Lança de osso","short":"Osso","level":1,"cost":7,"delay":3.5,"reach":4,"element":"physical","factor":1.45,"racial":true,"desc":"Arremessa um fragmento ósseo."},
		{"id":"lineage_undead_plague","name":"Peste funerária","short":"Peste","level":5,"cost":12,"delay":5.0,"reach":4,"element":"poison","factor":1.7,"racial":true,"desc":"Contamina as criaturas próximas ao alvo.","area":1},
		{"id":"lineage_undead_armor","name":"Escudo de ossos","short":"Escudo","level":10,"cost":16,"delay":7.0,"reach":0,"element":"shadow","factor":0,"racial":true,"desc":"Ossos flutuantes amortecem dano por 5s.","guard":5.0},
		{"id":"lineage_undead_skeleton","name":"Erguer esqueleto","short":"Esqueleto","level":16,"cost":21,"delay":26.0,"reach":0,"element":"shadow","factor":0,"racial":true,"desc":"Invoca um esqueleto por 12s que segue você e ataca seu alvo. Um lacaio por vez.","summon":{"name":"Esqueleto invocado","duration":12.0,"factor":0.45}},
		{"id":"lineage_undead_soul","name":"Dreno de alma","short":"Alma","level":24,"cost":26,"delay":12.0,"reach":3,"element":"shadow","factor":2.2,"racial":true,"desc":"Recupera 45% do dano real como vida.","leech":0.45},
		{"id":"lineage_undead_revenant","name":"Erguer espectro","short":"Espectro","level":35,"cost":34,"delay":34.0,"reach":0,"element":"shadow","factor":0,"racial":true,"desc":"Invoca um espectro por 16s, mais forte. Um lacaio por vez.","summon":{"name":"Espectro invocado","duration":16.0,"factor":0.65}},
	],
	"dragonkin":[
		{"id":"lineage_dragonkin_claw","name":"Garra flamejante","short":"Garra","level":1,"cost":7,"delay":3.5,"reach":1,"element":"fire","factor":1.7,"racial":true,"desc":"Garra ígnea de perto."},
		{"id":"lineage_dragonkin_breath","name":"Hálito de incêndio","short":"Hálito","level":5,"cost":12,"delay":5.0,"reach":4,"element":"fire","factor":1.7,"racial":true,"desc":"Expele chamas contra um grupo.","area":1},
		{"id":"lineage_dragonkin_scale","name":"Escamas glaciais","short":"Escamas","level":10,"cost":16,"delay":7.0,"reach":0,"element":"ice","factor":0,"racial":true,"desc":"Endurece as escamas por 5s.","guard":5.0},
		{"id":"lineage_dragonkin_frost","name":"Estouro glacial","short":"Geada","level":16,"cost":21,"delay":10.0,"reach":4,"element":"ice","factor":1.8,"racial":true,"desc":"Estilhaços de gelo retardam o alvo.","area":1,"slow":2.0},
		{"id":"lineage_dragonkin_thunder","name":"Presa trovejante","short":"Trovão","level":24,"cost":26,"delay":12.0,"reach":3,"element":"lightning","factor":2.6,"racial":true,"desc":"Concentra eletricidade contra a presa."},
		{"id":"lineage_dragonkin_wrath","name":"Fúria dracônica","short":"Brasas","level":35,"cost":34,"delay":16.0,"reach":4,"element":"fire","factor":2.2,"racial":true,"desc":"Incêndio dracônico atinge uma grande área.","area":2},
	],
	"demon":[
		{"id":"lineage_demon_hellfire","name":"Fogo infernal","short":"Infernal","level":1,"cost":7,"delay":3.5,"reach":4,"element":"fire","factor":1.45,"racial":true,"desc":"Conjura fogo do abismo."},
		{"id":"lineage_demon_curse","name":"Maldição da carne","short":"Maldição","level":5,"cost":12,"delay":5.0,"reach":4,"element":"shadow","factor":1.6,"racial":true,"desc":"Maldição corrói e retarda o alvo.","slow":4.0},
		{"id":"lineage_demon_claw","name":"Garras drenantes","short":"Garras","level":10,"cost":16,"delay":7.0,"reach":2,"element":"shadow","factor":1.8,"racial":true,"desc":"Drena 35% do dano real como vida.","leech":0.35},
		{"id":"lineage_demon_possess","name":"Possessão","short":"Possuir","level":16,"cost":21,"delay":32.0,"reach":3,"element":"shadow","factor":0,"racial":true,"desc":"Domina um inimigo comum por 6s; ele luta contra outros hostis. Não afeta elites e chefes.","possess":6.0},
		{"id":"lineage_demon_carapace","name":"Couraça abissal","short":"Couraça","level":24,"cost":26,"delay":12.0,"reach":0,"element":"shadow","factor":0,"racial":true,"desc":"Carne abissal reduz danos por 6s.","guard":6.0},
		{"id":"lineage_demon_inferno","name":"Inferno encarnado","short":"Inferno","level":35,"cost":34,"delay":16.0,"reach":4,"element":"fire","factor":2.2,"racial":true,"desc":"Chamas infernais devastam um grupo.","area":2},
	],
}
static func skills(race:String)->Array:
	return SPELLS.get(race,SPELLS.human)
static func tradition(race:String)->String:
	return TRADITIONS.get(race,TRADITIONS.human)
static func ability(race:String,id:String)->Dictionary:
	if id=="racial_"+race:return Ancestry.power(race)
	for spec in skills(race):
		if spec.id==id:return spec
	return {}
