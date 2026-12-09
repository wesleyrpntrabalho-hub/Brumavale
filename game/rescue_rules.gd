extends RefCounted
# Travel uses real map connections, never teleport links or an invented world coordinate.
const C=preload("res://game/content.gd")
const T=preload("res://game/quest_tracker.gd")

static func town(id:String)->bool:
	return C.MAPS.has(id) and (id=="village" or bool(C.MAPS[id].get("town",false)))

static func rescue_city(from:String,point:Vector2i,player:Dictionary)->String:
	if town(from):return from
	var best:="";var cost:=INF
	var ids:Array=C.MAPS.keys()
	ids.sort()
	for id in ids:
		if not town(str(id)):continue
		var route:=T.route(from,str(id),player)
		if route.is_empty():continue
		# Prefer the fewest region transitions, then distance to the first exit.
		var first:Vector2i=route[0].point
		var distance:=float(absi(first.x-point.x)+absi(first.y-point.y))
		var score:=float(route.size())*10000.0+distance
		if score<cost:best=str(id);cost=score
	if not best.is_empty():return best
	# A sealed or one-way instance can require evacuation even if no open
	# player route exists. Use its known physical parent chain where possible.
	var queue:Array[String]=[from]
	var visited:Dictionary={from:true}
	var head:=0
	while head<queue.size():
		var here:=queue[head]
		head+=1
		if town(here):return here
		var neighbours:Array[String]=[]
		for id in ids:
			if visited.has(id):continue
			var linked:bool=C.MAPS[here].exits.any(func(g):return g.to==id) or C.MAPS[id].exits.any(func(g):return g.to==here)
			if not linked:
				linked=C.MAPS[here].features.any(func(f):return f.kind=="passage" and f.get("to","")==id) or C.MAPS[id].features.any(func(f):return f.kind=="passage" and f.get("to","")==here)
			if linked:neighbours.append(str(id))
		for id in neighbours:
			visited[id]=true;queue.append(id)
	var birth:=str(player.get("birthplace","village"))
	return birth if town(birth) else "village"

static func can_respawn(enemy:Dictionary,spec:Dictionary)->bool:
	return not enemy.get("aiSummoned",false) and not enemy.has("siegeFront") and not enemy.get("eventEnemy",false) and (float(spec.get("respawn",0))>0 or C.BIOMES.challenge(enemy))

static func respawn_seconds(enemy:Dictionary,spec:Dictionary,map:Dictionary)->float:
	if not can_respawn(enemy,spec):return 0.0
	var rank:=str(enemy.get("rank","pawn"))
	if rank=="minion":return 30.0
	if enemy.get("rare",false):return 75.0
	if rank=="elite" or enemy.get("elite",false):return 120.0
	if rank=="boss" or bool(spec.get("boss",false)):return 180.0
	if rank=="commander":return 120.0
	if rank=="general":return 90.0
	var level:=maxi(1,int(enemy.get("level",map.get("min_level",1))))
	return 35.0 if level<10 else (45.0 if level<25 else (60.0 if level<45 else 75.0))
