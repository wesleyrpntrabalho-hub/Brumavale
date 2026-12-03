extends SceneTree
const Model = preload("res://game/model.gd")
const World = preload("res://game/world_view.gd")
const C = preload("res://game/content.gd")
const Art = preload("res://game/visuals.gd")
var failures := 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	check(Art.TERRAIN.get_size()==Vector2(256,768),"32px terrain atlas")
	check(Art.HEROES.get_size()==Vector2(576,168),"36 48x56 hero frames")
	check(Art.MONSTERS.get_size()==Vector2(768,96*ceili(float(C.ENEMY_TYPES.size())/2)),"4 frames per enemy")
	check(Art.SCENERY.get_size()==Vector2(960,1440),"high resolution scenery")
	for id in C.ENEMY_TYPES:
		check(Art.monster_row(id)>=0,"art mapped "+id)
	for i in C.ITEMS:
		var item: Dictionary=C.ITEMS[i]
		var texture: AtlasTexture=Art.item_texture(i,item)
		check(texture.region.size==Vector2(48,48),"item icon "+i)
		check(texture.region.end.x<=Art.ITEMS.get_width() and texture.region.end.y<=Art.ITEMS.get_height(),"icon within atlas "+i)
	var world=World.new()
	root.add_child(world)
	await process_frame
	var model=Model.new()
	model.terrain_override=world.is_walkable
	model.start({"name":"Arte","classId":"guardian"})
	for class_id in C.CLASSES:
		for direction in ["down","up","left","right"]:
			for frame in 3:
				var avatar: Dictionary={"classId":class_id,"skin":"#c78662","hair":"#382a29","tunic":"#4c8a77"}
				var hero: Texture2D=world._avatar_frame(avatar,direction,frame)
				check(hero.get_size()==Vector2(48,56),"avatar frame resolution")
				check(hero.get_image().get_used_rect().size.x>12,"non-empty frame")
	# All 29 maps load with original logical grid, new textures, nearest
	# filtering and bounded texture memory. Check blocked/walkable consistency
	# for the original tilemap-backed maps as well.
	for id in C.MAPS:
		var map: Dictionary=C.MAPS[id]
		model._destination(id,map.start)
		world.update_world(model,0.1)
		await process_frame
		check(world._chunk_nodes.size()>0,"terrain chunks "+id)
		for key in world._chunk_nodes:
			var data: Dictionary=world._chunk_data[key]
			check(data.texture.get_size()==Vector2(data.rect.size*32) and data.rect.size.x<=World.CHUNK and data.rect.size.y<=World.CHUNK,"bounded tile chunk "+key)
		check(world._ground.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST,"sharp pixels "+id)
		check(world._ground_cache.size()<=World.MAX_CACHED_CHUNKS,"bounded map memory")
		check(world._ground.scale==Vector2.ONE*world._zoom*0.5,"art scale "+id)
		check(world.is_walkable(id,map.start.x,map.start.y),"unchanged spawn "+id)
		check(world.tile_at(world._overlay.to_global(Vector2(map.start.x*16+8,map.start.y*16+8)))==Vector2i(map.start.x,map.start.y),"touch grid "+id)
		if id in ["village","cave"]:
			for y in map.height:
				for x in map.width:
					check(world.is_walkable(id,x,y)==not C.BLOCKED_TILES.contains(map.tiles[y][x]),"legacy visual walkability "+id+" "+str(Vector2i(x,y)))
	world.queue_free()
	await process_frame
	print("BRUMAVALE VISUAL TESTS: ", "OK" if failures==0 else "%d failures" % failures)
	quit(0 if failures==0 else 1)
