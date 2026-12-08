extends SceneTree
const Art=preload("res://game/art_direction.gd")
const V=preload("res://game/visuals.gd")
const C=preload("res://game/content.gd")
const Model=preload("res://game/model.gd")
const World=preload("res://game/world_view.gd")
var failures:=0
func check(ok:bool,label:String)->void:
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:
	call_deferred("_run")
func digest(im:Image)->String:
	return im.get_data().hex_encode().sha256_text()
func _run()->void:
	var poses:Dictionary={}
	var m:=Model.new()
	m.start({"name":"Arte","classId":"guardian"})
	var avatar:Dictionary=m.state.player.avatar
	for facing in Art.DIRS:
		for phase in 3:
			var im:=Art.avatar(avatar,facing,phase)
			check(im.get_size()==Vector2i(64,88) and im.get_used_rect().size.y>=70,"detailed traveler "+facing+str(phase))
			poses[digest(im)]=true
	check(poses.size()==12,"12 distinct new traveler poses")
	var race_looks:Dictionary={}
	for race in C.LORE.RACES:
		var appearance:=avatar.duplicate()
		appearance.race=race
		for heritage in ["0","1","2"]:
			appearance.heritage=heritage
			var im:=Art.avatar(appearance,"down",0)
			race_looks[digest(im)]=true
	check(race_looks.size()==36,"36 new ancestral appearances")
	var look:=avatar.duplicate()
	look.tunic="#ef5c4e"
	check(digest(Art.avatar(avatar,"down",0))!=digest(Art.avatar(look,"down",0)),"actual selected textile hue")
	var kinds:Dictionary={}
	for id in C.ITEMS:
		var item:Dictionary=C.ITEMS[id]
		if item.kind=="equipment" and item.slot=="armor" and int(item.get("defense",0))>1:
			var kind:=Art.armor_kind(id,item)
			if not kinds.has(kind):kinds[kind]=id
	check(kinds.size()==4,"all four armor families assigned to real gear")
	var family_art:Dictionary={}
	for kind in kinds:
		for facing in Art.DIRS:
			for frame in 3:
				var im:=Art.avatar(avatar,facing,frame,{"armor":kinds[kind]})
				check(digest(im)!=digest(Art.avatar(avatar,facing,frame)),"wearable armor "+str(kind)+" "+facing)
				if frame==0:family_art[digest(im)]=true
	check(family_art.size()==16,"16 directional garments")
	# Terrain is painted from the actual expanded map. Chunk boundaries do
	# not introduce seams and the low resolution path is exactly equivalent.
	for id in ["village","cave"]:
		var map:Dictionary=C.MAPS[id]
		var area:=Rect2i(7,6,23,21)
		var before:=V.terrain_image(map,area,32,false)
		var after:=V.terrain_image(map,area,32,true)
		check(digest(before)!=digest(after),"actual new terrain "+id)
		var a:=V.terrain_image(map,Rect2i(area.position,Vector2i(12,21)),32,true)
		check(digest(a)==digest(after.get_region(Rect2i(0,0,12*32,21*32))),"continuous material across chunk boundaries "+id)
		after.resize(area.size.x*16,area.size.y*16,Image.INTERPOLATE_NEAREST)
		check(digest(after)==digest(V.terrain_image(map,area,16,true)),"economical texture matches downsample "+id)
	var village:Dictionary=C.MAPS.village
	var buildings:=Art.buildings(village)
	var footprints:Dictionary={}
	var appearance_types:Dictionary={}
	for site in buildings:
		appearance_types[site.art]=true
		for p in site.cells:
			check(not footprints.has(p) and str(village.tiles[p.y][p.x]) in ["H","W","D"],"building stays on existing blocked footprint")
			footprints[p]=true
	var building_tiles:=0
	for y in village.height:
		for x in village.width:
			if village.tiles[y][x] in ["H","W","D"]:building_tiles+=1
	check(footprints.size()==building_tiles and buildings.size()>=12 and appearance_types.size()==4,"all original building blocks have full architecture")
	var world:=World.new()
	world._safe_rendering=true
	root.add_child(world)
	await process_frame
	m.terrain_override=world.is_walkable
	var original_save:=m.save()
	for id in ["village","cave","forest"]:
		m._destination(id,C.MAPS[id].start)
		for mode in Art.MODES:
			world.set_art_mode(mode)
			for zoom in 3:
				world.set_zoom_index(zoom)
				world.update_world(m,0.0)
				var pt:=Vector2i(m.state.player.x,m.state.player.y)
				check(world.tile_at(world._overlay.to_global(Vector2(pt*16)+Vector2(8,8)))==pt,"exact touch grid "+id+"/"+mode+"/"+str(zoom))
				for key in world._chunk_nodes:
					var tex:Texture2D=world._chunk_nodes[key].texture
					check(tex.get_width()<=384 and tex.get_height()<=384,"bounded Android chunk "+key)
		check(world.is_walkable(id,C.MAPS[id].start.x,C.MAPS[id].start.y),"spawn unchanged "+id)
	check(m.restore(original_save) and m.save().version==14,"existing save still restores")
	print("ART DIRECTION: ",buildings.size()," full building footprints, ",poses.size()," poses, ",race_looks.size()," ancestral variants; ",failures," failures")
	world.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
