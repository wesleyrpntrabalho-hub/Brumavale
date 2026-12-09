extends RefCounted
## 1.65: original regional atlas. Art only; all cells, spawn IDs and combat
## data remain in Content. Separate atlas pages keep mobile textures small.
const Props=preload("res://assets/world/art_v165/props.png")
const Architecture=preload("res://assets/world/art_v165/architecture.png")
const Surfaces=preload("res://assets/world/art_v165/surfaces.png")
const NPCs=preload("res://assets/world/art_v165/npcs.png")
const BestiaryA=preload("res://assets/world/art_v165/creatures_a.png")
const BestiaryB=preload("res://assets/world/art_v165/creatures_b.png")
const BestiaryC=preload("res://assets/world/art_v165/creatures_c.png")
const FAMILIES={"ice":0,"dune":1,"wetland":2,"grove":3,"ash":4,"forge":4,"crypt":4,"veil":4,"coast":5,"star":3,"ruins":3,"keep":3,"camp":3,"mine":4,"vale":3}
const ENEMIES_A=["wolf","thorn","treant","revenant","runeguard","colossus","shade","eclipse_guard","eclipse_lord","bog","spider","marsh_hydra","scorpion","raider","sand_wyrm","crystal_crawler","deep_knight","magma_colossus","sea_serpent","pirate","leviathan","frost_wolf","ice_golem","frost_drake","void_reaver","eclipse_mage","night_dragon","abyss_guard","void_beast","beast_king","winter_titan","echo_sprite","echo_guard","echo_keeper","ember_lizard","ember_golem"]
const ENEMIES_B=["ember_empress","amber_beetle","root_lurker","root_keeper","archive_wisp","star_sentry","tide_crawler","bone_sentinel","sepulcher_lord","glacial_spider","glacial_colossus","relic_guard","veil_serpent","root_worm","crystal_larva","wild_boar","mist_crow","giant_wasp","giant_leech","venom_toad","wandering_skeleton","chained_wraith","tomb_scarab","dune_lizard","ash_vulture","glacial_fox","frost_mite","tide_eel","salt_amphibian","ember_mite","void_larva","orc_warrior","orc_shaman","orc_archer","orc_champion","goblin_scout","goblin_alchemist","troll_warrior","troll_hunter","undead_necromancer","undead_lich","dragon_young"]
const ENEMIES_C=["dragon_drake","demon_servant","demon_herald","aurora_stag","saffron_sentinel","conclave_oracle"]
# Tile pages use 128x128 mirrored seamless swatches.
static var _surface_image:Image
static var _npc_source:Image
static var _tiles:Dictionary={}
static func family(map:Dictionary)->int:
	var style:String=str(map.get("architecture",""))
	var weather:String=str(map.get("weather","clear"))
	if weather=="snow":return 0
	if weather=="sand":return 1
	if weather=="coast":return 5
	if weather=="ash":return 4
	if style in FAMILIES:return FAMILIES[style]
	match str(map.get("biome","")):
		"ice":return 0
		"desert":return 1
		"marsh":return 2
		"volcano","void","ruins":return 4
		"coast":return 5
	if weather=="rain":return 2
	if weather=="storm":return 4
	return 3

static func original(map:Dictionary)->bool:
	return map.id in ["village","cave","home"]

static func map_surface(map:Dictionary,x:int,y:int,t:String)->int:
	if map.get("road_tiles",{}).has(Vector2i(x,y)) and t not in ["H","W","D","#","~","="]:
		return surface_index(map,":")
	return surface_index(map,t)

static func surface_index(map:Dictionary,t:String,exposed:bool=false)->int:
	var row:=family(map)
	var kind:=0
	if t=="~":
		if row==4 and not map.get("architecture","") in ["ash","forge"] and map.id!="volcano":return 14
		return [3,32,14,14,26,32][row]
	elif t=="=":kind=[5,5,3,5,4,3][row]
	elif t=="#":kind=[4,3,4,3,3,4][row]
	elif t in ["H","W","D"]:kind=[5,3,3,5,3,3][row]
	elif t==":":kind=[1,1,1,2,1,1][row]
	elif t in [",","*"]:kind=[2,2,1,1,5,5][row]
	elif t in ["x","o","c"]:kind=[4,4,4,3,4,4][row]
	elif t=="F":kind=[5,5,3,5,3,3][row]
	return row*6+kind

static func tile(index:int,x:int,y:int,deep:bool=false)->Image:
	var uv:=Vector2i(posmod(x,4)*32,posmod(y,4)*32)
	var key:=index*32+uv.y/32*4+uv.x/32+(16 if deep else 0)
	if _tiles.has(key):return _tiles[key]
	if _surface_image==null:
		_surface_image=Surfaces.get_image()
		_surface_image.convert(Image.FORMAT_RGBA8)
	var image:=_surface_image.get_region(Rect2i(Vector2i(index%6*128,index/6*128)+uv,Vector2i(32,32)))
	if deep:image.adjust_bcs(.65,1.0,1.0)
	_tiles[key]=image
	return image

static func clear_cache()->void:
	_tiles.clear()

static func architecture_row(map:Dictionary)->int:
	var style:String=map.get("architecture","")
	if style in ["keep"]:return 0
	if style in ["crypt"] or map.id in ["crypt","eclipse_ossuary","eclipse_vault","valdren_library"]:return 1
	if style in ["star","veil"] or map.id in ["sanctuary","conclave","valdren_observatory"]:return 2
	if style in ["forge","mine"] and map.id!="volcano":return 3
	return -1

static func prop_texture(index:int)->Texture2D:
	return Props if index<36 else Architecture

static func prop_cell(index:int)->Rect2:
	return cell(index if index<36 else index-36,160)

static func prop_index(map:Dictionary,t:String,seed:int)->int:
	var extra:=architecture_row(map)
	if extra>=0 and t in ["T","^","o","x","b","c"]:return 36+extra*6+(0 if t in ["T","^"] else (2 if t=="b" or t=="c" else 1))
	var row:=family(map)
	var kind:int={"T":0,"^":0,"b":2,"o":1,"c":1,"x":1,"!":2}.get(t,1)
	return row*6+kind

static func building_index(map:Dictionary,seed:int)->int:
	var extra:=architecture_row(map)
	return (36+extra*6 if extra>=0 else family(map)*6)+3+posmod(seed,3)

static func detail_index(map:Dictionary,row:int)->int:
	var extra:=architecture_row(map)
	return (36+extra*6 if extra>=0 else family(map)*6)+(2 if row in [8,12] else (1 if row in [10,14] else 2))

static func prop_size(index:int,seed:int)->Vector2:
	var size:Vector2=[Vector2(49,53),Vector2(31,26),Vector2(25,19),Vector2(80,70),Vector2(78,75),Vector2(77,65)][index%6]
	return size*(.9+float(seed%5)*.045) if index%6<3 else size

static func cell(index:int,pixels:int=128,cols:int=6)->Rect2:
	return Rect2(Vector2(index%cols*pixels,index/cols*pixels),Vector2(pixels,pixels))

static func enemy_art(kind:String)->Dictionary:
	var index:=ENEMIES_A.find(kind)
	if index>=0:return {"texture":BestiaryA,"rect":cell(index,112)}
	index=ENEMIES_B.find(kind)
	if index>=0:return {"texture":BestiaryB,"rect":cell(index,112)}
	index=ENEMIES_C.find(kind)
	if index>=0:return {"texture":BestiaryC,"rect":cell(index,112,3)}
	return {}

static func enemy_size(kind:String,boss:bool)->Vector2:
	const Identity=preload("res://game/creature_identity.gd")
	var size:float=Identity.magnify(kind)
	return Vector2(52,52)*size if boss else Vector2(39,39)*size

static func npc_index(map:Dictionary,npc:Dictionary,appearance:Dictionary)->int:
	var race:String=str(appearance.get("race",npc.get("race","human")))
	var role:String=str(appearance.get("outfit",npc.get("kind","citizen")))
	var office:String=str(npc.get("city_role",npc.get("occupation",""))).to_lower()
	var seed:=posmod(hash(str(npc.id)),97)
	match race:
		"sylvan":return {"robe":6,"guard":11,"artisan":9,"merchant":10}.get(role,7+seed%2)
		"forgekin":return {"guard":14,"merchant":16,"robe":15}.get(role,12 if "min" in office else 13 if role=="artisan" else 17)
		"demon":return 18 if role=="guard" else (20 if role=="merchant" else 19)
		"undead":return 22 if role=="guard" else (23 if role in ["merchant","artisan"] else 21)
		"orc":return 24 if role=="guard" else 25
		"goblin":return 26
		"troll":return 27
		"dragonkin":return 28 if role=="guard" else 29
		"tideborn":return 30 if role in ["sailor","citizen"] else 31
		"veiled":return 32
		"astral":return 33
	if family(map)==0:return 2 if role=="guard" else 34
	if family(map)==2 and role=="sailor":return 35
	if role in ["artisan","smith","armorer","miner"]:return 0
	if role=="guard":return 2
	if role in ["robe","scholar","priest","mage"]:return 3
	if role=="merchant":return 5
	return 1 if seed%2==0 else 4

# Local garment pigments follow the individual's existing customization. The
# detailed face, tools, outlines and skin of the painted template remain intact.
static func npc_image(index:int,appearance:Dictionary,source:Image=null)->Image:
	if _npc_source==null:
		_npc_source=NPCs.get_image()
		_npc_source.convert(Image.FORMAT_RGBA8)
	var image:=source if source!=null else _npc_source.get_region(Rect2i(cell(index,112)))
	image.convert(Image.FORMAT_RGBA8)
	var pigment:=Color.from_string(str(appearance.get("tunic","#6c6957")),Color("#6c6957"))
	var accent:=Color.from_string(str(appearance.get("accent","#b99a70")),Color("#b99a70"))
	for y in range(27,104):
		for x in 112:
			var c:=image.get_pixel(x,y)
			if c.a<.8 or c.s<.14 or c.v<.10 or c.v>.79:continue
			var saturated:=c.s>.31
			var neutral_brown:=c.h>.045 and c.h<.12
			if not saturated and not neutral_brown:continue
			var target:=pigment if x>22 and x<90 else accent
			var tint:=Color.from_hsv(target.h,lerpf(c.s,target.s,.52),c.v,c.a)
			var mix:=.26 if neutral_brown else .38
			image.set_pixel(x,y,c.lerp(tint,mix))
	return image

# Authored small garment ornaments, clipped to the existing opaque sprite.
# The same variant follows every pose. No changes to face, race or collision.
static func resident_detail(image:Image,appearance:Dictionary,variant:int)->void:
	var box:=image.get_used_rect()
	if not box.has_area():return
	var accent:=Color.from_string(str(appearance.get("accent","#b99a70")),Color("#b99a70"))
	var center:=box.position+Vector2i(roundi(box.size.x*(.42 if variant%2==0 else .58)),roundi(box.size.y*.51))
	var found:=false
	for dy in range(0,9):
		for dx in range(-5,6):
			var point:=center+Vector2i(dx,dy)
			if not Rect2i(Vector2i.ZERO,image.get_size()).has_point(point):continue
			if image.get_pixelv(point).a>.9 and image.get_pixelv(point).v>.19:
				center=point
				found=true
				break
		if found:break
	if not found:return
	# Diamond clasp, stitched bar, double button or patterned seam.
	var motifs:Array=[[Vector2i(0,-2),Vector2i(-2,0),Vector2i(0,0),Vector2i(2,0),Vector2i(0,2)],[Vector2i(-2,0),Vector2i(-1,0),Vector2i(0,0),Vector2i(1,0),Vector2i(2,0)],[Vector2i(-1,-2),Vector2i(0,-2),Vector2i(-1,2),Vector2i(0,2)],[Vector2i(-2,-2),Vector2i(-1,-1),Vector2i(0,0),Vector2i(1,1),Vector2i(2,2)]]
	for offset in motifs[posmod(variant,4)]:
		var p:Vector2i=center+offset
		if not Rect2i(Vector2i.ZERO,image.get_size()).has_point(p):continue
		var original:=image.get_pixelv(p)
		if original.a>.9:
			image.set_pixelv(p,original.lerp(accent.lightened(.20 if offset.y<0 else .02),.72))
