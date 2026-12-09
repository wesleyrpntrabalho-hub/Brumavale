extends RefCounted
const Residents=preload("res://game/resident_life.gd")
const Age=preload("res://game/age_rules.gd")
## A read-only journey planner. It never grants quests, reveals secret passages,
## triggers interactions, awards items or changes the underlying world.
const C=preload("res://game/content.gd")
const L=preload("res://game/living_world.gd")
const Lore=preload("res://game/living_rules.gd")
const Adventure=preload("res://game/adventure_director.gd")
const B=preload("res://game/biomes.gd")
const NONE=Vector2i(-1,-1)
const DIRECTIONS=["leste próximo","leste distante","sul","sudeste próximo","sudeste distante"]
const STATUS={"active":"Em curso","available":"Disponível","locked":"Bloqueada","complete":"Concluída"}

static func valid_id(id: String)->bool:
	if id in ["campaign","adventure","resident","rescue_return"]: return true
	var parts:=id.split(":",false,1)
	if parts.size()!=2: return false
	match parts[0]:
		"expedition": return C.QUESTS.has(parts[1])
		"story": return L.QUESTS.has(parts[1])
		"city": return not C.CITY_IDENTITY.quest(C.MAPS,parts[1]).is_empty()
		"survey", "travel": return C.MAPS.has(parts[1])
	return false

static func point(entity:Dictionary)->Vector2i:
	return Vector2i(int(entity.get("x",-1)),int(entity.get("y",-1)))

static func seen(player:Dictionary,map_id:String,p:Vector2i)->bool:
	return p!=NONE and player.get("discovered",{}).get(map_id,{}).has("%d,%d" % [floori(p.x/6.0),floori(p.y/6.0)])

static func _find(entries:Array,id:String)->Dictionary:
	for e in entries:
		if e.id==id: return e
	return {}

static func _entry(id:String,title:String,category:String,map_id:String,status:String,hint:String,level:int=1)->Dictionary:
	return {"id":id,"title":title,"category":category,"map":map_id,"status":status,"hint":hint,"level":level,"point":NONE,"kind":"","name":""}

static func _at(entry:Dictionary,entity:Dictionary,kind:String)->Dictionary:
	if not entity.is_empty():
		entry.point=point(entity)
		entry.kind=kind
		entry.name=str(entity.get("name",entry.title))
	return entry

static func _guide(entry:Dictionary,id:String)->Dictionary:
	return _at(entry,_find(C.MAPS[entry.map].npcs,id),"npc")

static func _feature(entry:Dictionary,state:Dictionary,id:String)->Dictionary:
	var f:=_find(C.MAPS[entry.map].features,id)
	if not f.is_empty() and seen(state.player,entry.map,point(f)) and not (f.get("secret",false) and not state.player.exploration.flags.get(id,false)):
		_at(entry,f,"feature")
	return entry

static func _hunt(entry:Dictionary,state:Dictionary,species:String="",boss:bool=false)->Dictionary:
	if state.mapId!=entry.map: return entry
	var nearest:Dictionary={}
	var best:=2147483647
	for e in state.enemies:
		if not e.alive or B.opt_in(e) or e.get("eventEnemy",false) or e.has("siegeFront") or e.get("aiSummoned",false) or state.get("possessions",{}).has(e.id): continue
		if not species.is_empty() and e.type!=species: continue
		if species.is_empty() and e.rank=="story": continue
		if boss and e.rank!="story": continue
		var p:=point(e)
		if not seen(state.player,entry.map,p): continue
		var delta:Vector2i=(p-point(state.player)).abs()
		var distance:int=delta.x+delta.y
		if distance<best:
			best=distance
			nearest=e
	if not nearest.is_empty():
		_at(entry,nearest,"hunt")
		entry.name=C.ENEMY_TYPES[nearest.type].name
	return entry

static func _loot(entry:Dictionary,state:Dictionary,item:String)->Dictionary:
	if state.mapId==entry.map:
		for loot in state.loot:
			if loot.items.has(item) and seen(state.player,entry.map,point(loot)):
				_at(entry,loot,"loot")
				entry.name=C.ITEMS[item].name
				break
	return entry

static func _campaign(state:Dictionary)->Dictionary:
	var q:Dictionary=state.quest
	var p:Dictionary=state.player
	var entry:=_entry("campaign",str(q.get("title","O selo da bruma")),"Campanha","village","active","Fale com a anciã.")
	match q.stage:
		"complete":
			entry.status="complete"
			entry.hint="O selo foi entregue. Brumavale está a salvo."
		"available": _guide(entry,"elder")
		"hunt":
			if q.kills>=3:
				entry.hint="Volte à anciã e receba a recompensa."
				_guide(entry,"elder")
			else:
				entry.map="cave"
				entry.hint="Derrote criaturas da Mina do Breu · %d/3." % q.kills
				_hunt(entry,state)
		"warden":
			if p.inventory.has("relic"):
				entry.hint="Leve o Selo de Brumavale à anciã."
				_guide(entry,"elder")
			else:
				entry.map="cave"
				entry.hint="Recolha o selo no espólio do Guardião." if q.bossDefeated else "Encontre e enfrente o Guardião da Bruma."
				if q.bossDefeated: _loot(entry,state,"relic")
				else: _hunt(entry,state,"warden",true)
	return entry

static func _expedition(state:Dictionary,map_id:String)->Dictionary:
	var q:Dictionary=C.QUESTS[map_id]
	var p:Dictionary=state.player
	var progress:Dictionary=state.quest.expeditions.get(map_id,{})
	var entry:=_entry("expedition:"+map_id,q.title,"Expedição",map_id,"available","Fale com o guia para aceitar.",q.level)
	if progress.is_empty():
		if p.level<q.level:
			entry.status="locked"
			entry.hint="Disponível no nível %d." % q.level
		else: _guide(entry,q.npc)
	elif progress.stage=="complete":
		entry.status="complete"
		entry.hint="Expedição concluída."
	else:
		entry.status="active"
		if int(progress.kills)<int(q.count):
			entry.hint="Derrote %s · %d/%d." % [C.ENEMY_TYPES[q.kill_type].name,progress.kills,q.count]
			_hunt(entry,state,q.kill_type)
		elif not p.inventory.has(q.token):
			entry.hint="Obtenha o troféu de %s." % C.ENEMY_TYPES[q.boss].name
			_loot(entry,state,q.token)
			if entry.point==NONE: _hunt(entry,state,q.boss,true)
		else:
			entry.hint="Troféu obtido. Volte ao guia para concluir."
			_guide(entry,q.npc)
	return entry

static func _story(state:Dictionary,id:String)->Dictionary:
	var q:Dictionary=L.QUESTS[id]
	var p:Dictionary=state.player
	var progress:Dictionary=p.get("sideQuests",{}).get(id,{})
	var entry:=_entry("story:"+id,q.title,"História",q.map,"available","Converse com o habitante.",q.level)
	if progress.is_empty():
		if p.level<q.level:
			entry.status="locked"
			entry.hint="Disponível no nível %d." % q.level
		else: _guide(entry,q.npc)
		return entry
	var branch:Dictionary=q[progress.branch]
	entry.detail=branch.title
	if progress.has("roll"):
		var roll:Dictionary=progress.roll
		entry.detail+=" · D20 %d + %d / CD %d · %s" % [roll.die,roll.bonus,roll.dc,"Sucesso" if roll.success else "Falha; a história continua"]
	if progress.stage=="complete":
		entry.status="complete"
		entry.hint=branch.ending
		return entry
	entry.status="active"
	entry.hint=Lore.task_text(branch.task,p,progress,C.ITEMS,C.ENEMY_TYPES,C.MAPS)
	if Lore.task_ready(branch.task,p,progress):
		entry.hint="Objetivo cumprido. Retorne ao habitante."
		_guide(entry,q.npc)
		return entry
	var task:Dictionary=branch.task
	match task.kind:
		"hunt":
			entry.map=task.map
			_hunt(entry,state,task.species)
		"survey":
			entry.map=task.map
			_feature(entry,state,task.marker)
		"deliver":
			# No fabricated material source or automatic purchase.
			entry.map=""
			entry.hint+=". Reúna os materiais antes de retornar."
	return entry

static func _survey(state:Dictionary,map_id:String)->Dictionary:
	var m:Dictionary=C.MAPS[map_id]
	var p:Dictionary=state.player
	var flags:Dictionary=p.exploration.flags
	var e:=_entry("survey:"+map_id,m.survey.name,"Exploração",map_id,"available","Registre os cinco marcos.")
	if flags.get(m.survey.treasure,false):
		e.status="complete"
		e.hint="Relíquia coletada."
		return e
	if not p.discovered.has(map_id):
		e.status="locked"
		e.hint="Visite esta região para iniciar a exploração."
		if m.has("root_region"):
			e.title="Exploração de um local oculto"
			e.map=""
			e.hint="Descubra a passagem durante suas aventuras."
		return e
	var count:=0
	var pending:Dictionary={}
	var index:=0
	for i in range(m.zones.size()):
		var zone:Dictionary=m.zones[i]
		if flags.get(zone.marker,false): count+=1
		elif pending.is_empty():
			pending=zone
			index=i
	if count>0: e.status="active"
	if not pending.is_empty():
		e.hint="Marcos %d/5 · explore o setor %s." % [count,DIRECTIONS[index] if index<DIRECTIONS.size() else "não explorado"]
		_feature(e,state,pending.marker)
	elif not str(m.survey.elite).is_empty() and not flags.get("defeat:"+str(m.survey.elite),false):
		e.hint="Marcos 5/5 · derrote o vigia regional."
		var enemy:=_find(state.enemies if state.mapId==map_id else m.enemies,m.survey.elite)
		if not enemy.is_empty() and seen(p,map_id,point(enemy)):
			_at(e,enemy,"hunt")
			e.name="Vigia regional"
	else:
		e.hint="Marcos 5/5 · procure a relíquia no último setor."
		_feature(e,state,m.survey.treasure)
	return e

static func _travel(state:Dictionary,map_id:String)->Dictionary:
	var m:Dictionary=C.MAPS[map_id]
	var p:Dictionary=state.player
	var e:=_entry("travel:"+map_id,"Viagem a "+m.name,"Destino livre",map_id,"available","Viaje até a região escolhida.",m.min_level)
	if (map_id=="home" and not p.get("house",false)) or (m.has("root_region") and not m.get("public_city",false) and not p.discovered.has(map_id)):
		e.status="locked"
		e.hint="Descubra ou desbloqueie este local antes de traçar a rota."
	elif state.mapId==map_id:
		e.status="complete"
		e.hint="Você chegou ao destino."
	return e

static func entry(state:Dictionary,id:String)->Dictionary:
	if state.is_empty() or not valid_id(id): return {}
	if id=="campaign": return _campaign(state)
	if id=="rescue_return":
		var recovery:Dictionary=state.player.get("rescueReturn",{})
		if recovery.is_empty() or not C.MAPS.has(recovery.get("map","")):return {}
		var complete:bool=bool(recovery.get("complete",false))
		var result:=_entry(id,"Retornar ao local da queda","Resgate",str(recovery.map),"complete" if complete else "active","Você retornou ao local da queda." if complete else "Percorra o mapa até onde foi resgatado.")
		result.detail="Resgatado pelos curandeiros de "+str(C.MAPS[recovery.city].name)+". Seus itens continuam na mochila."
		return result if complete else _at(result,recovery,"death")
	if id=="resident":
		var request:=Residents.active(state.player,C.MAPS)
		if request.is_empty():return {}
		var result:=_entry("resident",request.title,"Pedido de morador",request.map,"active",Residents.hint(request,state.player,C.ITEMS))
		result.detail="Prazo: fim do dia %d · %d moedas · %d XP"%[int(request.day)+2,request.gold,request.xp]
		var map:Dictionary=C.MAPS[request.map]
		var npcs:Array=state.get("npcs",map.npcs) if state.mapId==request.map else map.npcs
		if Residents.ready(request,state.player) or request.kind=="deliver":return _at(result,_find(npcs,request.npc),"npc")
		if request.kind=="talk":return _at(result,_find(npcs,request.target),"npc")
		return _at(result,_find(map.features,request.target),"feature")
	if id=="adventure":
		var a:Dictionary=state.player.get("adventure",{}).get("active",{})
		if a.is_empty(): return {}
		var scene:Dictionary=Adventure.SCENES[a.kind]
		var e:=_at(_entry(id,scene.title,"Aventura emergente",a.map,"active",Adventure.stage_title(a)),Adventure.marker(a),"hunt" if a.stage=="combat" else "feature")
		match a.stage:
			"offer": e.detail=Adventure.fill(scene.intro,a)
			"site": e.detail="Investigue "+scene.site+"."
			"combat": e.detail="Enfrente a ameaça; você pode partir e voltar."
			"detour": e.detail=scene.failure+" Procure "+scene.detour+"."
			"return": e.detail="Retorne a "+a.name+" e decida o destino do achado."
		return e
	var parts:=id.split(":",false,1)
	match parts[0]:
		"expedition": return _expedition(state,parts[1])
		"story": return _story(state,parts[1])
		"city": return _local_quest(state,parts[1])
		"survey": return _survey(state,parts[1])
		"travel": return _travel(state,parts[1])
	return {}

static func _local_quest(state:Dictionary,id:String)->Dictionary:
	var q:=C.CITY_IDENTITY.quest(C.MAPS,id)
	if q.is_empty():return {}
	var progress:Dictionary=state.player.get("cityQuests",{}).get(id,{})
	var stage:String=progress.get("stage","available")
	var result:=_entry("city:"+id,q.title,"Missão local",q.map,stage,q.intro)
	if stage=="complete":result.hint="Concluída.";return result
	if stage=="active" and int(progress.step)<q.steps.size():
		var task:Dictionary=q.steps[progress.step]
		result.hint=("Converse com " if task.kind=="talk" else "Investigue ")+task.name+" · %d/%d"%[progress.step+1,q.steps.size()]
		return _at(result,_find(C.MAPS[q.map].npcs if task.kind=="talk" else C.MAPS[q.map].features,task.id),"npc" if task.kind=="talk" else "feature")
	if stage=="active":result.hint="Retorne para receber a recompensa."
	return _guide(result,q.npc)

static func catalog(state:Dictionary)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if state.is_empty(): return result
	for id in ["rescue_return","campaign","adventure","resident"]:
		var e:=entry(state,id)
		if not e.is_empty(): result.append(e)
	for id in C.QUESTS: result.append(_expedition(state,id))
	for id in L.QUESTS: result.append(_story(state,id))
	for id in C.MAPS:
		result.append(_survey(state,id))
		for q in C.MAPS[id].get("city_quests",[]): result.append(_local_quest(state,q.id))
	return result

static func current(state:Dictionary)->Dictionary:
	return entry(state,str(state.get("player",{}).get("trackedQuest","")))

# Suggest an ongoing quest without changing the player's pinned journey.
static func guidance(state:Dictionary)->Dictionary:
	var pinned:=current(state)
	if not pinned.is_empty() and pinned.status in ["active","available"]:return pinned
	var candidates:Array[Dictionary]=[]
	var player:Dictionary=state.player
	for id in player.get("cityQuests",{}):
		if player.cityQuests[id].get("stage","")=="active":candidates.append(entry(state,"city:"+str(id)))
	for id in player.get("sideQuests",{}):
		if player.sideQuests[id].get("stage","")=="active":candidates.append(entry(state,"story:"+str(id)))
	for id in state.quest.get("expeditions",{}):
		if state.quest.expeditions[id].get("stage","")=="hunt":candidates.append(entry(state,"expedition:"+str(id)))
	if state.quest.stage in ["hunt","warden"] or (state.mapId=="village" and state.quest.stage=="available"):
		candidates.append(entry(state,"campaign"))
	var personal:=entry(state,"resident")
	if not personal.is_empty():candidates.append(personal)
	var adventure:=entry(state,"adventure")
	if not adventure.is_empty() and adventure.status=="active":candidates.append(adventure)
	for candidate in candidates:
		if not candidate.is_empty() and candidate.status=="active" and candidate.map==state.mapId:return candidate
	for candidate in candidates:
		if not candidate.is_empty() and candidate.status=="active":return candidate
	return {}

static func _edges(map_id:String,p:Dictionary,allow_blocked:bool)->Array[Dictionary]:
	var edges:Array[Dictionary]=[]
	var m:Dictionary=C.MAPS[map_id]
	var flags:Dictionary=p.exploration.flags
	for gate in m.exits:
		if gate.to=="home" and not p.get("house",false): continue
		edges.append({"from":map_id,"to":gate.to,"point":point(gate),"kind":"gate","name":"Saída para "+C.MAPS[gate.to].name,"block":""})
	for f in m.features:
		if f.kind!="passage": continue
		# A passage is eligible only after being observed, or actually opened.
		if not f.get("public",false) and not flags.get(f.id,false) and (f.get("secret",false) or not seen(p,map_id,point(f))): continue
		var requirements:PackedStringArray=[]
		for key in ["tool","key"]:
			if f.has(key) and not p.inventory.has(f[key]): requirements.append(C.ITEMS[f[key]].name)
		if f.has("flag") and not flags.get(f.flag,false): requirements.append("resolver o mecanismo")
		if f.has("era_chapter") and Age.chapter(p)<int(f.era_chapter): requirements.append("progredir no Legado")
		if not requirements.is_empty() and not allow_blocked: continue
		edges.append({"from":map_id,"to":f.to,"point":point(f),"kind":"passage","name":f.name,"block":", ".join(requirements)})
	return edges

static func route(from:String,to:String,p:Dictionary,allow_blocked:bool=false)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if not C.MAPS.has(from) or not C.MAPS.has(to) or from==to: return result
	var prior:Dictionary={from:{}}
	var queue:Array[String]=[from]
	var head:=0
	while head<queue.size():
		var here:String=queue[head]
		head+=1
		if here==to:
			var node:=to
			while node!=from:
				var edge:Dictionary=prior[node]
				result.push_front(edge)
				node=edge.from
			return result
		for edge in _edges(here,p,allow_blocked):
			if prior.has(edge.to): continue
			prior[edge.to]=edge
			queue.append(edge.to)
	return result

static func plan(state:Dictionary,e:Dictionary)->Dictionary:
	var result:Dictionary={"steps":[],"next":{},"note":""}
	if e.is_empty() or e.status in ["locked","complete"]: return result
	if e.map.is_empty():
		result.note="Reúna os materiais durante a exploração."
		return result
	if e.map==state.mapId:
		if e.point!=NONE:
			result.next={"point":e.point,"kind":e.kind,"name":e.name,"block":""}
			result.note="Caminhe até o ponto da queda." if e.kind=="death" else "Objetivo nesta região. Aproxime-se e interaja manualmente."
		else: result.note="Objetivo nesta região. Explore os setores ainda ocultos."
		return result
	var steps:=route(state.mapId,e.map,state.player)
	if steps.is_empty(): steps=route(state.mapId,e.map,state.player,true)
	if steps.is_empty():
		result.note="Nenhuma rota conhecida. Descubra novas passagens no Atlas."
		return result
	result.steps=steps
	result.next=steps[0]
	result.note="Próxima passagem: "+str(steps[0].name)
	if not str(steps[0].block).is_empty(): result.note+=" · Falta: "+str(steps[0].block)
	return result
