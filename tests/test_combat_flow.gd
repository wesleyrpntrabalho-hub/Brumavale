extends SceneTree
const M=preload("res://game/model.gd")
const C=preload("res://game/content.gd")
const AI=preload("res://game/enemy_ai.gd")
const Motion=preload("res://game/actor_motion.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	seed(1680)
	var m:=M.new()
	m.start({"name":"Esquiva","race":"human","starterWeapon":"sword"})
	m._destination("cave",C.MAPS.cave.start)
	var map:Dictionary=C.MAPS.cave.duplicate(true)
	map.width=24;map.height=24;map.npcs=[];map.exits=[];map.features=[];map.resources=[];map.road_tiles={}
	map.tiles=[]
	for y in map.height:
		var row:=""
		for x in map.width:row+="#" if x==0 or y==0 or x==23 or y==23 or Vector2i(x,y)==Vector2i(10,9) else "."
		map.tiles.append(row)
	m._terrain=map
	var p:Dictionary=m.state.player
	p.x=10;p.y=10
	var e:Dictionary={"id":"probe","type":"sentinel","rank":"pawn","x":11,"y":10,"homeX":11,"homeY":10,"hp":400,"maxHp":400,"alive":true,"facing":"left","moveWait":0.0,"attackWait":0.0,"stun":0.0,"slow":0.0,"respawn":0.0,"afflictions":{}}
	AI.reset(e)
	m.state.enemies=[e]
	m.state.targetId=e.id
	var vigor:float=p.stamina
	check(not m.dodge(Vector2i.UP) and p.stamina==vigor,"wall rejects dodge with no cost")
	check(m._begin_enemy_warning(e,"heavy",Vector2i(10,10),0,.82),"fixed threat")
	check(m.dodge() and m._point(p)==Vector2i(7,10),"auto dodge escapes and avoids blocking enemy")
	check(p.stamina==vigor-25 and m.state.targetId==null and not m.dodge(),"cost, cooldown and cancelled attack path")
	check(e.get("dodgeEscape",false),"actual escape tracked")
	var hp:int=p.hp
	m._resolve_enemy_warning(e,C.ENEMY_TYPES[e.type],m._point(p))
	check(p.hp==hp and e.get("counterWindow",0)==2.5,"missed telegraph opens short counter window")
	p.x=10;p.y=10
	m.state.cooldowns.attack=0
	m._basic_attack(e)
	check(not e.has("counterWindow") and m.state.effects.any(func(f):return f.text=="Contra-ataque!"),"one basic strike consumes opening")
	e.counterWindow=2.0
	AI.reset(e)
	check(not e.has("counterWindow") and not e.has("dodgeEscape"),"encounter reset discards transient bonus")
	var signatures:Dictionary={}
	for branch in ["sword","dagger","axe","greatsword","spear","bow","crossbow","staff"]:
		var action:String="shot" if branch in ["bow","crossbow"] else ("cast" if branch=="staff" else "strike")
		var cue:Dictionary={"motionActor":"hero","motionAction":action,"motionWeapon":branch,"motionDX":1.0,"motionDY":0.0,"motionDuration":.25,"ttl":.14}
		var pose:=Motion.sample({"x":0,"y":0,"facing":"right"},"hero",0,1,0,Motion.effect_index([cue]))
		var signature:=str([pose.offset,pose.scale,pose.weapon])
		check(not signatures.has(signature) and pose.offset.length()<=Motion.MAX_OFFSET,"distinct bounded choreography: "+branch)
		signatures[signature]=true
	check(AI.SPECIES_TACTICS.size()==31 and AI.BOSS_FAMILIES.size()==18,"expanded tactical roster")
	print("BRUMAVALE COMBAT FLOW: ","OK" if failures==0 else str(failures)+" failures")
	quit(0 if failures==0 else 1)
