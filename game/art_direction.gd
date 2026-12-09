extends RefCounted
## Original 1.62 visual pipeline. All geometry is derived from the existing
## map; visual assets never modify walkability, quests or the save format.
const C=preload("res://game/content.gd")
const Lore=preload("res://game/living_rules.gd")
const Races=preload("res://game/living_world.gd")
const PROPS=preload("res://assets/world/art_v162/scenery.png")
const MATERIALS=preload("res://assets/world/art_v162/materials.png")
const TRAVELER=preload("res://assets/world/art_v162/traveler.png")
const MASK=preload("res://assets/world/art_v162/traveler_mask.png")
const ARMOR=preload("res://assets/world/art_v162/armor.png")
const CREATURES=preload("res://assets/world/art_v162/mine_creatures.png")
const Regional=preload("res://game/regional_art.gd")
const MODES=["modern","economy","classic"]
const MODE_LABELS={"modern":"Nova arte · detalhada","economy":"Nova arte · econômica","classic":"Clássica · 1.60"}
const ZOOM_LABELS=["Amplo","Normal","Próximo"]
const ZOOM_FACTORS=[.87,1.0,1.18]
const DIRS={"down":0,"up":1,"left":2,"right":3}
const PROP_RECTS=[
	Rect2(4,7,152,149),Rect2(31,4,98,152),Rect2(4,59,152,97),Rect2(4,59,152,97),
	Rect2(4,16,152,140),Rect2(4,15,152,141),Rect2(11,4,138,152),Rect2(4,23,152,133),
	Rect2(14,4,132,152),Rect2(4,22,152,134),Rect2(4,49,152,107),Rect2(31,4,97,152),
	Rect2(4,6,152,150),Rect2(4,27,152,129),Rect2(4,46,152,110),Rect2(4,39,152,117)
]
const CREATURE_IDS=["mushling","rat","sentinel","warden","mine_bat","cave_centipede"]
const CREATURE_SIZES=[Vector2(25,30),Vector2(29,21),Vector2(42,43),Vector2(43,54),Vector2(39,24),Vector2(38,24)]
const CREATURE_RECTS=[
	Rect2(16,4,80,104),Rect2(120,4,95,104),Rect2(233,4,93,104),Rect2(340,13,104,95),
	Rect2(4,138,104,82),Rect2(116,133,104,87),Rect2(228,140,104,80),Rect2(340,144,104,76),
	Rect2(8,228,96,104),Rect2(116,230,104,102),Rect2(229,228,101,104),Rect2(340,244,104,88),
	Rect2(27,340,58,104),Rect2(136,340,63,104),Rect2(243,340,74,104),Rect2(340,352,104,92),
	Rect2(4,505,104,51),Rect2(116,503,104,53),Rect2(228,490,104,66),Rect2(340,485,104,70),
	Rect2(4,592,104,76),Rect2(116,595,104,72),Rect2(228,591,104,77),Rect2(340,606,104,61)
]
static var _materials:Image
static var _body:Image
static var _mask:Image
static var _armor:Image
static var _ground_tiles:Dictionary={}
static var _cliff_shadow:Image
static func active(map_id:String,mode:String)->bool:
	return mode!="classic" and C.MAPS.has(map_id)
static func prop_region(index:int)->Rect2:
	var source:Rect2=PROP_RECTS[index]
	source.position+=Vector2(index%4*160,index/4*160)
	return source
static func prop_index(map_id:String,token:String,seed:int)->int:
	if map_id=="cave":
		return {"x":14 if seed%4==0 else 12,"o":12,"c":13,"!":15 if seed%5==0 else 11,"b":12,"T":12,"^":12}.get(token,12)
	return {"T":0,"^":1,"b":2,"o":3,"c":13,"x":10,"!":11}.get(token,3)
static func prop_size(index:int,seed:int)->Vector2:
	var size:Vector2=[Vector2(48,48),Vector2(31,49),Vector2(25,16),Vector2(26,17),Vector2(80,70),Vector2(80,70),Vector2(80,78),Vector2(80,64),Vector2(30,35),Vector2(32,28),Vector2(24,17),Vector2(13,25),Vector2(29,30),Vector2(28,23),Vector2(30,23),Vector2(39,29)][index]
	return size*(.9+float(seed%5)*.045) if index not in [4,5,6,7,8,9,11,15] else size
static func detail_index(map_id:String,row:int)->int:
	return (13 if row==12 else 14) if map_id=="cave" else {7:11,8:2,9:10,10:8,12:13,13:9,14:10}.get(row,2)
static func token(map:Dictionary,x:int,y:int)->String:
	return map.tiles[y][x] if x>=0 and y>=0 and x<map.width and y<map.height else "#"
static func material(map:Dictionary,x:int,y:int)->int:
	var t:=token(map,x,y)
	if map.id=="cave":
		if t=="#":return 11 if token(map,x,y+1)!="#" else 10
		if t=="~":return 12
		if t=="=":return 13
		if t in [",","x","o","c"]:return 14
		if t in [":","<",">"]:return 15
		return 9 if posmod(x/3+y/3,3)==0 else 8
	if t in ["H","W","D"]:return 7
	if t=="~":return 4
	if t=="=":return 6
	if t==":":return 2
	if t=="#":return 10
	if t=="*":return 1
	if t in [",","o","x"]:return 3
	return 0
static func _tile(index:int,x:int,y:int,deep:bool=false)->Image:
	var local:=Vector2i(posmod(x,4)*32,posmod(y,4)*32)
	var key:=index*16+local.y/32*4+local.x/32+(256 if deep else 0)
	if _ground_tiles.has(key):return _ground_tiles[key]
	if _materials==null:
		_materials=MATERIALS.get_image()
		_materials.convert(Image.FORMAT_RGBA8)
	var tile:=_materials.get_region(Rect2i(Vector2i(index%4*128,index/4*128)+local,Vector2i(32,32)))
	if deep:tile.adjust_bcs(.70,1.0,1.0)
	_ground_tiles[key]=tile
	return tile
static func _edge_mix(canvas:Image,origin:Vector2i,source:Image,side:int,seed:int)->void:
	# Organic transition, always anchored to the world cell (chunk independent).
	for i in 32:
		var depth:=2+posmod(seed+i/3,5)
		for j in depth:
			var p:Vector2i=[Vector2i(i,j),Vector2i(31-j,i),Vector2i(i,31-j),Vector2i(j,i)][side]
			var color:=canvas.get_pixelv(origin+p).lerp(source.get_pixelv(p),.84*(1.0-float(j)/depth))
			canvas.set_pixelv(origin+p,color)
# 1.71: authored pixel motifs composited once into cached terrain chunks.
# All coordinates are world-seeded, so adjacent chunks and compact strips agree.
static func _landscape_detail(im:Image,p:Vector2i,map:Dictionary,x:int,y:int,t:String)->void:
	if map.id not in ["village","forest","cave"]:return
	var seed:int=posmod(x*73856093 ^ y*19349663,65521)
	if t in [".",",","*"] and map.id!="cave":
		for n in 3:
			var q:=p+Vector2i(4+posmod(seed+n*11,23),5+posmod(seed/7+n*7,21))
			var base:=im.get_pixelv(q)
			if posmod(seed+n,4)==0:
				im.fill_rect(Rect2i(q+Vector2i(0,2),Vector2i(4,2)),base.darkened(.23))
				im.fill_rect(Rect2i(q,Vector2i(2,3)),base.lerp(Color("#8c9a58"),.58))
				im.fill_rect(Rect2i(q+Vector2i(2,-2),Vector2i(2,4)),base.lerp(Color("#a6ad70"),.55))
			elif t=="*" and posmod(seed+n,3)==0:
				im.fill_rect(Rect2i(q,Vector2i(2,2)),base.lerp(Color("#c2ae78"),.65))
	elif t in [":","="] and map.id!="cave":
		for n in 2:
			var q:=p+Vector2i(4+posmod(seed+n*13,22),6+posmod(seed/11+n*12,20))
			var base:=im.get_pixelv(q)
			im.fill_rect(Rect2i(q,Vector2i(5,3)),base.darkened(.22))
			im.fill_rect(Rect2i(q,Vector2i(4,1)),base.lightened(.18))
	elif map.id=="cave" and t in [".",",","x","o","c",":"]:
		for n in 3:
			var q:=p+Vector2i(4+posmod(seed+n*9,23),5+posmod(seed/9+n*11,21))
			var base:=im.get_pixelv(q)
			im.fill_rect(Rect2i(q+Vector2i(0,2),Vector2i(5,2)),base.darkened(.29))
			im.fill_rect(Rect2i(q,Vector2i(4,2)),base.lightened(.17))
			if posmod(seed+n,7)==0:
				im.fill_rect(Rect2i(q+Vector2i(1,-2),Vector2i(2,3)),base.lerp(Color("#83a5ac"),.55))
	if t=="~":
		for side in 4:
			var d:Vector2i=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT][side]
			if token(map,x+d.x,y+d.y)=="~":continue
			for n in 5:
				var k:int=3+n*5+posmod(seed+n,2)
				var q:Vector2i=p+[Vector2i(k,3),Vector2i(27,k),Vector2i(k,27),Vector2i(3,k)][side]
				var base:=im.get_pixelv(q)
				im.fill_rect(Rect2i(q,Vector2i(2,2)),base.lerp(Color("#a1b4a0"),.32))

static func paint(map:Dictionary,area:Rect2i)->Image:
	var output:=Image.create(area.size.x*32,area.size.y*32,false,Image.FORMAT_RGBA8)
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			var p:=(Vector2i(x,y)-area.position)*32
			var idx:=material(map,x,y)
			var t:=token(map,x,y)
			if not Regional.original(map):
				var rid:=Regional.map_surface(map,x,y,t)
				var deep_wall:=t=="#" and token(map,x,y+1)=="#"
				output.blit_rect(Regional.tile(rid,x,y,deep_wall),Rect2i(0,0,32,32),p)
				var noise:=posmod(x*19+y*37,17)
				if t in ["#","W","H","D"]:
					var masonry:=t in ["#","W"]
					var exposed:=token(map,x,y+1) not in ["#","W","H","D"]
					if exposed:
						var shade:=Color("#20252c") if masonry else Color("#342a29")
						for yy in range(22,32):
							for xx in 32:
								var cp:=p+Vector2i(xx,yy)
								output.set_pixelv(cp,output.get_pixelv(cp).lerp(shade,.22+float(yy-22)*.043))
						output.fill_rect(Rect2i(p+Vector2i(0,22),Vector2i(32,1)),Color("#8b8170") if masonry else Color("#89745c"))
					if token(map,x,y-1) not in ["#","W","H","D"] and masonry:
						output.fill_rect(Rect2i(p,Vector2i(32,2)),Color("#777871"))
				for side in 4:
					var d:Vector2i=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT][side]
					var other:=token(map,x+d.x,y+d.y)
					if other in ["#","H","W","D"] or t in ["#","H","W","D"]:continue
					var adj:=Regional.map_surface(map,x+d.x,y+d.y,other)
					if adj!=rid:_edge_mix(output,p,Regional.tile(adj,x,y),side,noise+side)
				if t not in ["#","H","W","D"] and token(map,x,y-1) in ["#","H","W","D"]:
					if _cliff_shadow==null:
						_cliff_shadow=Image.create(32,7,false,Image.FORMAT_RGBA8)
						for yy in 7:_cliff_shadow.fill_rect(Rect2i(0,yy,32,1),Color(0,0,0,.34*(1.0-float(yy)/7.0)))
					output.blend_rect(_cliff_shadow,Rect2i(0,0,32,7),p)
				if t=="F":
					for yy in [7,19]:
						output.fill_rect(Rect2i(p+Vector2i(0,yy),Vector2i(32,4)),Color("#887154"))
						output.fill_rect(Rect2i(p+Vector2i(0,yy+3),Vector2i(32,2)),Color("#362c24"))
					for xx in [2,27]:
						output.fill_rect(Rect2i(p+Vector2i(xx,4),Vector2i(4,23)),Color("#4e3828"))
				_landscape_detail(output,p,map,x,y,t)
				continue
			var deep:bool=map.id=="cave" and t=="#" and token(map,x,y+1)=="#" and token(map,x,y-1)=="#" and token(map,x-1,y)=="#" and token(map,x+1,y)=="#"
			output.blit_rect(_tile(idx,x,y,deep),Rect2i(0,0,32,32),p)
			var seed:=posmod(x*19+y*37,17)
			if t=="~":
				for side in 4:
					var d:Vector2i=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT][side]
					if token(map,x+d.x,y+d.y)!="~":_edge_mix(output,p,_tile(5 if map.id=="village" else 9,x,y),side,seed+side)
			elif map.id=="village" and idx in [1,2,3]:
				for side in 4:
					var d:Vector2i=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT][side]
					if material(map,x+d.x,y+d.y)==0:_edge_mix(output,p,_tile(0,x,y),side,seed+side)
			if map.id=="cave" and t!="#" and token(map,x,y-1)=="#":
				if _cliff_shadow==null:
					_cliff_shadow=Image.create(32,7,false,Image.FORMAT_RGBA8)
					for yy in 7:_cliff_shadow.fill_rect(Rect2i(0,yy,32,1),Color(0,0,0,.34*(1.0-float(yy)/7.0)))
				output.blend_rect(_cliff_shadow,Rect2i(0,0,32,7),p)
			if map.id=="village" and t=="F":
				# A continuous split-rail fence on its original blocked cells.
				for yy in [7,19]:
					output.fill_rect(Rect2i(p+Vector2i(0,yy+3),Vector2i(32,3)),Color("#362c24"))
					output.fill_rect(Rect2i(p+Vector2i(0,yy),Vector2i(32,4)),Color("#887154"))
					output.fill_rect(Rect2i(p+Vector2i(0,yy),Vector2i(32,1)),Color("#b69b70"))
				for xx in [2,27]:
					output.fill_rect(Rect2i(p+Vector2i(xx,4),Vector2i(4,23)),Color("#4e3828"))
					output.fill_rect(Rect2i(p+Vector2i(xx,4),Vector2i(1,23)),Color("#aa8557"))
			_landscape_detail(output,p,map,x,y,t)
	return output
static func buildings(map:Dictionary)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	var visited:Dictionary={}
	for y in map.height:
		for x in map.width:
			var start:=Vector2i(x,y)
			if token(map,x,y) not in ["H","W","D"] or visited.has(start):continue
			var cells:Array[Vector2i]=[start]
			visited[start]=true
			var lo:=start
			var hi:=start
			var n:=0
			while n<cells.size():
				var pos:Vector2i=cells[n];n+=1
				lo=lo.min(pos);hi=hi.max(pos)
				for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
					var q:Vector2i=pos+d
					if not visited.has(q) and token(map,q.x,q.y) in ["H","W","D"] :
						cells.append(q);visited[q]=true
			var bounds:=Rect2i(lo,hi-lo+Vector2i.ONE)
			var art:=4+posmod(lo.x*3+lo.y,4)
			# The recognizable smith, chapel and mill are anchored to actual blocks.
			if bounds.has_point(Vector2i(42,15)):art=5
			elif lo.x<20 and lo.y<10:art=4 if lo.x<10 else 6
			elif lo.x>24 and lo.x<31 and lo.y<15:art=7
			var pixel_bounds:=Rect2(Vector2(bounds.position*16),Vector2(bounds.size*16))
			var foot:=Vector2(pixel_bounds.get_center().x,pixel_bounds.end.y-2)
			var regional:=not Regional.original(map)
			# A continuous wall or sprawling irregular footprint is terrain, not
			# a series of stretched identical building sprites.
			var houses:=0
			for cell in cells:
				if token(map,cell.x,cell.y)=="H":houses+=1
			var longest:=maxi(bounds.size.x,bounds.size.y)
			var shortest:=mini(bounds.size.x,bounds.size.y)
			var flat:=regional and (houses==0 or longest>18 or float(longest)/maxi(1,shortest)>2.8 or float(cells.size())/bounds.get_area()<.69)
			if regional:art=Regional.building_index(map,lo.x*3+lo.y)
			result.append({"kind":"building","foot":foot,"bounds":bounds,"rect":pixel_bounds,"art":art,"cells":cells,"regional":regional,"flat":flat})
	return result
static func armor_kind(id:String,item:Dictionary)->int:
	var label:=(id+" "+str(item.get("name",""))+" "+str(item.get("description",""))).to_lower()
	if "robe" in label or "manto" in label or "túnica" in label or "arcane" in label or "arcano" in label:return 3
	if "malha" in label or "chain" in label or "cota " in label or id=="mail":return 1
	if "couro" in label or "leather" in label or "gibão" in label or "couraça" in label:return 0
	return 2 if int(item.get("defense",0))>=9 or "placa" in label else 0
static func _shade(color:Color,source:Color)->Color:
	var value:=source.get_luminance()
	return color.darkened(clampf(.72-value*1.26,0,.65)).lightened(clampf((value-.42)*.44,0,.23))
static func _color(appearance:Dictionary,key:String,fallback:String)->Color:
	return Color.from_string(str(appearance.get(key,fallback)),Color(fallback))
static func _pixel(im:Image,x:int,y:int,color:Color)->void:
	if x>=0 and y>=0 and x<im.get_width() and y<im.get_height():im.set_pixel(x,y,color)
static func avatar(appearance:Dictionary,facing:String,phase:int,worn:Dictionary={})->Image:
	if _body==null:
		_body=TRAVELER.get_image();_mask=MASK.get_image();_armor=ARMOR.get_image()
		_body.convert(Image.FORMAT_RGBA8);_mask.convert(Image.FORMAT_RGBA8);_armor.convert(Image.FORMAT_RGBA8)
	var dir:int=DIRS.get(facing,0)
	var region:=Rect2i(clampi(phase,0,2)*64,dir*88,64,88)
	var im:=_body.get_region(region)
	var mask:=_mask.get_region(region)
	var skin:=_color(appearance,"skin","#c78662")
	var hair:=_color(appearance,"hair","#382a29")
	var tunic:=_color(appearance,"tunic","#4c8a77")
	var accent:=_color(appearance,"accent","#c69a62")
	var eyes:=_color(appearance,"eyes","#b5c9b5")
	var style:String=str(appearance.get("hairStyle","classic"))
	var race:=Lore.race_id(appearance)
	var pigment:=Color(Races.RACES[race].color)
	var outfit:String=str(appearance.get("outfit","adventurer"))
	# Masked, hand-painted faces retain shading instead of replacing sprites
	# with flat RGB pixels. Each avatar's selected colors are preserved.
	for y in 88:
		for x in 64:
			var source:=im.get_pixel(x,y)
			if source.a==0:continue
			var m:=mask.get_pixel(x,y)
			if m.r>.5:im.set_pixel(x,y,_shade(skin if style=="bald" else hair,source))
			elif m.g>.5:im.set_pixel(x,y,_shade(skin,source))
			elif m.b>.5:im.set_pixel(x,y,_shade(tunic,source))
	# Body armor is a directional garment, not a backpack icon.
	var id:String=str(worn.get("armor",""))
	var kind: int=-1
	if C.ITEMS.has(id) and int(C.ITEMS[id].get("defense",0))>1:kind=armor_kind(id,C.ITEMS[id])
	elif outfit in ["guard","smith","armorer","miner","hunter","merchant","innkeeper","priest","scholar","alchemist","mage","artisan","robe"]:kind=2 if outfit=="guard" else (3 if outfit in ["priest","scholar","alchemist","mage","robe"] else 0)
	if kind>=0:
		var layer:=_armor.get_region(Rect2i(dir*64,kind*64,64,64))
		var item:Dictionary=C.ITEMS.get(id,{})
		var tint:=Color.from_string(str(item.get("regional_tint",item.get("tint","#ffffff"))),Color.WHITE)
		if tint!=Color.WHITE:
			for y in layer.get_height():
				for x in layer.get_width():
					var base:=layer.get_pixel(x,y)
					if base.a>0:layer.set_pixel(x,y,Color(base.lerp(_shade(tint,base),.32),base.a))
		var offset:=Vector2i((1 if dir==3 else -1 if dir==2 else 0)*int(phase>0),13+int(phase==2))
		im.blend_rect(layer,Rect2i(8,0,48,64),offset+Vector2i(8,0))
	# Greaves and footwear tint their actual existing body pixels rather than
	# rendering floating inventory icons in front of the legs.
	for slot in ["legs","boots"]:
		if not worn.has(slot) or not C.ITEMS.has(worn[slot]):continue
		var item:Dictionary=C.ITEMS[worn[slot]]
		var metal:=Color.from_string(str(item.get("regional_tint",item.get("tint","#9da6a1"))),Color("#9da6a1"))
		for y in range(64 if slot=="legs" else 75,75 if slot=="legs" else 84):
			for x in 64:
				var pixel:=im.get_pixel(x,y)
				if pixel.a>0:im.set_pixel(x,y,pixel.lerp(_shade(metal,pixel),.72))
	# Readable racial silhouettes, including horns, ears, undead and body type.
	var head_x:=32+(2 if dir==3 else -2 if dir==2 else 0)
	var head_top:=7
	var detail:String=str(appearance.get("detail","none"))
	if style in ["long","braid"]:
		for side in [-1,1]:
			im.fill_rect(Rect2i(head_x+side*9-2,18,4,12 if style=="braid" else 8),hair.darkened(.34))
			im.fill_rect(Rect2i(head_x+side*9-1,18,1,11 if style=="braid" else 7),hair.lightened(.15))
	if race in ["sylvan","orc","goblin","troll","tideborn"]:
		for side in [-1,1]:
			for i in range(4 if race!="tideborn" else 6):
				im.fill_rect(Rect2i(head_x+side*(8+i)-1,16-i if race!="tideborn" else 14+i,2,3),skin.darkened(.18))
	if race in ["demon","dragonkin","veiled"]:
		for side in [-1,1]:
			for i in 5:
				im.fill_rect(Rect2i(head_x+side*(5+i)-1,head_top-i,3,3),pigment.darkened(.47))
				_pixel(im,head_x+side*(5+i),head_top-i,pigment.lightened(.20))
	if dir==0:
		if race=="undead":
			for i in [-4,4]:im.fill_rect(Rect2i(head_x+i-1,16,3,2),Color("#352b32"))
			for i in [-4,4]:_pixel(im,head_x+i,16,pigment.lightened(.3))
			for i in [-2,0,2]:_pixel(im,head_x+i,22,Color("#d0c9ba"))
		elif race in ["orc","troll","dragonkin"]:
			for side in [-1,1]:im.fill_rect(Rect2i(head_x+side*5,20,2,4),Color("#dabd8d"))
		else:
			for i in [-3,3]:_pixel(im,head_x+i,17,eyes)
		if detail=="beard" or race=="forgekin":
			im.fill_rect(Rect2i(head_x-5,21,10,3),hair.darkened(.26))
		elif detail=="scar":
			for i in 4:_pixel(im,head_x+4+i/2,17+i,skin.darkened(.55))
	if detail=="circlet" or race=="astral":
		im.fill_rect(Rect2i(head_x-7,12,14,2),accent)
		_pixel(im,head_x,11,pigment.lightened(.4))
	var heritage:String=str(appearance.get("heritage","0"))
	if heritage!="0":
		var y:=11 if heritage=="1" else 25
		im.fill_rect(Rect2i(head_x-1,y,3,3),pigment.lightened(.35) if heritage=="1" else accent)
	if detail=="cloak":
		for side in [-1,1]:
			for y in range(29,59):
				im.fill_rect(Rect2i(head_x+side*(17+(y-29)/12)-1,y,3,1),accent.darkened(.55))
	if worn.has("head") and C.ITEMS.has(worn.head):
		var item:Dictionary=C.ITEMS[worn.head]
		var metal:=Color.from_string(str(item.get("regional_tint",item.get("tint","#a4aca8"))),Color("#a4aca8"))
		for y in range(6,17 if dir==0 else 23):
			var wide:int=7+mini(4,(y-6)*2)
			im.fill_rect(Rect2i(head_x-wide,y,wide*2,1),metal.darkened(.40+float(y%3)*.035))
			_pixel(im,head_x-wide+1,y,metal.lightened(.15))
			_pixel(im,head_x+wide-2,y,metal.darkened(.63))
		im.fill_rect(Rect2i(head_x-9,13,18,2),metal.lightened(.16))
	var scale:Vector2={ "goblin":Vector2(.87,.79),"forgekin":Vector2(1.13,.88),"orc":Vector2(1.13,1.0),"troll":Vector2(1.20,1.0),"sylvan":Vector2(.94,1.0),"undead":Vector2(.92,1.0),"dragonkin":Vector2(1.10,1.0)}.get(race,Vector2.ONE)
	scale.x*=.92 if str(appearance.get("bodyType","1"))=="0" else (1.09 if str(appearance.get("bodyType","1"))=="2" else 1.0)
	if scale!=Vector2.ONE:
		var size:=Vector2i((Vector2(64,88)*scale).round())
		im.resize(size.x,size.y,Image.INTERPOLATE_NEAREST)
		var fitted:=Image.create(64,88,false,Image.FORMAT_RGBA8)
		var cut:=Vector2i(maxi(0,(size.x-64)/2),maxi(0,size.y-88))
		var span:=Vector2i(mini(64,size.x),mini(88,size.y))
		fitted.blit_rect(im,Rect2i(cut,span),Vector2i(maxi(0,(64-span.x)/2),88-span.y))
		im=fitted
	return im
static func clear_terrain_cache()->void:
	_ground_tiles.clear()
	Regional.clear_cache()
