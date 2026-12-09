extends SceneTree
const C=preload("res://game/content.gd")
const Model=preload("res://game/model.gd")
const World=preload("res://game/world_view.gd")
const Main=preload("res://game/main.gd")
const Art=preload("res://game/visuals.gd")
var failures:=0

func check(ok: bool,msg: String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize()->void:
	call_deferred("_run")

func pos(e: Dictionary)->Vector2i:
	return Vector2i(e.x,e.y)

func feature(map: Dictionary,id: String)->Dictionary:
	for f in map.features:
		if f.id==id: return f
	return {}

func touch(model, f: Dictionary)->void:
	model.dismiss_notice()
	for d in Model.DIRECTIONS:
		var p: Vector2i=pos(f)+d
		if model._walkable(p) and not model._occupied(p):
			model.state.player.x=p.x
			model.state.player.y=p.y
			break
	check(model.interact(pos(f)),"touch "+str(f.id))

func _run()->void:
	seed(1717)
	var world:=World.new()
	root.add_child(world)
	await process_frame
	var model:=Model.new()
	model.terrain_override=world.is_walkable
	model.start({"name":"Cartógrafo","classId":"guardian"})
	model.set_auto_loot(false)
	var old_area:=0
	var area:=0
	var mobs:=0
	var resources:=0
	var marks:=0
	var chests:=0
	var elites:=0
	var loot_types: Dictionary={}
	var feature_ids: Dictionary={}
	for id in C.BASE_MAPS:
		var m: Dictionary=C.MAPS[id]
		var old: Dictionary=C.BASE_MAPS[id]
		old_area+=old.width*old.height
		area+=m.width*m.height
		mobs+=m.legacy_enemy_count-old.enemies.size()
		resources+=m.resources.filter(func(e):return not e.has("regional_city")).size()-old.resources.size()
		check(m.width==old.width*3 and m.height==old.height*2 and m.tiles.size()==m.height,"sixfold area "+id)
		check(m.start==old.start and m.exits==old.exits,"preserved locations "+id)
		# New NPC metadata preserves all authored names/IDs/dialogue and positions.
		for i in old.npcs.size():
			for key in old.npcs[i]:
				check(m.npcs[i].get(key)==old.npcs[i][key],"legacy NPC "+id+"/"+str(key))
		check(m.enemies.slice(0,old.enemies.size())==old.enemies and m.resources.slice(0,old.resources.size())==old.resources,"legacy entities "+id)
		check(m.zones.size()==5,"five sectors "+id)
		var cuts: Array=C.FRONTIER.REGIONS[id].cuts
		var allowed: Dictionary={}
		for cell in cuts: allowed[Vector2i(cell[0],cell[1])]=true
		for y in m.height:
			check(m.tiles[y].length()==m.width,"map row length "+id)
			if y>=old.height: continue
			for x in old.width:
				if m.tiles[y][x]!=old.tiles[y][x]:
					var gate:bool=allowed.has(Vector2i(x,y)) and C.BLOCKED_TILES.contains(old.tiles[y][x]) and world.is_walkable(id,x,y)
					var aurora_cell:=Vector2i(x,y)
					var aurora_wall:bool=x in [0,77] or y in [0,55]
					var aurora_cleanup:bool=id=="capital" and old.tiles[y][x] in ["T","^"] and not aurora_cell in C.AURORA_WATCHTOWERS and m.tiles[y][x]==("#" if aurora_wall else ".")
					check(gate or aurora_cleanup,"only intentional gates or Aurora tower cleanup "+id)
		# Escape from the old centre without accidentally using any exit.
		var forbidden: Dictionary={}
		for e in m.exits+m.npcs: forbidden[pos(e)]=true
		var visited: Dictionary={pos(m.start):true}
		var queue: Array[Vector2i]=[pos(m.start)]
		var index:=0
		while index<queue.size():
			var cur: Vector2i=queue[index]
			index+=1
			for d in Model.DIRECTIONS:
				var next: Vector2i=cur+d
				if not visited.has(next) and not forbidden.has(next) and world.is_walkable(id,next.x,next.y):
					visited[next]=true
					queue.append(next)
		if id=="capital":
			var towers:Array[Vector2i]=[]
			for y in m.height:
				for x in m.width:
					if m.tiles[y][x] in ["T","^"]:towers.append(Vector2i(x,y))
			check(towers.size()==8 and towers.all(func(p):return p in C.AURORA_WATCHTOWERS),"exactly eight intentional towers")
			check(m.npcs.size()==38 and m.resources.size()==47 and m.features.size()==17,"unchanged Aurora population, services and objectives")
			for e in m.npcs+m.exits+m.features+m.resources:
				var p:=pos(e)
				check(world.is_walkable(id,p.x,p.y) and (visited.has(p) or Model.DIRECTIONS.any(func(d):return visited.has(p+d))),"Aurora accessible "+str(e.get("id",e.get("to",""))))
			for y in m.height:
				check(not world.is_walkable(id,0,y) and not world.is_walkable(id,m.width-1,y),"western and eastern boundary remains closed")
			for x in m.width:
				check(not world.is_walkable(id,x,0) and not world.is_walkable(id,x,m.height-1),"northern and southern boundary remains closed")
		var taken: Dictionary={}
		for e in old.enemies+old.npcs+old.exits+old.resources+old.get("features",[]): taken[pos(e)]=true
		for e in m.enemies.slice(old.enemies.size())+m.resources.slice(old.resources.size())+m.features.slice(old.get("features",[]).size()):
			check(not taken.has(pos(e)),"no overlap "+e.id)
			taken[pos(e)]=true
			check(visited.has(pos(e)),"connected extension "+e.id)
		for f in m.features:
			check(not feature_ids.has(f.id),"unique feature "+f.id)
			feature_ids[f.id]=true
			if not str(f.id).begins_with("frontier-"): continue
			if f.kind=="survey": marks+=1
			if f.kind=="chest":
				chests+=1
				for item in f.items: check(C.ITEMS.has(item),"valid supply "+item)
		for e in m.enemies:
			if not e.get("elite",false): continue
			elites+=1
			loot_types[e.rare_loot]=true
			check(C.ITEMS.has(e.rare_loot) and e.id==m.survey.elite,"elite reward "+e.id)
		if old.enemies.is_empty(): check(m.enemies.is_empty() and m.survey.elite=="","safe cities and property "+id)
	check(C.BASE_MAPS.size()==29 and area==401280 and area==old_area*6,"exact expansion size")
	check(mobs==790 and resources==555 and marks==145 and chests==87 and elites==25 and loot_types.size()==8,"all additions covered")
	# A v7 save from before the frontier has no added enemy records.
	model._destination("cave",C.MAPS.cave.start)
	var original_boss: Dictionary=model.state.enemies[C.MAPS.cave.base_enemy_count-1]
	model._damage_enemy(original_boss,original_boss.hp,"skill")
	model.state.player.gold=123
	model.state.player.mastery.sword=4
	var former: Dictionary=model.save()
	former.version=7
	for id in C.MAPS:
		former.worlds[id].enemies=former.worlds[id].enemies.slice(0,C.MAPS[id].base_enemy_count)
	former.player.exploration.flags["amber_supplies"]=true
	check(model.restore(JSON.stringify(former)),"migrate real v7 shape")
	check(model.state.mapId=="cave" and model.state.player.gold==123 and model.state.player.mastery.sword==4 and model._explored_flag("amber_supplies"),"v7 campaign preserved")
	check(not model.state.enemies[C.MAPS.cave.base_enemy_count-1].alive and model.state.enemies.size()==C.MAPS.cave.enemies.size(),"preserve dead boss append new spawns")
	var same_loot:=false
	for l in model.state.loot:
		if l.items.has("relic"):same_loot=true
	check(same_loot,"preserve boss relic")
	# Every new mission gates its reward on five distinct visits and elite
	# where required; one-time rewards, no need to accept a new city quest.
	for id in C.BASE_MAPS:
		model.dismiss_notice()
		var m: Dictionary=C.MAPS[id]
		model._destination(id,m.start)
		var chest: Dictionary=feature(m,m.survey.treasure)
		check(not model._activate_feature(chest),"unvisited chest locked "+id)
		for zone in m.zones:
			var f: Dictionary=feature(m,zone.marker)
			touch(model,f)
			check(model._explored_flag(f.id),"survey flag "+f.id)
		model.dismiss_notice()
		if not str(m.survey.elite).is_empty():
			check(not model._activate_feature(chest),"elite required "+id)
			var enemy: Dictionary=model._find_id(model.state.enemies,m.survey.elite)
			check(enemy.maxHp>int(C.ENEMY_TYPES[enemy.type].hp),"elite stronger "+id)
			model._damage_enemy(enemy,enemy.hp,"skill")
			check(model._explored_flag("defeat:"+enemy.id),"elite defeated flag "+id)
			check(is_equal_approx(enemy.respawn,75.0 if enemy.get("rare",false) else 120.0),"ranked elite respawn "+id)
		touch(model,chest)
		check(model._explored_flag(chest.id),"reward unlocked "+id)
		model.dismiss_notice()
		var wallet:int=model.state.player.gold
		check(not model._activate_feature(chest) and model.state.player.gold==wallet,"no repeated reward "+id)
		print("FRONTIER ",id," OK")
	# Walk all the way to a distant sector across contiguous terrain.
	model._destination("village",C.MAPS.village.start)
	var target: Vector2i=pos(C.MAPS.village.zones.back().center)
	check(model.go_to(target),"long path generated")
	check(model.state.path.size()>50,"actual long path")
	for i in 3000:
		if pos(model.state.player)==target: break
		model.tick(0.12)
	check(model.state.mapId=="village" and pos(model.state.player)==target,"walk across new sectors with no loading screen")
	# Chunk geometry remains globally anchored; terrain slices exactly match
	# the equivalent region of the full raster.
	var m: Dictionary=C.MAPS.village
	var patch:=Rect2i(23,24,6,5)
	var image: Image=Art.terrain_image(m,patch)
	var full: Image=Art.terrain_image(m,Rect2i(20,20,12,12))
	check(image.get_data()==full.get_region(Rect2i((patch.position-Vector2i(20,20))*32,patch.size*32)).get_data(),"pixel-perfect chunk boundaries")
	world.update_world(model)
	await process_frame
	check(world._chunk_nodes.size()>0 and world._ground_cache.size()<=16,"bounded visible cache")
	check(world.tile_at(world._overlay.to_global(Vector2(target*16)+Vector2(8,8)))==target,"touch in distant sector")
	# All exploration flags survive the new save version; malformed v10 missing
	# spawn data is still rejected rather than resetting the campaign.
	var saved: Dictionary=model.save()
	check(saved.version==14 and model.restore(JSON.stringify(saved)),"v13 round trip distant sector")
	for id in C.BASE_MAPS:
		check(model._explored_flag(C.MAPS[id].survey.treasure),"saved mission "+id)
	var corrupt: Dictionary=saved.duplicate(true)
	corrupt.worlds.forest.enemies.pop_back()
	check(not model.restore(corrupt),"reject truncated v8 spawn data")
	# Confirm every rare item can drop via actual elite combat logic.
	model._destination("eclipse",C.MAPS.eclipse.start)
	var elite: Dictionary=model._find_id(model.state.enemies,C.MAPS.eclipse.survey.elite)
	var dropped:=false
	for i in 100:
		elite.alive=true
		elite.hp=elite.maxHp
		model._damage_enemy(elite,elite.hp,"skill")
		if model.state.loot.back().items.has(elite.rare_loot):
			dropped=true
			break
	check(dropped,"actual named elite loot")
	# Atlas and journal render at narrow phone size, including local detail
	# view and 29-mission summary, using the actual expanded saved world.
	var main:=Main.new()
	main.save_path="user://brumavale-frontier-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	main._start_game({"name":"Atlas","classId":"guardian"})
	check(main.model.restore(JSON.stringify(saved)),"UI uses expanded save")
	main._process(0.0)
	main.ui.size=Vector2(360,640)
	main.ui._layout()
	main.ui.toggle_panel("map")
	await process_frame
	await process_frame
	check(main.ui._active_panel=="map","atlas works")
	main.ui.toggle_panel("journal")
	await process_frame
	check(main.ui._active_panel=="journal","journal works")
	main.queue_free()
	world.queue_free()
	await process_frame
	for suffix in ["",".bak",".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path("user://brumavale-frontier-test.json"+suffix))
	print("BRUMAVALE FRONTIER: ","OK" if failures==0 else str(failures)+" failures")
	quit(1 if failures else 0)
