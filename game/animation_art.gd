extends RefCounted
## Six original poses for each species and NPC template; bounded atlas cache.
const CREATURES=preload("res://assets/world/art_v166/creature_poses.png")
const NPCS=preload("res://assets/world/art_v166/npc_poses.png")
const REDESIGNED=preload("res://assets/world/art_v174/creatures_174_atlas.png")
const REDESIGNED_SPECIES=["wolf","rat","mine_bat","cave_centipede"]
const DRAWN=["wolf","thorn","treant","revenant","runeguard","colossus","shade","eclipse_guard","eclipse_lord","bog","spider","marsh_hydra","scorpion","raider","sand_wyrm","crystal_crawler","deep_knight","magma_colossus","sea_serpent","pirate","leviathan","frost_wolf","ice_golem","frost_drake","void_reaver","eclipse_mage","night_dragon","abyss_guard","void_beast","beast_king","winter_titan","echo_sprite","echo_guard","echo_keeper","ember_lizard","ember_golem","ember_empress","amber_beetle","root_lurker","root_keeper","archive_wisp","star_sentry","tide_crawler","bone_sentinel","sepulcher_lord","glacial_spider","glacial_colossus","relic_guard","veil_serpent","root_worm","crystal_larva","wild_boar","mist_crow","giant_wasp","giant_leech","venom_toad","wandering_skeleton","chained_wraith","tomb_scarab","dune_lizard","ash_vulture","glacial_fox","frost_mite","tide_eel","salt_amphibian","ember_mite","void_larva","orc_warrior","orc_shaman","orc_archer","orc_champion","goblin_scout","goblin_alchemist","troll_warrior","troll_hunter","undead_necromancer","undead_lich","dragon_young","dragon_drake","demon_servant","demon_herald","aurora_stag","saffron_sentinel","conclave_oracle","mushling","rat","sentinel","warden","mine_bat","cave_centipede"]
const Identity=preload("res://game/creature_identity.gd")
static var _page_cache:Dictionary={}
static var _page_order:Array[String]=[]
static func _page(path:String)->Texture2D:
	if _page_cache.has(path):
		_page_order.erase(path);_page_order.append(path)
		return _page_cache[path]
	if not ResourceLoader.exists(path):return null
	var loaded:=ResourceLoader.load(path,"Texture2D",ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
	if loaded!=null:
		while _page_cache.size()>=8:_page_cache.erase(_page_order.pop_front())
		_page_cache[path]=loaded;_page_order.append(path)
	return loaded
static func creature_texture(id:String)->Texture2D:
	var index:=DRAWN.find(id)
	if index<0:return null
	if index<6:return CREATURES
	return _page("res://assets/world/art_v166/c%d_%d.png"%[1+floori(float(index-6)/12),floori(float(posmod(index-6,12))/6)])
static func npc_texture(index:int)->Texture2D:
	if index<0 or index>=36:return null
	if index<6:return NPCS
	return _page("res://assets/world/art_v166/n%d_%d.png"%[1+floori(float(index-6)/12),floori(float(posmod(index-6,12))/6)])
static func creature_frame(pose:Dictionary,fallen:bool=false,kind:String="")->int:
	if fallen:return 5
	if float(pose.get("flash",0))>.13:return 4
	if not str(pose.get("action","")).is_empty():return 3 if float(pose.get("gesture",0))>.17 else 0
	if float(pose.get("charge",0))>.2:return 4
	if float(pose.get("progress",1))<.88:return 1+posmod(int(pose.get("frame",1)),2)
	if Identity.motion(kind) in ["flight","wing","float"]:return posmod(int(pose.get("frame",0)),3)
	return 0
static func creature_region(id:String,frame:int)->Rect2:
	var row:=DRAWN.find(id)
	return Rect2(Vector2(clampi(frame,0,5)*112,posmod(row,6)*112),Vector2(112,112)) if row>=0 else Rect2()
static func npc_frame(npc:Dictionary,pose:Dictionary,time:float)->int:
	var facing:String=npc.get("facing","down")
	var moving:=float(pose.get("progress",1))<.88
	if npc.has("id") and not moving and working(npc) and posmod(int(time*1.8+hash(str(npc.id))%7),4)<2:return 5
	if facing=="up":return 4
	if facing in ["left","right"]:return 3 if moving else 2
	if moving:return 1
	return 0
static func working(npc:Dictionary)->bool:
	var routine:String=str(npc.get("routine",""))
	return routine.begins_with("Trabalho") or routine.begins_with("Afazeres") or routine.begins_with("Ronda") or npc.get("alert",false)
static func npc_region(index:int,frame:int)->Rect2i:
	return Rect2i(frame*112,posmod(index,6)*112,112,112)
# A 2x2 shared-vertex mesh deforms legs, shoulders and wings independently.
# No per-entity texture creation; the texture atlas remains shared on mobile.
static func articulated(canvas:CanvasItem,texture:Texture2D,region:Rect2,rect:Rect2,tint:Color,kind:String,pose:Dictionary,time:float)->void:
	var motion:=Identity.motion(kind) if not kind.is_empty() else "walk"
	var progress:=float(pose.get("progress",1))
	var move:=sin(progress*PI) if progress<1 else 0.0
	var step:=sin(progress*TAU+float(int(pose.get("frame",0))%2)*PI)*move
	var gesture:=float(pose.get("gesture",0))
	var hurt:=float(pose.get("flash",0))
	var waving:=sin(time*motion_frequency(kind)+float(posmod(hash(kind),17))*.4)
	var active:=maxf(move,maxf(gesture,hurt))
	if motion in ["flight","wing","float","coil"]:active=maxf(active,.28)
	var work:=float(pose.get("work",0.0))
	active=maxf(active,work)
	if active<.025:
		canvas.draw_texture_rect_region(texture,rect,region,tint)
		return
	var vertices:=PackedVector2Array()
	var uv:=PackedVector2Array()
	var dimensions:=Vector2(texture.get_size())
	for iy in 3:
		for ix in 3:
			var x:=float(ix)*.5
			var y:=float(iy)*.5
			var p:=rect.position+rect.size*Vector2(x,y)
			var edge:=x*2.0-1.0
			var dx:=0.0
			var dy:=0.0
			if motion in ["flight","wing"]:
				dy+=absf(edge)*waving*(.12 if motion=="flight" else .085)*(1.0-y*.65)
				dx+=edge*waving*.028*(1.0-y*.5)
			elif motion in ["coil","float","crawl"]:
				dx+=sin(y*PI*1.5+time*5.0)*(.055 if motion=="coil" else .032)*(1-y*.4)
				dy+=edge*step*.025
			else:
				dy+=edge*step*maxf(0,y-.35)*(.08 if motion=="heavy" else .14)
				dx+=edge*step*maxf(0,y-.35)*.07
				if motion=="leap":dy-=move*(1.0-y)*.045
				if motion=="heavy":dx+=step*(1.0-y)*.035
				dx+=edge*work*(1.0-y)*.045
				dy-=work*absf(edge)*(1.0-y)*.04
			dx+=gesture*(1.0-y)*(.10 if motion=="leap" else .055)*float(pose.get("gesture_side",1.0))
			dy-=gesture*absf(edge)*(1.0-y)*.08
			dx-=hurt*(1-y)*.055
			vertices.append(p+rect.size*Vector2(dx,dy))
			uv.append((region.position+Vector2(.5,.5)+(region.size-Vector2.ONE)*Vector2(x,y))/dimensions)
	for iy in 2:
		for ix in 2:
			var i:=iy*3+ix
			var ids:=[i,i+1,i+4,i+3]
			var points:=PackedVector2Array()
			var tex:=PackedVector2Array()
			for vertex in ids:
				points.append(vertices[vertex]);tex.append(uv[vertex])
			canvas.draw_primitive(points,PackedColorArray([tint,tint,tint,tint]),tex,texture)

# Distinct visual rhythms, independent of AI tick rate or attack cooldown.
static func motion_frequency(kind:String)->float:
	match Identity.motion(kind):
		"flight":return 9.0 if kind=="giant_wasp" else 6.4
		"wing":return 3.1
		"float":return 2.4
		"coil":return 4.5
		"crawl":return 7.2
		"heavy":return 1.8
		"leap":return 5.8
	return 3.5

static func resident_variant(id:String)->int:
	return posmod(id.hash(),8)

static func resident_pose(npc:Dictionary,pose:Dictionary,time:float)->Dictionary:
	var result:=pose.duplicate()
	var shift:=float(posmod(str(npc.get("id","")).hash(),97))*.13
	var pace:=2.3 if npc.get("alert",false) else 1.6
	result.work=0.0
	if float(pose.get("progress",1.0))>=.88:
		if working(npc):result.work=(.5+.5*sin(time*pace*2.0+shift))*.55
		elif npc.has("socialWith"):result.work=(.5+.5*sin(time*2.1+shift))*.20
	result.gesture_side=-1.0 if npc.get("facing","down")=="left" else 1.0
	return result

# Four independently painted poses per redesigned species. The original
# fallen pose remains the corpse image; no live animation alters loot.
static func has_redesign(kind:String,fallen:bool=false)->bool:
	return not fallen and kind in REDESIGNED_SPECIES

static func redesigned_frame(kind:String,pose:Dictionary)->int:
	if float(pose.get("flash",0))>.13:return 3
	if not str(pose.get("action","")).is_empty() and float(pose.get("gesture",0))>.17:return 2
	if float(pose.get("charge",0))>.2:return 1
	if float(pose.get("progress",1))<.88:return posmod(int(pose.get("frame",1)),2)
	if kind=="mine_bat":return posmod(int(pose.get("frame",0)),2)
	return 0

static func redesigned_region(kind:String,frame:int)->Rect2:
	var row:=REDESIGNED_SPECIES.find(kind)
	return Rect2(clampi(frame,0,3)*112,row*112,112,112) if row>=0 else Rect2()
