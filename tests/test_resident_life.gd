extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const R=preload("res://game/resident_life.gd")
const T=preload("res://game/quest_tracker.gd")
const A=preload("res://game/age_rules.gd")
var failures:=0

func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize()->void:
	call_deferred("_run")

func reach(m,entity:Dictionary)->bool:
	for d in M.DIRECTIONS:
		var pos:Vector2i=R.point(entity)+d
		if m._walkable(pos) and not m._civilian_blocked().has(pos):
			m.state.player.x=pos.x
			m.state.player.y=pos.y
			return true
	return false

func open_request(m,npc:Dictionary)->bool:
	m.dismiss_notice()
	if not reach(m,npc):return false
	m._open_npc(npc)
	if m.state.notice.kind=="era_social":m.dialogue_choice("request_view")
	return m.state.notice.kind=="resident_request"

func _run()->void:
	var m:=M.new()
	m.start({"name":"Moradores","classId":"guardian"})
	var p:Dictionary=m.state.player
	m._destination("village",C.MAPS.village.start)
	var smith:Dictionary=m._find_id(m.state.npcs,"vale_smith")
	var inn:Dictionary=m._find_id(m.state.npcs,"vale_inn")
	p.worldMinutes=480.0
	check(reach(m,smith),"reach merchant")
	m._open_npc(smith)
	check(m.state.notice.kind=="shop","smith open at morning")
	m.dismiss_notice()
	p.worldMinutes=1380.0
	m._open_npc(smith)
	check(m.state.notice.kind=="dialog" and "fechado" in m.state.notice.text,"closed merchant states opening hours")
	var gold:int=p.gold
	check(not m.buy("city_forge_blade") and p.gold==gold,"closed merchant cannot transact")
	m.dismiss_notice()
	check(reach(m,inn),"reach inn")
	m._open_npc(inn)
	check(m.state.notice.kind=="shop","inn available at night")
	m.dismiss_notice()
	# Every deterministic task references an actual world entity or item.
	var kinds:Dictionary={}
	var cities:=0
	for map in C.MAPS.values():
		var first:=R.offer_ids(map,1)
		if first.is_empty():continue
		cities+=1
		check(first.size()<=3,"bounded daily offer count")
		for day in range(1,6):
			for id in R.offer_ids(map,day):
				var task:=R.task(map,R.find_npc(map,id),day)
				check(not task.is_empty(),"valid task")
				if task.is_empty():continue
				kinds[task.kind]=true
				match task.kind:
					"deliver":check(C.ITEMS.has(task.item),"valid delivery item")
					"talk":check(not R.find_npc(map,task.target).is_empty(),"real resident target")
					"site":check(map.features.any(func(f):return f.id==task.target),"real interactable landmark")
	check(cities>=5 and kinds.size()==3,"all three kinds across settlements")
	# Work/late-night schedules are tied to landmarks and the world clock.
	var map:Dictionary=C.MAPS.village
	var residents:Array=m.state.npcs.filter(func(n):return R.resident(n) and R.outfit(n)!="guard")
	check(residents.size()>=2,"living residents exist")
	if residents.size()<2:quit(1);return
	var a:Dictionary=residents[0]
	var b:Dictionary={}
	for n in residents:
		if n.id!=a.id and A.relation(a.id,n.id)!="rival":b=n;break
	check(not b.is_empty(),"compatible residents")
	if b.is_empty():quit(1);return
	check(a.has("residentPlan") and not a.residentPlan.workName.is_empty(),"resident has actual workplace")
	p.worldMinutes=60
	check(R.schedule(a,p,0).mode=="rest","night rest")
	p.worldMinutes=480
	check(R.schedule(a,p,0).mode=="work","day work")
	p.worldMinutes=1200
	check(R.schedule(a,p,0).mode=="social","evening social activity")
	var free:Dictionary=m._civilian_blocked()
	var placed:=false
	for y in range(1,map.height-1):
		for x in range(1,map.width-2):
			var pos:=Vector2i(x,y)
			var next:=pos+Vector2i.RIGHT
			if m._distance(pos,R.point(p))<6 or not m._walkable(pos) or not m._walkable(next) or free.has(pos) or free.has(next) or m._civilian_reserved.has(pos) or m._civilian_reserved.has(next):continue
			a.x=pos.x;a.y=pos.y;b.x=next.x;b.y=next.y
			a.anchorX=pos.x;a.anchorY=pos.y;b.anchorX=next.x;b.anchorY=next.y
			placed=true;break
		if placed:break
	check(placed,"found safe courtyard")
	m._civilian_cursor=m.state.npcs.find(a)
	m._tick_civilians(.5)
	check(a.get("socialWith","")==b.id and b.get("socialWith","")==a.id,"real paired conversation begins")
	check(not str(a.get("socialLine","")).is_empty() and not str(b.get("socialLine","")).is_empty(),"two distinct lines")
	# A nearby hostile must interrupt conversation and send the civilian toward safety.
	var enemy:Dictionary={"id":"fixture","type":"rat","rank":"pawn","x":a.x-1,"y":a.y,"alive":true,"hp":5,"maxHp":5}
	m.state.enemies.append(enemy)
	m._civilian_cursor=m.state.npcs.find(a)
	m._tick_civilians(.5)
	check(a.get("alert",false) and not a.has("socialWith") and "Busca abrigo" in a.routine,"nearby threat interrupts social behavior")
	m.state.enemies.erase(enemy)
	m._destination("village",map.start)
	p.worldMinutes=480
	# Exercise each request type through the model interaction and its persisted save.
	var exercised:Dictionary={}
	for day in range(1,20):
		p.worldDay=day
		for id in R.offer_ids(map,day):
			var expected:=R.task(map,R.find_npc(map,id),day)
			if exercised.has(expected.kind):continue
			var npc:Dictionary=m._find_id(m.state.npcs,id)
			if not open_request(m,npc):continue
			check(m.dialogue_choice("request_accept"),"accept actual request")
			var active:=R.active(p,C.MAPS)
			check(active.kind==expected.kind and p.trackedQuest=="resident","active request pinned")
			var entry:=T.current(m.state)
			check(entry.get("map","")==map.id and entry.get("point",T.NONE)!=T.NONE,"world atlas points at a real target")
			check(m.restore(m.save()),"save roundtrip")
			p=m.state.player
			active=R.active(p,C.MAPS)
			check(active.get("npc","")==id and p.trackedQuest=="resident","saved personal request survives")
			if expected.kind=="deliver":
				m._add_item(active.item,active.count)
			elif expected.kind=="talk":
				var target:Dictionary=m._find_id(m.state.npcs,active.target)
				check(reach(m,target),"reach requested person")
				m._open_npc(target)
			else:
				var target:Dictionary=m._find_id(map.features,active.target)
				check(reach(m,target),"reach requested landmark")
				m._activate_feature(target)
			check(R.ready(R.active(p,C.MAPS),p),"actual objective advances request")
			npc=m._find_id(m.state.npcs,id)
			check(open_request(m,npc),"return to giver")
			var before:int=p.gold
			var count:int=p.inventory.get(active.get("item",""),0)
			check(m.dialogue_choice("request_finish"),"claim reward")
			check(p.gold==before+active.gold and p.residentRequests.active.is_empty(),"one reward only")
			if expected.kind=="deliver":check(int(p.inventory.get(active.item,0))==count-active.count,"delivery consumes materials")
			check(not m.dialogue_choice("request_finish") and not m._resident_can_offer(npc),"no repeat payout")
			exercised[expected.kind]=true
			break
		if exercised.size()==3:break
	check(exercised.size()==3,"all three request types complete end to end")
	var legacy:Dictionary=m.save()
	legacy.player.erase("residentRequests")
	check(m.restore(legacy) and m.state.player.residentRequests.active.is_empty(),"legacy v14 save migrates")
	p=m.state.player
	p.worldDay+=1
	var id:String=R.offer_ids(map,p.worldDay)[0]
	check(open_request(m,m._find_id(m.state.npcs,id)) and m.dialogue_choice("request_accept"),"accept another day")
	p.worldDay+=3
	m.tick(.12)
	check(p.residentRequests.active.is_empty() and p.trackedQuest=="","expired request safely clears tracking")
	print("RESIDENT LIFE: %d cities, %d request types, %d failures"%[cities,exercised.size(),failures])
	quit(1 if failures else 0)
