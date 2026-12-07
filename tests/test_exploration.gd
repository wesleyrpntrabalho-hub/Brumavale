extends SceneTree
const Model = preload("res://game/model.gd")
const World = preload("res://game/world_view.gd")
const Content = preload("res://game/content.gd")
const Main = preload("res://game/main.gd")
var failures := 0
var model
var world

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("_run")

func feature(map_id: String, id: String) -> Dictionary:
	for f in Content.MAPS[map_id].get("features",[]):
		if f.id == id: return f
	return {}

func point(entity: Dictionary) -> Vector2i:
	return Vector2i(entity.x,entity.y)

func enter(map_id: String) -> void:
	model.dismiss_notice()
	model._destination(map_id,Content.MAPS[map_id].start)

func touch(id: String) -> void:
	model.dismiss_notice()
	var map: Dictionary = Content.MAPS[model.state.mapId]
	var f: Dictionary = feature(map.id,id)
	check(not f.is_empty(),"exists "+id)
	if f.is_empty(): return
	# Begin next to the feature, then use the real player interaction route.
	for delta in Model.DIRECTIONS:
		var pos: Vector2i = point(f)+delta
		if world.is_walkable(map.id,pos.x,pos.y) and not model._occupied(pos):
			model.state.player.x = pos.x
			model.state.player.y = pos.y
			break
	check(model.interact(point(f)),"touch "+id)

func kill_guard() -> void:
	var enemy: Dictionary = model.state.enemies[Content.MAPS[model.state.mapId].base_enemy_count-1]
	check(Content.ENEMY_TYPES[enemy.type].get("boss",false),"guardian spawn")
	model._damage_enemy(enemy,enemy.hp,"skill")

func _run() -> void:
	world = World.new()
	root.add_child(world)
	await process_frame
	model = Model.new()
	model.terrain_override = world.is_walkable
	model.start({"name":"Explorador","classId":"guardian"})
	var ids: Dictionary = {}
	var new_maps := 0
	var new_enemies := 0
	for map_id in Content.MAPS:
		var map: Dictionary = Content.MAPS[map_id]
		if map.has("root_region") and not map.get("public_city",false):
			new_maps += 1
			new_enemies += map.base_enemy_count
			check(not map.exits.is_empty(),"every new floor has an ungated return: "+map_id)
		var visited: Dictionary = {}
		var queue: Array[Vector2i] = [point(map.start)]
		visited[queue[0]] = true
		var cursor := 0
		while cursor < queue.size():
			var cell := queue[cursor]
			cursor += 1
			for delta in Model.DIRECTIONS:
				var next: Vector2i = cell+delta
				if not visited.has(next) and world.is_walkable(map_id,next.x,next.y):
					visited[next] = true
					queue.append(next)
		var taken: Dictionary = {point(map.start):true}
		for list in [map.enemies,map.npcs,map.resources,map.exits]:
			for entry in list: taken[point(entry)] = true
		for f in map.get("features",[]):
			check(not ids.has(f.id),"unique feature "+f.id)
			ids[f.id] = true
			check(visited.has(point(f)),"reachable "+map_id+"/"+f.id)
			check(not taken.has(point(f)),"feature not overlapping "+f.id)
			taken[point(f)] = true
			if f.kind=="passage":
				check(Content.MAPS.has(f.to),"valid destination "+f.id)
				check(world.is_walkable(f.to,f.spawn.x,f.spawn.y),"spawn walkable "+f.id)
				for exit in Content.MAPS[f.to].exits:
					check(point(exit)!=point(f.spawn),"no immediate return "+f.id)
				for req in ["tool","key"]:
					if f.has(req): check(Content.ITEMS.has(f[req]),"item exists "+f.id)
			if f.kind=="chest":
				for id in f.items: check(Content.ITEMS.has(id),"reward exists "+id)
	check(new_maps==16 and new_enemies==63,"32 maps, 63 new enemy spawns")
	# v5 save migration, retaining current player's equipment, stats and old worlds.
	var v5: Dictionary = model.save()
	v5.version=5
	v5.player.erase("exploration")
	v5.player.gold=73
	v5.player.mastery.sword=3
	for id in Content.MAPS:
		if Content.MAPS[id].has("root_region"): v5.worlds.erase(id)
	check(model.restore(JSON.stringify(v5)),"v5 migration")
	check(model.state.player.gold==73 and model.state.player.mastery.sword==3,"old progress preserved")
	check(model.save().worlds.size()==45,"new maps initialized")
	# Actual travel through the cave entrance and exploration tools.
	enter("cave")
	touch("amber_stair")
	check(model.state.mapId=="amber_galleries","enter second floor")
	touch("root_well")
	check(model.state.mapId=="amber_galleries","rope required")
	touch("amber_supplies")
	check(model.state.player.inventory.get("rope",0)==1 and model.state.player.inventory.get("shovel",0)==1,"free reusable tools")
	var gold: int = model.state.player.gold
	touch("amber_supplies")
	check(model.state.player.gold==gold and model.state.player.inventory.rope==1,"one-time chest")
	touch("root_well")
	check(model.state.mapId=="root_lake","rope entrance")
	check(model.state.player.inventory.rope==1,"rope retained")
	touch("lake_chest")
	check(not model._explored_flag("lake_chest"),"guardian treasure lock")
	kill_guard()
	touch("lake_chest")
	check(model._explored_flag("lake_chest"),"guardian unlock")
	model.dismiss_notice()
	var return_gate: Dictionary = Content.MAPS.root_lake.exits[0]
	model.state.player.inventory.erase("rope")
	check(model._take_step(point(return_gate)) and model.state.mapId=="amber_galleries","return without rope")
	enter("forest")
	touch("buried_roots")
	check(model.state.mapId=="root_vault","hidden shovel entrance")
	check(model.state.player.inventory.shovel==1,"shovel retained")
	touch("root_lake_pass")
	check(model.state.mapId=="root_lake","secret connection to mine")
	touch("lake_root_pass")
	check(model.state.mapId=="root_vault","secret connection back")
	# Puzzle reset, partial save progress, then solve and claim a persistent key.
	enter("ruins")
	touch("archive_stair")
	check(model.state.mapId=="valdren_library","tower floor")
	touch("observatory_gate")
	check(model.state.mapId=="valdren_library","puzzle gate locked")
	touch("archive_inscription")
	check(model.state.notice != null,"inscription readable")
	touch("archive_sun")
	touch("archive_star")
	check(model.state.player.exploration.sequence.archive==0,"wrong order resets")
	touch("archive_sun")
	var half: Dictionary = model.save()
	check(model.restore(JSON.stringify(half)),"partial puzzle restore")
	check(model.state.player.exploration.sequence.archive==1,"partial puzzle persisted")
	touch("archive_moon")
	touch("archive_star")
	check(model._explored_flag("archive_solved"),"puzzle solved")
	touch("observatory_gate")
	check(model.state.mapId=="valdren_observatory","tower top unlocked")
	kill_guard()
	touch("astral_chest")
	check(model.state.player.inventory.has("tide_key"),"tide key collected")
	enter("harbor")
	touch("harbor_gate")
	check(model.state.mapId=="tide_tunnel","harbor locked gate")
	touch("tide_to_cistern")
	check(model.state.mapId=="aurora_cistern","tunnel links cities")
	check(model._take_step(point(Content.MAPS.aurora_cistern.exits[0])),"exit cistern")
	check(model.state.mapId=="capital","arrive at Aurora")
	touch("aurora_gate")
	check(model.state.mapId=="aurora_cistern","return from Aurora")
	touch("cistern_to_tide")
	check(model.state.mapId=="tide_tunnel","return through tunnel")
	check(model.state.player.inventory.has("tide_key"),"key reusable")
	# Pressures can deal damage, but switches persist without rearming.
	enter("crypt")
	touch("ossuary_stair")
	check(model.state.mapId=="eclipse_ossuary","ossuary entrance")
	touch("sepulcher_gate")
	check(model.state.mapId=="eclipse_ossuary","key gate locked")
	var trap: Dictionary = feature("eclipse_ossuary","ossuary_trap_0")
	model.state.player.hp = model.state.player.maxHp
	var hp: int = model.state.player.hp
	check(hp>trap.damage,"test hero survives trap")
	check(model._take_step(point(trap)),"step onto trap")
	check(model.state.player.hp==hp-trap.damage,"trap deals damage")
	touch("ossuary_lever")
	hp=model.state.player.hp
	var trap2: Dictionary=feature("eclipse_ossuary","ossuary_trap_1")
	check(model._take_step(point(trap2)) and model.state.player.hp==hp,"switch disarms traps")
	touch("ossuary_cache")
	check(model.state.player.inventory.has("ossuary_key"),"ossuary key")
	touch("sepulcher_gate")
	check(model.state.mapId=="eclipse_vault","deep crypt gate")
	kill_guard()
	touch("sepulcher_cache")
	check(model._explored_flag("sepulcher_cache"),"deep crypt chest")
	model.dismiss_notice()
	check(model.restore(JSON.stringify(model.save())),"v8 full round trip")
	check(model._explored_flag("ossuary_safe") and model._explored_flag("archive_solved") and model._explored_flag("amber_supplies") and model._explored_flag("sepulcher_cache"),"all permanent progress persisted")
	check(model.state.player.inventory.has("tide_key") and model.state.player.inventory.has("ossuary_key"),"keys persisted")
	# Render every new dungeon at least once; UI accepts state with exploration fields.
	var main := Main.new()
	main.save_path = "user://brumavale-exploration-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	main._start_game({"name":"Atlas","classId":"guardian"})
	check(main.model.restore(JSON.stringify(model.save())),"interface test save")
	var ui = main.ui
	main._process(0.0)
	ui.toggle_panel("map")
	await process_frame
	await process_frame
	check(ui._active_panel=="map" and ui._panel_body.get_child_count()>20,"expanded atlas")
	ui.toggle_panel("journal")
	await process_frame
	check(ui._active_panel=="journal","expanded journal")
	ui._close_panel()
	for map_id in Content.MAPS:
		if not Content.MAPS[map_id].has("root_region"): continue
		enter(map_id)
		world.update_world(model)
		await process_frame
	world.queue_free()
	main.queue_free()
	await process_frame
	print("BRUMAVALE EXPLORATION: ", "OK" if failures==0 else "%d failures" % failures)
	quit(0 if failures==0 else 1)
