extends RefCounted
## Safe settlements anchored to the approved regional atlas. New names are
## working city names, not declarations about rulers, religions or divine origins.
const B=preload("res://game/biomes.gd")
const D=preload("res://game/depths.gd")
const HUB="caravan_crossing"
const BIRTHPLACES={
	"human":"capital","sylvan":"arvendal","forgekin":"khazren","veiled":"veilhaven","tideborn":"harbor","astral":"asterion",
	"orc":"kragtor","goblin":"grimfenda","troll":"vargom","undead":"nexadria","dragonkin":"drakhar","demon":"noxaria"
}
# [name, regional anchor, race, climate, color, building style, local description]
const CITIES={
	"arvendal":["Arvendal","forest","sylvan","mist","#86b887","grove","Os jardins silvanos crescem entre árvores antigas."],
	"khazren":["Khazren","underrealm","forgekin","cave","#ba9c70","forge","Salões de pedra, oficinas e braseiros sob a montanha."],
	"veilhaven":["Refúgio do Véu","crypt","veiled","mist","#aa95c8","veil","Comunidade livre à margem das antigas criptas."],
	"asterion":["Asterion","sanctuary","astral","clear","#c6b9e5","star","Enclave de viajantes astrais e observadores do céu."],
	"kragtor":["Krag-Tor","forest","orc","clear","#8da66b","camp","Pátios murados, tendas e salões dos clãs orcs."],
	"grimfenda":["Grimfenda","cave","goblin","cave","#b4ad6c","mine","Galerias habitadas e mercados de minério."],
	"vargom":["Vargom","marsh","troll","rain","#73a49a","wetland","Aldeia elevada entre as águas e pedras do brejo."],
	"nexadria":["Nexádria","crypt","undead","cave","#b8a4c9","crypt","Uma cidade de mortos conscientes, distinta das criptas hostis."],
	"drakhar":["Drakhar","frosthold","dragonkin","snow","#a6c7db","ice","Fortaleza dos descendentes humanoides dos dragões."],
	"noxaria":["Noxária","eclipse","demon","ash","#bf897e","ash","Reduto habitado por demônios livres, entre as terras do Eclipse."]
}
const W=60
const H=42
const SKIN={"orc":"#789460","goblin":"#a1a35c","troll":"#638f84","undead":"#c5c5b9","dragonkin":"#788eaf","demon":"#b66e70"}

static func city_for(race:String)->String:
	return str(BIRTHPLACES.get(race,"capital"))

static func xy(p:Vector2i)->Dictionary:
	return {"x":p.x,"y":p.y}

static func fill(grid:Array,r:Rect2i,ch:String)->void:
	for y in range(r.position.y,r.end.y):
		for x in range(r.position.x,r.end.x): grid[y][x]=ch

static func building(grid:Array,x:int,y:int,w:int,h:int,stone:bool)->void:
	fill(grid,Rect2i(x,y,w,h), "#" if stone else "H")
	if not stone:
		fill(grid,Rect2i(x,y+h-1,w,1),"W")
		grid[y+h-1][x+w/2]="D"

static func resident(id:String,name:String,role:String,race:String,color:String,p:Vector2i,dialogue:String,merchant:bool=false)->Dictionary:
	return {"id":id,"name":name,"kind":"merchant" if merchant else "guide","race":race,"city_role":role,"color":color,"dialogue":dialogue,"skin":SKIN.get(race,"#c78662"),"x":p.x,"y":p.y}

static func passage(id:String,name:String,p:Vector2i,to:String,spawn:Vector2i)->Dictionary:
	return {"id":id,"kind":"passage","name":name,"x":p.x,"y":p.y,"to":to,"spawn":xy(spawn),"mode":"road","public":true}

static func settlement(id:String,spec:Array,world_pos:Array,hub:bool=false)->Dictionary:
	var race:String=spec[2]
	var style:String=spec[5]
	var grid:Array=[]
	for y in H:
		var row:Array=[]
		for x in W:
			var border:bool=x<1 or y<1 or x>=W-1 or y>=H-1
			row.append("#" if border else ("." if (x*31+y*17)%9!=0 else ","))
		grid.append(row)
	# Central plaza and wide, continuous roads. The old terrain atlas remains unchanged.
	fill(grid,Rect2i(2,19,W-4,5),":")
	fill(grid,Rect2i(28,2,5,H-4),":")
	fill(grid,Rect2i(23,16,15,11),":")
	var stone:bool=style in ["forge","mine","crypt","ice","ash"]
	if not hub:
		for pos in [Vector2i(5,5),Vector2i(17,5),Vector2i(38,5),Vector2i(49,5),Vector2i(5,29),Vector2i(17,29),Vector2i(38,29),Vector2i(49,29)]:
			building(grid,pos.x,pos.y,7 if style!="camp" else 6,6 if style!="mine" else 7,stone)
		match style:
			"grove","camp":
				for x in [3,14,25,35,46,57]:
					for y in [3,14,27,38]: grid[y][x]="T"
			"wetland":
				for y in [12,13,26,27]:
					for x in range(3,57):
						if x<25 or x>36: grid[y][x]="~"
				for x in [8,21,42,53]:
					for y in [12,13,26,27]: grid[y][x]="="
			"forge","mine","crypt","ice","ash":
				for x in [3,14,25,35,46,57]:
					for y in [13,27]: grid[y][x]="!" if style in ["forge","ash"] else "c"
			_:
				for x in [4,15,44,55]:
					for y in [13,27]: grid[y][x]="c"
	else:
		for x in [4,16,39,50]:
			building(grid,x,10,6,5,false)
			building(grid,x,29,6,5,false)
	var tiles:Array=[]
	for row in grid: tiles.append("".join(row))
	var color:String=spec[4]
	var map:Dictionary={"id":id,"name":spec[0],"city_name":spec[0],"subtitle":spec[6],"width":W,"height":H,"tiles":tiles,"start":xy(Vector2i(30,21)),
		"npcs":[],"enemies":[],"resources":[],"exits":[],"features":[],"zones":[],"town":true,"public_city":true,"home_race":race,
		"root_region":spec[1],"world_pos":world_pos.duplicate(),"theme":"cave" if style in ["forge","mine","crypt"] else "village","weather":spec[3],"tint":color,"color":color,
		"min_level":1,"max_level":1,"loot_tier":1,"base_width":W,"base_height":H,"base_enemy_count":0,"legacy_enemy_count":0,"biome":"safe","pawn_hp":400,"history":spec[6],"encounters":[]}
	var advisory:String="As caravanas levam ao Vale e a todas as cidades. A saída regional conduz a terras perigosas; veja o nível no Atlas."
	map.npcs.append(resident(id+"-guide","Guia de "+str(spec[0]),"Guia",race,color,Vector2i(27,18),advisory))
	map.npcs.append(resident(id+"-merchant","Mercador de "+str(spec[0]),"Mercador",race,color,Vector2i(34,24),"Suprimentos para sua viagem.",true))
	map.npcs.append(resident(id+"-guard","Vigia local","Guarda",race,color,Vector2i(26,24),"A cidade é um abrigo. As estradas de fora podem ser perigosas."))
	# District landmarks have no power rewards or level gate.
	var landmarks:Array=[["Praça central",Vector2i(30,17)],["Mercado",Vector2i(10,21)],["Bairro das moradias",Vector2i(47,21)],["Pátio norte",Vector2i(30,9)],["Pátio sul",Vector2i(30,33)]]
	var markers:Array=[]
	for i in landmarks.size():
		var item:Array=landmarks[i]
		var p:Vector2i=item[1]
		var mark:String=id+"-mark-"+str(i)
		markers.append(mark)
		map.features.append({"id":mark,"kind":"survey","name":item[0],"text":spec[6],"x":p.x,"y":p.y})
		map.zones.append({"name":item[0],"rect":[p.x-3,p.y-2,7,5],"center":xy(p),"marker":mark})
	var treasure:String=id+"-registry"
	map.features.append({"id":treasure,"kind":"chest","name":"Registro da cidade","x":32,"y":25,"requires":markers,"items":{},"gold":0,"xp":0})
	map.survey={"name":"Cartografia · "+str(spec[0]),"treasure":treasure,"elite":""}
	return map

static func decorate(maps:Dictionary)->void:
	for id in CITIES:
		var spec:Array=CITIES[id]
		maps[id]=settlement(id,spec,maps[spec[1]].world_pos)
	var hub_spec:Array=["Entreposto das Caravanas","village","human","clear","#bdab87","camp","Estradas protegidas entre os povos; ponto de viagem ao Vale."]
	maps[HUB]=settlement(HUB,hub_spec,maps.village.world_pos,true)
	var hub:Dictionary=maps[HUB]
	# Routes to existing settlements are public, but do not overwrite any original gate.
	var destinations:Array=["village","capital","harbor"]+CITIES.keys()
	for i in destinations.size():
		var id:String=destinations[i]
		var city:Dictionary=maps[id]
		var pair:Array[Vector2i]=D.pair(maps,city,city.start)
		assert(pair.size()==2,"Caravan entrance "+id)
		var p:=Vector2i(4+i*4,5)
		var arrive:=Vector2i(p.x,6)
		hub.exits.append({"x":p.x,"y":p.y,"to":id,"spawn":xy(pair[1])})
		city.features.append(passage(id+"-caravan","Caravana → Entreposto",pair[0],HUB,arrive))
		if not CITIES.has(id): continue
		var region:String=CITIES[id][1]
		var parent:Dictionary=maps[region]
		# Two-way local connection, near the old regional start. No terrain edits.
		var entry:Array[Vector2i]=D.pair(maps,parent,parent.start)
		assert(entry.size()==2,"Regional entrance "+id)
		var local:Array[Vector2i]=D.pair(maps,city,{"x":30,"y":35})
		assert(local.size()==2,"City regional gate "+id)
		parent.features.append(passage(region+"-to-"+id,"Estrada de "+city.name,entry[0],id,local[1]))
		city.features.append(passage(id+"-to-"+region,"Saída regional → "+parent.name,local[0],region,entry[1]))
