extends SceneTree
const C=preload("res://game/content.gd")
const B=preload("res://game/biomes.gd")
const Model=preload("res://game/model.gd")
var failures:=0

func check(ok: bool,msg: String) -> void:
	if not ok:
		failures+=1
		push_error(msg)

func _initialize() -> void:
	call_deferred("_run")

func place(model, enemy: Dictionary) -> bool:
	for direction in B.STEPS:
		var p: Vector2i=B.point(enemy)+direction
		if model._walkable(p) and not model._occupied(p):
			model.state.player.x=p.x
			model.state.player.y=p.y
			model.state.targetId=enemy.id
			return true
	return false

func _run() -> void:
	seed(147)
	var model=Model.new()
	model.start({"name":"Balance","classId":"guardian"})
	var initial: Dictionary=model.save()
	var cave: Dictionary=C.MAPS.cave
	var counts: Dictionary={}
	for id in C.MAPS:
		var map: Dictionary=C.MAPS[id]
		var current: Array=initial.worlds[id].enemies
		for i in current.size():
			var e: Dictionary=current[i]
			var spec: Dictionary=C.ENEMY_TYPES[e.type]
			var old: int=B.v11_spawn_hp(map,map.enemies[i],spec)
			check(e.maxHp==B.minion_hp(map,map.enemies[i]) if e.rank=="minion" else e.maxHp>old,"minion exception, other enemies stronger "+e.id)
			if e.rank=="story": check(e.maxHp>=map.pawn_hp*3,"story boss never weaker than pawn "+e.id)
			if e.rank=="watch":
				check(e.maxHp>=map.pawn_hp*16 and B.neutral(e),"legacy watch strong and optional "+e.id)
			if id=="cave" and not counts.has(e.rank): counts[e.rank]=e.maxHp
	check(counts.minion==100 and counts.pawn==400 and counts.story==1200 and counts.watch==6400 and counts.general==1600,"cave balance exact")
	check(C.MAPS.forest.pawn_hp>C.MAPS.cave.pawn_hp and C.MAPS.volcano.pawn_hp>4000,"fixed rising regional health")
	check(B.regional_damage(C.MAPS.cave,C.ENEMY_TYPES.rat,9)==9,"starter damage remains")
	check(B.regional_damage(C.MAPS.underrealm,C.ENEMY_TYPES.mine_bat,7)>=36,"deep cave bats no longer have starter damage")
	print("CAVE HEALTH: ",counts,"; volcano base ",C.MAPS.volcano.pawn_hp)
	# Actual basic attacks, not a synthetic kill or a check of the constants.
	for klass in C.CLASSES:
		model.start({"name":"Balance","classId":klass})
		model._destination("cave",cave.start)
		var foe: Dictionary=model.state.enemies.filter(func(e):return e.rank=="pawn" and e.type=="mushling")[0]
		check(place(model,foe),"accessible starter target "+klass)
		var hits:=0
		while foe.alive and hits<100:
			model.state.cooldowns.attack=0.0
			model._basic_attack(foe)
			hits+=1
		check(not foe.alive and hits>=12 and hits<100,"starter enemy requires sustained real attacks "+klass)
		print("REAL BASIC ATTACKS TO KILL 400 PV: ",klass," = ",hits)
	# A legitimate start-level 1:1 fight using the real tick, basic technique
	# and ordinary starting healing, to catch an impossible starter region.
	model.start({"name":"Balance","classId":"guardian"})
	model._destination("cave",cave.start)
	var starter: Dictionary=model.state.enemies.filter(func(e):return e.rank=="pawn" and e.type=="mushling")[0]
	check(place(model,starter),"start battle position")
	model.state.enemies=[starter]
	model._target_enemy(starter)
	var elapsed:=0.0
	while elapsed<60 and starter.alive and model.state.mapId=="cave":
		if model.state.cooldowns.skill<=0 and model.state.player.mana>=C.CLASSES.guardian.skillCost:
			model.cast_skill("basic")
		if model.state.player.hp<45:
			model.use_item("health")
		model.tick(0.1)
		elapsed+=0.1
	check(not starter.alive and model.state.mapId=="cave","starter remains beatable with normal abilities and supplies")
	print("REAL STARTER BATTLE: ",elapsed,"s, alive=",model.state.mapId=="cave"," remaining HP=",model.state.player.hp)
	# A prepared level-six character (end of the recommended mine range)
	# can finish the reinforced compulsory guardian without an elite grind.
	seed(111)
	model.start({"name":"Prepared","classId":"guardian"})
	while model.state.player.level<6: model._award_xp(model.state.player.nextXp-model.state.player.xp)
	for n in 100: model._practice_weapon_hit("sword")
	for id in ["sword_1","woodshield","helm_1","legs_1","boots_1","ring_1"]:
		model._add_item(id,1)
		model.use_item(id)
	model._add_item("health",8)
	model._destination("cave",cave.start)
	var boss: Dictionary=model.state.enemies.filter(func(e): return e.type=="warden")[0]
	check(place(model,boss),"guardian battle position")
	model.state.enemies=[boss]
	model._target_enemy(boss)
	elapsed=0.0
	var hero: Dictionary=model.state.player
	while elapsed<140 and boss.alive and model.state.mapId=="cave":
		if model.state.cooldowns.skill<=0 and hero.mana>=C.CLASSES.guardian.skillCost: model.cast_skill("basic")
		if hero.hp<hero.maxHp*0.65: model.use_item("health")
		if boss.get("warning",0.0)>0.05 and boss.warning<0.55 and model.state.cooldowns.dodge<=0 and hero.stamina>=25: model.dodge()
		elif boss.get("warning",0.0)<=0 and model.state.targetId==null: model._target_enemy(boss)
		model.tick(0.1)
		elapsed+=0.1
	check(not boss.alive and model.state.mapId=="cave" and model.state.quest.bossDefeated,"prepared recommended-level hero can defeat required guardian")
	print("REAL GUARDIAN BATTLE: ",elapsed,"s, remaining HP=",hero.hp)
	# Reconstruct the actual v11 save shape with both wounded and defeated
	# enemies. Upgrade in place, not by starting the game again.
	var previous: Dictionary=initial.duplicate(true)
	previous.version=11
	for id in C.MAPS:
		var map: Dictionary=C.MAPS[id]
		for i in previous.worlds[id].enemies.size():
			var old: Dictionary=previous.worlds[id].enemies[i]
			old.maxHp=B.v11_spawn_hp(map,map.enemies[i],C.ENEMY_TYPES[old.type])
			old.hp=old.maxHp
			if old.rank=="minion":old.rank="pawn"
	var wounded: Dictionary=previous.worlds.cave.enemies[0]
	wounded.hp=100
	var guardian: Dictionary=previous.worlds.cave.enemies[cave.base_enemy_count-1]
	guardian.hp=0
	guardian.alive=false
	previous.quest.bossDefeated=true
	previous.player.gold=942
	previous.player.mastery.sword=8
	previous.player.exploration.flags["balance-old"]=true
	check(model.restore(JSON.stringify(previous)),"real v11 migration")
	var after: Dictionary=model.save()
	check(after.version==14 and after.player.gold==942 and after.player.mastery.sword==8 and after.player.exploration.flags.has("balance-old"),"preserve gold mastery flags")
	check(after.worlds.cave.enemies[0].hp==50 and after.worlds.cave.enemies[0].maxHp==100,"preserve health fraction")
	check(not after.worlds.cave.enemies[cave.base_enemy_count-1].alive and after.quest.bossDefeated,"no resurrection of defeated quest boss")
	var oldwatch: Dictionary=after.worlds.cave.enemies.filter(func(e):return e.rank=="watch")[0]
	check(oldwatch.hp==6400 and B.neutral(oldwatch),"old watch upgraded in existing character")
	check(model.restore(JSON.stringify(after)),"v12 reload")
	var invalid: Dictionary=previous.duplicate(true)
	invalid.worlds.cave.enemies.pop_back()
	check(not model.restore(invalid),"truncated v11 rejected")
	var event: Dictionary=model._adventure_enemy({"id":1,"map":"cave","threat":"rat"},Vector2i(6,8))
	check(event.maxHp==460,"adventure foes no longer use obsolete HP")
	print("DIFFICULTY TESTS: ","OK" if failures==0 else str(failures)+" failures")
	quit(0 if failures==0 else 1)
