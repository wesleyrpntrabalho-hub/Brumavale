extends SceneTree
const C=preload("res://game/content.gd")
const M=preload("res://game/model.gd")
const T=preload("res://game/quest_tracker.gd")
const V=preload("res://game/visuals.gd")
const B=preload("res://game/biomes.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize():
	call_deferred("_run")
func _run():
	var m:=M.new()
	m.start({"name":"Viajante","classId":"guardian","race":"dragonkin"})
	var total:=0
	var houses:Dictionary={}
	var locals:=0
	var monsters:=0
	for race in C.HOMELANDS.BIRTHPLACES:
		var id:String=C.HOMELANDS.city_for(race)
		var city:Dictionary=C.MAPS[id]
		var count:=0
		var human:=0
		for n in city.npcs:
			if city.npc_races[n.id]==race: count+=1
			if city.npc_races[n.id]=="human": human+=1
		check(city.dominant_race==race and count>=12 and count*1.0/city.npcs.size()>=.70,"dominant inhabitants "+id)
		if race=="dragonkin": check(human<=1,"nearly no humans in dragon city")
		total+=city.npcs.size()
		check(city.enemies.is_empty(),"safe city "+id)
		if C.HOMELANDS.CITIES.has(id):
			var parent:Dictionary=C.MAPS[city.root_region]
			check(city.world_pos!=parent.world_pos and city.features.any(func(f):return f.get("to","")==parent.id),"physical frontier "+id)
			var img:=V.terrain_image(city,Rect2i(1,1,mini(city.width-2,32),mini(city.height-2,24)))
			var hash_value:String=img.get_data().hex_encode().sha256_text()
			check(not houses.has(hash_value),"distinct house visuals "+id)
			houses[hash_value]=true
	for id in C.TERRITORIES.HABITATS:
		var map:Dictionary=C.MAPS[id]
		var added:int=map.get("territory_spawn_count",0)
		check(added>=2,"native fauna "+id)
		for e in map.enemies.slice(-added):
			check(e.type in C.TERRITORIES.HABITATS[id] and not map.road_tiles.has(B.point(e)) and B.walkable(map,B.point(e)),"habitat away from route "+e.id)
		check(not map.roadside_lodges.is_empty(),"regional shelter "+id)
		monsters+=added
		locals+=map.npcs.filter(func(n):return n.get("ambient_resident",false)).size()
		for gate in map.exits:
			if not C.MAPS[gate.to].has("root_region"): check(map.road_tiles.has(B.point(gate)),"road reaches exit "+id+" "+gate.to)
	check(C.MAPS[C.HOMELANDS.HUB].exits.size()==1 and C.MAPS[C.HOMELANDS.HUB].exits[0].to=="village","hub remains local")
	var old:Dictionary=m.save()
	old.mapId=C.HOMELANDS.HUB
	old.player.x=30
	old.player.y=21
	old.player.gold=555
	for id in C.TERRITORIES.HABITATS:
		old.worlds[id].enemies=old.worlds[id].enemies.slice(0,old.worlds[id].enemies.size()-C.MAPS[id].get("territory_spawn_count",0))
	check(m.restore(JSON.stringify(old)) and m.state.player.gold==555 and m.state.mapId==C.HOMELANDS.HUB,"v14 migration and saved hub visitor")
	check(T.route(C.HOMELANDS.HUB,"drakhar",m.state.player).size()>3,"hub no global shortcut")
	print("TERRITORIES: ",total," city residents; ",locals," frontier residents; ",monsters," new creatures; ",houses.size()," distinct house samples")
	print("BRUMAVALE TERRITORIES: ","OK" if failures==0 else "FAILED")
	quit(failures)
