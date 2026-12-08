extends RefCounted
## Original high-resolution presentation. Logical tile sizes and collision
## remain owned by Content and the original TileMapLayer, never by artwork.
const C = preload("res://game/content.gd")
const TERRAIN = preload("res://assets/world/visual/terrain.png")
const SCENERY = preload("res://assets/world/visual/scenery.png")
const HEROES = preload("res://assets/world/visual/heroes.png")
const MONSTERS = preload("res://assets/world/visual/monsters.png")
const ITEMS = preload("res://assets/world/visual/items.png")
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
	# Regional architectural insignia and materials, on the original pixel tiles.
	var accent:=Color(palette[1])
	var shadow:=Color(palette[2])
	if t=="H":
		match style:
			"ice","ash","keep","crypt","forge","mine":
				for i in [5,17,29]:
					image.fill_rect(Rect2i(i,2,2,28),shadow)
					image.fill_rect(Rect2i(i+2,3,1,25),accent.darkened(.23))
			"grove","wetland","camp","coast":
				for y in [5,15,25]:
					image.fill_rect(Rect2i(3,y,26,2),shadow)
				for x in [8,23]: image.fill_rect(Rect2i(x,2,2,28),accent.darkened(.28))
			"star","veil":
				image.fill_rect(Rect2i(15,4,2,24),accent)
				image.fill_rect(Rect2i(5,15,22,2),accent.darkened(.25))
				image.fill_rect(Rect2i(12,12,8,8),shadow)
				image.fill_rect(Rect2i(15,15,2,2),accent.lightened(.2))
	elif t=="W":
		if style=="wetland":
			# Raised stilt structure: separate legs and a damp open base.
			image.fill_rect(Rect2i(0,23,32,9),Color("#304947"))
			for x in [5,24]: image.fill_rect(Rect2i(x,19,4,13),shadow)
			image.fill_rect(Rect2i(2,20,28,3),accent.darkened(.27))
		elif style in ["ice","ash","crypt","keep","forge","star"]:
			image.fill_rect(Rect2i(12,6,8,14),shadow)
			image.fill_rect(Rect2i(14,5,4,2),accent)
			image.fill_rect(Rect2i(15,9,2,8),accent.darkened(.15))
		elif style in ["grove","camp","wetland","coast","veil"]:
			image.fill_rect(Rect2i(3,2,3,29),shadow)
			image.fill_rect(Rect2i(26,2,3,29),shadow)
			image.fill_rect(Rect2i(10,8,12,9),shadow)
			image.fill_rect(Rect2i(11,9,10,7),accent.darkened(.25))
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

static func terrain_image(map: Dictionary, area := Rect2i(), pixels_per_tile:int=32) -> Image:
	if area.size == Vector2i.ZERO:
		area = Rect2i(0, 0, map.width, map.height)
	if _tile_source == null:
		_tile_source = TERRAIN.get_image()
		_prepare_ground_shadows()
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

static func item_texture(id: String,item: Dictionary) -> AtlasTexture:
	var t := AtlasTexture.new()
	var index:int=RELIC_REGIONS.find(str(item.get("spoils",""))) if item.get("unique",false) else -1
	if index>=0:
		t.atlas=RELICS
		t.region=Rect2(index*48,0,48,48)
	else:
		t.atlas=ITEMS
		t.region=icon_region(icon_key(id,item))
	return t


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
