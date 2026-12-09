extends RefCounted
## Original high-resolution presentation. Logical tile sizes and collision
## remain owned by Content and the original TileMapLayer, never by artwork.
const C = preload("res://game/content.gd")
const ArtDirection=preload("res://game/art_direction.gd")
const TERRAIN = preload("res://assets/world/visual/terrain.png")
const SCENERY = preload("res://assets/world/visual/scenery.png")
const HEROES = preload("res://assets/world/visual/heroes.png")
const MONSTERS = preload("res://assets/world/visual/monsters.png")
const ITEMS = preload("res://assets/world/visual/items.png")
const EQUIPMENT_CLASSIC = preload("res://assets/world/visual/equipment.png")
const EQUIPMENT = preload("res://assets/world/art_v166/inventory.png")
const EQUIPPED_MODERN=preload("res://assets/world/art_v166/equipped.png")
const INVENTORY_MODERN=EQUIPMENT
const PORTRAIT_ITEMS=preload("res://assets/world/art_v170/item_portraits.png")
const PORTRAIT_INDEX={"helm_3":0,"sword_5":1,"staff_7":2,"bow_5":3,"city_guard_shield":4,"warden_armor":5,"legs_3":6,"boots_1":7,"ring_3":8,"warden_amulet":9}
const GearAtlas=preload("res://game/equipment_atlas.gd")
const WAND_ICONS=preload("res://assets/ui/wand_icons.png")
const WAND_INDEX=["wand_starter","wand_crystal","wand_ember"]
const RELICS = preload("res://assets/world/visual/relics.png")
const RELIC_REGIONS=["caverns","forest","marsh","ruins","desert","ice","coast","volcano","void"]
const MONSTER_ROWS = [
	"mushling","rat","sentinel","warden","wolf","thorn","treant","revenant","runeguard","colossus","shade","eclipse_guard","eclipse_lord",
	"bog","spider","marsh_hydra","scorpion","raider","sand_wyrm","crystal_crawler","deep_knight","magma_colossus","sea_serpent","pirate",
	"leviathan","frost_wolf","ice_golem","frost_drake","void_reaver","eclipse_mage","night_dragon","abyss_guard","void_beast","beast_king",
	"winter_titan","echo_sprite","echo_guard","echo_keeper","ember_lizard","ember_golem","ember_empress","amber_beetle","root_lurker",
	"root_keeper","archive_wisp","star_sentry","tide_crawler","bone_sentinel","sepulcher_lord","glacial_spider","glacial_colossus","relic_guard","veil_serpent",
	"mine_bat","cave_centipede","root_worm","crystal_larva","wild_boar","mist_crow","giant_wasp","giant_leech","venom_toad","wandering_skeleton","chained_wraith","tomb_scarab","dune_lizard","ash_vulture","glacial_fox","frost_mite","tide_eel","salt_amphibian","ember_mite","void_larva","orc_warrior","orc_shaman","orc_archer","orc_champion","goblin_scout","goblin_alchemist","troll_warrior","troll_hunter","undead_necromancer","undead_lich","dragon_young","dragon_drake","demon_servant","demon_herald","aurora_stag","saffron_sentinel","conclave_oracle"
]
const ICON_KEYS = ["sword","bow","staff","dagger","axe","spear","crossbow","greatsword","shield","armor","head","legs","boots","ring","accessory","health","mana","torch","rope","shovel","key","ore","herb","wood","fish","material","quest","rune_fire","rune_ice","rune_lightning","rune_poison","rune_light","rune_shadow","rune_ward","antidote"]
const STONE_REGIONS = ["ruins","crypt","eclipse","citadel","frosthold","valdren_library","valdren_observatory","aurora_cistern","eclipse_ossuary","eclipse_vault","citadel_reliquary"]

const TALL_TERRAIN := "#HWD"
const ROOF_RIDGE_LIGHT := Color("a58d7b")
const ROOF_RIDGE_DEPTH := Color("39303d")
const ROOF_EAVE := Color("282632")
const ROOF_EAVE_LIGHT := Color("726071")
const WATER_SHALLOW := Color("315b59")
const WATER_BANK := Color("565948")
const WATER_UNDERCUT := Color("1a2c32")
const WATER_FOAM := Color("708f7e")

static var _tile_source: Image
static var _north_shadow: Image
static var _west_shadow: Image
static var _corner_shadow: Image


static func token(map: Dictionary, x: int, y: int) -> String:
	if x<0 or y<0 or x>=int(map.width) or y>=int(map.height): return "#"
	return map.tiles[y][x]

static func row(map: Dictionary, x: int,y: int) -> int:
	var t: String = token(map,x,y)
	var id: String = map.id
	var weather: String = map.get("weather","clear")
	var masonry: bool = id in STONE_REGIONS
	var cave: bool = map.get("theme","cave" if id=="cave" else "village")=="cave"
	match t:
		"#":
			var exposed: bool = token(map,x,y+1)!="#"
			return (13 if exposed else 12) if masonry else (11 if exposed else 10)
		"~": return 9
		"H": return 14
		"W": return 15
		"D": return 16
		"=": return 17
		"F": return 18
		":": return 21 if weather=="snow" else (5 if weather=="sand" else 2)
		",":
			if weather=="snow": return 6
			if weather=="sand": return 5
			if weather=="rain": return 8
			return 1
		"*": return 2
	if cave:
		if id in ["volcano"]: return 7
		if id in ["root_lake","root_vault","sanctuary"]: return 22
		if id in ["frosthold","frozen_depths"]: return 21
		return 4 if masonry else 3
	if map.get("architecture","")=="ash" and map.get("public_city",false): return 7
	match weather:
		"snow": return 6
		"sand": return 5
		"rain": return 8
		"coast": return 20
		"mist": return 19
	return 0

static func tile_index(x: int,y: int) -> int:
	return posmod(x * 37 + y * 83 + x*y*13,8)

const Territories=preload("res://game/territories.gd")
static var _architecture_cache:Dictionary={}
static func _regional_building(style:String,t:String,seed:int,tile_row:int)->Image:
	var key:=style+":"+t+":"+str(seed)
	if _architecture_cache.has(key): return _architecture_cache[key]
	var palette:Array=Territories.MATERIALS[style]
	var material:=Color(palette[0] if t=="H" else palette[1])
	var image:=_tile_source.get_region(Rect2i(seed*32,tile_row*32,32,32))
	for y in 32:
		for x in 32:
			var base:=image.get_pixel(x,y)
			var light:=base.get_luminance()
			var tint:=material.lightened(maxf(0.0,(light-.42)*.65)).darkened(maxf(0.0,(.42-light)*.9))
			image.set_pixel(x,y,Color(base.lerp(tint,.74),base.a))
	# Hand-pixeled regional materials: broad planes remain legible even in
	# the 16-pixel Android terrain profile. Collision still uses H/W/D.
	var accent:=Color(palette[1])
	var shadow:=Color(palette[2])
	var stone:=style in ["keep","crypt","star","ice","ash","forge","mine","ruins","dune"]
	if t=="H":
		var course:=8 if stone else 6
		for y in range(0,32,course):
			var height:=mini(course,32-y)
			var span:=12 if stone else 8
			var offset:=posmod(seed+int(y/course)*5,span)
			for x in range(-offset,32,span):
				var left:=maxi(0,x)
				var right:=mini(32,x+span)
				var width:=right-left
				if width<=0: continue
				var variation:=float(posmod(x*7+y*3+seed,5)-2)*.035
				var face:=material.lightened(maxf(0.0,variation)).darkened(maxf(0.0,-variation))
				image.fill_rect(Rect2i(left,y,width,height),face)
				image.fill_rect(Rect2i(left,y,width,1),face.lightened(.17))
				image.fill_rect(Rect2i(left,y+height-1,width,1),shadow.darkened(.12))
				if x>=0 and height>2:
					image.fill_rect(Rect2i(x,y+1,1,height-2),shadow)
					if width>3: image.fill_rect(Rect2i(x+1,y+2,1,height-3),face.lightened(.12))
				if width>=6 and height>=5:
					image.fill_rect(Rect2i(left+3,y+2,width-5,1),face.darkened(.11))
					image.set_pixel(left+2,y+height-2,face.lightened(.22))
		if style in ["ice","grove","wetland","dune"]:
			var deposit:=Color("#a9c4cf") if style=="ice" else (Color("#72805a") if style!="dune" else Color("#b4a27e"))
			for i in 5:
				var x:=posmod(seed*11+i*7,28)
				var y:=posmod(i*11+seed*3,30)
				image.fill_rect(Rect2i(x,y,4,2),deposit.lerp(material,.48))
		if style in ["forge","ash","star","veil"]:
			for x in [7,23]:
				image.fill_rect(Rect2i(x,0,2,32),shadow)
				image.fill_rect(Rect2i(x+2,0,1,32),accent.darkened(.14))
	elif t=="W":
		if stone:
			for y in range(0,32,8):
				var offset:=posmod(seed+int(y/8)*7,13)
				for x in range(-offset,32,13):
					var left:=maxi(0,x)
					var width:=mini(32,x+13)-left
					if width<=0: continue
					var face:=material.darkened(float(posmod(x+y+seed,4))*.055)
					image.fill_rect(Rect2i(left,y,width,8),shadow)
					image.fill_rect(Rect2i(left,y,width,6),face)
					image.fill_rect(Rect2i(left,y,width,1),face.lightened(.2))
					if x>=0: image.fill_rect(Rect2i(x,y,1,6),shadow)
					if width>5: image.fill_rect(Rect2i(left+3,y+3,width-5,1),face.darkened(.11))
			# Recessed windows on selected stone facade tiles, never a door.
			if seed%3!=1:
				for y in range(5,21):
					var width:=4+mini(6,maxi(0,y-5)*2)
					image.fill_rect(Rect2i(16-width/2-1,y,width+2,1),accent.lightened(.14) if y<8 else shadow)
					image.fill_rect(Rect2i(16-width/2,y,width,1),shadow.darkened(.36))
				var glass:=Color("#c0a160") if style in ["dune","forge","ash"] else (Color("#7aa8bc") if style in ["ice","star"] else accent.darkened(.14))
				image.fill_rect(Rect2i(12,10,3,8),glass.darkened(.28))
				image.fill_rect(Rect2i(17,10,3,8),glass.darkened(.28))
				image.fill_rect(Rect2i(13,10,1,7),glass)
				image.fill_rect(Rect2i(11,21,10,2),accent.lightened(.2))
		else:
			for x in range(0,32,8):
				var face:=material.darkened(float(posmod(x+seed,3))*.06)
				image.fill_rect(Rect2i(x,0,8,32),face)
				image.fill_rect(Rect2i(x,0,1,32),shadow)
				image.fill_rect(Rect2i(x+1,0,1,32),face.lightened(.2))
				for i in 3:
					var y:=posmod(seed*3+x+i*11,28)
					image.fill_rect(Rect2i(x+3,y,1,4),face.darkened(.18))
			for x in [2,27]:
				image.fill_rect(Rect2i(x,0,3,32),shadow)
				image.fill_rect(Rect2i(x,0,1,32),accent.darkened(.15))
			if seed%3!=1:
				image.fill_rect(Rect2i(9,7,14,13),shadow)
				image.fill_rect(Rect2i(10,8,12,10),shadow.darkened(.24))
				image.fill_rect(Rect2i(11,9,4,7),Color("#98774f").lerp(accent,.3))
				image.fill_rect(Rect2i(17,9,4,7),Color("#98774f").lerp(accent,.3))
				image.fill_rect(Rect2i(8,19,16,2),accent.lightened(.16))
			if style=="wetland":
				image.fill_rect(Rect2i(0,24,32,8),Color("#304947"))
				for x in [5,24]:
					image.fill_rect(Rect2i(x,22,4,10),shadow)
					image.fill_rect(Rect2i(x,23,1,9),accent.darkened(.1))
			image.fill_rect(Rect2i(0,22,32,2),shadow)
	elif t=="D":
		# Aged plank or iron gate with a real arched opening silhouette.
		for y in range(2,31):
			var width:=10+mini(10,maxi(0,y-2)*2)
			var x:=16-width/2
			image.fill_rect(Rect2i(x-2,y,width+4,1),shadow)
			image.fill_rect(Rect2i(x,y,width,1),material.darkened(.25))
			for plank in [10,15,20]:
				if plank>=x and plank<x+width:
					image.set_pixel(plank,y,shadow.darkened(.15))
					if plank+1<x+width: image.set_pixel(plank+1,y,material.lightened(.12))
		for y in [12,24]:
			image.fill_rect(Rect2i(6,y,20,2),shadow)
			image.fill_rect(Rect2i(7,y,18,1),shadow.lightened(.28))
			for x in [8,23]: image.set_pixel(x,y,accent.lightened(.2))
		image.fill_rect(Rect2i(18,17,3,3),shadow)
		image.set_pixel(18,17,accent.lightened(.36))
	_architecture_cache[key]=image
	return image

static func _road_stones(image:Image,p:Vector2i,seed:int)->void:
	# Paint only a narrow cobbled ribbon over the existing walkable terrain.
	var dark:=Color("#514e45")
	var stone:=Color("#8b8774")
	for y in [3,13,23]:
		for x in [5,16,25]:
			var offset:=Vector2i(x+(seed+y)%3-1,y+(seed+x)%2)
			image.fill_rect(Rect2i(p+offset,Vector2i(6,4)),dark)
			image.fill_rect(Rect2i(p+offset+Vector2i(1,0),Vector2i(4,2)),stone.lightened(float((x+y+seed)%3)*.08))

static func _lodge(image:Image,p:Vector2i,style:String)->void:
	var palette:Array=Territories.MATERIALS[style]
	var roof:=Color(palette[0])
	var wall:=Color(palette[1]).darkened(.24)
	var dark:=Color(palette[2])
	image.fill_rect(Rect2i(p+Vector2i(5,15),Vector2i(22,15)),dark)
	image.fill_rect(Rect2i(p+Vector2i(7,15),Vector2i(18,12)),wall)
	for i in 9:
		var width:int=8+i*2
		image.fill_rect(Rect2i(p+Vector2i((32-width)/2,5+i),Vector2i(width,2)),roof.lightened(float(8-i)*.035))
	image.fill_rect(Rect2i(p+Vector2i(12,19),Vector2i(8,11)),dark)
	image.fill_rect(Rect2i(p+Vector2i(9,17),Vector2i(3,3)),Color(palette[1]))
	image.fill_rect(Rect2i(p+Vector2i(22,17),Vector2i(3,3)),Color(palette[1]))

static func terrain_image(map: Dictionary, area := Rect2i(), pixels_per_tile:int=32,reworked:bool=true) -> Image:
	if area.size == Vector2i.ZERO:
		area = Rect2i(0, 0, map.width, map.height)
	if _tile_source == null:
		_tile_source = TERRAIN.get_image()
		_prepare_ground_shadows()
	if reworked and ArtDirection.active(map.id,"modern"):
		if pixels_per_tile==16:
			var compact:=Image.create(area.size.x*16,area.size.y*16,false,Image.FORMAT_RGBA8)
			for offset in range(0,area.size.y,4):
				var height:=mini(4,area.size.y-offset)
				var strip:=ArtDirection.paint(map,Rect2i(area.position+Vector2i(0,offset),Vector2i(area.size.x,height)))
				strip.resize(area.size.x*16,height*16,Image.INTERPOLATE_NEAREST)
				compact.blit_rect(strip,Rect2i(Vector2i.ZERO,strip.get_size()),Vector2i(0,offset*16))
			return compact
		return ArtDirection.paint(map,area)
	if pixels_per_tile==16:
		# Paint at original resolution in bounded strips, then sample exactly
		# as NEAREST on a full chunk would. Peak CPU image storage is much
		# smaller, with precisely the same output pixels and collision.
		var compact:=Image.create(area.size.x*16,area.size.y*16,false,Image.FORMAT_RGBA8)
		for offset in range(0,area.size.y,4):
			var height:=mini(4,area.size.y-offset)
			var strip:=_paint_terrain(map,Rect2i(area.position+Vector2i(0,offset),Vector2i(area.size.x,height)))
			strip.resize(area.size.x*16,height*16,Image.INTERPOLATE_NEAREST)
			compact.blit_rect(strip,Rect2i(Vector2i.ZERO,strip.get_size()),Vector2i(0,offset*16))
		return compact
	return _paint_terrain(map,area)


static func trim_caches()->void:
	# Regional artwork is reproducible; keep only the shared atlas/shadows.
	_architecture_cache.clear()
	ArtDirection.clear_terrain_cache()


const MATERIAL_ACCENTS={
	"forest":["#56734d","#97a879"],"marsh":["#344c42","#718d68"],"void":["#514665","#9382ad"],
	"ruins":["#484650","#9c9590"],"ice":["#4c6b89","#c6e0e9"],"volcano":["#583b3b","#c07a51"],
	"desert":["#6c5a42","#c7aa74"],"coast":["#495e60","#aabdb3"],"caverns":["#3f4b5c","#778f9f"],
}
static func _material_detail(image:Image,origin:Vector2i,cell:Vector2i,map:Dictionary,token_id:String)->void:
	if token_id not in [".",",","*"] or map.get("road_tiles",{}).has(cell):return
	var palette:Array=MATERIAL_ACCENTS.get(map.get("biome","safe"),[])
	if palette.is_empty():return
	var seed:=posmod(cell.x*73+cell.y*139+cell.x*cell.y*29,99)
	if seed%4!=0:return
	var x:=4+2*(seed%10)
	var y:=4+2*(posmod(seed*13,10))
	var dark:=Color(palette[0]);var light:=Color(palette[1])
	# Small chips, flakes, reeds and seams read at 16px as well as 32px.
	var point:=origin+Vector2i(x,y)
	image.fill_rect(Rect2i(point+Vector2i(2,2),Vector2i(6,2)),dark)
	image.fill_rect(Rect2i(point,Vector2i(6,2)),light.darkened(.12))
	image.fill_rect(Rect2i(point+Vector2i(2,-2),Vector2i(2,2)),light)
	if seed%3==0:image.fill_rect(Rect2i(point+Vector2i(-2,4),Vector2i(2,2)),dark)
	if map.get("biome","") in ["forest","marsh"]:
		image.fill_rect(Rect2i(point+Vector2i(2,-4),Vector2i(2,4)),dark)
		image.fill_rect(Rect2i(point+Vector2i(4,-4),Vector2i(2,2)),light)

static func _paint_terrain(map:Dictionary,area:Rect2i)->Image:
	var built := Image.create(area.size.x * 32, area.size.y * 32, false, Image.FORMAT_RGBA8)
	var has_grass: bool = map.get("theme", "village") == "village" and map.get("weather", "") not in ["snow", "sand"]

	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var p := (Vector2i(x, y) - area.position) * 32
			var seed := tile_index(x, y)
			built.blit_rect(_tile_source, Rect2i(seed * 32, row(map, x, y) * 32, 32, 32), p)
			var t := token(map, x, y)
			var style:String=map.get("architecture","")
			if not style.is_empty() and t in ["H","W","D"]:
				built.blit_rect(_regional_building(style,t,seed,row(map,x,y)),Rect2i(0,0,32,32),p)
			var cell:=Vector2i(x,y)
			_material_detail(built,p,cell,map,t)
			if map.get("road_tiles",{}).has(cell) and not map.get("town",false):
				_road_stones(built,p,seed)
			if map.get("roadside_lodges",{}).has(cell):
				_lodge(built,p,style)
				continue
			var north := token(map, x, y - 1)
			var west := token(map, x - 1, y)
			if t == "~":
				if north != "~": _paint_bank(built, p, 0, seed)
				if token(map, x + 1, y) != "~": _paint_bank(built, p, 1, seed)
				if token(map, x, y + 1) != "~": _paint_bank(built, p, 2, seed)
				if west != "~": _paint_bank(built, p, 3, seed)
			elif t == "H":
				_paint_roof(built, p, north != "H", token(map, x, y + 1) != "H",
					west != "H", token(map, x + 1, y) != "H")
			elif t == ":" and has_grass:
				if west in [".", ","]:
					_paint_verge(built, p, 3, seed)
				if token(map, x + 1, y) in [".", ","]:
					_paint_verge(built, p, 1, seed)
				if north in [".", ","]:
					_paint_verge(built, p, 0, seed)
				if token(map, x, y + 1) in [".", ","]:
					_paint_verge(built, p, 2, seed)
			elif t == "#" and north != "#":
				built.fill_rect(Rect2i(p, Vector2i(32, 1)), Color("646775"))
			if TALL_TERRAIN.contains(t): continue
			if TALL_TERRAIN.contains(north):
				built.blend_rect(_north_shadow, Rect2i(0, 0, 32, 15), p)
			if TALL_TERRAIN.contains(west):
				built.blend_rect(_west_shadow, Rect2i(0, 0, 8, 32), p)
			elif not TALL_TERRAIN.contains(north) and TALL_TERRAIN.contains(token(map, x - 1, y - 1)):
				built.blend_rect(_corner_shadow, Rect2i(0, 0, 12, 14), p)
	return built

static func _prepare_ground_shadows() -> void:
	var umbra := Color("101421")
	_north_shadow = Image.create(32, 15, false, Image.FORMAT_RGBA8)
	_west_shadow = Image.create(8, 32, false, Image.FORMAT_RGBA8)
	_corner_shadow = Image.create(12, 14, false, Image.FORMAT_RGBA8)
	for y in range(15):
		umbra.a = 0.55 * pow(1.0 - y / 15.0, 1.65)
		_north_shadow.fill_rect(Rect2i(0, y, 32, 1), umbra)
		if y < 14:
			var width := maxi(1, 12 - int(y * 0.75))
			_corner_shadow.fill_rect(Rect2i(0, y, width, 1), Color(umbra, umbra.a * 0.43))
	for x in range(8):
		umbra.a = 0.40 * pow(1.0 - x / 8.0, 1.6)
		_west_shadow.fill_rect(Rect2i(x, 0, 1, 32), umbra)

static func _edge_strip(edge: int, start: int, length: int, depth: int, width: int) -> Rect2i:
	match edge:
		0: return Rect2i(start, depth, length, width)
		1: return Rect2i(32 - depth - width, start, width, length)
		2: return Rect2i(start, 32 - depth - width, length, width)
		_: return Rect2i(depth, start, width, length)

static func _paint_bank(built: Image, p: Vector2i, edge: int, seed: int) -> void:
	var foam := WATER_FOAM if edge in [0, 3] else WATER_SHALLOW.lightened(0.06)
	var palette := [WATER_BANK, WATER_UNDERCUT, foam, WATER_SHALLOW]
	for segment in range(8):
		var thickness := 2 + (seed + segment * 3) % 4
		for index in range(4):
			var strip := _edge_strip(edge, segment * 4, 4, 0 if index == 0 else thickness + index - 1,
				thickness if index == 0 else 1)
			strip.position += p
			built.fill_rect(strip, palette[index])

static func _paint_verge(built: Image, p: Vector2i, edge: int, seed: int) -> void:
	for segment in range(8):
		var depth := 1 + (seed * 3 + segment) % 3
		var strip := _edge_strip(edge, segment * 4, 4, 0, depth)
		strip.position += p
		built.fill_rect(strip, Color("4a6044") if (segment + seed) % 3 != 0 else Color("738061"))

static func _paint_roof(built: Image, p: Vector2i, ridge: bool, eave: bool, left: bool, right: bool) -> void:
	if ridge:
		built.fill_rect(Rect2i(p, Vector2i(32, 1)), ROOF_RIDGE_DEPTH)
		built.fill_rect(Rect2i(p + Vector2i(0, 1), Vector2i(32, 2)), ROOF_RIDGE_LIGHT)
		built.fill_rect(Rect2i(p + Vector2i(0, 3), Vector2i(32, 2)), ROOF_RIDGE_DEPTH)
		for x in range(5, 32, 9):
			built.fill_rect(Rect2i(p + Vector2i(x, 1), Vector2i(1, 3)), ROOF_EAVE_LIGHT)
	if eave:
		built.fill_rect(Rect2i(p + Vector2i(0, 27), Vector2i(32, 5)), ROOF_EAVE)
		built.fill_rect(Rect2i(p + Vector2i(0, 28), Vector2i(32, 1)), ROOF_EAVE_LIGHT)
	if left:
		built.fill_rect(Rect2i(p, Vector2i(2, 32)), ROOF_RIDGE_LIGHT.darkened(0.14))
		built.fill_rect(Rect2i(p + Vector2i(2, 0), Vector2i(1, 32)), ROOF_EAVE)
	if right:
		built.fill_rect(Rect2i(p + Vector2i(30, 0), Vector2i(2, 32)), ROOF_EAVE)


static func monster_row(id: String) -> int:
	return MONSTER_ROWS.find(id)

static func icon_key(id: String, item: Dictionary) -> String:
	if item.kind=="equipment": return str(item.get("branch","sword")) if item.slot=="weapon" else str(item.slot)
	if item.kind=="rune": return id
	if item.kind=="consumable": return "antidote" if item.get("cleanse",false) else ("health" if item.has("heal") else "mana")
	if item.kind=="tool": return id if id in ICON_KEYS else "torch"
	if item.kind=="quest": return "key" if id.ends_with("_key") else "quest"
	if id.contains("ore") or id=="copper" or id=="shard" or id=="rune_fragment": return "ore"
	if id.contains("wood"): return "wood"
	if id in ["fish","salmon","deep_fish","moon_fish"]: return "fish"
	if id in ["herb","sage","nightflower","sunpetal","spore"]: return "herb"
	return "material"

static func icon_region(key: String) -> Rect2:
	var index: int = ICON_KEYS.find(key)
	if index<0: index=ICON_KEYS.find("material")
	return Rect2(posmod(index,9)*48,floori(float(index)/9)*48,48,48)

static func gear_region(id:String)->Rect2:
	var i:int=GearAtlas.INDEX.get(id,-1)
	return Rect2(posmod(i,GearAtlas.COLS)*48,floori(float(i)/GearAtlas.COLS)*48,48,48) if i>=0 else Rect2()

static func item_texture(id: String,item: Dictionary) -> AtlasTexture:
	var t := AtlasTexture.new()
	var index:int=RELIC_REGIONS.find(str(item.get("spoils",""))) if item.get("unique",false) else -1
	if id in WAND_INDEX:
		t.atlas=WAND_ICONS
		t.region=Rect2(WAND_INDEX.find(id)*48,0,48,48)
	elif index>=0:
		t.atlas=RELICS
		t.region=Rect2(index*48,0,48,48)
	elif GearAtlas.INDEX.has(id):
		t.atlas=INVENTORY_MODERN
		t.region=gear_region(id)
	else:
		t.atlas=ITEMS
		t.region=icon_region(icon_key(id,item))
	return t


static func display_item_texture(id:String,item:Dictionary)->AtlasTexture:
	if PORTRAIT_INDEX.has(id):
		var index:int=PORTRAIT_INDEX[id]
		var texture:=AtlasTexture.new()
		texture.atlas=PORTRAIT_ITEMS
		texture.region=Rect2(index%5*32,floori(float(index)/5)*32,32,32)
		return texture
	return item_texture(id,item)

static func regional_tint(map: Dictionary) -> Color:
	var tint_text: String = map.get("tint","#ffffff")
	return Color.WHITE.lerp(Color(tint_text),0.37)

static func wall_decor(map: Dictionary, x: int,y: int) -> String:
	if token(map,x,y)!="#" or token(map,x,y+1)=="#":
		return ""
	var hash_value: int = posmod(x*37+y*71+x*y*13,97)
	if hash_value<9:
		return "!" if map.id in STONE_REGIONS or map.id=="cave" else "c"
	return ""


static func detail_row(map: Dictionary, x: int,y: int) -> int:
	var t: String = token(map,x,y)
	var seed: int = posmod(x*73+y*31+x*y*17,109)
	# All detail sprites are cosmetic, and only on existing terrain that
	# supports their appearance. City furniture never blocks a path.
	if t=="#" and token(map,x,y+1)!="#":
		if map.id in ["valdren_library","valdren_observatory"] and seed<14: return 13
		if map.id in STONE_REGIONS and seed>=14 and seed<23: return 10
		if map.id in ["ruins","crypt","eclipse","citadel"] and seed>=23 and seed<33: return 14
		return -1
	if t in ["H","W","D"]:
		if t=="W" and seed<28 and token(map,x,y+1) not in ["H","W","D"]: return 7
		return -1
	if t in [".",",","*"]:
		if map.id in ["village","harbor","capital","home"] or map.get("public_city",false):
			if token(map,x,y-1) in ["W","D"] and seed<34: return 9
			if t=="," and seed<20: return 8
		elif map.get("weather","") in ["mist","rain","clear","coast"] and seed<9: return 8
		elif map.id in ["crypt","eclipse_ossuary","eclipse_vault","citadel_reliquary"] and seed<4: return 11
		elif map.get("weather","")=="cave" and seed<5 and token(map,x,y-1)=="#": return 12
	return -1
