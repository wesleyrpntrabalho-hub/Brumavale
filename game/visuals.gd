extends RefCounted
## Original high-resolution presentation. Logical tile sizes and collision
## remain owned by Content and the original TileMapLayer, never by artwork.
const C = preload("res://game/content.gd")
const TERRAIN = preload("res://assets/world/visual/terrain.png")
const SCENERY = preload("res://assets/world/visual/scenery.png")
const HEROES = preload("res://assets/world/visual/heroes.png")
const MONSTERS = preload("res://assets/world/visual/monsters.png")
const ITEMS = preload("res://assets/world/visual/items.png")
const MONSTER_ROWS = [
	"mushling","rat","sentinel","warden","wolf","thorn","treant","revenant","runeguard","colossus","shade","eclipse_guard","eclipse_lord",
	"bog","spider","marsh_hydra","scorpion","raider","sand_wyrm","crystal_crawler","deep_knight","magma_colossus","sea_serpent","pirate",
	"leviathan","frost_wolf","ice_golem","frost_drake","void_reaver","eclipse_mage","night_dragon","abyss_guard","void_beast","beast_king",
	"winter_titan","echo_sprite","echo_guard","echo_keeper","ember_lizard","ember_golem","ember_empress","amber_beetle","root_lurker",
	"root_keeper","archive_wisp","star_sentry","tide_crawler","bone_sentinel","sepulcher_lord","glacial_spider","glacial_colossus","relic_guard","veil_serpent"
]
const ICON_KEYS = ["sword","bow","staff","dagger","axe","spear","crossbow","greatsword","shield","armor","head","legs","boots","ring","accessory","health","mana","torch","rope","shovel","key","ore","herb","wood","fish","material","quest","rune_fire","rune_ice","rune_lightning","rune_poison","rune_light","rune_shadow","rune_ward","antidote"]
const STONE_REGIONS = ["ruins","crypt","eclipse","citadel","frosthold","valdren_library","valdren_observatory","aurora_cistern","eclipse_ossuary","eclipse_vault","citadel_reliquary"]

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
	match weather:
		"snow": return 6
		"sand": return 5
		"rain": return 8
		"coast": return 20
		"mist": return 19
	return 0

static func tile_index(x: int,y: int) -> int:
	return posmod(x * 37 + y * 83 + x*y*13,8)

static func terrain_image(map: Dictionary, area := Rect2i()) -> Image:
	if area.size==Vector2i.ZERO: area=Rect2i(0,0,map.width,map.height)
	var w: int = area.size.x
	var h: int = area.size.y
	var atlas: Image = TERRAIN.get_image()
	var built := Image.create(w*32,h*32,false,Image.FORMAT_RGBA8)
	var shadow := Image.create(32,7,false,Image.FORMAT_RGBA8)
	for k in 7:
		shadow.fill_rect(Rect2i(0,k,32,1),Color(0.06,0.07,0.10,0.37*(1-float(k)/7)))
	# One texture generated only when changing areas. All tile surfaces are
	# genuine 32px art, drawn into the same 16 logical unit cells as before.
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			var t: String = token(map,x,y)
			var r: int = row(map,x,y)
			var p := (Vector2i(x,y)-area.position)*32
			built.blit_rect(atlas,Rect2i(tile_index(x,y)*32,r*32,32,32),p)
			if t=="~":
				# Irregular stepped shoreline. Only paint inside the water tile.
				var bank := Color("#6e8074")
				var foam := Color("#93ada3")
				if token(map,x,y-1)!="~":
					built.fill_rect(Rect2i(p,Vector2i(32,2)),bank)
					built.fill_rect(Rect2i(p+Vector2i(0,2),Vector2i(32,1)),foam)
				if token(map,x,y+1)!="~":
					built.fill_rect(Rect2i(p+Vector2i(0,30),Vector2i(32,2)),bank)
				if token(map,x-1,y)!="~":
					built.fill_rect(Rect2i(p,Vector2i(2,32)),bank)
					built.fill_rect(Rect2i(p+Vector2i(2,0),Vector2i(1,32)),foam)
				if token(map,x+1,y)!="~":
					built.fill_rect(Rect2i(p+Vector2i(30,0),Vector2i(2,32)),bank)
			elif t==":" and map.get("theme","village")=="village" and map.get("weather","") not in ["snow","sand"]:
				var grass := Color("#52674b")
				if token(map,x-1,y) in [".",","]:
					for k in 12: built.fill_rect(Rect2i(p+Vector2i(0,k*2),Vector2i(1+posmod(k+x+y,3),2)),grass)
				if token(map,x+1,y) in [".",","]:
					for k in 12: built.fill_rect(Rect2i(p+Vector2i(30-posmod(k+x+y,2),k*2),Vector2i(2+posmod(k+x+y,2),2)),grass)
			elif t=="H":
				# Architectural edges give the roof a readable volume rather than
				# blending rows of shingles into a flat carpet.
				if token(map,x,y-1)!="H":
					built.fill_rect(Rect2i(p,Vector2i(32,2)),Color("#bc9b78"))
					built.fill_rect(Rect2i(p+Vector2i(0,2),Vector2i(32,2)),Color("#594650"))
				if token(map,x,y+1)!="H":
					built.fill_rect(Rect2i(p+Vector2i(0,29),Vector2i(32,3)),Color("#2e2934"))
				if token(map,x-1,y)!="H":
					built.fill_rect(Rect2i(p,Vector2i(2,32)),Color("#a78571"))
				if token(map,x+1,y)!="H":
					built.fill_rect(Rect2i(p+Vector2i(30,0),Vector2i(2,32)),Color("#352c39"))
			elif not C.BLOCKED_TILES.contains(t) and token(map,x,y-1) in ["#","H","W","D"]:
				# Contact shadows make the vertical cave walls read as raised.
				built.blend_rect(shadow,Rect2i(0,0,32,7),p)
	return built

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
		if map.id in ["village","harbor","capital","home"]:
			if token(map,x,y-1) in ["W","D"] and seed<34: return 9
			if t=="," and seed<20: return 8
		elif map.get("weather","") in ["mist","rain","clear","coast"] and seed<9: return 8
		elif map.id in ["crypt","eclipse_ossuary","eclipse_vault","citadel_reliquary"] and seed<4: return 11
		elif map.get("weather","")=="cave" and seed<5 and token(map,x,y-1)=="#": return 12
	return -1
