extends RefCounted
## Innate, balanced ancestry powers independent of equipment and class.
## Cosmetic heritage is separate: changing it never changes combat modifiers.
const POWERS={
	"human":{"name":"Determinação","short":"Ânimo","cost":6,"delay":30.0,"element":"light","heal":0.10,"desc":"Recupera 10% da vida máxima."},
	"sylvan":{"name":"Laço de raízes","short":"Raízes","cost":8,"delay":22.0,"element":"earth","reach":3,"factor":1.0,"slow":4.0,"desc":"Raízes ferem e retardam o alvo por 4s."},
	"forgekin":{"name":"Pele de granito","short":"Granito","cost":8,"delay":28.0,"element":"earth","guard":5.0,"desc":"Reduz o dano recebido por 5s."},
	"veiled":{"name":"Passo da penumbra","short":"Véu","cost":8,"delay":30.0,"element":"shadow","evade":1.5,"desc":"Evita impactos diretos por 1,5s, sem teletransporte."},
	"tideborn":{"name":"Maré purificadora","short":"Maré","cost":8,"delay":28.0,"element":"ice","heal":0.12,"cleanse":true,"desc":"Recupera 12% de vida e remove queimadura e veneno."},
	"astral":{"name":"Pulso celeste","short":"Pulso","cost":0,"delay":35.0,"element":"lightning","manaGain":0.25,"desc":"Recupera 25% da mana máxima."},
	"orc":{"name":"Fúria dos clãs","short":"Fúria","cost":8,"delay":20.0,"element":"physical","reach":1,"factor":1.45,"stun":1.0,"desc":"Golpe próximo com breve interrupção."},
	"goblin":{"name":"Estilhaço de breu","short":"Breu","cost":7,"delay":20.0,"element":"poison","reach":4,"factor":1.05,"desc":"Dispara um fragmento venenoso a distância."},
	"troll":{"name":"Regeneração do brejo","short":"Regenerar","cost":9,"delay":38.0,"element":"earth","heal":0.22,"desc":"Regenera 22% da vida máxima."},
	"undead":{"name":"Toque sepulcral","short":"Drenar","cost":8,"delay":24.0,"element":"shadow","reach":2,"factor":1.15,"leech":0.35,"desc":"Dano sombrio e cura de 35% do dano real causado."},
	"dragonkin":{"name":"Sopro de brasa","short":"Sopro","cost":10,"delay":22.0,"element":"fire","reach":3,"factor":1.35,"area":1,"desc":"Sopro de fogo contra um alvo e inimigos adjacentes."},
	"demon":{"name":"Chama abissal","short":"Abismo","cost":10,"delay":24.0,"element":"shadow","reach":3,"factor":1.25,"area":1,"slow":1.5,"desc":"Energia do abismo fere e retarda o alvo."}
}
# [label, skin options, distinct cosmetic heritage labels, preferred hair/eyes]
const LOOKS={
	"human":["Traços humanos",["#f0bd97","#c78662","#955938","#633e32","#a9aaba"],["Viajante","Marcas de viagem","Linhagem de vigias"],"#382a29","#b5c9b5"],
	"sylvan":["Orelhas e marcas naturais",["#e9ccaa","#bda57d","#809a78","#9e795c"],["Folha jovem","Veios de raiz","Pintura do bosque"],"#6c5537","#a8d88c"],
	"forgekin":["Textura mineral",["#b9ada0","#827e82","#77706a","#c1a18a"],["Granito","Basalto","Veios de cobre"],"#5a4a3e","#d7a761"],
	"veiled":["Traços da penumbra",["#b5abc5","#81748e","#594f68","#c9c3d1"],["Penumbra","Máscara","Runas do véu"],"#2e2637","#dcb0e5"],
	"tideborn":["Barbatanas e escamas",["#7cb7b4","#568994","#a3c9c3","#486e78"],["Recife","Correnteza","Mar profundo"],"#28485b","#96d9de"],
	"astral":["Sinais celestes",["#d9c9d7","#a5abc9","#b59ed4","#e5dbb0"],["Estrela","Lua","Constelação"],"#c5c8d8","#f0deae"],
	"orc":["Presas e físico robusto",["#789460","#557449","#999253","#7d8750"],["Presas curtas","Presas longas","Pintura de clã"],"#252e25","#c9a063"],
	"goblin":["Orelhas largas, corpo pequeno",["#a1a35c","#82904a","#b3ad75","#64724b"],["Orelhas erguidas","Orelhas caídas","Nariz marcado"],"#40382a","#e0c371"],
	"troll":["Corpo alto e presas",["#638f84","#496d62","#738c61","#909b7c"],["Pele do brejo","Musgo","Cicatrizes"],"#304a3e","#b9d0a0"],
	"undead":["Ossos e olhos sobrenaturais",["#c5c5b9","#a9a59e","#d7d3c3","#7f8a89"],["Ossos","Rachaduras","Enfaixado"],"#58515e","#9cb6df"],
	"dragonkin":["Chifres, escamas e cauda",["#788eaf","#825a50","#6d9b83","#bca05e","#b8c2d2"],["Escamas do gelo","Chifres curvos","Crista dorsal"],"#374557","#b4ddeb"],
	"demon":["Chifres e marcas viscerais",["#b66e70","#884653","#74556e","#ae8c77","#674449"],["Chifres retos","Chifres curvos","Marcas abissais"],"#382a38","#edab87"]
}
static func power(race:String)->Dictionary:
	var spec:Dictionary=POWERS.get(race,POWERS.human).duplicate()
	spec.id="racial_"+race
	spec.level=1
	spec.reach=spec.get("reach",0)
	spec.factor=spec.get("factor",0.0)
	spec.racial=true
	return spec
static func look(race:String)->Array:return LOOKS.get(race,LOOKS.human)
static func palette(race:String)->Array:
	var list:Array=[]
	for i in look(race)[1].size():list.append([look(race)[1][i],"Tom "+str(i+1)])
	return list
static func variants(race:String)->Array:
	var list:Array=[]
	for i in 3:list.append([str(i),look(race)[2][i]])
	return list
static func variant(value:Variant)->String:
	return str(value) if str(value) in ["0","1","2"] else "0"
