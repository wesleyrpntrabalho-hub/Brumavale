extends SceneTree
const C=preload("res://game/content.gd")
const A=preload("res://game/adventure_director.gd")
const M=preload("res://game/model.gd")
const B=preload("res://game/biomes.gd")
var failures:=0

func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize()->void:
	call_deferred("_run")

func visit(model, id:String)->void:
	model.dismiss_notice()
	model._destination(id,C.MAPS[id].start)
	model.dismiss_notice()

func contact(model)->bool:
	model.dismiss_notice()
	if model.state.adventureSites.is_empty(): return false
	var marker:Dictionary=model.state.adventureSites[0]
	for d in M.DIRECTIONS:
		var pos: Vector2i=Vector2i(marker.x,marker.y)+d
		if model._walkable(pos) and not model._occupied(pos):
			model.state.player.x=pos.x
			model.state.player.y=pos.y
			return model.interact(Vector2i(marker.x,marker.y))
	return false

func start_scene(model, id:String,kind:String)->bool:
	visit(model,id)
	var p:Dictionary=model.state.player
	var region:String=C.MAPS[id].get("root_region",id)
	var seen:Array=A.MAP_SCENES[id].filter(func(other):return other!=kind)
	p.adventure=A.fresh(1147)
	p.adventure.regions[region]={"trust":0,"peril":0,"pending":{},"last":"","seen":seen}
	if A.ANCHORS.has(kind):
		var anchor:Vector2i=Vector2i(A.ANCHORS[kind][0],A.ANCHORS[kind][1])
		for step in M.DIRECTIONS:
			var pos: Vector2i=anchor+step
			if model._walkable(pos) and not model._occupied(pos):
				p.x=pos.x
				p.y=pos.y
				break
	if model._generate_adventure(): return p.adventure.active.kind==kind
	for zone in C.MAPS[id].zones:
		p.x=zone.center.x
		p.y=zone.center.y
		if model._generate_adventure(): return p.adventure.active.kind==kind
	return false

func _run()->void:
	var model:=M.new()
	model.start({"name":"Cronista","classId":"guardian"})
	var p:Dictionary=model.state.player
	while p.level<75: model._award_xp(p.nextXp-p.xp)
	var baseline:Dictionary=model.save()
	check(B.CHRONOLOGY.size()==6 and B.FAMILIES.size()==9,"world chronology and seals")
	check(A.FIRST_DELAY>=70 and A.MIN_DELAY>=150 and A.RECENT_STEPS>=90,"encounters much more spaced")
	var tested:=0
	var flows:Dictionary={}
	for id in C.MAPS:
		if C.MAPS[id].get("public_city",false): continue
		check(A.MAP_SCENES.has(id),"explicit local whitelist "+id)
		if id=="home":
			check(A.MAP_SCENES[id].is_empty(),"no private refuge events")
			continue
		var options:Array=A.MAP_SCENES[id]
		check(not options.is_empty(),"local stories "+id)
		var data:=A.fresh(49)
		for i in 60:
			data.serial=i
			var key:String=A.select(data,C.MAPS[id],bool(i%2),A.rng(data))
			check(key in options,"directed selection stays on map "+id)
			if id not in A.SOCIAL_MAPS:
				check(A.SCENES[key].has("origin") and A.flow(key)!="aid" and A.flow(key)!="trail","deep areas use traces, not wandering merchants "+id)
		for kind in options:
			if A.flow(kind)=="trail": continue
			var scene:Dictionary=A.SCENES[kind]
			var flow:String=A.flow(kind)
			flows[flow]=true
			check(C.ITEMS.has(scene.supply) and C.ITEMS.has(scene.reward),"actual resources "+kind)
			check(model.restore(baseline),"reset")
			check(start_scene(model,id,kind),"real generated local scene "+kind)
			p=model.state.player
			if p.adventure.active.is_empty(): continue
			var a:Dictionary=p.adventure.active
			check(a.kind==kind and a.map==id,"correct placement "+kind)
			if A.ANCHORS.has(kind):
				var anchor:Vector2i=Vector2i(A.ANCHORS[kind][0],A.ANCHORS[kind][1])
				check(model._distance(Vector2i(a.origin.x,a.origin.y),anchor)<=5,"near related town establishment "+kind)
			check(model.restore(JSON.stringify(model.save())),"persist local encounter "+kind)
			p=model.state.player
			a=p.adventure.active
			check(contact(model),"interact locally "+kind)
			var gold:int=p.gold
			match flow:
				"aid":
					model._add_item(scene.supply,1)
					var count:int=p.inventory.get(scene.supply,0)
					check(model.dialogue_choice("give") and p.inventory.get(scene.supply,0)==count-1,"aid consumes real item "+kind)
				"puzzle":
					check(not model.dialogue_choice("answer:999"),"reject forged answer")
					check(model.dialogue_choice("answer:"+str(scene.correct)),"solve authored riddle "+kind)
				"inspect","hazard":
					model._add_item(scene.supply,1)
					var count:int=p.inventory.get(scene.supply,0)
					check(model.dialogue_choice("secure") and p.inventory.get(scene.supply,0)==count-1,"secure with supply "+kind)
				"hunt":
					check(a.threat in scene.species,"correct local creature")
					check(model.dialogue_choice("follow") and contact(model) and model.dialogue_choice("fight"),"real hunt")
					if a.has("enemy"):
						model.dismiss_notice()
						model._damage_enemy(a.enemy,1000000,"damage")
			check(p.adventure.active.is_empty() and p.adventure.completed==1,"ends without fetch-return chain "+kind)
			check(p.adventure.remaining>=A.MIN_DELAY and p.adventure.remaining<=A.MAX_DELAY,"cooldown "+kind)
			check(p.adventure.history[0].kind==kind and p.adventure.history[0].result=="good","outcome persists "+kind)
			check(flow=="aid" or p.gold==gold,"no magical coins from anonymous ruins "+kind)
			check(model.restore(JSON.stringify(model.save())),"resolved quest save "+kind)
			p=model.state.player
			var memory:Dictionary=A.region(p.adventure,a.region)
			check(kind in memory.seen and memory.pending.is_empty(),"no repetitive sequel or replay "+kind)
			check(A.select(p.adventure,C.MAPS[id],true,A.rng(p.adventure))=="","exhausted story never repeats "+kind)
			tested+=1
	check(tested==39 and flows.size()==5,"39 authored scenes across five flows")
	# Refusing changes neither money nor reputation, and remains remembered after reload.
	check(model.restore(baseline) and start_scene(model,"village","city_relief") and contact(model),"refusal scene")
	p=model.state.player
	check(model.dialogue_choice("ignore"),"neutral refusal")
	check(p.adventure.active.is_empty() and p.adventure.abandoned==0 and p.adventure.regions.village.trust==0 and p.adventure.regions.village.peril==0,"no punishment just for refusing")
	check(model.restore(JSON.stringify(model.save())) and "city_relief" in model.state.player.adventure.regions.village.seen,"declined scene remembered")
	# Actual risk and distinct cost, no duplicate rewards.
	check(model.restore(baseline) and start_scene(model,"cave","mine_support") and contact(model),"hazard path")
	p=model.state.player
	for seed_value in range(1,1000):
		p.adventure.seed=seed_value
		if not A.dice(p.adventure,p.adventure.active,model._adventure_bonus(p.adventure.active),model._adventure_dc(p.adventure.active)).success: break
	var hp:int=p.hp
	check(model.dialogue_choice("study") and p.hp<hp and p.hp>0 and p.adventure.completed==0,"failed hazard injures but cannot kill")
	# Even generic old road scenes cannot repeat across different regions.
	var global_memory:=A.fresh(12)
	A.note_encounter(global_memory,{"kind":"caravan","region":"village"})
	for i in 100:
		global_memory.serial=i
		check(A.select(global_memory,C.MAPS.harbor,true,A.rng(global_memory))!="caravan","no identical story in another map")
	# Same regional family does not permit a sequel in an unrelated floor.
	var d:=A.fresh(9)
	d.serial=10
	d.regions.cave={"trust":0,"peril":3,"last":"cave","seen":["cave"],"pending":{"kind":"fallout","map":"cave","name":"Nara","past":"O eco dos mineiros","after":12}}
	check(A.select(d,C.MAPS.cave,true,A.rng(d))!="fallout","not immediate")
	d.serial=12
	check(A.select(d,C.MAPS.cave,true,A.rng(d))=="fallout","delayed sequel at its own place")
	check(A.select(d,C.MAPS.amber_galleries,true,A.rng(d))!="fallout","never a social sequel underground")
	# Migration from old director schema preserves its history and reduces spam.
	check(model.restore(baseline),"migration baseline")
	var legacy:Dictionary=model.save().duplicate(true)
	legacy.player.adventure.erase("director")
	legacy.player.adventure.erase("recent_kinds")
	legacy.player.adventure.remaining=1
	legacy.player.adventure.history=[{"kind":"caravan","map":"village","name":"Nara","result":"good","id":1}]
	check(model.restore(JSON.stringify(legacy)) and model.state.player.adventure.remaining>=A.FIRST_DELAY and "caravan" in model.state.player.adventure.regions.village.seen,"old save retains encounter history, new delay")
	print("WORLD STORY TESTS: ","OK" if failures==0 else "%d failures"%failures)
	quit(failures)
