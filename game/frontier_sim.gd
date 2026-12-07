extends RefCounted
## Autonomous territorial fronts. Simulation uses world time, not wall clock.
const Cal=preload("res://game/world_calendar.gd")
const Fronts={
	"forest":{"name":"Fronteira das Raízes","cities":["arvendal","kragtor"],"people":["Silvanos","Orcs"],"troops":["orc_warrior","orc_archer","orc_shaman"],"offset":0},
	"cave":{"name":"Veios do Breu","cities":["khazren","grimfenda"],"people":["Forjados","Goblins"],"troops":["goblin_scout","goblin_alchemist","goblin_scout"],"offset":1},
	"marsh":{"name":"Canais do Junco","cities":["harbor","vargom"],"people":["Filhos da Maré","Trolls"],"troops":["troll_warrior","troll_hunter","troll_warrior"],"offset":2},
	"ruins":{"name":"Marcos da Vigília","cities":["capital","nexadria"],"people":["Humanos","Mortos-vivos"],"troops":["wandering_skeleton","chained_wraith","undead_necromancer"],"offset":3},
	"mountains":{"name":"Passo das Escamas","cities":["drakhar","noxaria"],"people":["Dracônicos","Demônios"],"troops":["demon_servant","demon_herald","demon_servant"],"offset":4},
	"crypt":{"name":"Limite do Véu","cities":["veilhaven","asterion"],"people":["Velados","Astrais"],"troops":["raider","raider","raider"],"offset":5},
}
const PERIOD=12 # three simulated days; siege is one six-hour slot
const START=8
static func current_cycle(id:String,slot:int)->int:
	return floori(float(slot-START-int(Fronts[id].offset))/PERIOD)
static func starts(id:String,cycle:int)->int:
	return START+int(Fronts[id].offset)+cycle*PERIOD
static func seed_for(p:Dictionary,id:String,cycle:int)->int:
	return int(hash(str(p.get("adventure",{}).get("seed",1))+":"+id+":"+str(cycle))) & 0x7fffffff
static func normalize(p:Dictionary)->void:
	var raw:Variant=p.get("politics",{})
	var data:Dictionary=raw if raw is Dictionary else {}
	var kept:Dictionary={}
	for id in Fronts:
		var prior:Variant=data.get(id,{})
		var old:Dictionary=prior if prior is Dictionary else {}
		var cycle:int=current_cycle(id,Cal.slot(p))
		var owner:int=clampi(int(old.get("owner",0)) if old.get("owner",0) is int or old.get("owner",0) is float else 0,0,1)
		var saved:int=clampi(int(old.get("cycle",-1)) if old.get("cycle",-1) is int or old.get("cycle",-1) is float else -1,-1,maxi(-1,cycle))
		var defeated:Array=[]
		if old.get("defeated") is Array:
			for i in old.defeated:
				if i is int or i is float:
					var n:int=int(i)
					if n in [0,1,2] and n not in defeated:defeated.append(n)
		kept[id]={"owner":owner,"cycle":saved,"defeated":defeated,"resolved":bool(old.get("resolved",false)),"victories":clampi(int(old.get("victories",0)) if old.get("victories",0) is int or old.get("victories",0) is float else 0,0,1000000),"last":str(old.get("last","")).left(100)}
		# No retroactive torrent of war events for old saves.
		if not data.has(id):kept[id].cycle=maxi(-1,cycle-1)
	p.politics=kept
static func advance(p:Dictionary)->Array[String]:
	var news:Array[String]=[]
	var now:int=Cal.slot(p)
	for id in Fronts:
		var r:Dictionary=p.politics[id]
		var cycle:int=current_cycle(id,now)
		if cycle<0:continue
		# Resolve missed battles in a bounded manner; the most recent outcome is preserved.
		if r.cycle>=0 and not r.resolved and now>starts(id,r.cycle):
			_resolve(p,id,false)
			news.append(r.last)
		if r.cycle<cycle:
			r.cycle=cycle
			r.defeated=[]
			r.resolved=false
			if now>starts(id,cycle):
				_resolve(p,id,false)
				news.append(r.last)
			else:news.append("Cerco iniciado: "+Fronts[id].name+".")
	return news
static func _resolve(p:Dictionary,id:String,hero:bool)->void:
	var r:Dictionary=p.politics[id]
	if r.resolved:return
	var defensive:bool=hero or posmod(seed_for(p,id,r.cycle)+r.defeated.size()*13,100)<45+r.defeated.size()*15
	if not defensive:r.owner=1-int(r.owner)
	r.resolved=true
	if hero:r.victories+=1
	r.last=Fronts[id].name+": "+Fronts[id].people[r.owner]+" mantêm o controle." if defensive else Fronts[id].name+": "+Fronts[id].people[r.owner]+" conquistaram o território."
static func active(p:Dictionary,id:String)->bool:
	var r:Dictionary=p.get("politics",{}).get(id,{})
	return not r.is_empty() and int(r.cycle)>=0 and not r.resolved and Cal.slot(p)==starts(id,r.cycle)
static func siege_for(p:Dictionary,map_id:String)->String:
	for id in Fronts:
		if active(p,id) and Fronts[id].cities[int(p.politics[id].owner)]==map_id:return id
	return ""
static func defeat(p:Dictionary,id:String,unit:int)->bool:
	if not active(p,id) or unit not in [0,1,2]:return false
	var r:Dictionary=p.politics[id]
	if unit in r.defeated:return false
	r.defeated.append(unit)
	if r.defeated.size()==3:
		_resolve(p,id,true)
		return true
	return false
static func market_factor(city:String,p:Dictionary)->float:
	for id in Fronts:
		if not city in Fronts[id].cities:continue
		var r:Dictionary=p.get("politics",{}).get(id,{})
		if r.is_empty():return 1.0
		if active(p,id):return 1.15
		if Fronts[id].cities[int(r.owner)]==city:return 0.95
		return 1.08
	return 1.0
static func routine(npc:Dictionary,slot:int)->String:
	var phase:int=posmod(slot+int(hash(str(npc.id)))%4,4)
	return ["Descanso","Trabalho","Passeio","Encontro ao anoitecer"][phase]
