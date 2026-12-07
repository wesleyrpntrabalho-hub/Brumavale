extends RefCounted
const Ancestry=preload("res://game/ancestry_rules.gd")
## Class identity is innate; equipment and existing weapon mastery still supply stats.
const BASIC={"guardian":{"name":"Golpe de espada","element":"physical","range":1},"scout":{"name":"Flecha","element":"physical","range":3},"mystic":{"name":"Faísca","element":"lightning","range":3}}
const SKILLS={
	"guardian":[
		{"id":"heavy","name":"Ataque pesado","short":"Pesado","level":5,"cost":10,"delay":4.0,"reach":1,"element":"physical","factor":1.85,"stun":1.2,"desc":"Golpe forte que interrompe o inimigo."},
		{"id":"whirl","name":"Redemoinho","short":"Giro","level":10,"cost":15,"delay":6.0,"reach":1,"element":"physical","factor":1.5,"area":1,"desc":"Atinge os inimigos ao redor do guerreiro."},
		{"id":"guard","name":"Postura defensiva","short":"Guarda","level":15,"cost":16,"delay":12.0,"reach":0,"element":"physical","factor":0.0,"guard":3.0,"desc":"Reduz o dano recebido por três segundos."},
		{"id":"cleave","name":"Ruptura","short":"Ruptura","level":22,"cost":22,"delay":8.0,"reach":1,"element":"physical","factor":2.4,"stun":1.6,"desc":"Golpe esmagador, com interrupção."},
		{"id":"quake","name":"Tremor de guerra","short":"Tremor","level":32,"cost":28,"delay":12.0,"reach":1,"element":"earth","factor":2.0,"area":2,"desc":"Abala o chão e atinge adversários próximos."}
	],
	"scout":[
		{"id":"pierce","name":"Flecha perfurante","short":"Perfurar","level":1,"cost":10,"delay":4.0,"reach":4,"element":"physical","factor":1.65,"desc":"Disparo preciso a longa distância."},
		{"id":"snare","name":"Flecha enredante","short":"Laço","level":6,"cost":12,"delay":6.0,"reach":4,"element":"physical","factor":1.10,"slow":4.0,"desc":"Reduz a velocidade de um alvo."},
		{"id":"volley","name":"Chuva de flechas","short":"Chuva","level":12,"cost":18,"delay":7.0,"reach":4,"element":"physical","factor":1.4,"area":2,"desc":"Atinge um grupo perto do alvo."},
		{"id":"venom_arrow","name":"Flecha venenosa","short":"Veneno","level":20,"cost":21,"delay":8.0,"reach":4,"element":"poison","factor":1.7,"desc":"Aplica veneno no alvo."},
		{"id":"precision","name":"Disparo certeiro","short":"Certeiro","level":30,"cost":27,"delay":10.0,"reach":5,"element":"physical","factor":2.7,"desc":"Um disparo de alto dano."}
	],
	"mystic":[
		{"id":"heal","name":"Cura","short":"Cura","level":1,"cost":12,"delay":7.0,"reach":0,"element":"light","factor":0.0,"heal":0.18,"desc":"Recupera parte da própria vida, sem precisar de alvo."},
		{"id":"fire","name":"Bola de fogo","short":"Fogo","level":5,"cost":14,"delay":4.5,"reach":4,"element":"fire","factor":1.85,"area":1,"desc":"Queima o alvo e atinge criaturas próximas."},
		{"id":"ice","name":"Lança de gelo","short":"Gelo","level":10,"cost":18,"delay":5.5,"reach":4,"element":"ice","factor":1.65,"desc":"Congela e retarda o adversário."},
		{"id":"earth","name":"Espinhos de terra","short":"Terra","level":16,"cost":21,"delay":7.0,"reach":4,"element":"earth","factor":1.7,"area":1,"slow":2.0,"desc":"Espinhos emergem sob o alvo e seus vizinhos."},
		{"id":"death","name":"Toque da morte","short":"Morte","level":24,"cost":28,"delay":9.0,"reach":4,"element":"shadow","factor":2.65,"desc":"Energia sombria concentrada em um alvo."},
		{"id":"storm","name":"Tempestade arcana","short":"Raio","level":35,"cost":35,"delay":12.0,"reach":4,"element":"lightning","factor":2.0,"area":2,"desc":"Raios atingem um grupo inteiro."}
	]
}
static func ability(class_id:String,id:String,race:String="")->Dictionary:
	if not race.is_empty() and id=="racial_"+race:return Ancestry.power(race)
	for spec in SKILLS.get(class_id,[]):
		if spec.id==id:return spec
	return {}
static func attack_element(player:Dictionary)->String:
	var gear:String=str(player.get("element",""))
	return BASIC[player.avatar.classId].element if gear.is_empty() else ("light" if gear=="heal" else gear)
