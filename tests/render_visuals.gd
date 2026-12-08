extends SceneTree
## Render the actual OpenGL framebuffer with the torch off/on, including
## a mobile-sized viewport and the Android light/shadow budget.
const Main = preload("res://game/main.gd")
const C = preload("res://game/content.gd")
const World = preload("res://game/world_view.gd")
var main: Node
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _capture() -> Image:
	# No game time or enemy movement between captures.
	main.world.update_world(main.model,0.0)
	main.ui.update_state(main.model.state)
	for i in 5:
		await process_frame
		await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func _terrain_stats(image: Image, inner: float, outer: float) -> Dictionary:
	var world = main.world
	var p: Dictionary=main.model.state.player
	var flame: Vector2=world._foot(Vector2(p.x,p.y))+World.TORCH_OFFSET
	var area:Rect2=world._visible_playfield()
	var viewport:Rect2=root.get_visible_rect()
	var total:=0.0
	var count:=0
	var white:=0
	# Exclude character/flame, UI and edge pixels; evaluate terrain in a
	# sizeable ring around the hero, not just the bright torch sprite.
	for y in range(-192,193,8):
		for x in range(-192,193,8):
			var delta:=Vector2(x,y)
			if delta.length()<inner or delta.length()>outer: continue
			var pos:Vector2=world._overlay.to_global(flame+delta)
			if not area.grow(-8).has_point(pos) or pos.y<area.position.y+116.0: continue
			var pixel:=Vector2i((pos-viewport.position)/viewport.size*Vector2(image.get_size()))
			if pixel.x<0 or pixel.y<0 or pixel.x>=image.get_width() or pixel.y>=image.get_height(): continue
			var color:=image.get_pixelv(pixel)
			total+=color.r*0.2126+color.g*0.7152+color.b*0.0722
			if minf(color.r,minf(color.g,color.b))>0.90: white+=1
			count+=1
	check(count>=20,"enough unobstructed terrain samples")
	return {"lum":total/maxi(count,1),"white":float(white)/maxi(count,1),"count":count}

func _render_profile(mobile:bool) -> void:
	root.size = Vector2i(420,800) if mobile else Vector2i(1152,720)
	main = Main.new()
	main.world._mobile_rendering=mobile
	main.save_path = "user://brumavale-render-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted = true
	for frame in 3: await process_frame
	# Capture the original title art and new creator in the real framebuffer.
	if not mobile:
		for frame in 4:
			await process_frame
			await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png("res://dist/Brumavale-Abertura.png")==OK,"save title preview")
		main.ui._show_creator()
		for frame in 4:
			await process_frame
			await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png("res://dist/Brumavale-Personagem.png")==OK,"save creator preview")
	main._start_game({"name":"Ari","classId":"guardian"})
	if mobile:
		var village:Image=await _capture()
		check(village.save_png("res://dist/Brumavale-Vila-Mobile.png")==OK,"save refined mobile terrain and controls")
		main.model.track_quest("campaign")
		main.ui.update_state(main.model.state)
		main.ui.toggle_panel("journal")
		var journal:Image=await _capture()
		check(journal.save_png("res://dist/Brumavale-Diario.png")==OK,"save journey journal")
		main.model.track_quest("travel:forest")
		main.ui.update_state(main.model.state)
		main.ui.toggle_panel("map")
		var atlas:Image=await _capture()
		check(atlas.save_png("res://dist/Brumavale-Rotas.png")==OK,"save journey routes")
		main.ui._close_panel()
		main.model.track_quest("")
		main.model._add_item("spoils_caverns_artifact",1)
		main.ui.update_state(main.model.state)
		main.ui.toggle_panel("relics")
		for frame in 5: await process_frame
		for card in main.ui._panel_body.get_children():
			if card.get_meta("item_id","")=="spoils_caverns_artifact":
				main.ui._panel_scroll.ensure_control_visible(card)
				break
		var collection:Image=await _capture()
		check(collection.save_png("res://dist/Brumavale-Relicario.png")==OK,"save relic catalog preview")
		main.ui._close_panel()
	main.model._destination("cave", {"x":18,"y":12})
	var p: Dictionary = main.model.state.player
	p.worldMinutes = 480
	main.world._time=0.75
	main.model._add_item("torch",1)
	var off:Image=await _capture()
	check(off!=null and not off.is_empty(),"unlit cave framebuffer")
	if off==null or off.is_empty():
		main.queue_free()
		await process_frame
		return
	var before:Dictionary=_terrain_stats(off,24.0,72.0)
	var edge_before:Dictionary=_terrain_stats(off,116.0,190.0)
	check(main.model.toggle_torch(),"turn torch on through gameplay")
	var on:Image=await _capture()
	var after:Dictionary=_terrain_stats(on,24.0,72.0)
	var edge_after:Dictionary=_terrain_stats(on,116.0,190.0)
	var gain:float=after.lum-before.lum
	print("TORCH ", "mobile" if mobile else "desktop"," center off=",before.lum," on=",after.lum," edge off=",edge_before.lum," on=",edge_after.lum," white=",after.white)
	check(gain>=0.035 and after.lum>=before.lum*1.18,"torch noticeably lights the local path")
	check(after.lum<=0.52 and after.white<=0.045,"local light must not wash out terrain or turn it white")
	check(edge_after.lum<=edge_before.lum+0.015 and edge_after.lum<after.lum*0.80,"dark edges, no global brightening")
	var colors := {}
	for y in range(0,on.get_height(),8):
		for x in range(0,on.get_width(),8):
			colors[on.get_pixel(x,y).to_rgba32()] = true
	check(colors.size()>=150,"cave render retains terrain and atmosphere detail")
	if not mobile:
		check(off.save_png("res://dist/Brumavale-Mina-sem-tocha.png")==OK,"save unlit comparison")
		check(on.save_png("res://dist/Brumavale-Mina.png")==OK,"save lit comparison")
	else:
		check(on.save_png("res://dist/Brumavale-Tocha-Mobile.png")==OK,"save mobile preview")
	check(main.model.toggle_torch(),"turn torch off through gameplay")
	var relit_off:Image=await _capture()
	check(absf(float(_terrain_stats(relit_off,24.0,72.0).lum)-float(before.lum))<0.025,"darkness returns when extinguished")
	check(main.model.toggle_torch(),"relight torch")
	p.torchTime=0.05
	main.model.tick(0.1)
	var expired:Image=await _capture()
	check(not p.torchLit and absf(float(_terrain_stats(expired,24.0,72.0).lum)-float(before.lum))<0.025,"darkness returns when fuel expires")
	if mobile:
		# Real combat preview, after the unmodified lighting checks. Use a
		# canonical creature and a clear approach, not a mocked drawing.
		p.torchTime=300.0
		p.torchLit=true
		var foe:Dictionary=main.model.state.enemies.filter(func(e):return e.rank=="general")[0]
		var hero:=Vector2i(int(p.x),int(p.y))
		var found:=false
		for delta in [Vector2i(2,0),Vector2i(-2,0),Vector2i(0,2),Vector2i(0,-2),Vector2i(1,1),Vector2i(-1,-1)]:
			var pos:Vector2i=hero+delta
			if main.model._walkable(pos) and not main.model._occupied(pos) and main.model._line_of_sight(pos,hero):
				foe.x=pos.x
				foe.y=pos.y
				found=true
				break
		check(found,"visible general approach")
		if found:
			main.model.state.enemies=[foe]
			main.model.state.targetId=foe.id
			foe.hp=foe.maxHp-1
			check(main.model._begin_enemy_warning(foe,"sweep",hero,2,1.4),"real tactical preview warning")
			var danger:Image=await _capture()
			check(danger.save_png("res://dist/Brumavale-Instinto.png")==OK,"save tactical combat preview")
			# Capture three real frames of the hero's attack. The model has
			# already resolved damage; advance only the visual TTLs here.
			var approach:=Vector2i(foe.x,foe.y)
			var adjacent:=hero
			for delta in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
				var point:Vector2i=approach+delta
				if main.model._walkable(point) and not main.model._occupied(point):
					adjacent=point
					break
			if approach.distance_to(adjacent)==1.0:
				p.x=adjacent.x;p.y=adjacent.y
				main.world._movement.erase("hero")
				main.model.state.effects=[]
				main.model.state.cooldowns.attack=0
				foe.warning=0.0
				main.model._basic_attack(foe)
				check(main.model.state.effects.any(func(e):return e.get("motionActor")=="hero"),"real combat animation preview")
				var strip:Image
				for i in 3:
					if i>0:
						for e in main.model.state.effects:e.ttl-=.075
						main.world.update_world(main.model,.075)
					var moment:Image=await _capture()
					moment.convert(Image.FORMAT_RGBA8)
					if i==0:strip=Image.create(moment.get_width()*3,moment.get_height(),false,Image.FORMAT_RGBA8)
					strip.blit_rect(moment,Rect2i(Vector2i.ZERO,moment.get_size()),Vector2i(i*moment.get_width(),0))
				check(strip.save_png("res://dist/Brumavale-Animacao.png")==OK,"save gameplay animation strip")
			main.model.set_auto_loot(false)
			main.model._damage_enemy(foe,foe.hp,"skill")
			check(main.model.state.loot[-1].items.has("spoils_caverns_rare"),"guaranteed regional loot in real preview")
			var spoils:Image=await _capture()
			check(spoils.save_png("res://dist/Brumavale-Espolios.png")==OK,"save rarity loot preview")
	if mobile:
		# Choose a real occupied city street with nearby buildings; no mocked
		# assets or altered map geometry in the release screenshots.
		main.model.dismiss_notice()
		for id in ["arvendal","drakhar"]:
			var city:Dictionary=C.MAPS[id]
			main.model._destination(id,city.start)
			p.worldMinutes=660
			p.torchLit=false
			var best:=Vector2i(city.start.x,city.start.y)
			var score:=-1
			for npc in main.model._active_npcs():
				for delta in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
					var pos:Vector2i=Vector2i(npc.x,npc.y)+delta
					if not main.model._walkable(pos) or main.model._occupied(pos):continue
					var buildings:=0
					for y in range(maxi(0,pos.y-4),mini(city.height,pos.y+5)):
						for x in range(maxi(0,pos.x-4),mini(city.width,pos.x+5)):
							if city.tiles[y][x] in ["H","W"]:buildings+=1
					if buildings>score:
						score=buildings
						best=pos
			p.x=best.x;p.y=best.y
			check(score>0,"visible inhabited regional street "+id)
			var street:Image=await _capture()
			check(street.save_png("res://dist/Brumavale-"+id.capitalize()+".png")==OK,"save regional art preview "+id)
	DirAccess.remove_absolute(main.save_path)
	main.queue_free()
	await process_frame


# Same save, camera, location, time and simulated Android profile. The
# only changed variable is the art mode; no mock composition is used.
func _compare_scene(label:String)->void:
	main.world.set_art_mode("classic")
	var old:Image=await _capture()
	main.world.set_art_mode("modern")
	var fresh:Image=await _capture()
	old.convert(Image.FORMAT_RGBA8)
	fresh.convert(Image.FORMAT_RGBA8)
	var strip:=Image.create(old.get_width()*2,old.get_height(),false,Image.FORMAT_RGBA8)
	strip.blit_rect(old,Rect2i(Vector2i.ZERO,old.get_size()),Vector2i.ZERO)
	strip.blit_rect(fresh,Rect2i(Vector2i.ZERO,fresh.get_size()),Vector2i(old.get_width(),0))
	check(strip.save_png("res://dist/Brumavale-"+label+"-Antes-Depois.png")==OK,"save actual before/after "+label)
	check(fresh.save_png("res://dist/Brumavale-"+label+"-Modernizada.png")==OK,"save new art "+label)
	var delta:=0.0
	var count:=0
	for y in range(int(old.get_height()*.29),int(old.get_height()*.75),4):
		for x in range(12,old.get_width()-12,4):
			var a:=old.get_pixel(x,y)
			var b:=fresh.get_pixel(x,y)
			delta+=(absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b))/3.0
			count+=1
	delta/=maxi(1,count)
	print("ART COMPARISON ",label,": mean RGB difference ",delta)
	check(delta>=.035,"substantial visual difference "+label)

func _compare_art()->void:
	root.size=Vector2i(420,800)
	main=Main.new()
	main.world._mobile_rendering=true
	main.world._safe_rendering=true
	main.save_path="user://brumavale-art-preview.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	main._start_game({"name":"Ari","classId":"guardian"})
	main.world.set_zoom_index(1)
	var p:Dictionary=main.model.state.player
	p.worldMinutes=660
	# Existing village path by the chapel and shops.
	p.x=14;p.y=14
	main.world._movement.clear()
	await _compare_scene("Vila")
	main.model._destination("cave",{"x":18,"y":12})
	p.worldMinutes=480
	main.model._add_item("torch",1)
	check(main.model.toggle_torch(),"light cave for art comparison")
	await _compare_scene("Mina")
	# Real framebuffer previews across the newly detailed biomes.
	for id in ["forest","desert","marsh","mountains","harbor","crypt","volcano"]:
		main.model.dismiss_notice()
		var region:Dictionary=C.MAPS[id]
		main.model._destination(id,region.start)
		p.worldMinutes=660
		p.torchLit=false
		main.world._movement.clear()
		# Choose a walkable point near a living enemy to show both terrain and art.
		var found:=false
		for enemy in main.model.state.enemies:
			for delta in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
				var pos:Vector2i=Vector2i(enemy.x,enemy.y)+delta
				if main.model._walkable(pos) and not main.model._occupied(pos):
					p.x=pos.x;p.y=pos.y
					found=true
					break
			if found:break
		var scene:Image=await _capture()
		check(scene.save_png("res://dist/Brumavale-Visual-"+id+".png")==OK,"save actual regional framebuffer "+id)
	# Preview the nine effect renderers in an actual village scene.
	main.model.dismiss_notice()
	main.model._destination("village",{"x":14,"y":14})
	p.worldMinutes=1120
	main.world._movement.clear()
	var sheet:Image
	var index:=0
	for kind in ["fire","ice","lightning","necromancy","possess","light","poison","shadow","earth"]:
		main.model.state.effects.clear()
		main.model.state.effects.append({"kind":"skill","x":p.x,"y":p.y,"ttl":0.47,"text":"","visualSpell":kind})
		var scene:Image=await _capture()
		scene.convert(Image.FORMAT_RGBA8)
		if index==0:sheet=Image.create(scene.get_width()*3,scene.get_height()*3,false,Image.FORMAT_RGBA8)
		sheet.blit_rect(scene,Rect2i(Vector2i.ZERO,scene.get_size()),Vector2i(index%3*scene.get_width(),floori(index/3.0)*scene.get_height()))
		index+=1
	check(sheet.save_png("res://dist/Brumavale-Visual-Magias.png")==OK,"save actual magic effect samples")
	main.model.state.effects.clear()
	DirAccess.remove_absolute(main.save_path)
	main.queue_free()
	await process_frame

func _run() -> void:
	await _render_profile(false)
	await _render_profile(true)
	await _compare_art()
	print("BRUMAVALE RENDER: ", "OK" if failures==0 else "%d failures" % failures)
	quit(0 if failures==0 else 1)
