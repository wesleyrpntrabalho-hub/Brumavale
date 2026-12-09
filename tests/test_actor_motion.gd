extends SceneTree
const Motion=preload("res://game/actor_motion.gd")
const Model=preload("res://game/model.gd")
const World=preload("res://game/world_view.gd")
const C=preload("res://game/content.gd")
const E=preload("res://game/lineage_advancement.gd")
var failures:=0
func check(ok:bool,label:String)->void:
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	seed(1540)
	ProjectSettings.set_setting("brumavale/safe_mode",true)
	var world:=World.new()
	root.add_child(world)
	await process_frame
	var m:=Model.new()
	m.terrain_override=world.is_walkable
	m.start({"name":"Animação","race":"human","starterWeapon":"sword"})
	m._destination("cave",C.MAPS.cave.start)
	var p:Dictionary=m.state.player
	var foe:Dictionary={}
	for candidate in m.state.enemies:
		if candidate.alive and candidate.get("rank","pawn")=="pawn" and candidate.hp>p.attack*2+6:
			foe=candidate
			break
	check(not foe.is_empty(),"real cave creature found")
	if foe.is_empty():
		world.queue_free();quit(1);return
	var home:=Vector2i(p.x,p.y)
	var adjacent:=home
	for d in Model.DIRECTIONS:
		var cell:Vector2i=home+d
		if m._walkable(cell) and not m._occupied(cell):
			adjacent=cell
			break
	check(adjacent!=home,"walkable adjacent square")
	# Chained motion samples should start at the last visual position.
	world.update_world(m,0)
	var first:=world._position("probe",{"x":0,"y":0})
	world._position("probe",{"x":1,"y":0})
	world._time+=.06
	var mid:=world._position("probe",{"x":1,"y":0})
	check(first==Vector2.ZERO and mid.x>0 and mid.x<1,"continuous traversal")
	var linked:=world._position("probe",{"x":1,"y":1})
	check(linked.is_equal_approx(mid),"turn begins at previous displayed position")
	world._time+=Motion.TRAVEL_TIME
	check(world._position("probe",{"x":1,"y":1}).is_equal_approx(Vector2(1,1)),"settles at destination")
	check(world._position("probe",{"x":20,"y":20})==Vector2(20,20),"teleport snaps")
	# Independent limb motion must be bounded and directional, not gameplay.
	var walking_a:=Motion.sample(p,"probe",1.0,.5,1,{})
	var walking_b:=Motion.sample(p,"probe",1.0,.5,2,{})
	check(walking_a.grip!=walking_b.grip and walking_a.torso!=walking_b.torso,"alternating shoulder and hand gait")
	check(Vector2(walking_a.grip).length()<4 and Vector2(walking_b.grip).length()<4,"hand movement bounded")
	# Check the newly authored arm key poses without changing the action clock.
	var windup:=Motion.arm_keyframe("strike",.4,"sword")
	var impact:=Motion.arm_keyframe("strike",.6,"sword")
	var casting:=Motion.arm_keyframe("cast",.6,"staff")
	check(windup[0]!=impact[0] and casting[0]!=impact[0],"distinct anticipation, impact and cast limb poses")
	check(Motion.arm_keyframe("strike",0.0)[0]==Vector2.ZERO and Motion.arm_keyframe("strike",1.0)[0]==Vector2.ZERO,"return to idle at existing cue boundaries")
	# Actual basic strike, player hit, enemy preparation and release.
	foe.x=adjacent.x;foe.y=adjacent.y
	m.state.enemies=[foe]
	m.state.cooldowns.attack=0
	m.state.effects=[]
	m._basic_attack(foe)
	check(m.state.effects.any(func(e):return e.get("motionActor")=="hero" and e.get("motionAction")=="strike"),"real basic attack cue")
	check(m.state.effects.any(func(e):return e.get("hurtActor")=="enemy:"+str(foe.id)),"enemy hit cue")
	for v in m.state.effects:v.ttl-=.08
	world.update_world(m,.08)
	var before:=JSON.stringify(m.save())
	var strike:=world._pose(p,"hero",0)
	var hit:=world._pose(foe,"enemy:"+str(foe.id),0,true)
	check(strike.gesture>.5 and absf(strike.weapon)>.2 and strike.offset.length()>0,"weapon/body follow-through")
	check(hit.flash>0 and hit.offset.length()<=Motion.MAX_OFFSET,"damage reaction")
	check(strike.offset.length()<=Motion.MAX_OFFSET,"motion bounded within cell")
	check(Vector2(strike.grip).length()>0 and strike.grip!=strike.off_grip,"independent attack hand motion")
	await process_frame
	check(JSON.stringify(m.save())==before,"renderer never changes gameplay or saved state")
	# Healing draws its own cast and leaves actual mana/HP rules intact.
	m.state.effects=[]
	p.hp=1;p.mana=p.maxMana
	check(m.cast_class_skill(E.HEAL_ID),"real universal heal")
	for v in m.state.effects:v.ttl-=.24
	world.update_world(m,.24)
	var heal:=world._pose(p,"hero",0)
	check(heal.action=="heal" and heal.gesture>0.2 and heal.offset.y<0,"healing pose")
	await process_frame
	p.hp=p.maxHp
	m.state.effects=[]
	check(m._begin_enemy_warning(foe,"heavy",home,0,.82),"real fixed attack warning")
	foe.warning=.25
	world.update_world(m,0)
	var prep:=world._pose(foe,"enemy:"+str(foe.id),0,true)
	var tiles:Array=foe.warningTiles.duplicate(true)
	check(prep.charge>.5 and prep.scale.y<1 and prep.offset.length()>0,"anticipation pose")
	await process_frame
	m._resolve_enemy_warning(foe,C.ENEMY_TYPES[foe.type],home)
	check(m.state.effects.any(func(e):return e.kind=="enemy_impact" and e.tiles==tiles and e.get("motionActor")=="enemy:"+str(foe.id)),"release preserves exact warning cells")
	for v in m.state.effects:v.ttl-=.09
	world.update_world(m,.09)
	check(world._pose(foe,"enemy:"+str(foe.id),0,true).gesture>.1,"enemy attack follow-through")
	await process_frame
	# Death feedback comes from the real damage event but is not a new enemy.
	m.state.effects=[]
	m._damage_enemy(foe,foe.hp,"skill")
	check(not foe.alive and m.state.effects.any(func(e):return e.has("fallenType")),"death cue")
	world.update_world(m,.03)
	check(world._actors.any(func(actor):return actor.kind=="fallen"),"visible fading body")
	await process_frame
	m.state.effects=[]
	world.update_world(m,.6)
	check(not world._actors.any(func(actor):return actor.kind=="fallen") and world._motion_cues.is_empty(),"transient cues discarded")
	check(world._hero_textures.size()<=128 and world._spell_lights.is_empty(),"Android cache and lights unchanged")
	check(not m.save().has("effects"),"no new save fields")
	world.queue_free()
	await process_frame
	print("BRUMAVALE ANIMATION: ","OK" if failures==0 else str(failures)+" failures")
	quit(0 if failures==0 else 1)
