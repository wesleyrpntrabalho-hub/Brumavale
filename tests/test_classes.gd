extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const V=preload("res://game/class_rules.gd")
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
	for id in V.SKILLS:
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
		check(not m.cast_class_skill("death") and p.mana==mana,"locked/cross class spell")
		if id=="mystic":
			p.hp-=20
			m.state.targetId=null
			check(m.cast_class_skill("heal") and p.hp>p.maxHp-20 and p.mana<mana,"heal without target")
			check(not m.cast_class_skill("heal"),"cooldown")
		while p.level<35:m._award_xp(p.nextXp-p.xp)
		for spell in V.SKILLS[id]:
			m.state.cooldowns.skill=0.0
			m.state.classCooldowns={}
			p.mana=p.maxMana
			p.hp=p.maxHp-25
			p.x=11;p.y=10
			foe.hp=foe.maxHp;foe.alive=true
			m.state.targetId=foe.id
			check(m.cast_class_skill(spell.id),"unlocked cast "+id+"/"+spell.id)
			check(m.state.classCooldowns.has(spell.id) and not m.cast_class_skill(spell.id),"no spam "+spell.id)
		m._destination("village",C.MAPS.village.start)
		check(m.state.targetId==null,"map transition clears target")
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
