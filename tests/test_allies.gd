extends SceneTree
const C=preload("res://game/content.gd")
const M=preload("res://game/model.gd")
const A=preload("res://game/ally_rules.gd")
const W=preload("res://game/world_view.gd")
var failures:=0

func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize()->void:
	call_deferred("_run")

func level_to(m,level:int)->void:
	while m.state.player.level<level: m._award_xp(m.state.player.nextXp-m.state.player.xp)

func near(m,e:Dictionary)->void:
	for d in M.DIRECTIONS:
		var pos:Vector2i=m._point(e)+d
		if m._walkable(pos) and not m._occupied(pos):
			m.state.player.x=pos.x
			m.state.player.y=pos.y
			m.state.ally.x=pos.x
			m.state.ally.y=pos.y
			return

func _run()->void:
	var m:=M.new()
	m.start({"name":"Expedição","classId":"guardian"})
	var legacy:Dictionary=m.save()
	legacy.player.erase("allies")
	legacy.player.erase("activeAlly")
	legacy.player.pets={"fox":true}
	legacy.player.pet="fox"
	legacy.player.gold=1500
	check(m.restore(JSON.stringify(legacy)),"pre-ally v14 save")
	var p:Dictionary=m.state.player
	check(p.pet=="fox" and p.allies.is_empty() and p.activeAlly=="","legacy pet intact")
	check(not m.ally_command("brann","recruit"),"level gating")
	level_to(m,14)
	var gold:int=p.gold
	check(m.ally_command("brann","recruit") and p.gold==gold-140 and p.activeAlly=="brann","recruit in village")
	check(not m.ally_command("brann","recruit") and not m.ally_command("lyra","recruit"),"no duplicate or wrong town")
	var r:Dictionary=p.allies.brann
	check(r.mode=="follow" and r.hp==75 and r.vigor==12,"fresh record")
	check(not m.ally_command("brann","upgrade","weapon"),"gear rank gated")
	var world:=W.new()
	root.add_child(world)
	await process_frame
	world.update_world(m)
	check(world._actors.any(func(actor):return actor.kind=="ally"),"visible separate actor")
	# Following uses a real adjacent walkable step when the hero moves.
	var origin:Vector2i=m._point(m.state.ally)
	for d in M.DIRECTIONS:
		var q:Vector2i=m._point(p)+d*2
		if m._walkable(q) and not m._occupied(q) and m._distance(origin,q)>1:
			p.x=q.x
			p.y=q.y
			break
	m._tick_ally(0.15)
	check(m._point(m.state.ally)!=origin and m._walkable(m._point(m.state.ally)),"walkable follow")
	check(m.ally_command("brann","mode","support"),"support order")
	m._destination("cave",C.MAPS.cave.start)
	var e:Dictionary=m.state.enemies[0]
	near(m,e)
	p.hp=p.maxHp
	var before:int=p.hp
	m._enemy_hit(e,45)
	check(p.hp<before and r.hp<75 and r.vigor==11,"actual guard damage and resource transfer")
	check(not m.ally_command("brann","rest") and not m.ally_command("brann","dismiss"),"town-only recovery and selection")
	var vigor:int=r.vigor
	m._enemy_hit(e,45)
	check(r.vigor==vigor,"guard cooldown")
	r.xp=A.threshold(r.level)-1
	m._damage_enemy(e,e.hp,"damage")
	check(r.level==2,"participating victory earns XP and rank")
	var xp:int=r.xp
	var other:Dictionary=m.state.enemies[1]
	xp=r.xp
	m._damage_enemy(other,other.hp,"damage")
	check(r.xp==xp,"no passive experience")
	r.hp=0
	r.vigor=2
	m._sync_ally()
	check(m.state.ally.is_empty(),"downed actor")
	check(m.restore(JSON.stringify(m.save())),"downed save persists")
	p=m.state.player
	r=p.allies.brann
	check(r.hp==0 and r.vigor==2 and m.state.ally.is_empty(),"cannot heal by reload")
	m._destination("village",C.MAPS.village.start)
	check(m.state.ally.is_empty(),"cannot heal by travel")
	gold=p.gold
	check(m.ally_command("brann","rest") and p.gold==gold-A.rest_cost(r) and r.hp==A.max_hp("brann",r) and r.vigor==12,"paid rest restores")
	r.level=3
	m._add_item("iron_ore",10)
	gold=p.gold
	check(m.ally_command("brann","upgrade","armor") and r.armor==1 and p.gold==gold-60 and p.inventory.iron_ore==6,"gear consumes gold and ore")
	check(A.max_hp("brann",r)==95 and not m.ally_command("brann","upgrade","armor"),"gear effect and second rank gate")
	check(m.ally_command("brann","upgrade","weapon") and m.state.ally.equipment.weapon=="sword_1" and p.inventory.iron_ore==2,"weapon upgrade and rendering")
	m._destination("harbor",C.MAPS.harbor.start)
	check(m.ally_command("lyra","recruit") and p.activeAlly=="lyra" and p.allies.brann.armor==1,"second recruit, independent equipment")
	m.ally_command("lyra","mode","support")
	m._destination("cave",C.MAPS.cave.start)
	e=m.state.enemies[2]
	near(m,e)
	r=p.allies.lyra
	e.hp=5
	m._element_hit(e,1,"damage","physical",true)
	check(e.hp>=1 and e.hp<4 and r.vigor==11 and e.alive,"scout helps but cannot kill")
	m._element_hit(e,e.hp+5,"damage","physical",true)
	check(not e.alive and r.xp>0,"player finishes and ally gains XP")
	m._destination("capital",C.MAPS.capital.start)
	check(m.ally_command("mira","recruit"),"mystic recruitment")
	m.ally_command("mira","mode","support")
	m._destination("cave",C.MAPS.cave.start)
	e=m.state.enemies[3]
	near(m,e)
	r=p.allies.mira
	p.hp=floori(float(p.maxHp)/2)
	before=p.hp
	m._element_hit(e,1,"damage","physical",true)
	check(p.hp>before and r.vigor==10,"mystic heals limited amount")
	m.ally_command("mira","mode","retreat")
	m._ally_action=0
	m._element_hit(e,1,"damage","physical",true)
	check(r.vigor==10,"retreat does not attack")
	check(m.restore(JSON.stringify(m.save())) and m.state.player.allies.size()==3 and m.state.player.allies.mira.vigor==10 and m.state.player.activeAlly=="mira","roster and vigor round trip")
	var invalid:Dictionary=m.save()
	invalid.player.allies.mira.hp=999999
	invalid.player.allies.mira.vigor=-100
	invalid.player.activeAlly="fake"
	check(m.restore(invalid) and m.state.player.activeAlly=="" and m.state.player.allies.mira.vigor==0 and m.state.player.allies.mira.hp==A.max_hp("mira",m.state.player.allies.mira),"normalize malformed roster")
	world.queue_free()
	await process_frame
	print("ALLIES: ",failures," failures")
	quit(1 if failures else 0)
