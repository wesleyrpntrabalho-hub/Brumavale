extends RefCounted
## Original investigations. Stable IDs keep old saves and existing features intact.
const BLOCKED="~T^HWD#Fbocx"
const DIRECTIONS=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const CASES={
	"lantern":{
		"title":"A última lanterna",
		"sites":[["village",2],["cave",1],["amber_galleries",3]],
		"clues":["O mineiro que guardou a lanterna jurou que ela nunca deveria acender antes do primeiro pássaro cantar. A escada para as galerias de âmbar esconde seu juramento.","Entre as marcas do breu, uma frase foi preservada: ‘Quando a aurora alcançar a pedra, diga o nome da luz que nasce, não da luz que morre.’"],
		"question":"Qual luz cumpre o juramento da lanterna?",
		"answers":["A aurora","O crepúsculo","A lua nova"],"correct":0,
		"ending":"A lâmpada revela os nomes dos mineiros que abriram a primeira galeria. Eles não foram vítimas da Bruma: esconderam crianças do colapso e selaram a passagem.",
		"items":{"torch":2,"health":2},"gold":12,
	},
	"roots":{
		"title":"O pacto das raízes",
		"sites":[["forest",0],["root_lake",2],["forest",4]],
		"clues":["Os silvanos deixaram escrito: ‘A água alimenta a semente; a semente procura a luz; a luz devolve a sombra.’","No lago subterrâneo, três sinais rodeiam uma raiz. A inscrição ordena começar pelo que alimenta a semente e terminar pelo que protege do sol."],
		"question":"Em que ordem a natureza renova seu pacto?",
		"answers":["Luz, água, semente, sombra","Água, semente, luz, sombra","Sombra, luz, água, semente"],"correct":1,
		"ending":"A raiz abriga uma promessa de povos antigos: jamais erguer muralhas sobre nascentes. O selo foi criado para lembrar a promessa, não para aprisionar o bosque.",
		"items":{"antidote":2,"rune_ward":1},"gold":18,
	},
	"crown":{
		"title":"O rei sem coroa",
		"sites":[["ruins",3],["capital",1],["ruins",4]],
		"clues":["Uma crônica mutilada conta que havia três herdeiros: Edran empunhava a espada, Mael guardava o livro, e Sera levava o pão aos famintos.","A antiga lei de Valdren diz que só poderia receber a coroa quem entregasse o que possuía aos que nada tinham. Nem espada nem livro foram dados ao povo."],
		"question":"Quem era a verdadeira herdeira de Valdren?",
		"answers":["Edran","Mael","Sera"],"correct":2,
		"ending":"O nome de Sera fora raspado dos monumentos por recusar a guerra. Uma moeda partida conserva seu rosto: o povo a chamou de rainha muito antes da coroação.",
		"items":{"rune_fragment":2,"greater_mana":1},"gold":22,
	},
	"tide":{
		"title":"A maré que não voltou",
		"sites":[["harbor",0],["marsh",2],["isles",3]],
		"clues":["Um navegador anotou três sinais antes do desaparecimento: estrela ao norte, maré vazante e farol apagado. Somente o segundo sinal precedeu a partida real.","Uma carta encharcada explica que os navios partiam quando a água deixava o cais, nunca quando o farol se apagava."],
		"question":"Qual era o verdadeiro sinal de partida?",
		"answers":["A maré vazante","A estrela do norte","O farol apagado"],"correct":0,
		"ending":"O cofre contém a lista de uma frota que escolheu fugir em silêncio. Seus tripulantes fundaram um refúgio nas ilhas, longe dos impostos e das guerras de Valdren.",
		"items":{"greater_health":2,"rune_fragment":1},"gold":30,
	},
	"ice":{
		"title":"A memória sob o gelo",
		"sites":[["mountains",0],["frosthold",1],["mountains",4]],
		"clues":["Na passagem dos ventos, um escrito marca: ‘O gelo preserva a palavra, o fogo a destrói, o vento a carrega.’","A lápide de um guardião diz que a verdade não deve viajar nem se apagar: deve continuar intacta, mesmo quando o mundo muda."],
		"question":"Que elemento guarda a verdade segundo os antigos?",
		"answers":["Vento","Gelo","Fogo"],"correct":1,
		"ending":"A pedra liberta uma lembrança de antes da Bruma. Os guardiões do inverno mantinham os próprios relatos congelados para que nenhuma ordem pudesse reescrever a história.",
		"items":{"rune_ice":2,"greater_mana":2},"gold":35,
	},
	"eclipse":{
		"title":"A testemunha do eclipse",
		"sites":[["crypt",1],["eclipse",3],["citadel",2]],
		"clues":["Um fragmento de lápide fala de três testemunhas: a lâmina matou, a máscara ocultou, e o espelho refletiu o ocorrido.","Na terra do eclipse, a segunda inscrição afirma que a verdade pertence ao que viu sem participar, e não ao que executou ou escondeu o ato."],
		"question":"Quem testemunhou o primeiro eclipse sem participar dele?",
		"answers":["A lâmina","A máscara","O espelho"],"correct":2,
		"ending":"O selo revela que o eclipse foi previsto, mas não impedido. O cronista preservou este testemunho para acusar aqueles que escolheram esconder a catástrofe.",
		"items":{"rune_light":2,"rune_shadow":2,"rune_fragment":3},"gold":48,
	},
	"smith":{
		"title":"O juramento da bigorna",
		"sites":[["village",0],["ruins",0],["cave",2]],
		"clues":["O ferreiro marcava toda lâmina em três etapas: minério, forno, martelo. A marca do martelo nunca vinha antes do calor.","Uma inscrição antiga descreve o fogo como a ponte entre a pedra bruta e o metal moldado."],
		"question":"Qual etapa liga o minério ao martelo?",
		"answers":["O forno","A água","A bainha"],"correct":0,
		"ending":"A marca da bigorna preserva o segredo dos artesãos que forjaram ferramentas para reconstruir a vila.",
		"items":{"iron_ore":2,"health":1},"gold":18,
	},
	"echo":{
		"title":"O sino sem voz",
		"sites":[["forest",2],["marsh",1],["ruins",2]],
		"clues":["O sino chamava os viajantes para longe da neblina. Seu último toque não veio de bronze, mas da própria montanha.","O diário do vigia afirma que uma voz repetida na pedra indicava o caminho de volta."],
		"question":"O que substituiu o sino?",
		"answers":["O trovão","Um eco","A chuva"],"correct":1,
		"ending":"A pedra oca era uma câmara de ressonância que guiava os viajantes perdidos.",
		"items":{"torch":2,"rune_fragment":1},"gold":24,
	},
	"wings":{
		"title":"As asas esquecidas",
		"sites":[["mountains",1],["frosthold",0],["citadel",0]],
		"clues":["Três emblemas pertenciam aos vigias: asa, olho e coroa. O olho observava, a asa carregava a notícia, a coroa decidia.","Só o mensageiro podia cruzar a fronteira para levar a advertência, sem autoridade sobre os reis."],
		"question":"Qual emblema pertencia ao mensageiro?",
		"answers":["A coroa","O olho","A asa"],"correct":2,
		"ending":"O selo guarda uma carta de paz que nunca chegou aos soberanos.",
		"items":{"greater_mana":2,"rune_light":1},"gold":42,
	},

}

static func site_id(id:String,index:int)->String:
	return "mystery-"+id+"-"+str(index)

static func decorate(maps:Dictionary)->void:
	for id in CASES:
		var spec:Dictionary=CASES[id]
		for index in spec.sites.size():
			var loc:Array=spec.sites[index]
			var map:Dictionary=maps[loc[0]]
			var zone:Dictionary=map.zones[loc[1]]
			var position:Vector2i=_free_site(map,zone.center)
			assert(position!=Vector2i(-1,-1),"No mystery site: "+id)
			map.features.append({"id":site_id(id,index),"kind":"mystery_seal" if index==2 else "mystery_clue","mystery":id,"part":index,"name":"Selo ancestral" if index==2 else "Inscrição esquecida","x":position.x,"y":position.y})

static func _free_site(map:Dictionary,center:Dictionary)->Vector2i:
	var start:Vector2i=Vector2i(center.x,center.y)
	var taken:Dictionary={Vector2i(map.start.x,map.start.y):true}
	var blocked:Dictionary={}
	for obj in map.npcs+map.exits: blocked[Vector2i(obj.x,obj.y)]=true
	for obj in map.npcs+map.exits+map.enemies+map.resources+map.features: taken[Vector2i(obj.x,obj.y)]=true
	var queue:Array[Vector2i]=[start]
	var seen:Dictionary={start:true}
	var cursor:=0
	while cursor<queue.size():
		var pos:Vector2i=queue[cursor]
		cursor+=1
		if not taken.has(pos): return pos
		for d in DIRECTIONS:
			var next:Vector2i=pos+d
			if seen.has(next) or blocked.has(next) or next.x<0 or next.y<0 or next.x>=map.width or next.y>=map.height: continue
			if BLOCKED.contains(map.tiles[next.y][next.x]): continue
			seen[next]=true
			queue.append(next)
	return Vector2i(-1,-1)

static func clue_count(id:String,flags:Dictionary)->int:
	return int(flags.get(site_id(id,0),false))+int(flags.get(site_id(id,1),false))

static func known(id:String,flags:Dictionary)->bool:
	return clue_count(id,flags)>0 or bool(flags.get(site_id(id,2)+"-seen",false))

static func now(player:Dictionary)->int:
	return (int(player.get("worldDay",1))-1)*1440+floori(float(player.get("worldMinutes",480)))

static func normalize(player:Dictionary)->void:
	var raw:Variant=player.get("mysteryLocks",{})
	var locks:Dictionary={}
	if raw is Dictionary:
		for id in CASES:
			var value:Variant=raw.get(id,0)
			if (value is int or value is float) and is_finite(float(value)) and float(value)>now(player):
				locks[id]=clampi(int(value),now(player),now(player)+60)
	player.mysteryLocks=locks
