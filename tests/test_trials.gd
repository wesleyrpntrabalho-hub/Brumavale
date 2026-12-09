extends SceneTree
const C=preload("res://game/content.gd")
const M=preload("res://game/model.gd")
const T=preload("res://game/trial_rules.gd")
const B=preload("res://game/biomes.gd")
const L=preload("res://game/legendary_rules.gd")
var failures:=0

func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize()->void:
	call_deferred("_run")

func touch(m,id:String)->void:
	var spec:Dictionary=T.TRIALS[id]
	m.dismiss_notice()
	m._destination(spec.map,C.MAPS[spec.map].start)
	for step in B.STEPS:
		var q:Vector2i=B.point(spec)+step
		if m._walkable(q) and not m._occupied(q):
			m.state.player.x=q.x
			m.state.player.y=q.y
			m.interact(B.point(spec))
			return
	check(false,"reachable adjacent tile "+id)

func _run()->void:
	var m:=M.new()
	m.legendary_clock=func():return L.EVENTS.breu_202612.start
	m.start({"name":"Provador","classId":"guardian"})
	var old:Dictionary=m.save()
	old.player.erase("trials")
	check(m.restore(JSON.stringify(old)) and m.state.player.trials.size()==3,"legacy save")
	for id in T.TRIALS:
		var spec:Dictionary=T.TRIALS[id]
		var map:Dictionary=C.MAPS[spec.map]
		check(B.walkable(map,B.point(spec)) and B.walkable(map,B.point(spec.spawn)),"walkable marker and spawn "+id)
		for e in map.npcs+map.enemies+map.resources+map.features+map.exits:
			check(B.point(e)!=B.point(spec) and B.point(e)!=B.point(spec.spawn),"no overlap "+id)
		var queue:Array[Vector2i]=[B.point(map.start)]
		var seen:Dictionary={queue[0]:true}
		var cursor:=0
		while cursor<queue.size() and not seen.has(B.point(spec)):
			var q:Vector2i=queue[cursor];cursor+=1
			for step in B.STEPS:
				var next:Vector2i=q+step
				if not seen.has(next) and B.walkable(map,next):
					seen[next]=true
					queue.append(next)
		check(seen.has(B.point(spec)),"reachable "+id)
		touch(m,id)
		check(m._trial.is_empty(),"level requirement "+id)
		while m.state.player.level<spec.level:
			m._award_xp(m.state.player.nextXp-m.state.player.xp)
		touch(m,id)
		check(not m._trial.is_empty() and m.state.player.trials[id].attempts==1,"start via marker "+id)
		if m._trial.is_empty(): continue
		m._tick_trial(float(spec.seconds))
		check(m._trial.is_empty() and m.state.trialSites.size()==1,"timeout "+id)
		touch(m,id)
		m.state.player.x=spec.x+spec.radius+1
		m._tick_trial(0)
		check(m._trial.is_empty(),"boundary "+id)
		touch(m,id)
		var snapshot:Dictionary=m.save()
		check(snapshot.worlds[spec.map].enemies.size()==map.enemies.size(),"transient enemy not saved")
		check(m.restore(JSON.stringify(snapshot)) and m._trial.is_empty() and m.state.player.trials[id].attempts==3,"interrupted save")
		touch(m,id)
		var p:Dictionary=m.state.player
		var gold:int=p.gold
		var xp:int=p.xp
		m.set_auto_loot(true)
		var loot:int=m.state.loot.size()
		var torches:int=int(p.inventory.get("torch",0))
		for i in spec.waves.size():
			check(not m._trial_enemy.is_empty(),"wave spawned "+id)
			if m._trial_enemy.is_empty(): break
			var foe:Dictionary=m._trial_enemy
			check(foe.hp==spec.waves[i][1] and foe.type==spec.waves[i][0],"correct wave")
			m._sync_adventure()
			check(m.state.enemies.filter(func(e):return e.has("trialEvent")).size()==1,"one active foe")
			m._damage_enemy(foe,foe.hp,"skill")
			if i<2:
				check(p.gold==gold and p.xp==xp and m.state.loot.size()==loot and not p.trials[id].complete,"no premature completion gold or XP")
			check(int(p.inventory.get("torch",0))==torches+i+1,"one basic drop per defeated trial enemy")
		check(p.trials[id].complete and p.gold==gold+spec.gold and p.inventory.get(spec.trophy,0)==1,"one-time reward "+id)
		check(m._trial.is_empty() and m.state.trialSites.is_empty(),"finished marker removed")
		touch(m,id)
		check(m._trial.is_empty() and p.gold==gold+spec.gold and p.inventory.get(spec.trophy,0)==1,"no duplicate reward")
		check(m.restore(JSON.stringify(m.save())) and m.state.player.trials[id].complete,"completed record survives")
	m._destination("cave",C.MAPS.cave.start)
	check(m.state.legendarySites.size()==1,"seasonal event unaffected")
	if failures==0:print("BRUMAVALE TRIAL TESTS: OK")
	quit(1 if failures else 0)
