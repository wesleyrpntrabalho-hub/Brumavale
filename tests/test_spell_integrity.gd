extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const L=preload("res://game/lineage_rules.gd")
const E=preload("res://game/lineage_advancement.gd")
const R=preload("res://game/combat_rules.gd")
const T=preload("res://game/quest_tracker.gd")
const D=preload("res://game/mastery_rules.gd")
var failures:=0
var audited:Dictionary={}
var visual_signatures:Dictionary={}
const Magic=preload("res://game/magic_art.gd")
func check(ok:bool,label:String)->void:
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func reset(m)->void:
	for key in m.state.cooldowns:m.state.cooldowns[key]=0.0
	m.state.classCooldowns={}
func pawn(template:Dictionary,id:String,at:Vector2i)->Dictionary:
	var f:Dictionary=template.duplicate(true)
	f.id=id;f.x=at.x;f.y=at.y;f.rank="pawn";f.elite=false;f.rare=false
	f.alive=true;f.maxHp=100000;f.hp=f.maxHp;f.slow=0.0;f.stun=0.0;f.afflictions={}
	return f
func rejected(m,id:String,label:String)->void:
	var p:Dictionary=m.state.player
	var mana:int=p.mana
	var hp:int=p.hp
	var practice:int=E.practice(p)
	var cd:Dictionary=m.state.classCooldowns.duplicate(true)
	check(not m.cast_class_skill(id) and p.mana==mana and p.hp==hp and E.practice(p)==practice and m.state.classCooldowns==cd,label)
func status(f:Dictionary,element:String,label:String)->void:
	match element:
		"fire":check(f.afflictions.has("burn"),label+" burn")
		"poison":check(f.afflictions.has("venom"),label+" venom")
		"ice":check(f.afflictions.has("chill") and f.slow>=3,label+" chill")
func audit(m,template:Dictionary,spec:Dictionary)->void:
	var id:String=spec.id
	var p:Dictionary=m.state.player
	check(not audited.has(id) and R.ELEMENTS.has(spec.element) and spec.cost>=0 and spec.delay>0,"valid unique definition "+id)
	audited[id]=true
	var signature:=Magic.signature(id)
	check(not visual_signatures.has(signature),"unique visual signature "+id)
	visual_signatures[signature]=true
	reset(m)
	m.state.summons={};m.state.possessions={};m.state.effects=[]
	m.terrain_override=func(_map,_x,_y):return true
	p.x=10;p.y=10;p.hp=p.maxHp-200;p.mana=p.maxMana-75
	p.afflictions={}
	var f:=pawn(template,"audit-primary",Vector2i(11,10))
	var near:=pawn(template,"audit-near",Vector2i(10,11) if spec.get("self_area",false) else Vector2i(12,10))
	var far:=pawn(template,"audit-far",Vector2i(20,20))
	var neutral:=pawn(template,"audit-neutral",Vector2i(11,11))
	neutral.rank="watch"
	var controlled:=pawn(template,"audit-controlled",Vector2i(10,10))
	m.state.enemies=[f,near,far,neutral,controlled]
	m.state.targetId=f.id
	var mana:int=p.mana
	var hp:int=p.hp
	var level:int=p.level
	var attack:bool=not (spec.has("heal") or spec.has("guard") or spec.has("evade") or spec.has("manaGain") or spec.has("summon"))
	if spec.cost>0:
		p.mana=spec.cost-1
		rejected(m,id,"insufficient mana "+id)
		p.mana=mana
	p.level=spec.level-1
	rejected(m,id,"level gate "+id)
	p.level=level
	m._set_status(p,"shock",2)
	rejected(m,id,"shock gate "+id)
	p.afflictions={}
	if attack:
		m.state.targetId=null
		rejected(m,id,"no target "+id)
		m.state.targetId=far.id
		rejected(m,id,"out of range "+id)
		m.state.targetId=f.id
		m.terrain_override=func(_map,x,y):return Vector2i(x,y)!=Vector2i(11,10)
		rejected(m,id,"blocked sight "+id)
		m.terrain_override=func(_map,_x,_y):return true
	if spec.get("cleanse",false):
		m._set_status(p,"burn",3,2);m._set_status(p,"venom",3,2)
	if spec.has("guard"):m.state.cooldowns.guard=spec.guard+1
	if spec.has("evade"):m.state.cooldowns.evade=spec.evade+1
	if int(spec.get("area",0))>0:m.state.possessions[controlled.id]={"owner":"audit","left":10.0}
	check(m.cast_class_skill(id),"cast "+id)
	var cost:int=spec.cost
	var expected_mana:int=mana-cost
	if spec.has("manaGain"):expected_mana=mini(p.maxMana,expected_mana+maxi(1,roundi(p.maxMana*float(spec.manaGain))))
	check(p.mana==expected_mana and is_equal_approx(float(m.state.classCooldowns.get(id,0)),float(spec.delay)),"cost and cooldown "+id)
	if spec.has("heal"):
		check(p.hp==mini(p.maxHp,hp+maxi(1,roundi(p.maxHp*float(spec.heal)))),"healing "+id)
		if spec.get("cleanse",false):check(p.afflictions.is_empty(),"cleanse "+id)
	elif spec.has("guard"):check(m.state.cooldowns.guard>=spec.guard+1,"stronger guard retained "+id)
	elif spec.has("evade"):check(m.state.cooldowns.evade>=spec.evade+1,"stronger evasion retained "+id)
	elif spec.has("summon"):check(m.state.summons.has("host") and m.state.summons.host.left>=spec.summon.duration,"summon "+id)
	elif spec.has("possess"):check(m.state.possessions.has(f.id) and m.state.targetId==null,"possession "+id)
	elif attack:
		var raw:int=roundi((p.attack*float(spec.factor)+4)*float(D.modifiers(p).skill))
		var dealt:int=R.adjusted_damage(f.type,raw,spec.element)
		check(f.maxHp-f.hp==dealt,"exact effective damage "+id)
		status(f,spec.element,id)
		if spec.has("slow"):check(f.slow>=spec.slow,"explicit slow "+id)
		if spec.has("stun"):check(f.stun>0,"explicit stun "+id)
		if spec.has("leech"):check(p.hp==mini(p.maxHp,hp+roundi(dealt*float(spec.leech))),"leech "+id)
		if int(spec.get("area",0))>0:
			check(near.maxHp-near.hp==R.adjusted_damage(near.type,maxi(1,roundi(raw*0.65)),spec.element),"exact splash damage "+id)
			status(near,spec.element,id+" splash")
			var bursts:Array=m.state.effects.filter(func(v):return v.kind=="rune_burst")
			var center:Vector2i=Vector2i(10,10) if spec.get("self_area",false) else Vector2i(11,10)
			check(bursts.size()==1 and Vector2i(bursts[0].x,bursts[0].y)==center,"visual area center "+id)
		else:check(near.hp==near.maxHp,"single target "+id)
		check(far.hp==far.maxHp and neutral.hp==neutral.maxHp and controlled.hp==controlled.maxHp,"collateral immunity "+id)
	rejected(m,id,"shared cooldown "+id)
	m.state.cooldowns.skill=0.0
	rejected(m,id,"specific cooldown "+id)
func _run()->void:
	seed(1340)
	for race in L.SPELLS:
		var m:=M.new()
		m.start({"name":"Auditoria","race":race,"starterWeapon":"sword"})
		var p:Dictionary=m.state.player
		while p.level<40:m._award_xp(p.nextXp-p.xp)
		p.lineageMastery.practice=160
		m._destination("cave",C.MAPS.cave.start)
		var template:Dictionary=m.state.enemies[0].duplicate(true)
		for spec in L.skills(race)+[L.ability(race,"racial_"+race)]:
			audit(m,template,spec)
		for path in E.options(race):
			var city:String=C.HOMELANDS.city_for(race)
			m._destination(city,C.MAPS[city].start);reset(m)
			check(m.select_lineage(path),"path "+race+"/"+path)
			m._destination("cave",C.MAPS.cave.start)
			audit(m,template,E.signature(p))
	# The auxiliary interaction button must not choose even a nearby hostile.
	var m:=M.new()
	m.start({"name":"Interação","race":"human","starterWeapon":"sword"})
	m._destination("cave",C.MAPS.cave.start)
	m.terrain_override=func(_map,_x,_y):return true
	m.state.player.x=10;m.state.player.y=10
	var f:=pawn(m.state.enemies[0],"interact-test",Vector2i(11,10))
	m.state.enemies=[f];m.state.loot=[]
	check(not m.interact() and m.state.targetId==null,"interaction never attacks")
	check(m.interact(Vector2i(11,10)) and m.state.targetId==f.id,"explicit click still attacks")
	# A possessed creature must not become the next hunt objective.
	m.state.quest.stage="hunt"
	m.state.player.discovered.cave={"1,1":true}
	m.state.possessions[f.id]={"owner":"host","left":6.0}
	check(T.entry(m.state,"campaign").point==T.NONE,"tracker ignores possessed target")
	m.state.possessions={}
	check(T.entry(m.state,"campaign").point==Vector2i(11,10),"tracker restores released target")
	# Splash cannot pass through a solid intervening tile.
	var secondary:=pawn(f,"blocked",Vector2i(13,10))
	m.state.enemies=[f,secondary]
	m.terrain_override=func(_map,x,y):return Vector2i(x,y)!=Vector2i(12,10)
	m._spell_splash(f,Vector2i(11,10),{"area":2,"element":"fire"},100)
	check(secondary.hp==secondary.maxHp and secondary.afflictions.is_empty(),"splash respects walls")
	check(audited.size()==108,"all 108 distinct lineage abilities")
	print("SPELL INTEGRITY: ",audited.size()," spells; ",failures," failures")
	quit(1 if failures else 0)
