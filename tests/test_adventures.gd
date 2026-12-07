extends SceneTree

const C=preload("res://game/content.gd")
const M=preload("res://game/model.gd")
const A=preload("res://game/adventure_director.gd")
const Lore=preload("res://game/living_rules.gd")
const World=preload("res://game/world_view.gd")
const Main=preload("res://game/main.gd")
var failures:=0

func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize()->void:
	call_deferred("_run")

func go(model,id:String)->void:
	model.dismiss_notice()
	model._destination(id,C.MAPS[id].start)
	model.dismiss_notice()

func touch(model,marker:Dictionary)->bool:
	model.dismiss_notice()
	for d in M.DIRECTIONS:
		var cell:Vector2i=Vector2i(marker.x,marker.y)+d
		if model._walkable(cell) and not model._occupied(cell):
			model.state.player.x=cell.x
			model.state.player.y=cell.y
			return model.interact(Vector2i(marker.x,marker.y))
	return false

func contact(model)->bool:
	return model.state.adventureSites.size()==1 and touch(model,model.state.adventureSites[0])

func reachable(model,from:Vector2i,to:Vector2i)->bool:
	var p:Dictionary=model.state.player
	var former:=Vector2i(int(p.x),int(p.y))
	p.x=from.x
	p.y=from.y
	var path:Variant=model._find_path(func(cell): return model._distance(cell,to)<=1)
	p.x=former.x
	p.y=former.y
	return path!=null

func _run()->void:
	seed(1919)
	var world:=World.new()
	root.add_child(world)
	await process_frame
	var model:=M.new()
	model.terrain_override=world.is_walkable
	model.start({"name":"Explorador","classId":"guardian","race":"sylvan"})
	var p:Dictionary=model.state.player
	var old:=model.save()
	old.version=9
	old.player.erase("adventure")
	check(model.restore(JSON.stringify(old)),"v9 migration")
	p=model.state.player
	check(model.save().version==14 and p.adventure.active.is_empty() and p.level==1 and p.avatar.race=="sylvan","migration preserves character")
	go(model,"village")
	var steps:int=p.adventure.remaining
	for i in 10: model.tick(0.12)
	check(p.adventure.remaining==steps,"idling cannot generate events")
	# Walk an actual route, not teleporting to fake exploration.
	p.adventure.seed=4271
	p.adventure.remaining=20 # Controlled test; production uses a longer delay.
	var goal:Vector2i=model._adventure_tile(model._point(p),25,32,model._adventure_forbidden(),A.rng(p.adventure,17))
	check(goal!=M.NO_TILE,"walking route")
	var path:Variant=model._find_path(func(cell): return cell==goal)
	if path==null:
		check(false,"route accessible")
		quit(1)
		return
	p.adventure.seed=4271
	for cell in path:
		model._take_step(cell)
		if not p.adventure.active.is_empty(): break
	check(not p.adventure.active.is_empty(),"event triggered by actual exploration")
	if p.adventure.active.is_empty():
		quit(1)
		return
	check(p.adventure.recent.size()>=20 and model.state.adventureSites.size()==1,"encounter physically placed")
	var first:Dictionary=p.adventure.active.duplicate(true)
	go(model,"cave")
	check(model.state.adventureSites.is_empty(),"not projected into wrong map")
	check(model.restore(JSON.stringify(model.save())),"save with off-map adventure")
	p=model.state.player
	check(p.adventure.active==first,"preserved story and sites")
	go(model,"village")
	check(model.state.adventureSites.size()==1,"returned event")
	check(contact(model) and model.dialogue_choice("follow"),"accept first story before abandoning")
	model.dismiss_notice()
	check(model.abandon_adventure() and p.adventure.abandoned==1 and p.adventure.regions.village.peril==3,"abandon has regional consequence")
	model.dismiss_notice()
	check(A.select(p.adventure,C.MAPS.village,false,A.rng(p.adventure))!="fallout","sequel not immediate")
	p.adventure.serial+=2
	check(model._generate_adventure() and p.adventure.active.kind=="fallout" and p.adventure.active.name==first.name and p.adventure.active.past==A.SCENES[first.kind].title,"ignored story creates coherent sequel")
	model.abandon_adventure()
	model.dismiss_notice()
	check(p.adventure.regions.village.pending.is_empty(),"sequel doesn't loop automatically")
	# Every scene, both successful and failed tests, real supply use and outcome.
	model.start({"name":"Cronista","classId":"mystic"})
	p=model.state.player
	while p.level<75: model._award_xp(p.nextXp-p.xp)
	p.adventure.seed=1919
	var base:=model.save()
	var total:=0
	for kind in A.SCENES.keys().filter(func(id):return A.flow(id)=="trail"):
		for success in [true,false]:
			check(model.restore(base),"reset test character")
			p=model.state.player
			# Use a real generated placement then exercise every authored scene.
			go(model,"village")
			check(model._generate_adventure(),"generate scene test")
			var a:Dictionary=p.adventure.active
			a.kind=kind
			model._sync_adventure()
			var scene:Dictionary=A.SCENES[kind]
			check(C.ITEMS.has(scene.supply) and C.ITEMS.has(scene.reward),"valid scene materials "+kind)
			var from:Vector2i=model._point(p)
			check(reachable(model,from,model._point(a.origin)) and reachable(model,model._point(a.origin),model._point(a.site)) and reachable(model,model._point(a.site),model._point(a.detour)),"reachable chain "+kind)
			check(contact(model) and model.state.notice.kind=="adventure","encounter dialogue "+kind)
			check(not model.dialogue_choice("share"),"early reward denied")
			var supply:int=int(p.inventory.get(scene.supply,0))
			if success:
				model._add_item(scene.supply,1)
				supply+=1
				check(model.dialogue_choice("prepare") and int(p.inventory.get(scene.supply,0))==supply-1 and a.prepared,"prepare consumes once "+kind)
			else:
				check(model.dialogue_choice("follow") and int(p.inventory.get(scene.supply,0))==supply,"free route "+kind)
			check(a.stage=="site" and not model.dialogue_choice("test"),"can't resolve at a distance")
			check(contact(model),"physical second site")
			# Choose deterministic RNG seed for each tested branch; actual roll
			# happens via the dialogue, not by directly setting outcome.
			for new_seed in range(1,500):
				p.adventure.seed=new_seed
				if A.dice(p.adventure,a,model._adventure_bonus(a),model._adventure_dc(a)).success==success: break
			check(model.dialogue_choice("test") and a.roll.success==success,"real seeded roll "+kind)
			var roll:Dictionary=a.roll.duplicate(true)
			check(not model.dialogue_choice("test"),"no reroll")
			var snapshot:=model.save()
			check(model.restore(JSON.stringify(snapshot)),"persist challenge state")
			p=model.state.player
			a=p.adventure.active
			check(a.roll==roll,"roll remains fixed on reload")
			if not success:
				check(a.stage=="detour" and contact(model),"failure opens physical complication "+kind)
				var hp:int=p.hp
				var mins:float=p.worldMinutes
				var force:bool=total%4==3
				check(model.dialogue_choice("force" if force else "detour"),"complication resolved")
				check(p.hp>0 and (p.hp<hp if force else p.hp==hp),"cost of decision")
				check(is_equal_approx(p.worldMinutes,fposmod(mins+(5 if force else 35),1440.0)),"time cost")
			check(a.stage=="return" and contact(model),"return to original actor "+kind)
			var gold:int=p.gold
			var reward_count:int=int(p.inventory.get(scene.reward,0))
			var wanted:int=model._adventure_gold(a,success)
			check(model.dialogue_choice("share" if success else "keep"),"finish "+kind)
			check(p.gold==gold+wanted and int(p.inventory.get(scene.reward,0))==reward_count+1 and p.adventure.completed==1,"actual payout "+kind)
			check(p.adventure.active.is_empty() and model.state.adventureSites.is_empty() and not model.dialogue_choice("share"),"single payout")
			check(p.adventure.history[0].roll==roll and p.adventure.history[0].result==("good" if success else "profit"),"history records outcome")
			var memory:Dictionary=p.adventure.regions.village
			check(memory.trust==(4 if success else -2) and memory.peril==(0 if success else 2),"trust and danger")
			if scene.tone!="followup" and not memory.pending.is_empty():
				check(memory.pending.kind==("favor" if success else "debt") and memory.pending.map=="village","regional sequel scheduled")
				model.dismiss_notice()
				check(A.select(p.adventure,C.MAPS.village,false,A.rng(p.adventure))!=memory.pending.kind,"sequel delayed")
				p.adventure.serial+=2
				check(model._generate_adventure() and p.adventure.active.kind==("favor" if success else "debt") and p.adventure.active.name==a.name,"causal followup "+kind)
			total+=1
		print("ADVENTURE ",kind," BOTH PATHS OK")
	check(total==20,"all ten situations tested both ways")
	# Test context-sensitive selection independent of geometry.
	var day:=A.fresh(19)
	var day_scenes:Dictionary={}
	var night_scenes:Dictionary={}
	for i in 100:
		day.serial=i
		day_scenes[A.select(day,C.MAPS.village,false,A.rng(day))]=true
		night_scenes[A.select(day,C.MAPS.village,true,A.rng(day))]=true
	check(not day_scenes.has("night") and night_scenes.has("night") and day_scenes.size()>=4,"time changes available story types")
	# Trust has real merchant effects.
	check(model.restore(base),"merchant baseline")
	p=model.state.player
	var old_price:int=Lore.buy_price("merchant","living_ring",C.ITEMS.living_ring,p)
	p.adventure.regions.village={"trust":20,"peril":0,"pending":{},"last":""}
	check(Lore.buy_price("merchant","living_ring",C.ITEMS.living_ring,p)<old_price,"trust lowers price")
	p.adventure.regions.village.peril=20
	go(model,"village")
	model._generate_adventure()
	check(model._adventure_dc(p.adventure.active)>=16,"peril raises difficulty")
	# Every existing exploration region can place a non-overlapping chain.
	var maps_tested:=0
	for id in C.MAPS:
		p.adventure=A.fresh(632+maps_tested)
		go(model,id)
		if id=="home" or C.MAPS[id].get("public_city",false):
			check(not model._generate_adventure(),"no encounters in private refuge")
			continue
		if not model._generate_adventure():
			for zone in C.MAPS[id].zones:
				p.x=zone.center.x
				p.y=zone.center.y
				if model._generate_adventure(): break
		var a:Dictionary=p.adventure.active
		check(not a.is_empty(),"generation possible in "+id)
		if a.is_empty(): continue
		var blocked:Dictionary=model._adventure_forbidden()
		for pos in [a.origin,a.site,a.detour]:
			check(model._walkable(model._point(pos)) and not blocked.has(model._point(pos)),"nonoverlap on "+id)
		check(reachable(model,model._point(p),model._point(a.origin)) and reachable(model,model._point(a.origin),model._point(a.site)),"accessible sites "+id)
		maps_tested+=1
	check(maps_tested==36,"all public maps support encounters")
	# Combat branch uses a real combatant; save retains HP and doesn't modify static spawns.
	check(model.restore(base),"combat reset")
	p=model.state.player
	go(model,"cave")
	p.adventure.regions.cave={"trust":0,"peril":0,"pending":{},"last":"","seen":["mine_support"]}
	if not model._generate_adventure():
		for zone in C.MAPS.cave.zones:
			p.x=zone.center.x
			p.y=zone.center.y
			if model._generate_adventure(): break
	check(not p.adventure.active.is_empty(),"cave opportunity")
	if p.adventure.active.is_empty():
		quit(1)
		return
	var a:Dictionary=p.adventure.active
	check(not a.threat.is_empty(),"valid local monster")
	check(contact(model) and model.dialogue_choice("follow"),"accept combat story")
	check(contact(model) and model.dialogue_choice("fight") and a.stage=="combat","combat spawned")
	if a.stage!="combat":
		quit(1)
		return
	var enemy:Dictionary=a.enemy
	var foe_id:String=enemy.id
	check(model.state.enemies.size()==C.MAPS.cave.enemies.size()+1 and model.save().worlds.cave.enemies.size()==C.MAPS.cave.enemies.size(),"dynamic threat separate")
	model.dismiss_notice()
	model._damage_enemy(enemy,2,"damage")
	var hp:int=enemy.hp
	check(model.restore(JSON.stringify(model.save())),"mid-combat save")
	p=model.state.player
	a=p.adventure.active
	enemy=model._find_id(model.state.enemies,foe_id)
	check(enemy.hp==hp and enemy.eventEnemy and a.stage=="combat","threat HP persisted")
	go(model,"village")
	check(model.state.adventureSites.is_empty() and model._find_id(model.state.enemies,foe_id).is_empty(),"can retreat")
	go(model,"cave")
	enemy=model._find_id(model.state.enemies,foe_id)
	check(not enemy.is_empty() and enemy.hp==hp,"return resumes combat")
	model._damage_enemy(enemy,1000000,"damage")
	check(a.stage=="return" and model._find_id(model.state.enemies,foe_id).is_empty(),"defeat advances chain and despawns threat")
	check(contact(model) and model.dialogue_choice("share"),"combat ending")
	check(model.restore(JSON.stringify(model.save())),"completed combat save valid")
	# Malformed optional adventure fields are sanitized, not destructive to campaign.
	var corrupt:=model.save()
	corrupt.player.adventure.active={"kind":"shrine","map":"village","stage":"combat","origin":{}}
	corrupt.player.adventure.regions={"fake":42}
	check(model.restore(JSON.stringify(corrupt)) and model.state.player.adventure.active.is_empty() and model.state.player.level>=75,"malformed optional event repaired")
	# Real UI/marker interaction on mobile layout.
	var main:=Main.new()
	main.save_path="user://brumavale-adventure-test.json"
	root.add_child(main)
	main.set_process(false)
	main.audio.muted=true
	await process_frame
	main._start_game({"name":"UI","classId":"guardian"})
	check(main.model._generate_adventure(),"UI event")
	main._process(0)
	main.ui.toggle_panel("adventures")
	await process_frame
	check(main.ui._active_panel=="adventures" and main.ui._panel_body.get_child_count()>3,"chronicle panel rendered")
	main.ui._close_panel()
	check(contact(main.model),"actual UI encounter")
	main._process(0)
	await process_frame
	check(main.ui._notice.kind=="adventure" and main.ui._notice.choices.size()==3,"three touch choices")
	main.handle_action("dialogue_choice","follow")
	main._process(0)
	check(main.model.state.player.adventure.active.stage=="site","UI command advances story")
	main.handle_action("close_notice")
	main.ui.toggle_panel("map")
	await process_frame
	check(main.ui._active_panel=="map","atlas available")
	DirAccess.remove_absolute(main.save_path)
	main.queue_free()
	world.queue_free()
	print("BRUMAVALE EMERGENT ADVENTURES: ", "OK" if failures==0 else "%d failures" % failures)
	quit(0 if failures==0 else 1)
