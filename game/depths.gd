extends RefCounted
## Optional subterranean expedition, after the established world is decorated.
const B = preload("res://game/biomes.gd")
const IDS = ["echo_grotto","fracture_ways","silent_abyss"]
const DATA = [
	["Gruta dos Ecos","O som revela passagens esquecidas pelos mineiros.",12,17,"#719fba",["Pórtico dos Mineiros","Poço dos Ecos","Galeria Azul","Câmara das Estalactites","Ninho do Eco"],"Vigia dos Ecos"],
	["Veios da Fratura","Veios pulsantes atravessam rochas partidas.",18,24,"#aa86bd",["Fenda do Norte","Veio Partido","Câmara da Pressão","Pilares de Quartzo","Forja Soterrada"],"Carapaça da Fratura"],
	["Abismo Silencioso","As últimas lanternas de Valdren jazem no escuro.",25,32,"#668f9b",["Escada Morta","Vigília de Pedra","Poço sem Fundo","Arquivo Sepulto","Portão do Silêncio"],"Sentinela do Silêncio"],
]
const ROOM_X = [2,18,34,2,18,34]
const ROOM_Y = [2,2,2,19,19,19]
const CENTERS = [Vector2i(7,7),Vector2i(23,7),Vector2i(39,7),Vector2i(7,24),Vector2i(23,24),Vector2i(39,24)]

static func xy(p: Vector2i) -> Dictionary:
	return {"x":p.x,"y":p.y}

static func stamp(data: Dictionary,p: Vector2i) -> Dictionary:
	data.merge(xy(p))
	return data

static func carve(grid: Array, x: int,y: int,w: int,h: int) -> void:
	for row in range(y,y+h):
		for col in range(x,x+w): grid[row][col]="."

static func passage(id: String, name: String, p: Vector2i, to: String, spawn: Vector2i) -> Dictionary:
	return stamp({"id":id,"kind":"passage","name":name,"to":to,"spawn":xy(spawn),"mode":"crack","secret":true},p)

static func floor_map(i: int, previous: String, back: Vector2i) -> Dictionary:
	var id: String=IDS[i]
	var d: Array=DATA[i]
	var grid: Array=[]
	for y in 32:
		var row: Array=[]
		row.resize(48)
		row.fill("#")
		grid.append(row)
	for r in 6: carve(grid,ROOM_X[r],ROOM_Y[r],12,11)
	# Different loops and chokes on each level; all rooms remain connected.
	for y in [6,23]:
		carve(grid,13,y,6,3)
		carve(grid,29,y,6,3)
	for column in [[7,39],[7,23],[23,39]][i]:
		carve(grid,column-1,12,3,8)
	# Mineral pillars create alternate routes around room interiors.
	for r in 6:
		var p: Vector2i=CENTERS[r]+Vector2i(2 if (r+i)%2==0 else -2,-2)
		grid[p.y][p.x]="#"
		grid[p.y+1][p.x]="#"
	var tiles: Array=[]
	for row in grid: tiles.append("".join(row))
	var m: Dictionary={"id":id,"name":d[0],"subtitle":d[1],"width":48,"height":32,"tiles":tiles,"start":xy(Vector2i(4,7)),
		"npcs":[],"enemies":[],"resources":[],"exits":[stamp({"to":previous,"spawn":xy(back)},Vector2i(2,7))],
		"theme":"cave","tint":d[4],"color":d[4],"min_level":d[2],"max_level":d[3],"weather":"cave","loot_tier":2+i,
		"world_pos":[0,1],"floor":-4-i,"root_region":"cave","explore_hint":d[1]+" Registre os marcos e descubra a rota secreta.",
		"features":[],"zones":[],"base_width":48,"base_height":32,"base_enemy_count":0,"legacy_enemy_count":0,
		"biome":"caverns","history":B.REGIONS[id].story,"encounters":[]}
	m.pawn_hp=B.base_hp(m)
	var markers: Array=[]
	for r in 5:
		var room: int=[0,1,2,3,5][r]
		var mark: String=id+"-mark-"+str(r)
		markers.append(mark)
		var p: Vector2i=CENTERS[room]
		m.zones.append({"name":d[5][r],"rect":[ROOM_X[room],ROOM_Y[room],12,11],"center":xy(p),"marker":mark})
		m.features.append(stamp({"id":mark,"kind":"survey","name":d[5][r],"text":B.REGIONS[id].story},p))
	var switch_id: String=id+"-lever"
	m.features.append(stamp({"id":switch_id,"kind":"switch","name":"Alavanca de contenção","flag":id+"-safe"},Vector2i(25,25)))
	var trap_positions: Array=[Vector2i(15,7),Vector2i(31,24),Vector2i(31,7)]
	for n in 2:
		m.features.append(stamp({"id":id+"-trap-"+str(n),"kind":"trap","name":"Placa de desabamento","disabled_by":id+"-safe","damage":14+8*i},trap_positions[(i+n)%3]))
	m.features.append(stamp({"id":id+"-inscription","kind":"inscription","name":"Registro da expedição","text":"As placas cedem sob o peso. A alavanca aguarda na câmara central inferior; a saída continua livre. "+("A relíquia abre o retorno oculto ao Lago das Raízes." if i==2 else "Uma passagem na última câmara desce ainda mais.")},Vector2i(5,4)))
	var species: Array=B.REGIONS[id].species
	# Two inhabitants per room, away from exits and the landmarks.
	for r in 6:
		for n in 2:
			var p: Vector2i=Vector2i(ROOM_X[r]+3+n*5,ROOM_Y[r]+8)
			m.enemies.append(stamp({"id":id+"-pawn-"+str(r*2+n),"type":species[(r+n)%species.size()],"rank":"pawn","optional_encounter":true},p))
	var general: Dictionary=stamp({"id":id+"-general","type":species[0],"rank":"general","optional_encounter":true,"encounter_name":d[6],"encounter_lore":B.REGIONS[id].story},Vector2i(41,21))
	m.enemies.append(general)
	m.encounters.append(general)
	var treasure: String=id+"-relic"
	m.features.append(stamp({"id":treasure,"kind":"chest","name":"Relíquia de "+d[0],"requires":markers,"defeat":general.id,"items":{"iron_ore":4+i*2,"rune_fragment":2+i,"health":2},"gold":45+i*20,"xp":100+i*50},Vector2i(43,26)))
	m.survey={"name":"Cartografia · "+d[0],"treasure":treasure,"elite":general.id}
	if i<2:
		m.features.append(passage(id+"-descent","Fenda descendente",Vector2i(43,24),IDS[i+1],Vector2i(4,7)))
	return m

# Select a reachable open pair without occupying legacy objects or arrival points.
static func pair(maps: Dictionary,map: Dictionary,center: Dictionary) -> Array[Vector2i]:
	var used: Dictionary={B.point(map.start):true}
	for e in map.npcs+map.exits+map.features+map.resources+map.enemies: used[B.point(e)]=true
	for other in maps.values():
		for e in other.exits+other.features:
			if e.get("to","")==map.id: used[B.point(e.spawn)]=true
	var start: Vector2i=B.point(center)
	var queue: Array[Vector2i]=[start]
	var seen: Dictionary={start:true}
	var cursor:=0
	while cursor<queue.size():
		var p: Vector2i=queue[cursor]
		cursor+=1
		if B.walkable(map,p) and not used.has(p):
			for d in B.STEPS:
				var q: Vector2i=p+d
				if B.walkable(map,q) and not used.has(q): return [p,q]
		for d in B.STEPS:
			var q: Vector2i=p+d
			if B.walkable(map,q) and not seen.has(q):
				seen[q]=true
				queue.append(q)
	return []

static func decorate(maps: Dictionary) -> void:
	var lake: Dictionary=maps.root_lake
	var entrance:=pair(maps,lake,lake.zones[1].center)
	assert(entrance.size()==2,"Depths entrance must have a clear arrival")
	var gate:=passage("depths-rope","Poço dos Ecos",entrance[0],IDS[0],Vector2i(4,7))
	gate["tool"]="rope"
	gate["mode"]="rope"
	lake.features.append(gate)
	for i in IDS.size():
		maps[IDS[i]]=floor_map(i,"root_lake" if i==0 else IDS[i-1],entrance[1] if i==0 else Vector2i(42,24))
	var shortcut:=pair(maps,lake,lake.zones[4].center)
	assert(shortcut.size()==2,"Depths shortcut must have a clear arrival")
	var secret:=passage("depths-return","Portão do Silêncio",Vector2i(43,24),"root_lake",shortcut[1])
	secret["flag"]=IDS[2]+"-relic"
	maps[IDS[2]].features.append(secret)
	var reverse:=passage("depths-shortcut","Passagem do Silêncio",shortcut[0],IDS[2],Vector2i(42,24))
	reverse["flag"]=secret.flag
	lake.features.append(reverse)
