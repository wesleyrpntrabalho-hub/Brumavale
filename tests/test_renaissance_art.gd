extends SceneTree
const C=preload("res://game/content.gd")
const Art=preload("res://game/art_direction.gd")
const R=preload("res://game/regional_art.gd")
const Magic=preload("res://game/magic_art.gd")
const V=preload("res://game/visuals.gd")
const World=preload("res://game/world_view.gd")
const Model=preload("res://game/model.gd")
var failures:=0
func check(ok:bool,message:String)->void:
	if not ok:
		failures+=1
		push_error(message)
func _initialize()->void:call_deferred("_run")

func digest(im:Image)->String:
	return im.get_data().hex_encode().sha256_text()

func _run()->void:
	var pages:Dictionary={}
	for id in C.MAPS:
		var map:Dictionary=C.MAPS[id]
		check(Art.active(id,"modern") and Art.active(id,"economy") and not Art.active(id,"classic"),"every map upgrades "+id)
		var area:=Rect2i(Vector2i(map.start.x,map.start.y).clamp(Vector2i.ZERO,Vector2i(map.width-8,map.height-8)),Vector2i(8,8))
		var upgraded:=V.terrain_image(map,area,32,true)
		check(upgraded.get_size()==Vector2i(256,256) and digest(upgraded)!=digest(V.terrain_image(map,area,32,false)),"new surfaces "+id)
		var small:=V.terrain_image(map,Rect2i(area.position,Vector2i(4,8)),32,true)
		check(digest(small)==digest(upgraded.get_region(Rect2i(0,0,128,256))),"seamless chunks "+id)
		var footprints:Dictionary={}
		for site in Art.buildings(map):
			check(site.rect.has_area(),"nonempty building "+id)
			for cell in site.cells:
				check(not footprints.has(cell) and Art.token(map,cell.x,cell.y) in ["H","W","D"],"structure stays inside blocked cells "+id)
				footprints[cell]=true
		for npc in map.npcs:
			var index:=R.npc_index(map,npc,npc.get("appearance",{}))
			check(index>=0 and index<36,"NPC has detailed role/race sprite "+str(npc.id))
		if not R.original(map):pages[str(R.family(map))]=true
	check(pages.size()==6,"all six regional surface palettes used")
	var covered:=0
	for id in C.ENEMY_TYPES:
		if id in Art.CREATURE_IDS:
			covered+=1
			continue
		var definition:Dictionary=R.enemy_art(id)
		if definition.is_empty():
			check(false,"missing detailed art "+id)
			continue
		var texture:Texture2D=definition.texture
		var data:=texture.get_image()
		data.convert(Image.FORMAT_RGBA8)
		var sprite:=data.get_region(Rect2i(definition.rect))
		check(sprite.get_used_rect().has_area(),"nonempty creature sprite "+id)
		covered+=1
	for i in 60:
		var tex:=R.prop_texture(i)
		var data:=tex.get_image()
		data.convert(Image.FORMAT_RGBA8)
		check(data.get_region(Rect2i(R.prop_cell(i))).get_used_rect().has_area(),"nonempty architecture/prop "+str(i))
	for i in 36:
		var data:=R.NPCs.get_image()
		data.convert(Image.FORMAT_RGBA8)
		check(data.get_region(Rect2i(R.cell(i,112))).get_used_rect().has_area(),"nonempty NPC sprite "+str(i))
	var magic_frames:Dictionary={}
	for element in Magic.INDEX:
		var data:=Magic.TEXTURE.get_image()
		data.convert(Image.FORMAT_RGBA8)
		var sprite:=data.get_region(Rect2i(Magic.region(element)))
		check(sprite.get_used_rect().has_area(),"nonempty spell "+element)
		magic_frames[digest(sprite)]=true
	check(magic_frames.size()==9,"nine distinct effect sprites")
	var m:=Model.new()
	m.start({"name":"Preservação","classId":"guardian"})
	var save:=m.save()
	var world:=World.new()
	world._safe_rendering=true
	root.add_child(world)
	await process_frame
	for id in ["village","forest","marsh","desert","mountains","isles","crypt","volcano","arvendal","drakhar","noxaria","asterion"]:
		m._destination(id,C.MAPS[id].start)
		world.update_world(m,0.0)
		check(world.uses_new_art(),"modern world renderer "+id)
		for chunk in world._chunk_nodes.values():
			check(chunk.texture.get_width()<=384 and chunk.texture.get_height()<=384,"bounded Android tile page")
		check(world.is_walkable(id,int(m.state.player.x),int(m.state.player.y)),"original spawn preserved "+id)
		await process_frame
	check(m.restore(save) and m.save().version==14,"existing v14 save restored")
	print("RENAISSANCE ART: ",C.MAPS.size()," maps, ",covered," detailed species, 36 NPC role sprites, 60 scenery sprites, 9 spell arts; ",failures," failures")
	world.queue_free()
	await process_frame
	quit(failures)
