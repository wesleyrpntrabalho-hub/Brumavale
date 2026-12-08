extends RefCounted
## Deterministic resident schedules and personal requests. No global NPC simulation
## or background threads; the active map animates a bounded number of residents.
const Cal=preload("res://game/world_calendar.gd")
const Chronicle=preload("res://game/world_chronicle.gd")
const Politics=preload("res://game/frontier_sim.gd")
const Population=preload("res://game/population_identity.gd")
const Age=preload("res://game/age_rules.gd")
const NONE=Vector2i(-1,-1)
const DIRECTIONS=[Vector2i.UP,Vector2i.LEFT,Vector2i.DOWN,Vector2i.RIGHT]
const WORK_TAGS={
	"guard":["vigília","vigia","quartel","muralha","sentinela","mirante","ponte","torre"],
	"artisan":["oficina","forja","bigorna","estaleiro","guincho","depósito","artesãos"],
	"merchant":["mercado","contrato","armazém","depósito","carga"],
	"robe":["arquivo","jardim","curandeir","observatório","relógio","memória","poço"],
	"sailor":["cais","canoa","barco","rede","farol","estaleiro","ponte"],
	"citizen":["praça","pátio","jardim","clareira","salão","mercado"]
}
const SHELTER=["abrigo","moradia","alojamento","câmara","casa","salão","palafita","jardim","pátio"]
const SOCIAL=["estalagem","taverna","taberna","fogueira","praça","mercado","pátio","salão","jardim","clareira"]
const SUPPLIES={"artisan":["wood","copper"],"robe":["herb","health"],"sailor":["fish","wood"],"merchant":["wood","herb"],"citizen":["wood","herb"],"guard":["health","wood"]}

static func point(entity:Dictionary)->Vector2i:
	return Vector2i(int(entity.get("x",-1)),int(entity.get("y",-1)))

static func dist(a:Vector2i,b:Vector2i)->int:
	return absi(a.x-b.x)+absi(a.y-b.y)

static func resident(npc:Dictionary)->bool:
	return npc.get("ambient_resident",false) and not npc.get("caravan",false) and not npc.has("localquest")

static func outfit(npc:Dictionary)->String:
	return str(npc.get("life",{}).get("outfit",npc.get("appearance",{}).get("outfit",Population.role_outfit(str(npc.get("city_role",npc.get("occupation","Morador"))),str(npc.get("kind","guide"))))))

static func hours(npc:Dictionary)->Vector2i:
	# Innkeepers and medical suppliers provide emergency service day and night.
	var role:=str(npc.get("city_role",npc.get("occupation",""))).to_lower()
	if str(npc.id) in ["vale_inn","vale_alchemist"] or "estalaj" in role or "curandeir" in role or "alquim" in role:return Vector2i(0,24)
	if "pesc" in role or "naveg" in role:return Vector2i(5,18)
	if "armeir" in role or "ferreir" in role or "forj" in role:return Vector2i(7,18)
	return Vector2i(6,20)

static func shop_open(npc:Dictionary,p:Dictionary)->bool:
	var shift:=hours(npc)
	var minute:=float(p.get("worldMinutes",480))
	return minute>=shift.x*60 and minute<shift.y*60

static func shop_hours(npc:Dictionary)->String:
	var shift:=hours(npc)
	return "24 horas" if shift==Vector2i(0,24) else "%02dh–%02dh"%[shift.x,shift.y]

static func settlement(map:Dictionary)->bool:
	return map.id=="village" or (map.get("town",false) and map.id!="home")

static func locations(map:Dictionary)->Array:
	return map.get("local_sites",map.get("features",[]) if map.id=="village" else []).filter(func(f):return f.kind in ["survey","local_site"])

static func _places(map:Dictionary)->Array:
	var result:Array=locations(map)
	# The original Vale inn is a genuine merchant location, not invented scenery.
	for n in map.get("npcs",[]):
		if n.id=="vale_inn" or str(n.get("city_role","")).to_lower().contains("estalaj"):
			result.append({"id":n.id,"name":"Estalagem de "+str(n.name),"x":n.x,"y":n.y})
		elif map.id=="village" and n.get("kind")=="merchant":
			result.append({"id":n.id,"name":str(n.get("city_role","Mercado"))+" · "+str(n.name),"x":n.x,"y":n.y})
	return result

static func _place(map:Dictionary,origin:Vector2i,tags:Array)->Dictionary:
	var best:Dictionary={}
	var score:=2147483647
	for f in _places(map):
		var matched:=false
		for tag in tags:
			if tag in str(f.name).to_lower():matched=true;break
		var d:=dist(origin,point(f))+(0 if matched else 30)
		if tags==SOCIAL and matched and ("estalagem" in str(f.name).to_lower() or "taverna" in str(f.name).to_lower()) and dist(origin,point(f))<=12:d-=5
		if d<score:score=d;best=f
	return best

static func plan(map:Dictionary,npc:Dictionary)->Dictionary:
	var pos:=point(npc)
	var job:=outfit(npc)
	var work:=_place(map,pos,WORK_TAGS.get(job,WORK_TAGS.citizen))
	var social:=_place(map,pos,SOCIAL)
	var shelter:=_place(map,pos,SHELTER)
	return {"home":pos,"work":point(work) if not work.is_empty() else pos,"workName":str(work.get("name",map.name)),"social":point(social) if not social.is_empty() else pos,"socialName":str(social.get("name",map.name)),"shelter":point(shelter) if not shelter.is_empty() else pos,"shelterName":str(shelter.get("name","pátio protegido"))}

static func schedule(npc:Dictionary,p:Dictionary,now:float)->Dictionary:
	var plan:Dictionary=npc.get("residentPlan",{})
	var phase:=posmod(Cal.slot(p),4)
	var job:=outfit(npc)
	var home:Vector2i=plan.get("home",point(npc))
	if npc.get("kind")=="merchant" and not resident(npc):
		return {"mode":"shop","goal":home,"label":"Atendendo · "+shop_hours(npc) if shop_open(npc,p) else "Fechado · "+shop_hours(npc)}
	if not resident(npc) and not npc.get("caravan",false):
		return {"mode":"post","goal":home,"label":"Vigia de posto" if job=="guard" else "Disponível para conversar"}
	if job=="guard":
		var step:=posmod(int(now/12.0)+int(npc.get("life",{}).get("phase",0)),4)
		var guard_goal:Vector2i=plan.get("work",home) if step%2==0 else home+DIRECTIONS[step]*4
		return {"mode":"patrol","goal":guard_goal,"label":"Ronda · "+str(plan.get("workName","vias locais"))}
	if phase==0:return {"mode":"rest","goal":home,"label":"Descansando perto de casa"}
	if phase==1:return {"mode":"work","goal":plan.get("work",home),"label":"Trabalho · "+str(plan.get("workName","bairro"))}
	if phase==2 and int(npc.get("life",{}).get("phase",0))%2==0:
		return {"mode":"work","goal":plan.get("work",home),"label":"Afazeres · "+str(plan.get("workName","bairro"))}
	if phase==3:return {"mode":"social","goal":plan.get("social",home),"label":"Encontro · "+str(plan.get("socialName","bairro"))}
	return {"mode":"social","goal":plan.get("social",home),"label":"Pausa · "+str(plan.get("socialName","bairro"))}

static func news(map:Dictionary,p:Dictionary)->String:
	if not Politics.siege_for(p,map.id).is_empty():return "Os vigias deram o alarme. Os moradores procuram abrigo enquanto durar a invasão."
	if not map.get("town",false):return "O tempo nas redondezas: "+str(Cal.NAMES.get(Cal.weather(map,p),"Estável"))+"."
	match Chronicle.phase(map.id,p):
		"shortage":return "Os estoques estão menores; o mercado sente a escassez de hoje."
		"caravan":return "A caravana trouxe mercadorias. Hoje há mais movimento nas rotas e nos pátios."
		_:return "O abastecimento está regular. "+str(Cal.NAMES.get(Cal.weather(map,p),"O tempo está estável"))+" nas ruas."

static func social_lines(map:Dictionary,p:Dictionary,a:Dictionary,b:Dictionary)->Array[String]:
	var weather:=Cal.weather(map,p)
	var trust:=int(p.get("localReputation",{}).get(map.id,0))
	if not Politics.siege_for(p,map.id).is_empty():return ["O alarme soou!","Vamos procurar abrigo."]
	if trust>=3:return ["O viajante ajudou nossa cidade.","É bom contar com aliados."]
	if map.get("town",false) and Chronicle.phase(map.id,p)=="shortage":return ["O estoque está baixo.","Precisamos dividir os suprimentos."]
	if map.get("town",false) and Chronicle.phase(map.id,p)=="caravan":return ["A caravana chegou!","Vamos conferir o mercado."]
	if weather in ["rain","storm","snow","ash"]:return ["O tempo está difícil.","Melhor terminar o trabalho cedo."]
	var topic:int=posmod(hash(str(a.id)+str(b.id)+str(Cal.slot(p))),3)
	match topic:
		0:return ["Como vai seu ofício?","Ainda tenho trabalho no bairro."]
		1:return ["Encontramo-nos ao anoitecer?","Sim, no ponto de encontro."]
		_:return ["Ouvi notícias da estrada.","Conte-me quando voltarmos."]

static func eligible(map:Dictionary,npc:Dictionary)->bool:
	return settlement(map) and resident(npc)

static func offer_ids(map:Dictionary,day:int)->Array[String]:
	var ids:Array[String]=[]
	for n in map.get("npcs",[]):
		if eligible(map,n):ids.append(str(n.id))
	var selected:Array[String]=[]
	if ids.is_empty():return selected
	var start:=posmod(day*3+hash(map.id),ids.size())
	for i in mini(3,ids.size()):selected.append(ids[(start+i)%ids.size()])
	return selected

static func find_npc(map:Dictionary,id:String)->Dictionary:
	for n in map.get("npcs",[]):
		if n.id==id:return n
	return {}

static func task(map:Dictionary,npc:Dictionary,day:int)->Dictionary:
	if npc.is_empty() or not eligible(map,npc):return {}
	var seed:int=posmod(hash(str(map.id)+":"+str(npc.id)+":"+str(day)),2147483647)
	var job:=outfit(npc)
	var req:Dictionary={"map":map.id,"npc":npc.id,"day":day,"giver":npc.name,"title":"Pedido de "+str(npc.name),"xp":7}
	var sites:Array=locations(map)
	var neighbors:Array=map.npcs.filter(func(n):return n.id!=npc.id and resident(n))
	# Duties shape the need. Every target is an existing interactive entity.
	if (job=="guard" or seed%3==0) and not sites.is_empty():
		var site:Dictionary=sites[seed%sites.size()]
		req.merge({"kind":"site","target":site.id,"targetName":site.name,"text":"Preciso de notícias de "+str(site.name)+". Confira o local e volte para me contar.","gold":10})
	elif seed%3==1 and not neighbors.is_empty():
		var other:Dictionary=neighbors[seed%neighbors.size()]
		req.merge({"kind":"talk","target":other.id,"targetName":other.name,"text":"Preciso combinar uma tarefa com "+str(other.name)+". Fale com essa pessoa e volte até mim.","gold":8})
	else:
		var choices:Array=SUPPLIES.get(job,SUPPLIES.citizen)
		var item:String=choices[seed%choices.size()]
		req.merge({"kind":"deliver","item":item,"count":1 if item=="health" else 2,"text":"Preciso de materiais para continuar meu ofício. Você pode ajudar?","gold":12})
	return req

static func active(p:Dictionary,maps:Dictionary)->Dictionary:
	var a:Dictionary=p.get("residentRequests",{}).get("active",{})
	if a.is_empty() or not maps.has(a.get("map","")):return {}
	var map:Dictionary=maps[a.map]
	var npc:=find_npc(map,str(a.get("npc","")))
	if npc.is_empty() or int(a.get("day",0))<int(p.worldDay)-2 or int(a.get("day",0))>int(p.worldDay):return {}
	var result:=task(map,npc,int(a.day))
	if not result.is_empty():result.progress=bool(a.get("progress",false))
	return result

static func normalize(p:Dictionary,maps:Dictionary)->void:
	var raw:Variant=p.get("residentRequests",{})
	var old:Dictionary=raw if raw is Dictionary else {}
	var done:Dictionary={}
	var previous:Variant=old.get("done",{})
	if previous is Dictionary:
		for id in maps:
			var value:Variant=previous.get(id,0)
			if settlement(maps[id]) and (value is int or value is float) and is_finite(float(value)) and int(value)==int(p.worldDay):done[id]=int(value)
	var record:Dictionary={}
	var a:Variant=old.get("active",{})
	if a is Dictionary and maps.has(a.get("map","")) and a.get("npc","") is String and (a.get("day",0) is int or a.get("day",0) is float) and is_finite(float(a.get("day",0))):
		var day:int=int(a.get("day",0))
		var map:Dictionary=maps[a.map]
		if day>=int(p.worldDay)-2 and day<=int(p.worldDay) and day>=1 and str(a.get("npc","")) in offer_ids(map,day) and not task(map,find_npc(map,str(a.get("npc",""))),day).is_empty():
			record={"map":a.map,"npc":a.npc,"day":day,"progress":a.get("progress",false)==true}
	p.residentRequests={"active":record,"done":done}
	if not record.is_empty() and int(done.get(record.map,0))==int(p.worldDay):p.residentRequests.active={}

static func ready(task:Dictionary,p:Dictionary)->bool:
	if task.is_empty():return false
	if task.kind=="deliver":return int(p.inventory.get(task.item,0))>=int(task.count)
	return bool(task.get("progress",false))

static func hint(task:Dictionary,p:Dictionary,items:Dictionary)->String:
	if task.is_empty():return ""
	if ready(task,p):return "Volte a "+str(task.giver)+" para concluir."
	if task.kind=="deliver":return "Entregue %s · %d/%d."%[items[task.item].name,mini(int(p.inventory.get(task.item,0)),int(task.count)),task.count]
	return ("Converse com " if task.kind=="talk" else "Confira ")+str(task.targetName)+"."
