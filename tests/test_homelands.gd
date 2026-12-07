extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const W=preload("res://game/world_view.gd")
const T=preload("res://game/quest_tracker.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var world:=W.new()
	root.add_child(world)
	var m:=M.new()
	m.terrain_override=world.is_walkable
	var cities:Dictionary={}
	for race in C.LORE.RACES:
		m.start({"name":"Viajor","classId":"guardian","race":race})
		var city:String=C.HOMELANDS.city_for(race)
		cities[city]=true
		check(m.state.mapId==city and m.state.player.birthplace==city and m.state.player.level==1 and m.state.enemies.is_empty(),"safe natal city "+race)
		world.update_world(m,0.1)
		check(world.avatar_texture(m.state.player.avatar).get_size()==Vector2(48,56),"humanoid avatar "+race)
		var route:=T.route(city,"village",m.state.player)
		check(not route.is_empty() and route[0].to==C.HOMELANDS.HUB,"safe caravan route "+race)
		for edge in route:
			check(C.MAPS[edge.to].get("town",edge.to=="village"),"no hostile region")
			if edge.kind=="passage":
				var f:Dictionary=C.MAPS[m.state.mapId].features.filter(func(x):return x.kind=="passage" and T.point(x)==edge.point)[0]
				check(m._activate_feature(f),"real passage "+race)
			else:
				check(m._take_step(edge.point),"real gate "+race)
		check(m.state.mapId=="village","reaches campaign "+race)
		check(m.restore(m.save()) and m.state.player.birthplace==city,"origin persisted "+race)
		m._lose_fight()
		check(m.state.mapId==city,"respawn at homeland "+race)
	check(cities.size()==12 and C.MAPS.size()==43,"12 cities and 43 maps")
	check(world._dragon_scale("dragon_young")<1 and world._dragon_scale("dragon_drake")>1.5,"dragon sizes distinct")
	m.start({"name":"Antigo","classId":"guardian"})
	var old:Dictionary=m.save()
	old.player.erase("birthplace")
	for id in C.MAPS:
		if C.MAPS[id].get("public_city",false): old.worlds.erase(id)
	check(m.restore(old) and m.state.mapId=="village" and m.state.player.birthplace=="village" and m.save().worlds.size()==43,"legacy progress without relocation")
	world.queue_free()
	await process_frame
	print("BRUMAVALE HOMELANDS: ","OK" if failures==0 else "FAILED")
	quit(failures)
