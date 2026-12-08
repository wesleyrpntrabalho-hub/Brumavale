extends RefCounted
## Regional roads, settlement identity and population. No base map tiles,
## existing NPC IDs, quest IDs or enemy spawns are replaced.
const H=preload("res://game/homelands.gd")
const B=preload("res://game/biomes.gd")
const D=preload("res://game/depths.gd")
const L=preload("res://game/living_world.gd")
const Identity=preload("res://game/city_identity.gd")
const Population=preload("res://game/population_identity.gd")
const Regional=preload("res://game/regional_economy.gd")
const STEPS=[Vector2i.UP,Vector2i.LEFT,Vector2i.DOWN,Vector2i.RIGHT]
# Dominant ancestry, optional neighbouring ancestry, architectural style.
const REGIONS={
	"village":["human","sylvan","vale"],"capital":["human","forgekin","keep"],"harbor":["tideborn","human","coast"],
	"cave":["goblin","forgekin","mine"],"forest":["sylvan","orc","grove"],"ruins":["human","veiled","ruins"],
	"crypt":["undead","veiled","crypt"],"marsh":["troll","tideborn","wetland"],
	"desert":["human","orc","dune"],"underrealm":["forgekin","goblin","forge"],
	"isles":["tideborn","human","coast"],"mountains":["dragonkin","forgekin","ice"],
	"frosthold":["dragonkin","forgekin","ice"],"sanctuary":["astral","sylvan","star"],
	"eclipse":["demon","veiled","ash"],"citadel":["demon","undead","ash"],"volcano":["forgekin","demon","forge"],
	"home":["human","sylvan","vale"]
}
const NEIGHBORS={"human":"forgekin","sylvan":"orc","orc":"sylvan","goblin":"forgekin","forgekin":"goblin","troll":"tideborn","tideborn":"human","undead":"veiled","veiled":"undead","astral":"sylvan","dragonkin":"forgekin","demon":"undead"}
# The colours are original regional materials, not replacement sprites.
const MATERIALS={
	"vale":["#846345","#a89874","#573e2d","Madeira e telha"],
	"keep":["#58616d","#b7a789","#594638","Pedra e ardósia"],
	"coast":["#486e78","#89a99e","#594a3a","Madeira naval"],
	"grove":["#3f6652","#9db77d","#564638","Casas entre raízes"],
	"camp":["#79523d","#c6a16b","#47362d","Couro, madeira e paliçadas"],
	"mine":["#655c42","#b5a05d","#564731","Oficinas escavadas"],
	"forge":["#504e58","#b08357","#42383b","Alvenaria e cobre"],
	"wetland":["#526853","#93b18a","#554938","Palafitas de madeira"],
	"crypt":["#504655","#a5a49b","#37313d","Mausoléus habitados"],
	"veil":["#56536e","#a591bf","#3c374f","Casas fechadas e tecido violeta"],
	"star":["#4b536f","#b6badb","#383a55","Observatórios de pedra"],
	"ice":["#46596f","#a3c8da","#353e55","Fortalezas de escamas e gelo"],
	"ash":["#593f47","#b47465","#34272e","Basalto e ferro vermelho"],
	"dune":["#91704c","#cfbc8b","#69533d","Arenito e tecidos"],
	"ruins":["#6c6865","#a7a18b","#494744","Pedra reaproveitada"]
}
const OFFSETS={"arvendal":Vector2(-0.35,-0.40),"kragtor":Vector2(0.42,0.32),"grimfenda":Vector2(-0.38,-0.35),"vargom":Vector2(0.40,-0.36),"asterion":Vector2(-0.36,0.40),"veilhaven":Vector2(-0.40,0.36),"nexadria":Vector2(0.38,-0.31),"khazren":Vector2(0.36,0.38),"drakhar":Vector2(0.40,-0.37),"noxaria":Vector2(0.40,0.38)}
const HABITATS={
	"cave":["mine_bat","cave_centipede","goblin_scout"],
	"forest":["wild_boar","wolf","giant_wasp"],
	"ruins":["wandering_skeleton","tomb_scarab","revenant"],
	"crypt":["undead_necromancer","wandering_skeleton","shade"],
	"marsh":["giant_leech","venom_toad","troll_warrior"],
	"desert":["dune_lizard","scorpion","ash_vulture"],
	"underrealm":["crystal_crawler","crystal_larva","root_worm"],
	"isles":["salt_amphibian","tide_eel","sea_serpent"],
	"mountains":["frost_wolf","glacial_fox","frost_mite"],
	"frosthold":["dragon_young","dragon_drake","frost_mite"],
	"sanctuary":["echo_sprite","echo_guard","chained_wraith"],
	"eclipse":["demon_servant","void_larva","demon_herald"],
	"citadel":["void_larva","void_beast","chained_wraith"],
	"volcano":["ember_mite","ember_lizard","ember_golem"]
}
const ROLES=["Habitante","Artesão","Caçador","Vigia","Lavrador","Viajante","Aprendiz","Morador","Carregador","Batedor"]
const DIALOGUES=["A estrada de pedra leva a outras terras. Respeite os limites da cidade.","As construções daqui protegem nossa gente do clima e das criaturas.","Os caçadores evitam as estradas patrulhadas quando procuram monstros.","Quem vem de longe encontra abrigo, desde que respeite os moradores.","Nem todos os povos seguem o mesmo costume. Conheça as cidades vizinhas."]

# Everyday occupations and local conversation, not canonical political history.
const CITY_CULTURE={
	"capital":[["Escrivão","Mensageira","Pedreiro","Caravaneira","Vigia da torre"],["Os sinais nas torres avisam quando uma caravana se aproxima.","O pátio reúne artesãos das estradas do Vale."]],
	"harbor":[["Pescadora","Navegador","Carpinteiro naval","Guardião do farol","Mergulhadora"],["As marés decidem quando os barcos partem.","O farol e os registros dos recifes mantêm nossos barcos longe dos rochedos."]],
	"arvendal":[["Cultivador","Tecelã de fibras","Guardião do bosque","Coletora de sementes"],["As raízes sustentam nossas casas. Não corte os galhos marcados.","As pontes deixam a água seguir seu curso pelo bosque."]],
	"kragtor":[["Armeiro","Treinadora","Curtidor","Vigia da paliçada","Batedora do clã"],["O pátio de treino fica aberto para quem respeita nossas regras.","As peles secam perto das forjas antes do frio."]],
	"khazren":[["Lapidadora","Ferreiro","Engenheira","Mineiro","Mestre de galerias"],["Ouça as pedras antes de trabalhar nas galerias.","O cobre é guardado longe do calor das bigornas."]],
	"grimfenda":[["Mecânica","Sucateiro","Avaliadora","Operador de guincho","Cobradora de fretes"],["Todo pedaço de metal pode virar uma ferramenta.","Nunca entre no fosso sem verificar as cordas do guincho."]],
	"vargom":[["Barqueira","Herbalista","Consertador de redes","Vigia dos canais"],["As casas ficam acima da água, mesmo quando o brejo cresce.","Siga as pontes; o fundo do canal esconde lama profunda."]],
	"nexadria":[["Memorialista","Restaurador","Vigia de relicários","Gravadora de inscrições"],["Preservar um nome é preservar uma lembrança.","As lamparinas ficam acesas junto às inscrições."]],
	"drakhar":[["Observador de ninhos","Forjadora de gelo","Cronista","Vigia do mirante","Guardião das escamas"],["Os dragões verdadeiros voam acima do mirante; somos povos diferentes.","As pontes frias exigem botas firmes e passo atento."]],
	"noxaria":[["Lapidadora de vidro","Forjador de basalto","Artesã de máscaras","Vigia da brasa"],["Quando a cinza sobe, cubra o rosto e procure abrigo.","O vidro e o basalto precisam esfriar devagar."]],
	"asterion":[["Cartógrafa celeste","Polidor de lentes","Relojoeira","Observador do zênite"],["As lentes apontam para sinais diferentes conforme a hora.","O relógio e os mapas precisam concordar."]],
	"veilhaven":[["Tecelã","Lanternista","Registrador","Vigia do pátio","Porteira"],["As lanternas nos guiam pelos pátios estreitos.","Quem procura abrigo pode perguntar pelos registros de nomes."]]
}

static func point(e:Dictionary)->Vector2i:
	return Vector2i(e.x,e.y)

static func occupied(m:Dictionary)->Dictionary:
	var result:Dictionary={}
	for e in m.npcs+m.enemies+m.resources+m.features+m.exits: result[point(e)]=true
	return result

# A path search respecting the same blocked terrain and entrances as the game.
static func reachable(m:Dictionary,start:Vector2i,blocked:Dictionary,goal:Vector2i=Vector2i(-1,-1))->Dictionary:
	var previous:Dictionary={start:start}
	var queue:Array[Vector2i]=[start]
	var head:=0
	while head<queue.size():
		var p:=queue[head]
		head+=1
		if p==goal: break
		for d in STEPS:
			var q:Vector2i=p+d
			if not previous.has(q) and B.walkable(m,q) and (q==goal or not blocked.has(q)):
				previous[q]=p
				queue.append(q)
	return previous

static func closest(cells:Dictionary,aim:Vector2i,used:Dictionary)->Vector2i:
	var best:=Vector2i(-1,-1)
	var distance:=2147483647
	for p:Vector2i in cells:
		if used.has(p): continue
		var score:int=(p-aim).length_squared()
		if score<distance:
			best=p
			distance=score
	return best

static func regional_entrance(maps:Dictionary,parent:Dictionary,city:String)->Array[Vector2i]:
	# Distinct quarters in the expanded terrain, reachable from the old core.
	var offset:Vector2=OFFSETS[city]
	var aim:=Vector2i(roundi(parent.width*(0.63+offset.x*0.32)),roundi(parent.height*(0.50+offset.y*0.53)))
	var blocked:=occupied(parent)
	var cells:=reachable(parent,point(parent.start),blocked)
	var used:=blocked.duplicate()
	for other in maps.values():
		for e in other.exits+other.features:
			if e.get("to","")==parent.id: used[point(e.spawn)]=true
	var p:=closest(cells,aim,used)
	if p.x<0: return []
	for d in STEPS:
		var q:Vector2i=p+d
		if cells.has(q) and not used.has(q): return [p,q]
	return D.pair(maps,parent,parent.start)

static func _mark_path(roads:Dictionary,tree:Dictionary,from:Vector2i,to:Vector2i)->void:
	var p:=to
	if not tree.has(p):
		var found:=false
		for d in STEPS:
			if tree.has(p+d):
				roads[p]=true
				p+=d
				found=true
				break
		if not found: return
	while p!=from:
		roads[p]=true
		p=tree[p]
	roads[from]=true

static func _roads(maps:Dictionary,m:Dictionary)->void:
	if (not REGIONS.has(m.id) and not m.get("public_city",false)) or m.id=="home": return
	var blocked:Dictionary=occupied(m)
	var points:Array[Vector2i]=[point(m.start)]
	for e in m.exits:
		if not maps[e.to].has("root_region") and e.to!="home":
			points.append(point(e))
	for e in m.features:
		if e.kind=="passage" and e.get("public",false): points.append(point(e))
	for other in maps.values():
		for e in other.exits+other.features:
			if e.get("to","")==m.id and (e in other.exits or e.get("public",false)) and (not other.has("root_region") or other.get("public_city",false)):
				points.append(point(e.spawn))
	var roads:Dictionary={}
	blocked.erase(points[0])
	var tree:=reachable(m,points[0],blocked)
	for target in points:
		_mark_path(roads,tree,points[0],target)
	m.road_tiles=roads

static func _resident(m:Dictionary,race:String,role:String,index:int,p:Vector2i)->void:
	var name:String=role+" "+L.RACES[race].name
	var dialogue:String=DIALOGUES[index%DIALOGUES.size()]
	if CITY_CULTURE.has(m.id):dialogue=CITY_CULTURE[m.id][1][index%CITY_CULTURE[m.id][1].size()]
	var n:=H.resident(m.id+"-local-"+str(index),name,role,race,L.RACES[race].color,p,dialogue)
	n["ambient_resident"]=true
	n["skin"]=L.RACES[race].get("skin",H.SKIN.get(race,"#c78662"))
	# Clothes vary naturally within the same ancestry.
	n.color=Color(n.color).darkened(0.13*(index%3)).to_html(false)
	m.npcs.append(n)

static func _population(m:Dictionary,dominant:String,neighbor:String,city:bool)->void:
	var used:=occupied(m)
	used[point(m.start)]=true
	var roads:Dictionary=m.get("road_tiles",{})
	for p in roads: used[p]=true
	for p in m.get("arrival_cells",[]): used[p]=true
	for e in m.npcs+m.features+m.resources+m.exits:
		for d in STEPS: used[point(e)+d]=true
	# Never place people on spawn/arrival squares; keep all exits and features accessible.
	var hard:=occupied(m)
	var connected:=reachable(m,point(m.start),hard)
	var candidates:Dictionary={}
	for p:Vector2i in connected:
		if not used.has(p):
			var open:=0
			for d in STEPS:
				if B.walkable(m,p+d) and not hard.has(p+d): open+=1
			if open>=3: candidates[p]=true
	# Keep residents and quest IDs, spread their actual anchor positions.
	var crowd_reserved:=used.duplicate()
	for n in m.npcs:
		for dx in range(-3,4):
			for dy in range(-3,4):
				if absi(dx)+absi(dy)<=3:crowd_reserved[point(n)+Vector2i(dx,dy)]=true
	var count:int=Identity.citizen_count(m.id) if city else 6
	var axes:Array=[Vector2(-0.75,-0.65),Vector2(-0.65,0.62),Vector2(0.7,-0.64),Vector2(0.65,0.64),Vector2(-0.7,0),Vector2(0.7,0)]
	var center:=Vector2i(m.width/2,m.height/2) if m.get("public_city",false) else point(m.start)
	var outposts:Array[Vector2i]=[]
	if not city:
		for f in m.features:
			if f.kind=="passage" and f.get("public",false): outposts.append(point(f))
		if not roads.is_empty():
			for aim in [Vector2i(m.width*2/3,m.height/3),Vector2i(m.width/2,m.height*2/3)]:
				var p:=closest(roads,aim,{})
				if p.x>=0: outposts.append(p)
	for i in count:
		var axis:Vector2=axes[i%axes.size()]
		var span:=Vector2(21,15) if m.get("public_city",false) else Vector2(14,10)
		var anchor:Vector2i=center
		if not outposts.is_empty() and i>=2: anchor=outposts[(i-2)%outposts.size()]
		var aim:=anchor+Vector2i(axis*span)+Vector2i((i/6)*2,(i%3)*2)
		var p:=closest(candidates,aim,crowd_reserved) if city else closest(candidates,aim,used)
		if p.x<0:p=closest(candidates,aim,used)
		while p.x>=0:
			var free:=0
			for d in STEPS:
				if B.walkable(m,p+d) and not hard.has(p+d): free+=1
			if free>=3: break
			candidates.erase(p)
			p=closest(candidates,aim,used)
		if p.x<0: break
		used[p]=true
		hard[p]=true
		crowd_reserved[p]=true
		for dx in range(-3,4):
			for dy in range(-3,4):
				if absi(dx)+absi(dy)<=3:crowd_reserved[p+Vector2i(dx,dy)]=true
		var race:String=neighbor if i==count-1 or (m.id=="forest" and i%3==0) else dominant
		var roles:Array=CITY_CULTURE[m.id][0] if CITY_CULTURE.has(m.id) else ROLES
		_resident(m,race,roles[i%roles.size()],i,p)
	m.dominant_race=dominant
	m.npc_races={}
	for n in m.npcs:
		m.npc_races[n.id]=n.get("race",dominant)

static func _lodges(m:Dictionary)->void:
	# Roadside shelters occupy existing blocked cells. No terrain/collision change.
	var roads:Dictionary=m.get("road_tiles",{})
	var used:=occupied(m)
	var candidates:Dictionary={}
	for p:Vector2i in roads:
		for dy in range(-6,7):
			for dx in range(-6,7):
				if abs(dx)+abs(dy)>6: continue
				var q:=p+Vector2i(dx,dy)
				if q.x<2 or q.y<2 or q.x>=m.width-2 or q.y>=m.height-2 or used.has(q): continue
				if m.tiles[q.y][q.x] in ["#","T","^","H","W","D","b","o","c","x","F"]: candidates[q]=true
	if candidates.is_empty():
		# Endgame dead ends like the caldera have only a short public road.
		# Reuse a blocked rock face beside an accessible part of the region.
		var open:=reachable(m,point(m.start),used)
		for p:Vector2i in open:
			for d in STEPS:
				var q:Vector2i=p+d
				if q.x<2 or q.y<2 or q.x>=m.width-2 or q.y>=m.height-2 or used.has(q): continue
				if m.tiles[q.y][q.x] in ["#","T","^","H","W","D","b","o","c","x","F"]: candidates[q]=true
	var lodges:Dictionary={}
	for aim in [Vector2i(m.width/3,m.height/3),Vector2i(m.width*2/3,m.height*2/3),point(m.start)+Vector2i(9,5)]:
		var p:=closest(candidates,aim,lodges)
		if p.x>=0: lodges[p]=true
	m.roadside_lodges=lodges

static func _local_habitats(m:Dictionary)->void:
	if not HABITATS.has(m.id): return
	var used:=occupied(m)
	used[point(m.start)]=true
	for p in m.get("arrival_cells",[]): used[p]=true
	var roads:Dictionary=m.get("road_tiles",{})
	for p:Vector2i in roads:
		for dy in range(-3,4):
			for dx in range(-3,4): used[p+Vector2i(dx,dy)]=true
	var connected:=reachable(m,point(m.start),occupied(m))
	var candidates:Dictionary={}
	for p:Vector2i in connected:
		if used.has(p): continue
		var free:=0
		for d in STEPS:
			if B.walkable(m,p+d) and not used.has(p+d): free+=1
		if free>=3: candidates[p]=true
	var count:=0
	for i in HABITATS[m.id].size():
		var aim:=Vector2i(int(m.width*(.66+.11*(i%2))),int(m.height*(.3+.24*i)))
		var p:=closest(candidates,aim,used)
		if p.x<0: continue
		used[p]=true
		m.enemies.append({"id":"habitat-"+m.id+"-"+str(i),"type":HABITATS[m.id][i],"x":p.x,"y":p.y,"rank":"pawn","optional_encounter":true})
		count+=1
	m.territory_spawn_count=count
	m.race_spawn_count=int(m.get("race_spawn_count",0))+count

static func _set_tile(m:Dictionary,x:int,y:int,t:String)->void:
	var row:String=m.tiles[y]
	m.tiles[y]=row.substr(0,x)+t+row.substr(x+1)

static func _shape_houses(m:Dictionary,style:String)->void:
	var width:=6 if style=="camp" else 7
	var height:=7 if style=="mine" else 6
	for base in [Vector2i(5,5),Vector2i(17,5),Vector2i(38,5),Vector2i(49,5),Vector2i(5,29),Vector2i(17,29),Vector2i(38,29),Vector2i(49,29)]:
		for dy in height:
			for dx in width:
				var x:int=base.x+dx
				var y:int=base.y+dy
				if not m.tiles[y][x] in ["#","H","W","D"]: continue
				var corner:bool=dx in [0,width-1] and dy in [0,height-1]
				var trim:bool=(style in ["grove","wetland","star","veil","crypt"] and corner)
				if style=="grove" or style=="star": trim=trim or (dy==0 and dx in [1,width-2])
				if style=="camp": trim=(dy==0 and dx in [0,1,width-2,width-1]) or (dy==1 and dx in [0,width-1])
				if style=="ice": trim=dy in [1,height-2] and dx in [0,width-1]
				if style=="ash": trim=(dy==0 and dx%2==1) or (dy==height-2 and dx in [0,width-1])
				if style=="mine": trim=dy==0 and dx in [0,width-1]
				if trim:
					_set_tile(m,x,y,".")
				elif dy==height-1:
					_set_tile(m,x,y,"D" if dx==width/2 else "W")
				else:
					_set_tile(m,x,y,"H")

static func _city_content(m:Dictionary,race:String)->void:
	var used:=Identity.reserve(m)
	if not m.has("local_sites"):
		m.local_sites=[]
		for i in Identity.SITES[m.id].size():
			var site:Array=Identity.SITES[m.id][i]
			var pos:=Identity.place(m,Vector2i(site[1],site[2]),used)
			assert(pos.x>=0,"Local site "+m.id)
			var f:Dictionary={"id":m.id+"-site-"+str(i),"kind":"local_site","name":site[0],"text":site[3],"x":pos.x,"y":pos.y}
			m.features.append(f)
			m.local_sites.append(f)
	m.city_quests=[]
	var rows:Array=Identity.QUESTS[m.id]
	for i in rows.size():
		var row:Array=rows[i]
		var site:Dictionary=m.local_sites[row[3][0]]
		var pos:=Identity.place(m,point(site)+Vector2i(3,2),used,true)
		assert(pos.x>=0,"Quest giver "+m.id)
		var id:String=m.id+"-localquest-"+str(i)
		var n:=H.resident(id,row[1],"Missão",race,L.RACES[race].color,pos,row[2])
		n.localquest=id
		n.skin=L.RACES[race].get("skin",H.SKIN.get(race,"#c78662"))
		m.npcs.append(n)
		var q:Dictionary={"id":id,"map":m.id,"title":row[0],"npc":id,"intro":row[2],"steps":[],"gold":8+2*row[3].size(),"xp":12+3*row[3].size()}
		for j in row[3].size():
			var landmark:Dictionary=m.local_sites[row[3][j]]
			var task:Dictionary={"kind":"site","id":landmark.id,"name":landmark.name}
			# Special local craft puzzles use explicit choices, not combat.
			if i==0 and j==0 and m.id in ["asterion","khazren","vargom","noxaria","grimfenda"]:
				task.kind="puzzle"
				match m.id:
					"asterion": task.merge({"question":"A lente deve mirar o zênite ou o chão?","answers":["Zênite","Chão","Parede"],"correct":0})
					"khazren": task.merge({"question":"Como desobstruir a ventilação?","answers":["Fechar as aberturas","Liberar as entradas","Acender fogo no duto"],"correct":1})
					"vargom": task.merge({"question":"Qual água é mais segura?","answers":["Água da fenda","Água parada","Água filtrada"],"correct":2})
					"noxaria": task.merge({"question":"Qual filtro deve ser preparado para as cinzas?","answers":["Filtro de tecido fechado","Tecido rasgado","Sem filtro"],"correct":0})
					"grimfenda": task.merge({"question":"Qual peça precisa ser examinada antes de acionar o guincho?","answers":["A pintura","A engrenagem","A placa de preço"],"correct":1})
			q.steps.append(task)
		m.city_quests.append(q)
	for i in m.city_quests.size():
		if i%2==1:
			var other:Dictionary=m.npcs.filter(func(n):return n.id==m.city_quests[(i+1)%m.city_quests.size()].npc)[0]
			m.city_quests[i].steps.append({"kind":"talk","id":other.id,"name":other.name})

static func decorate(maps:Dictionary)->void:
	# Connect each city to its own geographically appropriate frontier.
	for id in H.CITIES:
		var city:Dictionary=maps[id]
		var parent:Dictionary=maps[H.CITIES[id][1]]
		var entry:=regional_entrance(maps,parent,id)
		assert(entry.size()==2,"Regional entrance "+id)
		var local:=D.pair(maps,city,city.get("gate_hint",{"x":30,"y":35}))
		assert(local.size()==2,"City regional gate "+id)
		parent.features.append(H.passage(parent.id+"-to-"+id,"Estrada de "+city.name,entry[0],id,local[1]))
		city.features.append(H.passage(id+"-to-"+parent.id,"Portão → "+parent.name,local[0],parent.id,entry[1]))
		var offset:Vector2=OFFSETS[id]
		city.world_pos=[parent.world_pos[0]+offset.x,parent.world_pos[1]+offset.y]
	# Mark traffic routes before adding population.
	for id in maps:
		var m:Dictionary=maps[id]
		m.arrival_cells=[]
		for other in maps.values():
			for e in other.exits+other.features:
				if e.get("to","")==id: m.arrival_cells.append(point(e.spawn))
		if Identity.PLANS.has(id):
			_city_content(m,m.get("home_race",REGIONS.get(id,["human"])[0]))
		_roads(maps,m)
	for id in maps:
		var m:Dictionary=maps[id]
		var city:bool=id in H.BIRTHPLACES.values() or id=="village" or id==H.HUB
		var spec:Array=[]
		if H.CITIES.has(id):
			var c:Array=H.CITIES[id]
			spec=[c[2],NEIGHBORS[c[2]],c[5]]
		elif id==H.HUB: spec=["human","tideborn","camp"]
		elif REGIONS.has(id): spec=REGIONS[id]
		if spec.is_empty(): continue
		if H.CITIES.has(id) and not m.get("redesigned_city",false): _shape_houses(m,spec[2])
		m.architecture=spec[2]
		m.architecture_material=MATERIALS[spec[2]][3]
		_population(m,spec[0],spec[1],city)
		if Regional.CULTURES.has(id):
			var market:Dictionary=Regional.CULTURES[id]
			m.regional_market=market
			for i in m.npcs.size():
				if m.npcs[i].id!=market.merchant:continue
				m.npcs[i]=m.npcs[i].duplicate(true)
				if not market.merchant_name.is_empty():m.npcs[i].name=market.merchant_name
				m.npcs[i].city_role="Mercador"
				m.npcs[i].color=spec_color(m)
		Population.decorate(m)
		if not city:
			_lodges(m)
			_local_habitats(m)
		m.local_fauna=[]
		for e in m.enemies:
			if not e.type in m.local_fauna: m.local_fauna.append(e.type)

	_regional_resources(maps)
	Identity.clear_cache()

static func spec_color(m:Dictionary)->String:
	return L.RACES[m.dominant_race].color

static func _regional_resources(maps:Dictionary)->void:
	# Nodes sit off the public roads; players may gather without blocking travel.
	for city in Regional.CULTURES:
		var spec:Dictionary=Regional.CULTURES[city]
		var m:Dictionary=maps[spec.source]
		var roads:Dictionary=m.get("road_tiles",{})
		var taken:=occupied(m)
		taken[point(m.start)]=true
		for p in m.get("arrival_cells",[]):taken[p]=true
		var candidates:Dictionary={}
		for p:Vector2i in roads:
			for d in STEPS:
				var q:Vector2i=p+d
				if B.walkable(m,q) and not taken.has(q) and not roads.has(q):
					var free:=0
					for off in STEPS:
						if B.walkable(m,q+off) and not taken.has(q+off):free+=1
					if free>=2:candidates[q]=true
		for i in 2:
			var aim:=Vector2i(m.width*(1+i)/3,m.height*(2-i)/3)
			var p:=closest(candidates,aim,taken)
			assert(p.x>=0,"Regional resource "+str(city))
			var node:Dictionary={"id":"regional-"+city+"-"+str(i),"x":p.x,"y":p.y,"kind":spec.kind,"tier":1,"amount":2,"cooldown":100,"material":spec.material,"name":spec.material_name,"color":spec.tint,"regional_city":city}
			m.resources.append(node)
			taken[p]=true
			candidates.erase(p)
		if not m.has("regional_resources"):m.regional_resources=[]
		m.regional_resources.append(spec.material)
