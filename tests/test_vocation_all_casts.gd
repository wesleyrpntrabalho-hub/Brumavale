extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const V=preload("res://game/vocation_rules.gd")
var failures:int=0
var casts:int=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var m:=M.new()
	m.start({"name":"Test","race":"human","classId":"guardian","vocationMode":true})
	m._destination("cave",C.MAPS.cave.start)
	m.dismiss_notice()
	var p:Dictionary=m.state.player
	var foes:Array=m.state.enemies.duplicate(true)
	var source:Dictionary={}
	for foe in foes:
		if m._can_possess(foe,"host"):
			source=foe.duplicate(true)
			break
	check(not source.is_empty(),"eligible ordinary foe fixture")
	if source.is_empty():
		quit(1)
		return
	# Fixture uses real map collision and a durable ordinary enemy, but does
	# not alter campaign files or exercise all live encounter combinations.
	m.state.enemies=[]
	var origin:Vector2i=M.NO_TILE
	var map:Dictionary=C.MAPS.cave
	for y in range(2,int(map.height)-2):
		for x in range(2,int(map.width)-2):
			var cell:=Vector2i(x,y)
			if m._vocation_safe_cell(cell) and m._vocation_safe_cell(cell+Vector2i.UP) and m._vocation_safe_cell(cell+Vector2i.DOWN) and m._vocation_safe_cell(cell+Vector2i.LEFT) and m._vocation_safe_cell(cell+Vector2i.RIGHT):
				origin=cell
				break
		if origin!=M.NO_TILE:break
	check(origin!=M.NO_TILE,"four-way safe fixture")
	if origin==M.NO_TILE:
		quit(1)
		return
	for race in V.CATALOG:
		for class_id in V.CLASSES:
			p.avatar.race=race
			p.avatar.classId=class_id
			p.equipment.weapon=C.CLASSES[class_id].weapon
			p.inventory[p.equipment.weapon]=1
			p.level=35
			p.maxHp=600
			p.maxMana=300
			p.attack=30
			for spec in V.skills(race,class_id):
				var foe:Dictionary=source.duplicate(true)
				foe.x=origin.x+1
				foe.y=origin.y
				foe.maxHp=100000
				foe.hp=100000
				foe.alive=true
				m.state.enemies=[foe]
				m.state.notice=null
				m.state.targetId=foe.id
				m.state.path=[]
				m.state.summons.clear()
				m.state.possessions.clear()
				m.state.vocationWalls=[]
				m.state.vocationTraps=[]
				m._vocation_marks.clear()
				m._vocation_zones.clear()
				m.state.classCooldowns.clear()
				m.state.effects=[]
				for key in m.state.cooldowns:m.state.cooldowns[key]=0.0
				p.x=origin.x
				p.y=origin.y
				p.facing="down"
				p.hp=300
				p.mana=300
				p.formLock=0.0
				p.afflictions.clear()
				var ok:bool=m.cast_class_skill(spec.id)
				check(ok,"cast "+str(spec.id)+" "+str(spec.behavior))
				if not ok:continue
				casts+=1
				check(p.mana==300-int(spec.cost),"mana "+str(spec.id))
				check(float(m.state.classCooldowns.get(spec.id,0))>0,"cooldown "+str(spec.id))
				check(not m.cast_class_skill(spec.id),"repeat blocked "+str(spec.id))
				match str(spec.behavior):
					"summon_army","spectral_volley":check(m.state.summons.size()==2,"two summons "+str(spec.id))
					"wall":check(m.state.vocationWalls.size()==1 and not m._walkable(m._point(m.state.vocationWalls[0])),"wall collision")
					"trap":
						check(m.state.vocationTraps.size()==1,"trap deployed")
						m._tick_vocation_objects(.5)
						check(m.state.vocationTraps.is_empty() and foe.hp<foe.maxHp,"trap triggered")
					"teleport":check(m._point(p)!=origin,"teleport moved hero")
					"possess":check(m.state.possessions.has(foe.id),"possession")
					"form":check(m.state.cooldowns.form>0,"transformation")
					"heal":check(p.hp>300,"healing")
					"zone","gravity_zone","storm":check(m._vocation_zones.size()==1,"persistent area")
					_:
						if spec.shape!="self" and float(spec.factor)>0:check(foe.hp<foe.maxHp,"damage "+str(spec.id))
	print("VOCATION ALL CASTS: ",casts,"/180; failures=",failures)
	quit(1 if failures else 0)
