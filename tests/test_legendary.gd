extends SceneTree
const C=preload("res://game/content.gd")
const M=preload("res://game/model.gd")
const L=preload("res://game/legendary_rules.gd")
const B=preload("res://game/biomes.gd")
const W=preload("res://game/world_view.gd")
const ID="breu_202612"
var clock:int=0
var failures:=0

func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize()->void:
	call_deferred("_run")

func touch(m,part:int)->bool:
	var marker:Dictionary=L.marker(ID,part)
	m.dismiss_notice()
	m._destination(marker.map,C.MAPS[marker.map].start)
	for step in B.STEPS:
		var q:Vector2i=B.point(marker)+step
		if m._walkable(q) and not m._occupied(q):
			m.state.player.x=q.x
			m.state.player.y=q.y
			return m.interact(B.point(marker))
	return false

func level_to(m,level:int)->void:
	while m.state.player.level<level: m._award_xp(m.state.player.nextXp-m.state.player.xp)

func _run()->void:
	var spec:Dictionary=L.EVENTS[ID]
	check(spec.end-spec.start==L.DURATION and L.status(ID,spec.start-1)=="upcoming" and L.status(ID,spec.start)=="active" and L.status(ID,spec.end-1)=="active" and L.status(ID,spec.end)=="expired","exact ten days and inclusive/exclusive boundaries")
	for part in [-1,0,1,2]:
		var marker:Dictionary=L.marker(ID,part)
		var map:Dictionary=C.MAPS[marker.map]
		check(B.walkable(map,B.point(marker)),"walkable clue")
		for e in map.npcs+map.enemies+map.resources+map.features+map.exits:
			check(B.point(e)!=B.point(marker),"no overlap "+marker.id)
		var wall:Dictionary={}
		for e in map.npcs+map.exits: wall[B.point(e)]=true
		var queue:Array[Vector2i]=[B.point(map.start)]
		var visited:Dictionary={queue[0]:true}
		var cursor:=0
		while cursor<queue.size() and not visited.has(B.point(marker)):
			var point:Vector2i=queue[cursor];cursor+=1
			for step in B.STEPS:
				var q:Vector2i=point+step
				if not visited.has(q) and not wall.has(q) and B.walkable(map,q):
					visited[q]=true
					queue.append(q)
		check(visited.has(B.point(marker)),"reachable from existing route "+marker.id)
		if part==-1:
			check(B.walkable(map,B.point(spec.spawn)),"walkable boss spawn")
			for e in map.npcs+map.enemies+map.resources+map.features+map.exits:
				check(B.point(e)!=B.point(spec.spawn),"boss spawn no overlap")
	clock=spec.start-1
	var m:=M.new()
	m.legendary_clock=func():return clock
	m.start({"name":"Caçador","classId":"guardian"})
	var old:Dictionary=m.save()
	old.player.erase("legendary")
	old.player.gold=321
	check(m.restore(JSON.stringify(old)) and m.state.player.gold==321,"prior save compatible")
	m._destination("cave",C.MAPS.cave.start)
	check(m.state.legendarySites.is_empty(),"before start no markers")
	clock=spec.start
	m.tick(0)
	check(m.state.legendarySites.size()==1,"start appears without restart")
	touch(m,0)
	check(m.state.player.legendary.records[ID].clues.is_empty(),"minimum level")
	level_to(m,12)
	var p:Dictionary=m.state.player
	var world:=W.new()
	root.add_child(world)
	await process_frame
	check(touch(m,0) and p.legendary.records[ID].clues==[0],"actual clue interaction")
	m.dismiss_notice()
	world.update_world(m)
	check(world._actors.any(func(x):return x.kind=="feature" and x.data.kind=="legendary"),"visible event clue")
	touch(m,0)
	check(p.legendary.records[ID].clues.size()==1,"duplicates excluded")
	m.dismiss_notice()
	m._destination(spec.arena.map,C.MAPS[spec.arena.map].start)
	check(m.state.legendarySites.is_empty(),"arena locked until all clues")
	touch(m,2)
	touch(m,1)
	check(p.legendary.records[ID].clues.size()==3,"all three clues, any order")
	m.dismiss_notice()
	var baseline:Dictionary=m.save()
	check(m.restore(JSON.stringify(baseline)) and m.state.player.legendary.records[ID].clues.size()==3,"clues survive old-style roundtrip")
	check(touch(m,-1) and not m._legendary_enemy.is_empty(),"summon at covil")
	if m._legendary_enemy.is_empty():
		quit(1)
		return
	var foe:Dictionary=m._legendary_enemy
	check(foe.hp==6500 and B.neutral(foe) and m.state.enemies.size()==C.MAPS[spec.arena.map].enemies.size()+1,"optional hard encounter")
	check(m.save().worlds[spec.arena.map].enemies.size()==C.MAPS[spec.arena.map].enemies.size(),"event enemy not stored in base spawns")
	m._sync_adventure()
	check(m.state.enemies.count(foe)==1,"normal adventure sync retains boss exactly once")
	var gold:int=m.state.player.gold
	m._damage_enemy(foe,foe.hp,"skill")
	check(m.state.player.legendary.records[ID].completed and m.state.player.inventory[spec.trophy]==1 and m.state.player.gold==gold+spec.gold,"victory trophy paid directly")
	m.dismiss_notice()
	touch(m,-1)
	check(m._legendary_enemy.is_empty() and m.state.player.gold==gold+spec.gold,"no repeated reward")
	clock=spec.end
	m.tick(0)
	check(m.restore(JSON.stringify(m.save())) and m.state.player.inventory[spec.trophy]==1 and m.state.player.legendary.records[ID].completed,"expired history preserved")
	clock=spec.start
	check(m.restore(JSON.stringify(m.save())) and m.state.legendaryNow==spec.end,"rollback cannot reopen")
	# Another character reaches the deadline mid-fight; neither a stale marker
	# nor a stale enemy reference can grant a trophy.
	var n:=M.new()
	clock=spec.end-1
	n.legendary_clock=func():return clock
	n.start({"name":"Atrasado","classId":"guardian"})
	level_to(n,12)
	for i in 3: touch(n,i)
	check(touch(n,-1),"encounter before boundary")
	var stale:Dictionary=n._legendary_enemy
	clock=spec.end
	n.tick(0)
	check(n._legendary_enemy.is_empty() and n.state.legendarySites.is_empty() and not n.state.enemies.has(stale),"expiry removes live encounter")
	n._damage_enemy(stale,stale.hp,"skill")
	check(not n.state.player.inventory.has(spec.trophy) and not n.state.player.legendary.records[ID].completed,"expired enemy cannot reward")
	clock=spec.start
	n.tick(0)
	check(n.state.legendaryNow==spec.end and n.state.legendarySites.is_empty(),"expired event stays closed after clock rollback")
	world.queue_free()
	await process_frame
	print("LEGENDARY: ",failures," failures")
	quit(1 if failures else 0)
