extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const B=preload("res://game/biomes.gd")
const L=preload("res://game/lineage_rules.gd")
const E=preload("res://game/lineage_advancement.gd")
const T=preload("res://game/quest_tracker.gd")
var failures:=0
func check(ok:bool,label:String)->void:
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func place(m,foe:Dictionary)->bool:
	for d in B.STEPS:
		var pos:Vector2i=B.point(foe)+d
		if m._walkable(pos) and not m._occupied(pos):
			m.state.player.x=pos.x;m.state.player.y=pos.y
			return true
	return false
func travel(m,to:String)->bool:
	var route:Array=T.route(m.state.mapId,to,m.state.player)
	if route.is_empty():return false
	for edge in route:
		m.dismiss_notice()
		var from:String=m.state.mapId
		if edge.kind=="passage":m.interact(edge.point)
		else:m.go_to(edge.point)
		for i in 2500:
			if m.state.mapId!=from or m.state.notice!=null:break
			m.tick(0.12)
		if m.state.mapId!=edge.to:return false
	return m.state.mapId==to
func _run()->void:
	var m:=M.new()
	var fastest:=999.0
	var slowest:=0.0
	var most_potions:=0
	var victories:=0
	for race in L.SPELLS:
		for weapon in L.STARTER_WEAPONS.values():
			seed(1340)
			m.start({"name":"Fundamentos","race":race,"starterWeapon":weapon})
			var p:Dictionary=m.state.player
			check(p.level==1 and p.equipment.weapon==weapon and p.maxHp==C.CLASSES[p.avatar.classId].hp and p.maxMana==C.CLASSES[p.avatar.classId].mana and (p.avatar.classId!="guardian" or p.equipment.get("shield")=="woodshield"),"actual class origin "+race+"/"+weapon)
			m._destination("cave",C.MAPS.cave.start)
			var f:Dictionary=m.state.enemies[0]
			check(place(m,f),"starter position "+race+"/"+weapon)
			m.state.enemies=[f]
			check(m.interact(B.point(f)),"click target "+race+"/"+weapon)
			var elapsed:=0.0
			var potions:=0
			while elapsed<100 and f.alive and m.state.mapId=="cave" and m.state.notice==null:
				if p.hp<=p.maxHp*0.50 and m.use_item("health"):potions+=1
				if p.mana<15:m.use_item("mana")
				var innate:Dictionary=L.ability(race,"racial_"+race)
				if p.hp<p.maxHp*0.70 or (innate.has("manaGain") and p.mana<p.maxMana*0.50):
					m.cast_class_skill(innate.id)
				m.cast_class_skill(L.skills(race)[0].id)
				m.tick(0.12)
				elapsed+=0.12
			var won:bool=not f.alive and m.state.mapId=="cave" and p.hp>0
			check(won,"starter 1:1 "+race+"/"+weapon)
			print("STARTER ",race,"/",weapon,": ",roundi(elapsed),"s, HP=",p.hp,", potions=",potions,", win=",won)
			if won:
				victories+=1
				fastest=minf(fastest,elapsed);slowest=maxf(slowest,elapsed);most_potions=maxi(most_potions,potions)
		# Level progression through actual award logic, not fabricated stats.
		var p:Dictionary=m.state.player
		for level in range(p.level+1,101):
			var hp:int=p.maxHp
			var mana:int=p.maxMana
			var attack:int=p.attack
			m._award_xp(p.nextXp-p.xp)
			check(p.level==level and p.maxHp==hp+10 and p.maxMana==mana+11 and p.attack>=attack and p.xp==0 and p.nextXp>0,"progression "+race+"/"+str(level))
		check(m.restore(JSON.stringify(m.save())) and m.state.player.level==100 and m.state.player.avatar.race==race,"level 100 save "+race)
		# Actual public travel in both directions, without teleporting to exits.
		m.start({"name":"Peregrino","race":race,"starterWeapon":"bow"})
		var city:String=m.state.mapId
		check(travel(m,"village"),"outbound "+race)
		check(travel(m,city),"return "+race)
		check(m.state.player.level==1,"road travel does not grant levels "+race)
	# Every gate and discoverable passage must have a valid walkable arrival.
	var gates:=0
	for map in C.MAPS.values():
		for gate in map.exits+map.features.filter(func(f):return f.kind=="passage"):
			gates+=1
			check(C.MAPS.has(gate.to) and gate.has("spawn"),"destination "+map.id+"/"+str(gate.to))
			if C.MAPS.has(gate.to) and gate.has("spawn"):
				check(B.walkable(C.MAPS[gate.to],B.point(gate.spawn)),"walkable arrival "+map.id+"/"+gate.to)
	print("FOUNDATIONS: ",victories,"/36 starter victories; ",roundi(fastest),"–",roundi(slowest),"s; max potions ",most_potions,"; ",gates," transitions; ",failures," failures")
	quit(1 if failures else 0)
