extends RefCounted
## Two overseas lands and an endgame conclave, each with a distinct topology.
const B=preload("res://game/biomes.gd")
const D=preload("res://game/depths.gd")
const H=preload("res://game/homelands.gd")
const DATA=[
	{"id":"auroral_reach","short":"auroral","name":"Altiplano de Aurélia","culture":"Clãs da Aurora","history":"Além do Mar de Inverno, os Clãs da Aurora erguem torres de cobre e juram proteger a memória coletiva. Seu antigo farol adoeceu após o Eclipse.","family":"ice","theme":"village","weather":"snow","level":45,"color":"#86b5be","species":["aurora_stag","glacial_fox","aurora_stag"],"boss":"aurora_stag","boss_name":"Cérvulo do Sol Frio","rooms":["Embarcadouro de cobre","Torres de gelo","Pomar da aurora","Círculo de juramentos","Farol adormecido"],"race":"astral","reward":"rune_light"},
	{"id":"saffron_coast","short":"saffron","name":"Continente de Saffra","culture":"Liga das Dunas Vermelhas","history":"Na outra margem do oceano, a Liga das Dunas cultiva jardins cercados por canais. A seca reacendeu a disputa entre as casas navegadoras.","family":"desert","theme":"village","weather":"sand","level":50,"color":"#c89a69","species":["saffron_sentinel","dune_lizard","saffron_sentinel"],"boss":"saffron_sentinel","boss_name":"O Guardião das Cisternas","rooms":["Cais dos navegantes","Jardim de açafrão","Canais vermelhos","Arquivo das casas","Cisterna do pacto"],"race":"forgekin","reward":"rune_fire"},
	{"id":"conclave","short":"conclave","name":"Conclave das Âncoras","culture":"Vigília transoceânica","history":"Aurélia e Saffra construíram um observatório comum sobre uma ilha sem bandeira. A Bruma possuiu seu autômato central, guardião do tratado.","family":"void","theme":"cave","weather":"ash","level":60,"color":"#a895c5","species":["conclave_oracle","void_larva","conclave_oracle"],"boss":"conclave_oracle","boss_name":"Oráculo das Três Âncoras","rooms":["Ponte oriental","Observatório rachado","Câmara dos registros","Salão das três casas","Trono do Oráculo"],"race":"human","reward":"rune_shadow"}
]
static func make_map(spec:Dictionary,back:Vector2i)->Dictionary:
	var id:String=spec.id
	var grid:Array=[]
	for y in 42:
		var row:Array=[]
		row.resize(64);row.fill("#");grid.append(row)
	# Different room sizes and routes, large walkable outdoor plazas and corridors.
	var rooms:Array[Rect2i]=[Rect2i(2,4,16,13),Rect2i(23,2,16,14),Rect2i(45,4,17,13),Rect2i(6,25,19,15),Rect2i(36,24,25,16)]
	if spec.short=="saffron":rooms=[Rect2i(2,4,16,13),Rect2i(3,25,17,15),Rect2i(24,12,17,15),Rect2i(44,3,18,14),Rect2i(43,25,18,15)]
	elif spec.short=="conclave":rooms=[Rect2i(2,4,16,13),Rect2i(23,3,16,13),Rect2i(45,4,17,13),Rect2i(24,23,16,16),Rect2i(44,24,18,16)]
	for room in rooms:D.carve(grid,room.position.x,room.position.y,room.size.x,room.size.y)
	for i in range(1,rooms.size()):
		var a:Vector2i=rooms[i-1].get_center();var b:Vector2i=rooms[i].get_center()
		D.carve(grid,mini(a.x,b.x),a.y-1,absi(a.x-b.x)+1,3)
		D.carve(grid,b.x-1,mini(a.y,b.y),3,absi(a.y-b.y)+1)
	# Regional terrain details avoid every marked cell and leave corridors open.
	for i in rooms.size():
		var room:Rect2i=rooms[i]
		for y in range(room.position.y+1,room.end.y-1):
			for x in range(room.position.x+1,room.end.x-1):
				if spec.short=="auroral":
					if (x+y*3)%11==0:grid[y][x]=","
					if x==room.position.x+1 and y%4==0:grid[y][x]="T"
				elif spec.short=="saffron":
					if (x+y)%6==0:grid[y][x]=":"
					if y==room.end.y-2 and x%3!=0:grid[y][x]="~"
				else:
					if x%5==0 and y%6==0:grid[y][x]=":"
					if x==room.position.x+1 and y%5==0:grid[y][x]="^"
	for i in rooms.size():
		var room:Rect2i=rooms[i]
		if spec.short!="conclave":
			for x in range(room.position.x+2,room.position.x+6):grid[room.position.y+1][x]="H"
		else:
			for x in [room.position.x+2,room.end.x-3]:grid[room.position.y+1][x]="c"
	var tiles:Array=[]
	for row in grid:tiles.append("".join(row))
	var m:Dictionary={"id":id,"name":spec.name,"subtitle":spec.culture,"width":64,"height":42,"tiles":tiles,"start":D.xy(Vector2i(5,10)),"npcs":[],"enemies":[],"resources":[],"exits":[D.stamp({"to":"harbor","spawn":D.xy(back)},Vector2i(2,10))],"theme":spec.theme,"color":spec.color,"tint":spec.color,"weather":spec.weather,"min_level":spec.level,"max_level":spec.level+15,"loot_tier":5 if spec.level<60 else 7,"world_pos":[8.6+DATA.find(spec)*.45,4.1],"floor":0,"root_region":"harbor","history":spec.history,"biome":spec.family,"features":[],"zones":[],"encounters":[],"base_width":64,"base_height":42,"base_enemy_count":0,"legacy_enemy_count":0,"explore_hint":spec.history,"continent":spec.short,"culture":spec.culture,"architecture":"ice" if spec.short=="auroral" else ("dune" if spec.short=="saffron" else "star")}
	m.pawn_hp=B.base_hp(m)
	var markers:Array=[]
	for i in rooms.size():
		var room:Rect2i=rooms[i];var center:Vector2i=room.get_center()
		var marker:String=id+"-mark-"+str(i)
		markers.append(marker)
		m.zones.append({"name":spec.rooms[i],"rect":[room.position.x,room.position.y,room.size.x,room.size.y],"center":D.xy(center),"marker":marker})
		m.features.append(D.stamp({"id":marker,"kind":"survey","name":spec.rooms[i],"text":spec.history},center))
		if i>0:
			for n in 2:
				var p:Vector2i=room.position+Vector2i(3+n*5,3)
				m.enemies.append(D.stamp({"id":id+"-pawn-"+str(i*2+n),"type":spec.species[(i+n)%3],"rank":"pawn","optional_encounter":true},p))
	if spec.short!="conclave":
		for i in 3:
			var roles:Array=["Cartógrafa","Guardião do pacto","Artesão"]
			var resident:Dictionary=H.resident(id+"-resident-"+str(i),["Yvara","Tarek","Solenne"][i] if spec.short=="auroral" else ["Sahir","Nadima","Farun"][i],roles[i],spec.race,spec.color,Vector2i(7+i*3,7),spec.history)
			resident.ambient_resident=true
			resident.appearance={"race":spec.race,"classId":["scout","guardian","mystic"][i],"skin":resident.skin,"tunic":spec.color,"hair":["#e6c9ae","#64503c","#9293a5"][i],"accent":["#e6bd6d","#91a4a5","#a8756c"][i],"hairStyle":["short","long","braid"][i],"outfit":["sailor","guard","robe"][i]}
			m.npcs.append(resident)
	var final:Rect2i=rooms[4]
	var guardian:Dictionary=D.stamp({"id":"era-"+spec.short+"-general","type":spec.boss,"rank":"general","optional_encounter":true,"encounter_name":spec.boss_name,"encounter_lore":spec.history},final.position+Vector2i(4,6))
	m.enemies.append(guardian);m.encounters.append(guardian)
	var treasure:String=id+"-relic"
	m.features.append(D.stamp({"id":treasure,"kind":"chest","name":"Memória de "+spec.culture,"requires":markers,"defeat":guardian.id,"items":{spec.reward:4,"greater_health":3},"gold":350,"xp":650},final.position+Vector2i(11,10)))
	m.survey={"name":"Expedição · "+spec.name,"treasure":treasure,"elite":guardian.id}
	if spec.short=="conclave":m.features.append(D.stamp({"id":"era-ending","kind":"era_ending","name":"Mesa do tratado"},final.position+Vector2i(13,5)))
	return m
static func decorate(maps:Dictionary)->void:
	var harbor:Dictionary=maps.harbor
	for i in DATA.size():
		var spec:Dictionary=DATA[i]
		var pair:Array[Vector2i]=D.pair(maps,harbor,harbor.zones[i].center)
		assert(pair.size()==2,"new continental route")
		var gate:Dictionary=D.passage("era-voyage-"+spec.short,"Travessia · "+spec.name,pair[0],spec.id,Vector2i(5,10))
		gate.secret=false
		gate.public=true
		gate.mode="boat"
		gate.era_chapter=2 if spec.short=="conclave" else 1
		harbor.features.append(gate)
		maps[spec.id]=make_map(spec,pair[1])
