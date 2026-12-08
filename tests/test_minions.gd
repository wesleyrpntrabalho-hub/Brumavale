extends SceneTree
const C=preload("res://game/content.gd")
const B=preload("res://game/biomes.gd")
const Model=preload("res://game/model.gd")
const Living=preload("res://game/living_world.gd")
const Lore=preload("res://game/living_rules.gd")
var failures:=0

func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
	if not ok:
		failures+=1
		push_error(label)

func _adjacent(m,enemy:Dictionary)->bool:
	for d in B.STEPS:
		var cell:Vector2i=B.point(enemy)+d
		if m._walkable(cell) and not m._occupied(cell):
			m.state.player.x=cell.x
			m.state.player.y=cell.y
			return true
	return false

func _run()->void:
	seed(618)
	var m=Model.new()
	m.start({"name":"Minions","classId":"guardian"})
	var fresh:Dictionary=m.save()
	var previous:Dictionary=fresh.duplicate(true)
	var total:=0
	var all_foes:=0
	var hps:Dictionary={}
	for id in C.MAPS:
		var map:Dictionary=C.MAPS[id]
		var found:=0
		for i in map.enemies.size():
			var spawn:Dictionary=map.enemies[i]
			var enemy:Dictionary=fresh.worlds[id].enemies[i]
			var spec:Dictionary=C.ENEMY_TYPES[spawn.type]
			var old:Dictionary=previous.worlds[id].enemies[i]
			all_foes+=1
			if enemy.rank!="minion":
				check(enemy.maxHp==B.previous_spawn_hp(map,spawn,spec),"unselected foe unchanged "+enemy.id)
				continue
			total+=1;found+=1
			hps[enemy.maxHp]=int(hps.get(enemy.maxHp,0))+1
			check(enemy.maxHp==B.minion_hp(map,spawn) and enemy.hp==enemy.maxHp and enemy.maxHp<B.previous_spawn_hp(map,spawn,spec),"minion life and legacy rank "+enemy.id)
			check(not B.challenge(enemy) and not B.opt_in(enemy) and not enemy.get("elite",false) and not Living.RARE.has(enemy.id) and not B.legacy_boss(enemy.type,spec),"ordinary creature, never a leader "+enemy.id)
			check(B.attack_damage(map,spec,enemy,int(spec.damage)+2)<=7 and B.minion_reward(enemy,int(spec.xp))<=24 and B.minion_reward(enemy,int(spec.gold),true)<=5,"bounded damage and loot "+enemy.id)
			check(Lore.enemy_name(enemy,spec.name).ends_with("Minion"),"display name "+enemy.id)
			# Exact 1.63 ordinary-pawn world records, including wounds and kills.
			old.rank="pawn"
			old.maxHp=B.previous_spawn_hp(map,spawn,spec)
			old.hp=roundi(old.maxHp*.5) if found%2==1 else 0
			old.alive=old.hp>0
			old.respawn=8.0 if not old.alive else 0.0
		check(found==B.MINION_SPAWNS.get(id,{}).size(),"all authored IDs resolve "+id)
		if map.get("town",false):check(found==0,"safe city "+id)
	check(total>10 and total<all_foes/10 and hps.has(100) and hps.has(150) and hps.has(180) and hps.has(240),"selected variety, majority unaffected")
	print("MINION POPULATION: ",total," / ",all_foes," · health ",hps)
	# Every original birth city has a small hunting group near at least one
	# existing public exit; no changes to routes or coordinates are necessary.
	var cities:Array=["village","capital","harbor"]+C.HOMELANDS.CITIES.keys()
	for id in cities:
		var map:Dictionary=C.MAPS[id]
		var nearby:=false
		for gate in map.exits+map.features.filter(func(f):return f.get("kind")=="passage" and f.get("public",false)):
			var dest:Dictionary=C.MAPS[gate.to]
			for e in fresh.worlds[gate.to].enemies:
				if e.rank=="minion" and e.maxHp in [100,150] and B.point(e).distance_to(B.point(gate.spawn))<=20:nearby=true
		check(nearby,"starter hunting near "+id)
	previous.player.gold=157
	previous.player.xp=3
	check(m.restore(JSON.stringify(previous)),"1.63 save migration")
	var upgraded:Dictionary=m.save()
	check(upgraded.version==14 and upgraded.player.gold==157 and upgraded.player.xp==3 and upgraded.quest.stage==previous.quest.stage and upgraded.quest.bossDefeated==previous.quest.bossDefeated and upgraded.quest.huntHistory.cave==3,"save preserves progress")
	for id in B.MINION_SPAWNS:
		for i in upgraded.worlds[id].enemies.size():
			var now:Dictionary=upgraded.worlds[id].enemies[i]
			if now.rank!="minion":continue
			var old:Dictionary=previous.worlds[id].enemies[i]
			check(now.alive==old.alive and now.hp==(roundi(now.maxHp*float(old.hp)/old.maxHp) if old.alive else 0) and now.respawn==old.respawn,"wound and respawn preserved "+now.id)
	check(m.restore(JSON.stringify(upgraded)),"new save reload")
	var latest:Dictionary=m.save()
	for id in B.MINION_SPAWNS:
		for i in latest.worlds[id].enemies.size():
			var a:Dictionary=latest.worlds[id].enemies[i]
			var b:Dictionary=upgraded.worlds[id].enemies[i]
			if a.rank=="minion":check(a.hp==b.hp and a.maxHp==b.maxHp and a.alive==b.alive,"no rescaling "+a.id)
	var invalid:Dictionary=previous.duplicate(true)
	invalid.worlds.cave.enemies[0].maxHp=9999
	check(not m.restore(invalid),"reject forged old HP")
	# All three starter styles beat both entrance HP values using actual
	# automatic basic attacks and enemy ticks, without potions or guard.
	for klass in C.CLASSES:
		for id in ["fungo-entrada","fungo-camara"]:
			m.start({"name":"Iniciante","classId":klass})
			m._destination("cave",C.MAPS.cave.start)
			var foe:Dictionary=m._find_id(m.state.enemies,id)
			var hero:Dictionary=m.state.player
			check(_adjacent(m,foe),"stand beside minion")
			m.state.enemies=[foe]
			var spec:Dictionary=C.ENEMY_TYPES[foe.type]
			var old_gold:int=hero.gold
			var before:int=hero.inventory.get(spec.drop,0)
			var ground_before:int=m.state.loot.size()
			check(m._target_enemy(foe),"target minion")
			var time:=0.0
			while foe.alive and m.state.mapId=="cave" and time<45:
				m.tick(.1)
				time+=.1
			check(not foe.alive and m.state.mapId=="cave" and hero.hp>=hero.maxHp*.55,"beginner victory without healing "+klass+"/"+id)
			check(hero.xp==B.minion_reward(foe,int(spec.xp)) and hero.gold-old_gold==B.minion_reward(foe,int(spec.gold),true) and hero.inventory.get(spec.drop,0)==before+1 and m.state.loot.size()==ground_before,"small XP/gold and auto loot "+klass)
			check(m.state.quest.huntHistory.cave==1,"counts for original quest")
			print("REAL MINION DUEL: ",klass," · ",foe.maxHp," PV · ",snappedf(time,.1)," s · remaining ",hero.hp,"/",hero.maxHp," PV")
	print("MINION TESTS: ","OK" if failures==0 else str(failures)+" failures")
	quit(failures)
