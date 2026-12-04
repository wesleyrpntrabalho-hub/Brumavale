extends RefCounted
## Permanent, finite service chains for the three existing factions.
const RANKS=[0,25,50,100,200,350]
const TITLES={
	"wardens":["Recruta","Sentinela","Escudeiro","Vigia","Capitão","Marechal"],
	"ancients":["Iniciado","Escriba","Adepto","Erudito","Arcanista","Guardião do Saber"],
	"traders":["Aprendiz","Feitor","Corretor","Mestre mercador","Intendente","Patrono da Maré"],
}
const MISSIONS={
	"wardens":[
		{"title":"A patrulha dos freixos","story":"A Ordem precisa de uma trilha segura para os viajantes do bosque.","kind":"hunt","map":"forest","species":"wolf","count":6,"rep":8,"gift":"health","quantity":2},
		{"title":"Juramento em ruínas","story":"As sentinelas de Valdren ameaçam as incursões da Ordem.","kind":"hunt","map":"ruins","species":"runeguard","count":8,"rep":12,"gift":"torch","quantity":2},
		{"title":"O caminho sob os juncos","story":"Proteja os coletores do pântano das criaturas que dominam suas margens.","kind":"hunt","map":"marsh","species":"bog","count":10,"rep":18,"gift":"antidote","quantity":2},
		{"title":"A bandeira no alto","story":"Enfrente voluntariamente um General nas Montanhas de Valdren. A Ordem não exige uma Elite.","kind":"rank","map":"mountains","rank":"general","count":1,"rep":25,"gift":"rune_fragment","quantity":3},
	],
	"ancients":[
		{"title":"O códice das raízes","story":"Registre dois marcos do Bosque da Névoa para o arquivo do Círculo.","kind":"survey","map":"forest","markers":["frontier-forest-marker-1","frontier-forest-marker-5"],"count":2,"rep":8,"gift":"mana","quantity":2},
		{"title":"A biblioteca partida","story":"Mapeie os vestígios de Valdren, onde juramentos antigos foram quebrados.","kind":"survey","map":"ruins","markers":["frontier-ruins-marker-2","frontier-ruins-marker-4"],"count":2,"rep":12,"gift":"torch","quantity":2},
		{"title":"Fragmentos da memória","story":"Entregue fragmentos rúnicos para reparar inscrições do arquivo.","kind":"deliver","materials":{"rune_fragment":8},"count":8,"rep":18,"gift":"rune_ward","quantity":2},
		{"title":"O silêncio dos picos","story":"Confirme três marcos glaciais; os relatos ajudarão a compreender a Bruma.","kind":"survey","map":"mountains","markers":["frontier-mountains-marker-1","frontier-mountains-marker-2","frontier-mountains-marker-5"],"count":3,"rep":25,"gift":"rune_fragment","quantity":3},
	],
	"traders":[
		{"title":"As primeiras caravanas","story":"Forneça madeira e cobre para reparar carroças dos comerciantes.","kind":"deliver","materials":{"wood":8,"copper":6},"count":14,"rep":8,"gift":"health","quantity":2},
		{"title":"Mercadorias da maré","story":"O Sindicato precisa abastecer as cozinhas do porto.","kind":"deliver","materials":{"fish":8,"salmon":4},"count":12,"rep":12,"gift":"mana","quantity":2},
		{"title":"As rodas de ferro","story":"Entregue minério e madeira de carvalho para reconstruir as caravanas.","kind":"deliver","materials":{"iron_ore":8,"oak":6},"count":14,"rep":18,"gift":"torch","quantity":3},
		{"title":"O acordo da prata","story":"O último carregamento restaurará a confiança dos negociantes de Aurora.","kind":"deliver","materials":{"silver_ore":10,"rune_fragment":5},"count":15,"rep":25,"gift":"greater_health","quantity":2},
	],
}
const REQUIREMENTS=[0,25,50,100]

static func rank(rep:int)->int:
	var result:=0
	for i in RANKS.size():
		if rep>=RANKS[i]: result=i
	return result

static func mission(faction:String,index:int)->Dictionary:
	var list:Array=MISSIONS.get(faction,[])
	return list[index] if index>=0 and index<list.size() else {}

static func normalize(player:Dictionary)->void:
	var raw:Variant=player.get("factionService",{})
	var service:Dictionary=raw if raw is Dictionary else {}
	var faction:String=player.get("faction","")
	var total:int=MISSIONS.get(faction,[]).size()
	var index:Variant=service.get("completed",0)
	var completed:int=clampi(int(index),0,total) if (index is int or index is float) and is_finite(float(index)) else 0
	if service.get("faction","")!=faction: completed=0
	var active:bool=service.get("faction","")==faction and completed<total and service.get("active",false)==true
	var spec:Dictionary=mission(faction,completed)
	var raw_kills:Variant=service.get("kills",0)
	var kills:int=clampi(int(raw_kills),0,int(spec.get("count",0))) if active and spec.get("kind") in ["hunt","rank"] and (raw_kills is int or raw_kills is float) and is_finite(float(raw_kills)) else 0
	player.factionService={"faction":faction,"completed":completed,"active":active,"kills":kills}

static func progress(spec:Dictionary,player:Dictionary)->int:
	match spec.get("kind"):
		"deliver":
			var total:=0
			for id in spec.materials: total+=mini(int(spec.materials[id]),int(player.get("inventory",{}).get(id,0)))
			return total
		"survey":
			var total:=0
			for marker in spec.markers:
				if player.get("exploration",{}).get("flags",{}).get(marker,false): total+=1
			return total
		"hunt","rank":
			return int(player.get("factionService",{}).get("kills",0))
	return 0

static func matches(spec:Dictionary,map:String,enemy:Dictionary,challenge:bool)->bool:
	if spec.get("map")!=map: return false
	if spec.get("kind")=="hunt": return not challenge and enemy.get("type")==spec.species
	if spec.get("kind")=="rank": return challenge and enemy.get("rank")==spec.rank
	return false
