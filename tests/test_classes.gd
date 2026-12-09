extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const V=preload("res://game/class_rules.gd")
const L=preload("res://game/lineage_rules.gd")
const R=preload("res://game/combat_rules.gd")
const B=preload("res://game/biomes.gd")
var failures:=0
func check(ok:bool,label:String)->void:
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:
	call_deferred("_run")
func setup(id:String):
	var m:=M.new()
	m.start({"name":"Vocação","classId":id})
	m._destination("cave",C.MAPS.cave.start)
	m.terrain_override=func(_map,_x,_y):return true
	m.state.player.x=10
	m.state.player.y=10
	var foe:Dictionary=m.state.enemies[0]
	foe.x=12
	foe.y=10
	foe.stun=100.0
	m.state.enemies=[foe]
	return m
func _run()->void:
	for id in V.BASIC:
		var m=setup(id)
		var p:Dictionary=m.state.player
		var foe:Dictionary=m.state.enemies[0]
		var hp:int=foe.hp
		check(p.range==V.BASIC[id].range and m.interact(Vector2i(foe.x,foe.y)) and m.state.targetId==foe.id,"select "+id)
		if id=="guardian":check(foe.hp==hp and not m.state.path.is_empty(),"melee chases before hitting")
		else:check(foe.hp<hp,"ranged immediate attack")
		var first:int=foe.hp
		m.state.cooldowns.attack=0.0
		check(m.go_to(Vector2i(10,11)) and m.state.targetId==foe.id,"walk retains target "+id)
		m.tick(0.1)
		check(B.point(p)==Vector2i(10,11) and m.state.targetId==foe.id,"manual movement + target "+id)
		if id=="guardian":check(foe.hp==first,"melee cannot hit out of range")
		else:check(foe.hp<first,"ranged attacks while moving")
		m._follow_action()
		check(m._action.is_empty() and m.state.targetId==foe.id,"arrival never re-chases")
		var mana:int=p.mana
		check(not m.cast_class_skill("lineage_human_death") and p.mana==mana,"level lock")
		check(not m.cast_class_skill("lineage_demon_hellfire") and p.mana==mana,"foreign spell forbidden")
		p.x=11;p.y=10
		foe.hp=foe.maxHp
		foe.alive=true
		check(m.cast_class_skill("lineage_human_spark"),"human spark independent of weapon "+id)
		m._destination("village",C.MAPS.village.start)
		check(m.state.targetId==null,"map transition clears target")
	var all_ids:Dictionary={}
	for race in L.SPELLS:
		var m=setup("guardian")
		var p:Dictionary=m.state.player
		p.avatar.race=race
		var foe:Dictionary=m.state.enemies[0]
		foe.rank="pawn";foe.elite=false;foe.rare=false
		while p.level<35:m._award_xp(p.nextXp-p.xp)
		check(L.skills(race).size()==6,"six spells "+race)
		for spell in L.skills(race):
			check(not all_ids.has(spell.id),"unique spell "+spell.id)
			all_ids[spell.id]=true
			m.state.cooldowns.skill=0.0
			m.state.classCooldowns={}
			m.state.summons={}
			m.state.possessions={}
			p.mana=p.maxMana-1
			p.hp=p.maxHp-25
			p.x=11;p.y=10
			foe.hp=foe.maxHp;foe.alive=true
			m.state.targetId=foe.id
			check(m.cast_class_skill(spell.id),"unlocked cast "+race+"/"+spell.id)
			check(m.state.classCooldowns.has(spell.id) and not m.cast_class_skill(spell.id),"no spam "+spell.id)
	check(all_ids.size()==72,"72 distinct racial spells")
	var m2=setup("guardian")
	var p2:Dictionary=m2.state.player
	p2.avatar.race="demon"
	p2.level=35
	p2.mana=100
	var pawn:Dictionary=m2.state.enemies[0]
	pawn.rank="boss"
	var other:Dictionary=pawn.duplicate(true)
	other.id="test-other";other.x=13;other.rank="pawn";other.alive=true
	m2.state.enemies.append(other)
	m2.state.targetId=pawn.id
	var mana2:float=p2.mana
	check(not m2.cast_class_skill("lineage_demon_possess") and p2.mana==mana2,"boss immune without mana loss")
	pawn.rank="pawn";pawn.elite=false;pawn.rare=false
	var before:int=other.hp
	check(m2.cast_class_skill("lineage_demon_possess") and m2.state.possessions.has(pawn.id),"possession active")
	check(m2.state.targetId==null and not m2._target_enemy(pawn),"possessed pawn friendly")
	m2._tick_racial_companions(0.1)
	check(other.hp<before,"possessed pawn attacks another enemy")
	m2._tick_racial_companions(6.1)
	check(m2.state.possessions.is_empty(),"possession expires")
	p2.avatar.race="undead";p2.mana=100
	m2.state.cooldowns.skill=0
	m2.state.targetId=other.id
	check(m2.cast_class_skill("lineage_undead_skeleton") and m2.state.summons.has("host"),"necromancy summons")
	m2.state.cooldowns.skill=0
	check(not m2.cast_class_skill("lineage_undead_revenant"),"one summon at a time")
	var minion:Dictionary=m2.state.summons.host
	minion.x=other.x;minion.y=other.y-1
	before=other.hp
	m2._tick_racial_companions(0.1)
	check(other.hp<before,"summon attacks selected enemy")
	m2._destination("village",C.MAPS.village.start)
	check(m2.state.summons.is_empty() and m2.state.possessions.is_empty(),"companions cleared on transition")
	var fresh:=M.new()
	fresh.start({"name":"Livre","race":"human","starterWeapon":"bow"})
	check(fresh.state.player.range==5 and fresh.state.player.equipment.weapon=="bow" and fresh.state.player.maxHp==C.CLASSES.scout.hp,"archer origin and class stats")
	check(fresh.restore(JSON.stringify(fresh.save())) and fresh.state.player.avatar.race=="human","new creator save round-trip")
	var m:=M.new()
	m.start({"name":"Legado","classId":"mystic"})
	var save:Dictionary=m.save()
	save.player.gold=919
	for id in ["forest","desert"]:
		var map:Dictionary=C.MAPS[id]
		var extra:int=map.race_spawn_count
		save.worlds[id].enemies=save.worlds[id].enemies.slice(0,-extra)
		for e in map.enemies.slice(-extra,-extra+2 if extra>2 else map.enemies.size()):
			check(B.walkable(map,B.point(e)) and not (map.npcs+map.exits+map.resources+map.features+map.enemies.slice(0,-extra)).any(func(other):return B.point(other)==B.point(e)),"orc spawn free")
	check(m.restore(JSON.stringify(save)) and m.state.player.gold==919 and m.state.player.avatar.classId=="mystic","v14 old world migration")
	for id in ["forest","desert"]:
		check(m.save().worlds[id].enemies.size()==C.MAPS[id].enemies.size(),"orc suffix appended")
	check(R.family_name("orc_shaman")=="Orcs" and R.family_name("night_dragon")=="Dracônicos" and R.reach("orc_shaman")==3 and R.attack_element("orc_shaman")=="earth","families and range")
	check(m.restore(JSON.stringify(m.save())),"new roundtrip")
	if failures==0:print("BRUMAVALE CLASS TESTS: OK")
	quit(1 if failures else 0)
