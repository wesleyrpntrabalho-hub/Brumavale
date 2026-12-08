extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const P=preload("res://game/frontier_sim.gd")
const Cal=preload("res://game/world_calendar.gd")
const R=preload("res://game/combat_rules.gd")
const E=preload("res://game/lineage_advancement.gd")
const Myst=preload("res://game/mystery_rules.gd")
const Chronicle=preload("res://game/world_chronicle.gd")
var failures:int=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var m:=M.new()
	m.start({"name":"Vigia","race":"human","starterWeapon":"sword"})
	var p:Dictionary=m.state.player
	var motifs:Dictionary={}
	for race in E.FORMS:
		var form:Dictionary=E.FORMS[race]
		motifs[form.motif]=true
		check(form.power>1 and not form.elements.is_empty(),"form "+race)
	check(motifs.size()==12,"twelve independent forms")
	m._destination("cave",C.MAPS.cave.start)
	while p.level<40:m._award_xp(p.nextXp-p.xp)
	p.lineageMastery.practice=160;p.lineageMastery.path="tempest"
	p.exploration.flags[Myst.site_id("lantern",2)]=true
	p.exploration.flags[Myst.site_id("roots",2)]=true
	p.mana=100
	check(m.activate_form() and not m.activate_form(),"form activation and lock")
	var foe:Dictionary=m.state.enemies.filter(func(e):return e.rank=="pawn" and e.type=="mushling")[0]
	foe.alive=true
	var hp:int=foe.hp
	m._element_hit(foe,100,"skill","fire",false)
	check(hp-foe.hp==R.adjusted_damage(foe.type,122,"fire"),"form actual damage")
	m.state.cooldowns.form=0.0
	check(m.restore(JSON.stringify(m.save())) and m.state.cooldowns.formReady>0,"form cooldown persists")
	p=m.state.player
	foe=m.state.enemies.filter(func(e):return e.rank=="pawn" and e.type=="mushling")[0];foe.alive=true;foe.hp=foe.maxHp
	for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
		var q:Vector2i=m._point(foe)+d
		if m._walkable(q):p.x=q.x;p.y=q.y;break
	m.state.targetId=foe.id;p.stamina=100
	check(m.start_charge() and not m.release_charge() and p.stamina==100,"early release no cost")
	check(m.start_charge(),"hold charge")
	m._tick_charge(1.5)
	check(m.release_charge() and p.stamina==80 and foe.injuryTime>0,"charged strike consumes vigor and injures")
	p.hp=p.maxHp
	m._hurt(ceili(p.maxHp*.25),false,"physical")
	check(p.injury.kind=="fracture" and p.injury.left>0,"player critical injury")
	m._destination("arvendal",C.MAPS.arvendal.start)
	var before:Dictionary={}
	for npc in m.state.npcs:before[npc.id]=m._point(npc)
	for i in 8:m._tick_civilians(2.5)
	var moved:int=0
	var occupied:Dictionary={}
	for npc in m.state.npcs:
		var q:Vector2i=m._point(npc)
		if before.get(npc.id,q)!=q:
			moved+=1
			if npc.get("ambient_resident",false) and not npc.get("caravan",false):
				check(not m._civilian_reserved.has(q),"resident leaves interactions and streets clear")
		check(not occupied.has(q),"civilian tile unique")
		occupied[q]=true
	check(moved>0,"autonomous residents move")
	for i in 4:
		if Chronicle.phase("arvendal",p)=="caravan":break
		Cal.advance(p,1440)
	m._sync_caravan()
	var cart:Dictionary=m._find_id(m.state.npcs,"caravan:arvendal")
	check(not cart.is_empty(),"physical caravan")
	if not cart.is_empty():
		var origin:Vector2i=m._point(cart)
		for i in 8:m._tick_civilians(2.5)
		check(origin!=m._point(cart),"caravan travels")
	p.worldDay=3;p.worldMinutes=0.0;p.erase("politics");P.normalize(p)
	m._update_politics()
	check(P.active(p,"forest"),"war begins by world clock")
	var units:Array=m.state.enemies.filter(func(e):return e.has("siegeFront"))
	check(units.size()==3,"three real invaders")
	var gold:int=p.gold
	for e in units:m._damage_enemy(e,e.hp,"damage")
	check(p.politics.forest.victories==1 and p.gold==gold+45 and not P.active(p,"forest"),"defend city once")
	check(m.restore(JSON.stringify(m.save())),"politics save restores")
	p=m.state.player
	check(p.politics.forest.victories==1,"victory persists")
	# A randomly generated adventure seed could favor the defender in every
	# sampled cycle. Use a reproducible attacker-win fixture and advance past
	# the siege window; still verify the real offscreen resolution and market.
	var cycle:int=int(p.politics.forest.cycle)+1
	var fixture:int=1
	p.adventure.seed=fixture
	while posmod(P.seed_for(p,"forest",cycle),100)<45 and fixture<1000:
		fixture+=1
		p.adventure.seed=fixture
	check(fixture<1000,"deterministic siege seed fixture")
	Cal.advance(p,float(P.starts("forest",cycle)+1-Cal.slot(p))*360.0)
	P.advance(p)
	check(p.politics.forest.owner==1 and p.politics.forest.resolved and p.politics.forest.victories==1,"offscreen territory conquest")
	check(P.market_factor("arvendal",p)>P.market_factor("kragtor",p),"territorial economy")
	for front in P.Fronts:
		for owner in 2:
			var slot:int=P.starts(front,0)
			p.worldDay=1+floori(slot/4.0);p.worldMinutes=posmod(slot,4)*360.0
			p.erase("politics");P.normalize(p)
			p.politics[front].owner=owner
			var city:String=P.Fronts[front].cities[owner]
			m._destination(city,C.MAPS[city].start)
			var troops:Array=m.state.enemies.filter(func(e):return e.has("siegeFront"))
			check(troops.size()==3,"all front owner locations "+city)
			for troop in troops:check(C.ENEMY_TYPES.has(troop.type),"valid invader type "+troop.type)
	for spec in C.SECRET_DUNGEONS.DATA:
		m._destination(spec.parent,C.MAPS[spec.parent].start)
		var gate:Dictionary=m._find_id(C.MAPS[spec.parent].features,spec.id+"-gate")
		p.exploration.flags.erase(spec.flag)
		check(not m._activate_feature(gate),"sealed dungeon "+spec.id)
		p.exploration.flags[spec.flag]=true
		check(m._activate_feature(gate) and m.state.mapId==spec.id,"dungeon entrance")
		var map:Dictionary=C.MAPS[spec.id]
		var chest:Dictionary=m._find_id(map.features,spec.id+"-relic")
		check(not m._activate_feature(chest),"chest initially locked")
		for f in map.features:
			if f.kind in ["survey","switch"]:
				check(m._activate_feature(f),"interactable "+f.id)
				m.state.notice=null
		check(not m._activate_feature(chest),"guardian still guards treasure")
		foe=m._find_id(m.state.enemies,spec.id+"-general")
		m._damage_enemy(foe,foe.hp,"damage")
		check(m._activate_feature(chest),"guardian and survey unlock reward")
		m.state.notice=null
		check(not m._activate_feature(chest),"treasure once")
	check(m.restore(JSON.stringify(m.save())),"dungeon save restores")
	print("COMPLETION TESTS: ","OK" if failures==0 else failures)
	quit(failures)
