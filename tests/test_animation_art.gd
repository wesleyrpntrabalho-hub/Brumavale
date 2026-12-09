extends SceneTree
const Anim=preload("res://game/animation_art.gd")
const Magic=preload("res://game/magic_art.gd")
const Visuals=preload("res://game/visuals.gd")
const C=preload("res://game/content.gd")
const Gear=preload("res://game/equipment_atlas.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:failures+=1;push_error(msg)
func distinct(texture:Texture2D,rects:Array,label:String)->void:
	var image:=texture.get_image()
	image.convert(Image.FORMAT_RGBA8)
	var seen:Dictionary={}
	for rect in rects:
		var sprite:=image.get_region(Rect2i(rect))
		check(sprite.get_used_rect().has_area(),label+" empty "+str(rect))
		var hash_key:=sprite.get_data().hex_encode().sha256_text()
		check(not seen.has(hash_key),label+" repeated "+str(rect))
		seen[hash_key]=true
func _initialize()->void:
	var frames:Array=[]
	check(Anim.DRAWN.size()==90,"All creature species")
	for start in range(0,90,6):
		frames.clear()
		var atlas:=Anim.creature_texture(Anim.DRAWN[start])
		check(atlas!=null,"Creature atlas "+str(start))
		if atlas==null:continue
		for i in range(start,start+6):
			for f in 6:frames.append(Anim.creature_region(Anim.DRAWN[i],f))
		distinct(atlas,frames,"Creature pose "+str(start))
	check(Anim.creature_frame({"progress":0.4,"frame":1})==2,"walking frame")
	check(Anim.creature_frame({"action":"strike","gesture":0.8})==3,"attack frame")
	check(Anim.creature_frame({"flash":0.4})==4,"hurt frame")
	check(Anim.creature_frame({},true)==5,"fallen frame")
	check(Anim.REDESIGNED.get_size()==Vector2(448,448),"new creature atlas native resolution")
	frames.clear()
	for kind in Anim.REDESIGNED_SPECIES:
		check(Anim.has_redesign(kind) and not Anim.has_redesign(kind,true),"alive atlas; original corpse "+kind)
		check(Anim.redesigned_frame(kind,{"action":"pounce","gesture":.8})==2,"drawn attack pose "+kind)
		check(Anim.redesigned_frame(kind,{"flash":.4})==3,"drawn recoil pose "+kind)
		for f in 4:frames.append(Anim.redesigned_region(kind,f))
	distinct(Anim.REDESIGNED,frames,"New independently painted creatures")
	for start in range(0,36,6):
		frames.clear()
		var atlas:=Anim.npc_texture(start)
		check(atlas!=null,"NPC atlas "+str(start))
		if atlas==null:continue
		for i in range(start,start+6):
			for f in 6:frames.append(Anim.npc_region(i,f))
		distinct(atlas,frames,"NPC pose "+str(start))
	check(Anim._page_cache.size()<=8,"Bounded texture cache")
	check(Anim.motion_frequency("giant_wasp")>Anim.motion_frequency("night_dragon") and Anim.motion_frequency("warden")<Anim.motion_frequency("wolf"),"species-specific rhythm")
	var resident:Dictionary={"id":"smith-a","routine":"Trabalho","facing":"left"}
	var work:=Anim.resident_pose(resident,{"progress":1.0},1.3)
	check(float(work.work)>=0 and float(work.work)<=.55 and work.gesture_side==-1.0,"bounded resident work pose")
	check(is_zero_approx(float(Anim.resident_pose(resident,{"progress":.4},1.3).work)),"work suppressed while walking")
	check(Anim.resident_variant("smith-a")==Anim.resident_variant("smith-a") and Anim.resident_variant("smith-a")<8,"stable resident appearance")
	check(Anim.npc_frame({"facing":"up"},{},0)==4,"back view")
	check(Anim.npc_frame({"facing":"right"},{"progress":0.4},0)==3,"profile walk")
	frames.clear()
	for kind in ["fire","ice","lightning","necromancy","possess","light","poison","shadow","earth"]:
		for f in 4:frames.append(Magic.phase_region(kind,f))
	distinct(Magic.PHASES,frames,"Spell phase")
	frames.clear()
	for kind in ["fire","ice","lightning","necromancy","possess","light","poison","shadow","earth"]:
		for f in 8:frames.append(Magic.detail_region(kind,f))
	distinct(Magic.DETAIL,frames,"New elemental silhouette")
	frames.clear()
	for id in Gear.INDEX:frames.append(Visuals.gear_region(id))
	distinct(Visuals.INVENTORY_MODERN,frames,"Inventory")
	distinct(Visuals.EQUIPPED_MODERN,frames,"Equipped")
	print("ANIMATION ART: 540 creature poses, 216 NPC poses, 36 spell stages, ",Gear.INDEX.size()," gear icons; ",failures," failures")
	quit(failures)
