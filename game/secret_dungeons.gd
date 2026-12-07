extends RefCounted
## Two full optional dungeons, unique layouts, hazards, guardians and one-time treasure.
const B=preload("res://game/biomes.gd")
const D=preload("res://game/depths.gd")
const IDS=["verdant_sanctum","ashen_catacomb"]
const DATA=[
	{"id":"verdant_sanctum","parent":"forest","zone":4,"flag":"mystery-roots-2","name":"Santuário das Raízes Ocultas","gate":"Raiz entrelaçada","level":18,"theme":"village","weather":"mist","family":"forest","color":"#71966b","species":["giant_wasp","wild_boar","mist_crow"],"boss":"treant","boss_name":"O Coração Espinhal","story":"Um santuário esquecido protege sementes que sobreviveram ao Eclipse.","rooms":["Pátio dos brotos","Ninho silvestre","Poço da seiva","Galeria dos ramos","Coração do bosque"],"reward":{"wood":8,"rune_poison":3,"greater_health":2}},
	{"id":"ashen_catacomb","parent":"crypt","zone":2,"flag":"mystery-eclipse-2","name":"Catacumba da Cinza Real","gate":"Lápide partida","level":32,"theme":"cave","weather":"cave","family":"ruins","color":"#a98caa","species":["wandering_skeleton","tomb_scarab","chained_wraith"],"boss":"sepulcher_lord","boss_name":"O Rei das Cinzas","story":"Um sepulcro real foi escondido para proteger o último testemunho do Eclipse.","rooms":["Portão queimado","Ossário","Arcadas antigas","Altar do luto","Túmulo real"],"reward":{"silver_ore":5,"rune_light":3,"greater_mana":2}}
]
static func carve(grid:Array,r:Rect2i)->void:
	for y in range(r.position.y,r.end.y):
		for x in range(r.position.x,r.end.x):grid[y][x]="."
static func floor_map(spec:Dictionary,back:Vector2i)->Dictionary:
	var id:String=spec.id
	var grid:Array=[]
	for y in 30:
		var row:Array=[]
		row.resize(46);row.fill("#");grid.append(row)
	var rooms:Array[Rect2i]=[Rect2i(2,3,10,9),Rect2i(18,2,10,10),Rect2i(34,3,10,9),Rect2i(6,19,11,9),Rect2i(29,18,14,10)]
	if id=="ashen_catacomb":
		rooms=[Rect2i(2,3,10,9),Rect2i(2,19,10,9),Rect2i(18,10,10,10),Rect2i(34,3,10,9),Rect2i(34,19,10,9)]
		for r in [Rect2i(6,11,3,9),Rect2i(11,22,12,3),Rect2i(21,18,3,6),Rect2i(25,12,14,3),Rect2i(37,10,3,11)]:carve(grid,r)
	else:
		for r in [Rect2i(11,6,8,3),Rect2i(27,6,8,3),Rect2i(8,11,3,9),Rect2i(16,22,14,3),Rect2i(37,11,3,8)]:carve(grid,r)
	for room in rooms:carve(grid,room)
	var tiles:Array=[]
	for row in grid:tiles.append("".join(row))
	var start:=Vector2i(4,7)
	var m:Dictionary={"id":id,"name":spec.name,"subtitle":spec.story,"width":46,"height":30,"tiles":tiles,"start":D.xy(start),"npcs":[],"enemies":[],"resources":[],"exits":[D.stamp({"to":spec.parent,"spawn":D.xy(back)},Vector2i(2,7))],"theme":spec.theme,"color":spec.color,"tint":spec.color,"weather":spec.weather,"min_level":spec.level,"max_level":spec.level+6,"loot_tier":3 if spec.level<25 else 4,"world_pos":[1,2],"floor":-2,"root_region":spec.parent,"history":spec.story,"biome":spec.family,"features":[],"zones":[],"encounters":[],"base_width":46,"base_height":30,"base_enemy_count":0,"legacy_enemy_count":0,"explore_hint":"Registre cinco marcos, desative as armadilhas e enfrente o guardião da relíquia."}
	m.pawn_hp=B.base_hp(m)
	var markers:Array=[]
	for i in rooms.size():
		var room:Rect2i=rooms[i]
		var center:Vector2i=room.get_center()
		var marker:String=id+"-mark-"+str(i)
		markers.append(marker)
		m.zones.append({"name":spec.rooms[i],"rect":[room.position.x,room.position.y,room.size.x,room.size.y],"center":D.xy(center),"marker":marker})
		m.features.append(D.stamp({"id":marker,"kind":"survey","name":spec.rooms[i],"text":spec.story},center))
		for n in 2:
			var p:=room.position+Vector2i(2+n*4,2)
			m.enemies.append(D.stamp({"id":id+"-pawn-"+str(i*2+n),"type":spec.species[(i+n)%3],"rank":"pawn","optional_encounter":true},p))
	var r:Rect2i=rooms[1]
	m.features.append(D.stamp({"id":id+"-lever","kind":"switch","name":"Mecanismo antigo","flag":id+"-safe"},r.position+Vector2i(2,7)))
	for i in [2,3]:
		var room:Rect2i=rooms[i]
		m.features.append(D.stamp({"id":id+"-trap-"+str(i),"kind":"trap","name":"Espinhos da raiz" if id=="verdant_sanctum" else "Placa de cinzas","disabled_by":id+"-safe","damage":20 if spec.level<25 else 36},room.position+Vector2i(4,7)))
	var final_room:Rect2i=rooms[4]
	var general:Dictionary=D.stamp({"id":id+"-general","type":spec.boss,"rank":"general","optional_encounter":true,"encounter_name":spec.boss_name,"encounter_lore":spec.story},final_room.position+Vector2i(2,5))
	m.enemies.append(general);m.encounters.append(general)
	var relic:String=id+"-relic"
	m.features.append(D.stamp({"id":relic,"kind":"chest","name":"Relíquia de "+spec.name,"requires":markers,"defeat":general.id,"items":spec.reward,"gold":120 if spec.level<25 else 200,"xp":250 if spec.level<25 else 420},final_room.position+Vector2i(8,7)))
	m.survey={"name":"Expedição · "+spec.name,"treasure":relic,"elite":general.id}
	return m
static func decorate(maps:Dictionary)->void:
	for spec in DATA:
		var parent:Dictionary=maps[spec.parent]
		var pair:Array[Vector2i]=D.pair(maps,parent,parent.zones[spec.zone].center)
		assert(pair.size()==2,"secret entrance must be reachable")
		var entrance:Dictionary=D.passage(spec.id+"-gate",spec.gate,pair[0],spec.id,Vector2i(4,7))
		entrance.flag=spec.flag
		parent.features.append(entrance)
		maps[spec.id]=floor_map(spec,pair[1])
